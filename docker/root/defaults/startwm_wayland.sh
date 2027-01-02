#!/usr/bin/env bash
# selkies-session

# Default files
if [ ! -f "${HOME}"/Desktop/pcsx2-qt.desktop ]; then
  mkdir -p "${HOME}"/Desktop
  cp /defaults/desktop/* "${HOME}"/Desktop
  sudo cp /defaults/desktop/* /usr/share/applications/
  chmod +x "${HOME}"/Desktop/*.desktop
fi

if [ -f "${HOME}/Desktop/pcsx2-qt.desktop" ] && grep -q '^Exec=/usr/games/pcsx2-qt$' "${HOME}/Desktop/pcsx2-qt.desktop"; then
  cp /defaults/desktop/pcsx2-qt.desktop "${HOME}/Desktop/pcsx2-qt.desktop"
  chmod +x "${HOME}/Desktop/pcsx2-qt.desktop"
fi

# Steam shortcuts, refreshed on every start so an existing /config gets them too
mkdir -p "${HOME}"/Desktop
for app in steam protonup-qt; do
  cp "/defaults/desktop/${app}.desktop" "${HOME}/Desktop/"
  chmod +x "${HOME}/Desktop/${app}.desktop"
  sudo cp "/defaults/desktop/${app}.desktop" /usr/share/applications/
done

monitor_proton_dirs() {
    local LOCKFILE="/tmp/proton_monitor.lock"
    local SEARCH_DIR="$HOME/.steam/steam/steamapps/common"
    local SOURCE_FILE="/defaults/user_settings.py"
    if [ -f "$LOCKFILE" ]; then
        local PID=$(cat "$LOCKFILE")
        if kill -0 "$PID" > /dev/null 2>&1; then
            echo "Proton monitor is already running with PID $PID."
            return 0
        fi
    fi
    echo $$ > "$LOCKFILE"
    while true; do
        if [ -f "$SOURCE_FILE" ]; then
            shopt -s nullglob
            for dir in "$SEARCH_DIR"/*Proton*/; do
                if [ -d "$dir" ]; then
                    # Check if the destination file does NOT exist
                    if [ ! -f "$dir/user_settings.py" ]; then
                        echo "Copying settings to: $dir"
                        cp "$SOURCE_FILE" "$dir/"
                    fi
                fi
            done
            shopt -u nullglob
        fi
        sleep 1
    done
}

(monitor_proton_dirs) &

# selkies-wm is built into selkies; the session only has to stay alive
exec sleep infinity
