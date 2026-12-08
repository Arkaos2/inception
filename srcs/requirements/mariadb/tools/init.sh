#!/bin/sh
set -e

DB_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)
DB_PASSWORD=$(cat /run/secrets/db_password)

mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld /var/lib/mysql

# Premier lancement : le volume est vide, on initialise les tables système
if [ ! -d /var/lib/mysql/mysql ]; then
	echo "[mariadb] Initialisation du datadir..."
	mariadb-install-db --user=mysql --datadir=/var/lib/mysql > /dev/null
fi

# Création de la base et de l'utilisateur WordPress (une seule fois)
if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then
	echo "[mariadb] Création de la base ${MYSQL_DATABASE}..."
	mysqld --user=mysql --bootstrap << EOF
USE mysql;
FLUSH PRIVILEGES;
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
EOF
fi

echo "[mariadb] Démarrage..."
# exec : mysqld devient le PID 1 et reçoit bien les signaux
exec mysqld --user=mysql
