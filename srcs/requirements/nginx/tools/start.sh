#!/bin/sh
set -e

# Certificat auto-signé (généré une seule fois)
if [ ! -f /etc/nginx/ssl/inception.crt ]; then
	openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
		-keyout /etc/nginx/ssl/inception.key \
		-out /etc/nginx/ssl/inception.crt \
		-subj "/C=FR/L=Paris/O=42/CN=${DOMAIN_NAME}"
fi

sed -i "s/__DOMAIN_NAME__/${DOMAIN_NAME}/" /etc/nginx/conf.d/inception.conf

# daemon off : nginx reste au premier plan, PID 1
exec nginx -g "daemon off;"
