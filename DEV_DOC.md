# Documentation développeur

## Prérequis
VM Linux (Debian) avec Docker, le plugin Docker Compose, make et openssl.
Ajoutez `127.0.0.1 saibelab.42.fr` dans `/etc/hosts`.

## Configuration
- `srcs/.env` : login, domaine, noms de la base, des utilisateurs, etc.
- `secrets/*.txt` : mots de passe. Ils sont générés par `make` s'ils sont absents, et vous pouvez les éditer à la main.

## Build et lancement
```sh
make            # = make up : setup + docker compose up -d --build
make re         # tout reconstruire de zéro
```

## Gestion
```sh
make ps / make logs
docker exec -it mariadb mariadb -u root -p
docker exec -it wordpress wp user list --allow-root
docker volume ls / docker network ls
```

## Données persistantes
- `mariadb_data` → `/home/saibelab/data/mariadb` (monté sur `/var/lib/mysql`)
- `wordpress_data` → `/home/saibelab/data/wordpress` (monté sur `/var/www/html` dans wordpress et nginx)

Les données survivent à `make down`. Seul `make fclean` les supprime.
