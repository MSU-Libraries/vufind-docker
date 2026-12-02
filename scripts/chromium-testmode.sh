#!/bin/bash

USER_DATA_DIR="/root/chromium-user-data-dir/"
LOG_DIR=/var/log/chromium/
DEBUG_ADDRESS=0.0.0.0
DEBUG_PORT=9222
WINDOW_SIZE="1800,980"

STDOUT="${LOG_DIR}stdout.log"
STDERR="${LOG_DIR}errors.log"
mkdir -p $LOG_DIR

declare -a args
args=("$@")
if [ "${HEADLESS_BROWSER}" -eq 1 ]; then
    echo "Browser in headless mode"
    args+=(--headless)
else
    echo "Browser in GUI mode"
fi

echo "Redirecting stdout and stderr to $STDOUT and $STDERR"
chromium-browser \
    --no-sandbox \
    --disable-gpu \
    --remote-debugging-address=${DEBUG_ADDRESS} \
    --remote-debugging-port=${DEBUG_PORT} \
    --window-size="${WINDOW_SIZE}" \
    --disable-extensions \
    --user-data-dir="${USER_DATA_DIR}" \
    "${args[@]}" \
    > "$STDOUT" \
    2> "$STDERR"

# Not recommended to use selenium, Selenium 4 is not supported, Selenium 3 requires a code change in order to work
#java -jar /opt/selenium-server.jar # S3
#java -jar /opt/selenium-server.jar standalone --selenium-manager true # S4

# If using chrome
# Run chrome with preferred parameters
#google-chrome \
#  --no-sandbox --disable-gpu \
#  --remote-debugging-address=0.0.0.0 --remote-debugging-port=9222 \
#  --user-data-dir="$USER_DATA_DIR" \
#  --disable-extensions \
#  --disable-default-apps \
#  --disable-save-password-bubble \
#  --password-store=basic \
#  --disable-features=AutofillServerCommunication,PasswordManagerSettingsMigration \
#  --no-first-run \
#  --no-default-browser-check \
#  --disable-infobars \
#  --disable-features=TranslateUI,DefaultBrowserSettingEnabled \
#  --disable-features=AutofillEnableAccountWalletStorage \
#  --disable-sync \
#  --disable-popup-blocking \
#  --disable-logging \
#  --disable-crash-reporter \
#  --disable-hang-monitor \
#  --disable-background-networking \
#  --disable-domain-reliability \
#  --disable-component-extensions-with-background-pages \
#  --disable-client-side-phishing-detection \
#  --disable-prompt-on-repost \
#  --disable-notifications \
#  --window-size="1800,980" --enable-logging --v=1 \
#  "${args[@]}" \
#  > "$STDOUT" \
#  2> "$STDERR"

#  Explanation of Flags
#  --disable-extensions
#  Full Screen:
#  --start-fullscreen: Launches Chrome in full-screen mode.

#  Suppress First-Run Prompts:
#  --no-first-run: Prevents the "Welcome to Chrome" screen and the popup asking to make Chrome the default browser.

#  --disable-default-apps: Disables installation of default Chrome apps on first run.
#  Disable Anonymous Data Collection:
#  --disable-sync: Turns off Google account sync.
#  --disable-background-networking: Disables background requests (e.g., metrics collection).
#  --disable-logging, --disable-crash-reporter, --disable-hang-monitor: Suppress error reporting and background logging.

#  Prevent Other Popups:
#  --disable-infobars: Disables the "Chrome is not your default browser" infobar.
#  --disable-popup-blocking: Prevents Chrome from blocking popups (optional, depending on your use case).
#  --disable-features=TranslateUI: Disables the translation popup.
#  --disable-features=DefaultBrowserSettingEnabled: Ensures the "Set as default browser" popup doesn’t show.

#  Performance Optimization:
#  --disable-component-extensions-with-background-pages: Prevents unnecessary background processes.
#  --disable-prompt-on-repost: Suppresses the "Resubmit form" prompt.