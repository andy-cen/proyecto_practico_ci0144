#!/usr/bin/env bash
# CI-0144 - Etapa 4
# Respaldo fisico diario de MariaDB primario SJO

set -Eeuo pipefail
umask 077

readonly BACKUP_DIR="/var/backups/mariadb"
readonly RETENTION=2
readonly TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
readonly ARCHIVE="mariadb-full-${TIMESTAMP}.tar.gz"

# Evitar ejecuciones simultaneas
exec 9>/run/ci0144-mariadb-backup.lock
flock -n 9 || exit 1

# Crear directorio temporal
WORK_DIR="$(mktemp -d "${BACKUP_DIR}/.work.XXXXXX")"

# Limpiar archivos temporales al finalizar
cleanup() {
    rm -rf -- "$WORK_DIR"
}

trap cleanup EXIT
trap 'logger -t etapa4 "ERROR: Fallo respaldo MariaDB SJO"' ERR

echo "[$(date -Is)] Iniciando respaldo MariaDB"

# Generar respaldo fisico completo
mariabackup --backup \
    --open-files-limit=65536 \
    --user=root \
    --target-dir="${WORK_DIR}/full"

# Preparar respaldo para su recuperacion
mariabackup --prepare \
    --open-files-limit=65536 \
    --target-dir="${WORK_DIR}/full"

# Registrar coordenadas para PITR
echo "Coordenadas del binary log:"
cat "${WORK_DIR}/full/xtrabackup_binlog_info"

# Comprimir respaldo
tar -czf "${WORK_DIR}/${ARCHIVE}" \
    -C "${WORK_DIR}/full" .

# Verificar integridad del archivo comprimido
gzip -t "${WORK_DIR}/${ARCHIVE}"

# Publicar respaldo terminado
mv "${WORK_DIR}/${ARCHIVE}" \
    "${BACKUP_DIR}/${ARCHIVE}"

# Mantener unicamente los dos respaldos mas recientes
shopt -s nullglob

BACKUPS=("${BACKUP_DIR}"/mariadb-full-*.tar.gz)

while (( ${#BACKUPS[@]} > RETENTION )); do
    echo "Eliminando respaldo antiguo: ${BACKUPS[0]}"
    rm -- "${BACKUPS[0]}"
    BACKUPS=("${BACKUPS[@]:1}")
done

echo "[$(date -Is)] Respaldo finalizado correctamente"

ls -lh "${BACKUP_DIR}/${ARCHIVE}"

logger -t etapa4 \
    "OK: Respaldo MariaDB SJO completado: ${ARCHIVE}"
