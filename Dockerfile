FROM php:8.1-apache

# Metadonnées
LABEL maintainer="votre-email@domain.com"
LABEL description="Dolibarr ERP/CRM Containerisé avec Sécurité"

# Variables d'environnement
ENV DOLI_DB_HOST=db
ENV DOLI_DB_NAME=dolibarr
ENV DOLI_DB_USER=dolibarr
ENV DOLI_DB_PASSWORD=dolibarrpass
ENV DOLI_URL='http://localhost'

# Mise à jour et installation des paquets SYSTEME
RUN apt-get update && apt-get install -y \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    libzip-dev \
    libxml2-dev \
    default-mysql-client \
    unzip \
    curl \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Configuration et installation GD
RUN docker-php-ext-configure gd --with-freetype --with-jpeg
RUN docker-php-ext-install gd

# Extensions ESSENTIELLES seulement
RUN docker-php-ext-install pdo_mysql
RUN docker-php-ext-install zip
RUN docker-php-ext-install xml
RUN docker-php-ext-install soap
RUN docker-php-ext-install bcmath

# Modules Apache
RUN a2enmod rewrite

# Répertoire de travail
WORKDIR /var/www/html

# CORRECTION SIMPLIFIÉE : Copier directement au bon endroit
# Si htdocs existe, copier son contenu, sinon copier tout
COPY . /tmp/dolibarr/
RUN if [ -d "/tmp/dolibarr/htdocs" ]; then \
        cp -r /tmp/dolibarr/htdocs/* /var/www/html/ ; \
        cp -r /tmp/dolibarr/scripts /var/www/html/ 2>/dev/null || true ; \
    else \
        cp -r /tmp/dolibarr/* /var/www/html/ ; \
    fi && \
    rm -rf /tmp/dolibarr

# Création des répertoires nécessaires
RUN mkdir -p documents conf \
    && chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html

# Configuration PHP sécurisée
RUN { \
    echo 'memory_limit = 256M'; \
    echo 'upload_max_filesize = 64M'; \
    echo 'post_max_size = 64M'; \
    echo 'max_execution_time = 300'; \
    echo 'max_input_time = 300'; \
    echo 'date.timezone = Europe/Paris'; \
    echo 'expose_php = Off'; \
    echo 'display_errors = Off'; \
    echo 'log_errors = On'; \
    echo 'error_log = /var/log/php_errors.log'; \
} > /usr/local/etc/php/conf.d/dolibarr.ini

# Port exposé
EXPOSE 80

# Healthcheck simplifié
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost/ || exit 1

# Commande de démarrage
CMD ["apache2-foreground"]