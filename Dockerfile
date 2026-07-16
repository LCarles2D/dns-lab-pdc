FROM ubuntu:22.04

RUN apt-get update && apt-get install -y \
    bind9 \
    bind9utils \
    && rm -rf /var/lib/apt/lists/*

# CREAR LA CARPETA ZONES EXPLÍCITAMENTE
RUN mkdir -p /var/run/named /etc/bind/zones /var/lib/bind && \
    chown -R bind:bind /var/run/named /etc/bind /var/lib/bind

EXPOSE 53/tcp
EXPOSE 53/udp

CMD ["/usr/sbin/named", "-g", "-u", "bind", "-c", "/etc/bind/named.conf"]