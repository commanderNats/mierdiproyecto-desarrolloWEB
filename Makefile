~~~{"variant":"standard","title":"Makefile for MySQL database","id":"20251124-007"}
# Makefile for MySQL database

# Container and image names
DB_CONTAINER_NAME = flipbook_mysql_db
DB_IMAGE_NAME = flipbook_mysql_image
DB_PORT = 3307
MYSQL_ROOT_PASSWORD = rootpass
MYSQL_USER = flipbook_user
MYSQL_PASSWORD = apppass123
MYSQL_DATABASE = flipbook_database

# Build Docker image
build:
	docker build -t $(DB_IMAGE_NAME) .

# Run container
run:
	docker run --name $(DB_CONTAINER_NAME) -d -p $(DB_PORT):3306 \
	-e MYSQL_ROOT_PASSWORD=$(MYSQL_ROOT_PASSWORD) \
	-e MYSQL_USER=$(MYSQL_USER) \
	-e MYSQL_PASSWORD=$(MYSQL_PASSWORD) \
	-e MYSQL_DATABASE=$(MYSQL_DATABASE) \
	$(DB_IMAGE_NAME)

# Stop container
stop:
	docker stop $(DB_CONTAINER_NAME)
	docker rm $(DB_CONTAINER_NAME)

# Import SQL files (if you want manual import, optional)
import:
	docker cp 00-init.sql $(DB_CONTAINER_NAME):/docker-entrypoint-initdb.d/00-init.sql
	docker cp 01-database.sql $(DB_CONTAINER_NAME):/docker-entrypoint-initdb.d/01-database.sql
	docker cp 02-seed_data.sql $(DB_CONTAINER_NAME):/docker-entrypoint-initdb.d/02-seed_data.sql
	@echo "SQL files copied to container. Restart container to apply."

# Open interactive MySQL shell
cli:
	docker exec -it $(DB_CONTAINER_NAME) mysql -u $(MYSQL_USER) -p$(MYSQL_PASSWORD) $(MYSQL_DATABASE)
~~~

docker build -t flipbook_mysql_image .

docker run --name flipbook_mysql_db -d -p 3307:3306 -e MYSQL_ROOT_PASSWORD=rootpass -e MYSQL_USER=flipbook_user -e MYSQL_PASSWORD=apppass123 -e MYSQL_DATABASE=flipbook_database flipbook_mysql_image

docker stop flipbook_mysql_db
docker rm flipbook_mysql_db

docker exec -it flipbook_mysql_db mysql -u flipbook_user -p flipbook_database


