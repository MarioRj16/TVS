#!/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "This script must be run as root. Exiting."
    exit 1
fi

CONFIG_FILE="tvsapp"

touch "/etc/nginx/sites-available/$CONFIG_FILE"

PORTS=$(grep -oP 'server localhost:\K[0-9]+' "/etc/nginx/sites-available/$CONFIG_FILE")

# Start DB
if systemctl is-active --quiet elasticsearch; then
    echo "Database service: elasticsearch is already running."
else
    echo "Starting database service: elasticsearch..."
    systemctl start elasticsearch
fi

for PORT in $PORTS; do
    SERVICE_NAME="tvsapp@$PORT.service"
    echo "Starting $SERVICE_NAME..."
    systemctl start "$SERVICE_NAME"
done

if [ ! -L "/etc/nginx/sites-enabled/$CONFIG_FILE" ]; then
    echo "Enabling site '$CONFIG_FILE'..."
    ln -s /etc/nginx/sites-available/$CONFIG_FILE /etc/nginx/sites-enabled/$CONFIG_FILE
else
    echo "Site '$CONFIG_FILE' is already enabled."
fi

echo "Reloading Nginx..."
systemctl reload nginx

echo "Script completed successfully."
