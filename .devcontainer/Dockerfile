FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       xfce4 \
       xfce4-goodies \
       xrdp \
       xorgxrdp \
       dbus-x11 \
       x11-xserver-utils \
    && (adduser xrdp ssl-cert || true) \
    && printf '#!/bin/sh\nexec startxfce4\n' > /etc/xrdp/startwm.sh \
    && chmod 0755 /etc/xrdp/startwm.sh \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*
