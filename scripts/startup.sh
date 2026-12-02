#!/bin/bash
echo 'Start of startup.sh'
VUFIND_URL="http://localhost/vufind" # TODO address might change
SOLR_URL="http://localhost:8983/solr/"

# ----------------
# VNC Setup -- Start
# ----------------
if [ "${VNC_SERVER}" -eq 0 ]; then
    echo "No VNC server"
    echo "No X Display"
else
    text_color single bold 'Start of VNC setup'
    RESOLUTION="1920x1080"

    rm -f "/tmp/.X${DISPLAY_PORT}-lock" "/tmp/.X11-unix/X${DISPLAY_PORT}"
    Xvnc ":${DISPLAY_PORT}" -geometry ${RESOLUTION} -depth 24 -SecurityTypes None -rfbport 5900 &
    export DISPLAY=:${DISPLAY_PORT}
    text_color single bold 'End of VNC setup'
fi
# ----------------
# VNC Setup -- End
# ----------------

text_color single bold 'Starting solr if not already started'
if ! curl -s "${SOLR_URL}"; then
    /mnt/scripts/phing.sh setup_solr
fi

text_color single bold "Setting up rights"
chown -R "${UID}":0 "$VUFIND_HOME"
/mnt/scripts/clear-vufind-cache.sh

text_color single bold 'Starting chromium'
/mnt/scripts/chromium-testmode.sh "${VUFIND_URL}" &

text_color single bold 'End of startup.sh'

exit 0