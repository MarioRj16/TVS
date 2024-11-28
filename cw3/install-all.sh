#!/bin/bash

# Constants
BASE_DIR="/opt/isel/tvs/tvsapp"
SCRIPT_DIR="$BASE_DIR/scripts"
NGINX_DIR="/etc/nginx/sites-available"
NGINX_ENABLED_DIR="/etc/nginx/sites-enabled"
SYSTEMD_DIR="/etc/systemd/system"
SOCKET_FILE="/run/isel/tvsctld/request"
TVSGRP="tvsgroup"
BIN_DIR="/opt/isel/tvs/tvsapp/bin"

if [[ $EUID -ne 0 ]]; then
  echo "This script must be run as root"
  exit 1
fi

echo "Compiling tvsctl and tvsctld..."
if ! go build -o tvsctl-cli/src/tvsctl tvsctl-cli/src/tvsctl.go; then
  echo "Failed to compile tvsctl"
  exit 1
fi
if ! go build -o tvsctl-srv/src/tvsctld tvsctl-srv/src/tvsctld.go; then
  echo "Failed to compile tvsctld"
  exit 1
fi

echo "Creating necessary directories..."
mkdir -p "$BIN_DIR"
mkdir -p "$SCRIPT_DIR"
mkdir -p "$(dirname "$SOCKET_FILE")"

echo "Copying binaries..."
cp tvsctl-cli/src/tvsctl "$BIN_DIR/"
cp tvsctl-srv/src/tvsctld "$BIN_DIR/"
chmod 750 tvsctl-cli/src/tvsctl "$BIN_DIR/tvsctl"

echo "Copying management scripts..."
cp tvsctl-srv/bin/scripts/*.sh "$SCRIPT_DIR/"
chmod 750 "$SCRIPT_DIR/"*.sh

echo "Setting permissions for the socket directory..."
chown root:$TVSGRP "$(dirname "$SOCKET_FILE")"
chmod 770 "$(dirname "$SOCKET_FILE")"

echo "Configuring systemd service and socket files..."
cp tvsctl-srv/etc/service/tvsctld.service "$SYSTEMD_DIR/"
cp tvsctl-srv/etc/socket/tvsctld.socket "$SYSTEMD_DIR/"
chmod 644 "$SYSTEMD_DIR/tvsctld.service" "$SYSTEMD_DIR/tvsctld.socket"

echo "Reloading systemd..."
systemctl daemon-reload

echo "Enabling and starting the socket..."
if systemctl is-active --quiet tvsctld.socket; then
  systemctl restart tvsctld.socket
else
  echo "Starting tvsctld.socket..."
  systemctl start tvsctld.socket
fi

cp tvsctl-srv/etc/nginx/tvsapp "$NGINX_DIR/"
# TODO: Should we start nginx if it's not running?
if systemctl is-active --quiet nginx; then
  echo "Nginx is already running."
else 
  echo "Nginx is not running. Starting Nginx..."
  systemctl start nginx
fi

echo "Setting group permissions for $TVSGRP..."
usermod -a -G $TVSGRP $USER

echo "Installation completed successfully!"
echo "Ensure that all scripts and binaries are functioning as expected."
