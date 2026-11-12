#!/bin/bash
set -euo pipefail
umask 077

BACKUP_ROOT="/var/lib/ipa/backup"
REMOTE="backupipa@10.4.18.10"
SSH_KEY="/root/.ssh/ipa_backup_ed25519"

# Impedir ejecuciones simultáneas.
exec 9>/run/lock/ipa-backup-remote.lock

flock -n 9 || {
    echo "ERROR: ya existe un respaldo en ejecución"
    exit 1
}

# Comprobar que se ejecuta como root.
if [[ "$EUID" -ne 0 ]]; then
    echo "ERROR: ejecutar como root"
    exit 1
fi

# Comprobar que existe la clave SSH.
if [[ ! -f "$SSH_KEY" ]]; then
    echo "ERROR: no existe la clave SSH"
    exit 1
fi

# Archivos temporales para identificar y verificar el respaldo.
MARKER=$(mktemp /run/ipa-backup-start.XXXXXX)
MANIFEST=$(mktemp /run/ipa-backup-sha256.XXXXXX)

trap 'rm -f -- "$MARKER" "$MANIFEST"' EXIT

echo "=== INICIANDO RESPALDO COMPLETO DE FREEIPA ==="

ipa-backup

echo "=== IDENTIFICANDO RESPALDO GENERADO ==="

mapfile -d '' -t BACKUPS < <(
    find "$BACKUP_ROOT" \
      -mindepth 1 \
      -maxdepth 1 \
      -type d \
      -name 'ipa-full-*' \
      -newer "$MARKER" \
      -print0
)

if [[ "${#BACKUPS[@]}" -ne 1 ]]; then
    echo "ERROR: no se identificó exactamente un respaldo nuevo"
    exit 1
fi

BACKUP_DIR="${BACKUPS[0]}"
BACKUP_NAME="${BACKUP_DIR##*/}"

if [[ ! "$BACKUP_NAME" =~ ^ipa-full-[0-9]{4}-[0-9]{2}-[0-9]{2}-[0-9]{2}-[0-9]{2}-[0-9]{2}$ ]]; then
    echo "ERROR: nombre de respaldo inesperado"
    exit 1
fi

# Verificar archivos obligatorios.
for FILE in header ipa-full.tar; do
    if [[ ! -f "$BACKUP_DIR/$FILE" ]]; then
        echo "ERROR: falta $FILE"
        exit 1
    fi
done

echo "Respaldo: $BACKUP_NAME"

echo "=== GENERANDO SHA256 ==="

(
    cd "$BACKUP_DIR"
    sha256sum header ipa-full.tar
) > "$MANIFEST"

cat "$MANIFEST"

echo "=== TRANSFIRIENDO RESPALDO A LIM ==="

# El directorio .ready se publica únicamente
# después de transferir todos los archivos.

sftp \
  -b - \
  -o BatchMode=yes \
  -o IdentitiesOnly=yes \
  -o StrictHostKeyChecking=yes \
  -o ConnectTimeout=10 \
  -i "$SSH_KEY" \
  "$REMOTE" <<SFTP
mkdir $BACKUP_NAME.uploading
put $BACKUP_DIR/header $BACKUP_NAME.uploading/header
put $BACKUP_DIR/ipa-full.tar $BACKUP_NAME.uploading/ipa-full.tar
put $MANIFEST $BACKUP_NAME.uploading/SHA256SUMS
rename $BACKUP_NAME.uploading $BACKUP_NAME.ready
bye
SFTP

echo "=== TRANSFERENCIA COMPLETADA ==="
echo "Respaldo enviado: $BACKUP_NAME"
echo "Pendiente de validación y archivado por LIM."
