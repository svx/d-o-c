-- Creates the linkwarden database in the shared postgres instance.
-- The affine database is created automatically via POSTGRES_DB in docker-compose.yml.
CREATE DATABASE linkwarden;
GRANT ALL PRIVILEGES ON DATABASE linkwarden TO doc;
