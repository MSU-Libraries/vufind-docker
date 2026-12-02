#!/bin/bash
text_color single bold underline 'Start of vufind_initial_setup.sh'

git config --global --add safe.directory /usr/local/vufind
# Check if the directory is empty
if [[ -z "$(find "${VUFIND_HOME}" -mindepth 1 -print -quit 2>/dev/null)" ]]; then
    echo "Cloning vufind in ${VUFIND_HOME}"
    git clone https://github.com/vufind-org/vufind/ "$VUFIND_HOME"
fi

text_color single bold "Update database conf"
sed -ir "s#^database\s*=.*#database          = mysql://${DATABASE_USER}:${DATABASE_PASS}@${DATABASE_HOST}:${DATABASE_PORT}/${DATABASE_NAME}#" "${VUFIND_HOME}/config/vufind/config.ini"

rm -rf "${VUFIND_HOME}/env.sh" "${VUFIND_HOME}/env.bat" "${VUFIND_HOME}/composer.phar" "${VUFIND_LOCAL_DIR}"

text_color single bold 'Executing phing startup'
/mnt/scripts/phing.sh startup > /usr/local/vufind/phing.log
text_color single bold 'End of phing startup'

text_color single bold "Linking apache conf"
[ ! -e /etc/apache2/conf-enabled/vufind.conf ] && ln -s "${VUFIND_LOCAL_DIR}/httpd-vufind.conf" /etc/apache2/conf-enabled/vufind.conf

text_color single bold "Allowing encoded slashes"
/mnt/scripts/add_apache_directive.sh /etc/apache2/sites-available/000-default.conf "AllowEncodedSlashes On"

text_color single bold 'Reloading apache'
apachectl graceful

text_color single bold underline "End of vufind_initial_setup.sh"

exit 0
