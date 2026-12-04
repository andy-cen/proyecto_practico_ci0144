#!/usr/bin/env bash

set -Eeuo pipefail
umask 077

APP="${1:?Aplicacion requerida}"

case "$APP" in
    aula|nube|soporte) ;;
    *) exit 1 ;;
esac

CERT="/etc/pki/tls/certs/${APP}.crt"
KEY="/etc/pki/tls/private/${APP}.key"
DEST="/etc/haproxy/certs/${APP}.pem"

openssl verify \
    -CAfile /etc/ipa/ca.crt \
    -verify_hostname "${APP}.g04.ci0144.cr" \
    "$CERT"

# Verificar que el certificado y la clave coincidan
CERT_PUB=$(openssl x509 -in "$CERT" -pubkey -noout)
KEY_PUB=$(openssl pkey -in "$KEY" -pubout)

if [ "$CERT_PUB" != "$KEY_PUB" ]; then
    echo "Error: certificado y clave no coinciden" >&2
    exit 1
fi

TEMP=$(mktemp "/etc/haproxy/certs/.${APP}.XXXXXX")

trap 'rm -f "$TEMP"' EXIT

cat "$CERT" "$KEY" > "$TEMP"

chmod 600 "$TEMP"
chown root:root "$TEMP"

mv -f "$TEMP" "$DEST"

restorecon "$DEST"

if systemctl is-active --quiet haproxy; then
    /usr/sbin/haproxy -c \
        -f /etc/haproxy/haproxy.cfg

    systemctl reload haproxy
fi

logger -t etapa-4 \
    "Certificado HAProxy actualizado: ${APP}"
