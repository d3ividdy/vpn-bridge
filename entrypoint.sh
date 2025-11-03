#!/bin/bash
set -e

LOCAL_PORT=${LOCAL_PORT}
REMOTE_IP=${REMOTE_IP}
REMOTE_PORT=${REMOTE_PORT}
PROTOCOL=${PROTOCOL:-tcp}

echo "[*] Iniciando VPN com arquivo: /ovpn/file/client.ovpn"
openvpn --config /ovpn/file/client.ovpn --daemon

echo "[*] Aguardando interface tun0..."
until ip addr show tun0 &>/dev/null; do
  sleep 1
done
echo "[✓] VPN conectada!"

echo "[*] Encaminhando container:${LOCAL_PORT} -> ${REMOTE_IP}:${REMOTE_PORT}"
if [ "$PROTOCOL" = "udp" ]; then
  exec socat udp-listen:${LOCAL_PORT},fork,reuseaddr udp-sendto:${REMOTE_IP}:${REMOTE_PORT}
else
  exec socat tcp-listen:${LOCAL_PORT},fork,reuseaddr tcp-connect:${REMOTE_IP}:${REMOTE_PORT}
fi
