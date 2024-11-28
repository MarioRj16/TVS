#!/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "This script must be run as root. Exiting."
    exit 1
fi

CONFIG_FILE="tvsapp"
DB_SERVICE="elasticsearch"

STOP_DB=false

while getopts "db" opt; do
    case $opt in
        d) STOP_DB=true ;;
        *) echo "Usage: $0 [-d]" 
           exit 1 ;;
    esac
done

if [ ! -L "/etc/nginx/sites-enabled/$CONFIG_FILE" ]; then
    echo "The site '$CONFIG_FILE' is not enabled. Exiting without making changes."
    exit 1
fi

PORTS=$(grep -oP 'server localhost:\K[0-9]+' "/etc/nginx/sites-available/$CONFIG_FILE")

for PORT in $PORTS; do
    SERVICE_NAME="tvsapp@$PORT.service"
    echo "Stopping $SERVICE_NAME..."
    systemctl stop "$SERVICE_NAME"
done

# Stop Elasticsearch DB if the -d flag is provided
if $STOP_DB; then
    echo "Stopping database service: $DB_SERVICE..."
    ## systemctl stop "$DB_SERVICE"
fi

rm /etc/nginx/sites-enabled/$CONFIG_FILE

echo "Reloading Nginx..."
systemctl reload nginx

echo "Script completed successfully."
