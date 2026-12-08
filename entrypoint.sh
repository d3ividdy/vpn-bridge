#!/bin/bash
set -e

LOCAL_PORT=${LOCAL_PORT}
REMOTE_IP=${REMOTE_IP}
REMOTE_PORT=${REMOTE_PORT}
PROTOCOL=${PROTOCOL:-tcp}  # tcp ou udp

# O container vive enquanto o OpenVPN e o socat viverem: o primeiro que sair encerra o script com erro, e o
# restart: always do compose sobe os dois de novo. Com o OpenVPN em --daemon, a morte dele deixava o container
# "Up" sem tun0, porque só o socat segurava o processo principal.

# No docker stop, encerra os filhos e sai sem erro (o bash como PID 1 só atende o SIGTERM com trap).
encerrar() {
  echo "[*] Sinal de parada recebido; encerrando OpenVPN e socat"
  kill $(jobs -p) 2>/dev/null || true
  wait 2>/dev/null || true
  exit 0
}
trap encerrar TERM INT

echo "[*] Iniciando VPN com arquivo: /ovpn/file/client.ovpn"
# Sem --daemon: o OpenVPN fica filho deste script, e o log dele vai para o docker logs.
openvpn --config /ovpn/file/client.ovpn &
VPN_PID=$!

echo "[*] Aguardando interface tun0..."
until ip addr show tun0 &>/dev/null; do
  if ! kill -0 "$VPN_PID" 2>/dev/null; then
    wait "$VPN_PID" && codigo=0 || codigo=$?
    echo "[x] OpenVPN saiu antes de subir o tun0 (código ${codigo}); encerrando para o Docker reiniciar"
    exit 1
  fi
  sleep 1
done
echo "[✓] VPN conectada!"

echo "[*] Encaminhando container:${LOCAL_PORT} -> ${REMOTE_IP}:${REMOTE_PORT}"
if [ "$PROTOCOL" = "udp" ]; then
  socat udp-listen:${LOCAL_PORT},fork,reuseaddr udp-sendto:${REMOTE_IP}:${REMOTE_PORT} &
else
  socat tcp-listen:${LOCAL_PORT},fork,reuseaddr tcp-connect:${REMOTE_IP}:${REMOTE_PORT} &
fi
SOCAT_PID=$!

# Espera o primeiro dos dois sair. A reconexão normal (ping-restart) acontece dentro do mesmo processo do
# OpenVPN, com o tun0 mantido pelo persist-tun do perfil, e não derruba o container.
set +e
wait -n -p saiu "$VPN_PID" "$SOCAT_PID"
codigo=$?
if [ "$saiu" = "$VPN_PID" ]; then quem="OpenVPN"; else quem="socat"; fi
echo "[x] ${quem} saiu (código ${codigo}); encerrando para o Docker reiniciar"
kill $(jobs -p) 2>/dev/null
exit 1