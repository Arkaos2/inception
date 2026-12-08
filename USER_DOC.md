# Documentation utilisateur

## Services fournis
- Site WordPress accessible en HTTPS sur https://saibelab.42.fr
- Base de données MariaDB (interne, non exposée)

## Démarrer / arrêter
```sh
make        # démarre
make stop   # met en pause
make start  # relance
make down   # arrête et supprime les conteneurs (les données restent)
```

## Accès
- Site : https://saibelab.42.fr (le certificat est auto-signé, acceptez l'avertissement)
- Administration : https://saibelab.42.fr/wp-admin
  - utilisateur : `WP_ADMIN_USER` dans `srcs/.env`
  - mot de passe : `secrets/wp_admin_password.txt`

## Identifiants
Tous les mots de passe sont dans le dossier `secrets/`. Il est généré automatiquement par `make` et n'est pas versionné.

## Vérifier que tout fonctionne
```sh
make ps     # les 3 conteneurs doivent être "Up"
make logs   # journaux
```
