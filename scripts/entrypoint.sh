#!/bin/bash

FLAG_FILE="/home/ubuntu/container_initialized"

source /mnt/scripts/utilities/text_color.sh

text_color single bold underline 'Start of entrypoint.sh'

if [[ -z "$VUFIND_HOME" ]]; then
    text_color single bold red "Please, set \$VUFIND_HOME. Exiting."
    exit 1
fi

if [[ ! -d "$VUFIND_HOME" ]]; then
    text_color single blue "Creating directory $VUFIND_HOME"
    mkdir -p "$VUFIND_HOME"
fi

text_color single bold 'Starting mariadb'
# Options are to prevent the public key retrieval
mariadbd --old_passwords=OFF --default-authentication-plugin=mysql_native_password --secure_auth=ON --user=mysql &
# Wait up to $DB_MAX_WAIT_TIME seconds for the server to finish starting before launching your app
DB_MAX_WAIT_TIME=10
attempts=0
until mariadb-admin ping --silent; do
  attempts=$((attempts + 1))
  if [ "$attempts" -ge ${DB_MAX_WAIT_TIME} ]; then
    text_color single bold red underline "Error: MariaDB failed to start within ${DB_MAX_WAIT_TIME} seconds." >&2
    exit 1
  fi
  sleep 1
done

# Setting up a root password otherwise the connection fails in some places
mariadb -u root -e "
ALTER USER 'root'@'localhost' IDENTIFIED VIA mysql_native_password USING PASSWORD('${DATABASE_ROOT_PASSWORD}');
FLUSH PRIVILEGES;
"

text_color single bold 'Starting apache'
apachectl graceful

if [ ! -f "$FLAG_FILE" ]; then
    text_color single bold "Setting up vufind"
    /mnt/scripts/vufind_initial_setup.sh
    touch "$FLAG_FILE"
fi

/mnt/scripts/startup.sh

bash
text_color single bold underline 'End of entrypoint.sh'

exit 0
