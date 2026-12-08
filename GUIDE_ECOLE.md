# Guide : rendre Inception depuis l'école

Les postes de 42 sont sous Linux avec VirtualBox installé, mais **sans `sudo`**.
On travaille donc dans une **VM Debian**, où l'on est administrateur.

---

## 1. Créer la VM (une seule fois, environ 30 min)

1. **Dossier de la VM** : ne pas la mettre dans le home (trop petit).
   Dans VirtualBox : *Fichier → Paramètres → Général → Dossier par défaut des machines*.
   Mettre `/sgoinfre/saibelab` (ou `/goinfre/saibelab` selon le campus).
   ⚠️ Sur certains campus `goinfre` est vidé régulièrement : vérifier lequel garde les fichiers.
2. **ISO** : télécharger Debian 12 *netinst* sur https://www.debian.org/distrib/
3. **Créer la VM** (*Nouvelle*) :
   - nom `inception`, type Linux, Debian 64-bit
   - **4 Go de RAM, 2 CPU, disque de 20 Go**
   - cocher *Skip unattended installation*
4. **Installer Debian** :
   - nom d'utilisateur : **`saibelab`** (le projet utilise `/home/saibelab/data`)
   - logiciels : **Environnement de bureau (XFCE)** et **serveur SSH**

---

## 2. Préparer la VM (une seule fois)

Dans un terminal de la VM :

```sh
su -
apt update && apt install -y sudo git make curl ca-certificates openssl
usermod -aG sudo saibelab
exit
```

➡️ **Se déconnecter puis se reconnecter** (pour que `sudo` soit actif).

Installer Docker :

```sh
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian bookworm stable" | sudo tee /etc/apt/sources.list.d/docker.list
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo usermod -aG docker saibelab
echo "127.0.0.1 saibelab.42.fr" | sudo tee -a /etc/hosts
```

➡️ **Se déconnecter puis se reconnecter** (pour le groupe `docker`).

Vérifier :

```sh
docker run --rm hello-world
docker compose version
```

---

## 3. Récupérer le projet et le lancer

```sh
git clone <url_du_depot> ~/inception
cd ~/inception
make
make ps        # mariadb, wordpress, nginx doivent être "Up"
```

`make` génère automatiquement les mots de passe dans `secrets/` (dossier non versionné).

---

## 4. Tester

### Dans le navigateur (Firefox dans la VM)
- https://saibelab.42.fr : accepter le certificat auto-signé, le site WordPress s'affiche
- https://saibelab.42.fr/wp-admin : utilisateur `boss`, mot de passe dans `secrets/wp_admin_password.txt`

### En ligne de commande

```sh
# HTTPS OK, HTTP (port 80) doit échouer
curl -k -I https://saibelab.42.fr
curl -I http://saibelab.42.fr

# TLS 1.2/1.3 uniquement
openssl s_client -connect saibelab.42.fr:443 -tls1_2 </dev/null | grep Protocol   # OK
openssl s_client -connect saibelab.42.fr:443 -tls1_1 </dev/null                   # doit échouer

# Réseau et volumes
docker network ls | grep inception
docker volume ls
docker volume inspect mariadb_data wordpress_data | grep device   # /home/saibelab/data/...

# Utilisateurs WordPress (admin = boss, sans "admin" dans le nom)
docker exec wordpress wp user list --allow-root

# Base de données
docker exec -it mariadb mariadb -u wpuser -p"$(cat secrets/db_password.txt)" wordpress
#   SHOW TABLES;   puis   exit
docker exec -it mariadb mariadb -u root     # doit renvoyer "Access denied"

# Redémarrage automatique après un crash
docker kill nginx && sleep 5 && make ps     # nginx revient "Up"

# Vérifications du code (ne doivent rien trouver)
grep -rn "latest\|tail -f\|sleep infinity\|while true\|network: host\|links:" srcs/
grep -rni "password" srcs/requirements/*/Dockerfile
```

### Persistance
1. Écrire un commentaire ou modifier une page sur le site.
2. Redémarrer la VM : `sudo reboot`
3. `cd ~/inception && make`
4. La modification doit toujours être là.

### Repartir de zéro
```sh
make fclean   # supprime tout, données comprises
make          # tout doit se reconstruire
```

---

## 5. Rendre le projet

L'URL du dépôt de rendu se trouve sur la page du projet dans l'intra.

```sh
cd ~/inception
git remote add vogsphere <url_intra>
git push vogsphere main
```

✅ Vérifier que **`secrets/` n'est pas dans le dépôt** (`git ls-files | grep secrets` ne doit rien afficher).

---

## 6. Le jour de l'évaluation

- La VM doit être **prête à l'avance** : allumée, Docker installé et fonctionnel.
- L'évaluateur clone le dépôt de rendu, lit le code, lance `make` et fait ses tests (section 4).
- Questions probables :
  - différence entre VM et Docker
  - PID 1 et pourquoi utiliser `exec` dans les scripts
  - pourquoi pas de `tail -f` / `sleep infinity`
  - volumes nommés et bind mounts
  - réseau Docker (bridge) et `network: host`
  - Docker secrets et variables d'environnement
  - rôle de `fastcgi_pass wordpress:9000`
  - TLS 1.2/1.3 et certificat auto-signé
  - ce que fait `docker compose`, différence entre image et conteneur

---

## Récap

| Quand | Quoi |
|---|---|
| Une seule fois | Créer la VM, installer Debian, sudo, git, Docker |
| À chaque session | `git clone` / `git pull`, puis `make` |
| Avant de rendre | Tous les tests de la section 4, persistance après reboot |
| Rendu | `git push` sur vogsphere, sans `secrets/` |
