#!/bin/bash

CONFIG_FILE="$1"
DIRECTIVE="$2"

# Check if the directive already exists
if grep -q "$DIRECTIVE" "$CONFIG_FILE"; then
    echo "The directive '$DIRECTIVE' already exists in $CONFIG_FILE."
else
    # Insert the directive inside the <VirtualHost> block
    sed -i "/<\/VirtualHost>/i \ \ \ \ $DIRECTIVE" "$CONFIG_FILE"

    echo "Added '$DIRECTIVE' to $CONFIG_FILE."
fi

exit 0
