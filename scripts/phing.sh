#!/bin/bash

if [ ! -d "$VUFIND_HOME" ]; then
    echo "\$VUFIND_HOME is not defined"
    exit 1
fi
# Reinstall dependencies
if [ ! -e "${VUFIND_HOME}/vendor" ]
then
    echo "cd to \$VUFIND_HOME"
    cd "${VUFIND_HOME}" || (echo "Cannot cd to \$VUFIND_HOME" && exit 1)
    composer install
fi

export SOLR_ADDITIONAL_START_OPTIONS="-force"
# Run phing with preferred parameters
"${VUFIND_HOME}"/vendor/bin/phing \
    -Dextra_shutdown_cleanup="chown -R www-data:www-data ${VUFIND_CACHE_DIR}" \
    -Dmysqlrootpass="${DATABASE_ROOT_PASSWORD}" \
    -Dmysqlhost="127.0.0.1" \
    -Dapacheconfdir="/etc/apache2/conf-enabled" \
    -Dapachectl="/etc/init.d/apache2" \
    -Dvufindurl=http://localhost/vufind \
    -Dmink_driver=chrome \
    -Dphpunit_extra_params=--display-deprecations \
    "$@"

exit $?
