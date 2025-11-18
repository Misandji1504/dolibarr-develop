-- Script d'initialisation sécurisé pour Dolibarr
CREATE DATABASE IF NOT EXISTS dolibarr CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Création d'un utilisateur dédié avec des privilèges restreints
CREATE USER IF NOT EXISTS 'dolibarr_user'@'%' IDENTIFIED BY 'SecureDolibarrPass123!';
GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, DROP, INDEX, ALTER ON dolibarr.* TO 'dolibarr_user'@'%';
FLUSH PRIVILEGES;