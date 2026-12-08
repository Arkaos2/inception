*This project has been created as part of the 42 curriculum by saibelab.*

# Inception

## Description
Petite infrastructure web conteneurisée avec Docker Compose :
- **nginx** : seul point d'entrée, HTTPS (TLSv1.2/1.3) sur le port 443 ;
- **wordpress** : WordPress + php-fpm (port 9000, réseau interne) ;
- **mariadb** : base de données (port 3306, réseau interne).

Chaque image est construite depuis `debian:bookworm` (avant-dernière Debian stable).

### Choix techniques
- **Machine virtuelle vs Docker** : une VM émule une machine complète avec son propre noyau ; un conteneur partage le noyau de l'hôte et isole seulement les processus. Il est donc plus léger et démarre plus vite.
- **Secrets vs variables d'environnement** : les variables non sensibles sont dans `srcs/.env`. Les mots de passe sont des *Docker secrets* montés dans `/run/secrets/`. Ils n'apparaissent ni dans `docker inspect` ni dans les images.
- **Réseau Docker vs réseau hôte** : un réseau bridge dédié (`inception`) isole les services. Ils se joignent par leur nom (`mariadb`, `wordpress`), et seul le port 443 est exposé.
- **Volumes Docker vs bind mounts** : on utilise des volumes nommés (`mariadb_data`, `wordpress_data`) gérés par Docker. Leurs données sont stockées dans `/home/saibelab/data`.

## Instructions
```sh
make        # génère les secrets, crée les dossiers de données, build et lance
make down   # arrête
make fclean # supprime tout (y compris les données)
```
Ajoutez `127.0.0.1 saibelab.42.fr` dans `/etc/hosts`, puis ouvrez https://saibelab.42.fr.

## Resources
- https://docs.docker.com/compose/
- https://nginx.org/en/docs/
- https://make.wordpress.org/cli/handbook/
- https://mariadb.com/kb/en/
- IA : utilisée pour générer un squelette du projet. Chaque fichier a ensuite été relu, compris et testé.
