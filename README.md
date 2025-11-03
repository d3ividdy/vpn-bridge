# vpn-bridge

VPN Bridge - Connect Server OpenVPN's with container using socat for map ports

## Use

docker run

```sh
docker run -d \
  --name vpn-bridge-emp-001 \
  --restart always \
  -e LOCAL_PORT=3001 \
  -e REMOTE_IP=10.255.255.10 \
  -e REMOTE_PORT=3000 \
  -e PROTOCOL=tcp \
  -p 3001:3001 \
  -v ./client01.ovpn:/ovpn/file/client.ovpn \
  --cap-add=NET_ADMIN \
  --device /dev/net/tun \
  d3ividdy/vpn-bridge:0.0.1
```

docker compose (v2 builtin)

```yml
services:
  vpn-bridge-emp-001:
    container_name: vpn-bridge-emp-001
    image: d3ividdy/vpn-bridge:0.0.1
    restart: always
    environment:
      - LOCAL_PORT=3001               # porta local exposta
      - REMOTE_IP=10.255.255.10       # IP virtual na VPN do servidor remoto
      - REMOTE_PORT=3000              # porta do serviço na VPN do servidor remoto
      - PROTOCOL=tcp                  # tcp ou udp
    ports:
      - "3001:3001"                   # porta exposta no host
    volumes:
      - ./client01.ovpn:/ovpn/file/client.ovpn
    cap_add:
      - NET_ADMIN
    devices:
      - /dev/net/tun
```

## Envs

| ENV         | Values             | Obs                   |
| ----------- | ------------------ | :-------------------- |
| LOCAL_PORT  | number (ex: 3000)  | Local port container  |
| REMOTE_IP   | ip (ex: 10.0.0.10) | Ip in Virtual Network |
| REMOTE_PORT | number (ex: 3000)  | Remote Server Port    |
| PROTOCOL    | udp / tcp          | Connection Protocol   |

## Notes

```sh
# build
docker build -t d3ividdy/vpn-bridge:<tag> . --no-cache

# push
docker push d3ividdy/vpn-bridge:<tag>
```
