#!/usr/bin/env bash
set -euo pipefail

stage=$1
mkdir "$stage/configs" "$stage/.keys"
cp -R assets "$stage/"
cp configs/config.example.yaml "$stage/configs/"
secret=$(openssl rand -hex 32)
sed "s/^secret:.*/secret: $secret/" configs/config.example.yaml > "$stage/configs/config.yaml"
openssl genrsa -out "$stage/.keys/server.key" 3072
openssl req -new -x509 -sha256 -days 365 \
  -key "$stage/.keys/server.key" -out "$stage/.keys/server.cert" \
  -subj '/O=Marble/CN=Anar K. Jafarov/emailAddress=anar.k.jafarov@gmail.com' \
  -addext 'subjectAltName=DNS:Marble,DNS:localhost,IP:127.0.0.1,IP:::1' \
  -addext 'basicConstraints=critical,CA:FALSE' -addext 'extendedKeyUsage=serverAuth'
chmod 600 "$stage/.keys/server.key"
