LOGIN		:= $(shell grep '^LOGIN=' srcs/.env | cut -d= -f2)
DATA_DIR	:= /home/$(LOGIN)/data
COMPOSE		:= docker compose -f srcs/docker-compose.yml --env-file srcs/.env
SECRETS		:= secrets/db_root_password.txt secrets/db_password.txt \
			   secrets/wp_admin_password.txt secrets/wp_user_password.txt

all: up

# Crée les dossiers des volumes et génère les mots de passe s'ils n'existent pas
setup: $(SECRETS)
	@mkdir -p $(DATA_DIR)/mariadb $(DATA_DIR)/wordpress

secrets/%.txt:
	@mkdir -p secrets
	@openssl rand -base64 18 | tr -d '/+=\n' > $@
	@echo "Secret généré : $@"

up: setup
	$(COMPOSE) up -d --build

down:
	$(COMPOSE) down

stop:
	$(COMPOSE) stop

start:
	$(COMPOSE) start

logs:
	$(COMPOSE) logs -f

ps:
	$(COMPOSE) ps

clean: down
	docker system prune -af

# Supprime TOUT : conteneurs, images, volumes et données persistantes
fclean:
	$(COMPOSE) down -v --rmi all --remove-orphans
	docker system prune -af
	sudo rm -rf $(DATA_DIR)

re: fclean all

.PHONY: all setup up down stop start logs ps clean fclean re
