FROM alpine:latest

WORKDIR /ovpn

RUN apk add --no-cache openvpn socat bash iproute2

COPY entrypoint.sh .

RUN chmod +x /ovpn/entrypoint.sh

ENTRYPOINT ["/ovpn/entrypoint.sh"]
