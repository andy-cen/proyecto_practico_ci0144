#!/bin/bash
set -euo pipefail
shopt -s nullglob

REPO="/srv/backups"
DEST="$REPO/freeipa/ipa01.sjo"
INCOMING="$DEST/incoming"
UUID="a5305de0-adb6-4365-945b-818b155df4ad"

# Impedir escrituras si el disco de respaldos no está montado.
mountpoint -q "$REPO" || {
    echo "ERROR: repositorio no montado"
    exit 1
}

[[ "$(findmnt -n -o UUID --target "$REPO")" == "$UUID" ]] || {
    echo "ERROR: UUID del repositorio incorrecto"
    exit 1
}

stage=""
trap 'if [[ -n "$stage" && -d "$stage" ]]; then rm -rf -- "$stage"; fi' EXIT

for ready in "$INCOMING"/ipa-full-*.ready; do
    [[ -d "$ready" && ! -L "$ready" ]] || continue

    name="${ready##*/}"
    name="${name%.ready}"

    [[ "$name" =~ ^ipa-full-[0-9]{4}-[0-9]{2}-[0-9]{2}-[0-9]{2}-[0-9]{2}-[0-9]{2}$ ]] || {
        echo "ERROR: nombre de respaldo inválido"
        exit 1
    }

    [[ ! -e "$DEST/$name" ]] || {
        echo "ERROR: el respaldo ya existe: $name"
        exit 1
    }

    for file in header ipa-full.tar SHA256SUMS; do
        [[ -f "$ready/$file" && ! -L "$ready/$file" ]] || {
            echo "ERROR: archivo faltante o inválido: $file"
            exit 1
        }
    done

    # Copiar a una ubicación temporal protegida.
    stage="$(mktemp -d "$DEST/.validando.XXXXXXXX")"

    cp -- "$ready/header" "$ready/ipa-full.tar" \
       "$ready/SHA256SUMS" "$stage/"

    chown root:root "$stage"/*
    chmod 600 "$stage"/*

    # Aceptar únicamente los dos archivos esperados en el manifiesto.
    [[ "$(wc -l < "$stage/SHA256SUMS")" -eq 2 ]]
    grep -Eq '^[a-f0-9]{64}  header$' "$stage/SHA256SUMS"
    grep -Eq '^[a-f0-9]{64}  ipa-full.tar$' "$stage/SHA256SUMS"

    # Comprobar integridad y lectura del archivo TAR.
    (
        cd "$stage"
        sha256sum --status -c SHA256SUMS
    )

    tar -tf "$stage/ipa-full.tar" > /dev/null

    # Archivar sin sobrescribir respaldos anteriores.
    mv -- "$stage" "$DEST/$name"
    stage=""

    # Eliminar únicamente la copia temporal de recepción.
    rm -rf -- "$ready"

    echo "RESPALDO VERIFICADO Y ARCHIVADO: $name"
done
