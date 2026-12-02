#FROM debian:trixie
FROM ubuntu:26.10

WORKDIR /

ENV TZ=America/Detroit \
    DEBIAN_FRONTEND=noninteractive

ENV DISPLAY_PORT=99
ENV DISPLAY=${DISPLAY_PORT}

ARG DOCKER_EXEC_PATH=/usr/local/vufind

# Setup Timezone
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && \
    echo $TZ > /etc/timezone

# Install vufind dependencies and common tools
RUN apt-get update && \
    apt-get install -y wget curl unzip git jq \
        apache2 default-jdk libapache2-mod-php mariadb-server \
        php-pear php php-curl php-dev php-gd php-intl php-json php-ldap php-mbstring php-mysql php-soap php-xml php-zip php-pcov memcached php-memcached

RUN ln -s /usr/bin/mariadb /usr/bin/mysql

# Install chromium
RUN apt-get update && apt-get install -y --no-install-recommends \
software-properties-common \
ca-certificates \
&& add-apt-repository -y ppa:xtradeb/apps \
&& apt-get update \
&& apt-get install -y --no-install-recommends chromium \
&& ln -s /usr/bin/chromium /usr/local/bin/chromium-browser

# Install google chrome
#RUN \
#    curl -fSsL https://dl.google.com/linux/linux_signing_key.pub | gpg --dearmor | tee /usr/share/keyrings/google-chrome.gpg > /dev/null && \
#    echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/google-chrome.gpg] http://dl.google.com/linux/chrome/deb/ stable main' | tee /etc/apt/sources.list.d/google-chrome.list && \
#    apt-get update && \
#    apt install -y google-chrome-stable

# Install selenium
#RUN TAG=$(curl -s https://api.github.com/repos/SeleniumHQ/selenium/releases/latest | jq -r '.tag_name' | cut -d- -f2) && \
#    wget -O /opt/selenium-server.jar https://github.com/SeleniumHQ/selenium/releases/download/selenium-${TAG}/selenium-server-${TAG}.jar

# Install display and vnc server
RUN apt-get install -y tigervnc-standalone-server

RUN a2enmod rewrite

# Install composer
RUN \
    EXPECTED_CHECKSUM="$(php -r 'copy("https://composer.github.io/installer.sig", "php://stdout");')" && \
    php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');" && \
    ACTUAL_CHECKSUM="$(php -r "echo hash_file('sha384', 'composer-setup.php');")" && \
    if [ "$EXPECTED_CHECKSUM" != "$ACTUAL_CHECKSUM" ]; then \
        >&2 echo 'ERROR: Invalid installer checksum'; \
        rm composer-setup.php; \
        exit 1; \
    fi && \
    php composer-setup.php --quiet && \
    rm composer-setup.php

# Install nvm, npm, grunt; nvm necessary for certain phing commands, grunt for scss
RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash && \
    export NVM_DIR="/root/.nvm" && \
    [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh" && \
    nvm install lts/* && \
    nvm alias default lts/* && \
    nvm use default

# Install misc software
RUN apt-get install -y zsh vim

# Setup ZSH & install oh-my-zsh
RUN \
    chsh -s /usr/bin/zsh && \
    sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh) --unattended" && \
    { \
        echo 'for file in ~/.zsh_{aliases,functions}; do'; \
        echo '	[ -r "$file" ] && [ -f "$file" ] && source "$file"'; \
        echo 'done'; \
        echo 'unset file'; \
    } >> /root/.zshrc

WORKDIR ${DOCKER_EXEC_PATH}

ENTRYPOINT ["sh", "-c", "[ -f /mnt/scripts/entrypoint.sh ] && ([ -x /mnt/scripts/entrypoint.sh ] && /mnt/scripts/entrypoint.sh || echo 'Entrypoint script not executable') || echo 'Entrypoint script not found'"]
