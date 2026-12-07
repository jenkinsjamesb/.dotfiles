#!/usr/bin/env bash

# Function to stream all sources together asynchronously
generate_list() {
    grep -h "^Name=" /usr/share/applications/*.desktop ~/.local/share/applications/*.desktop 2>/dev/null |
        cut -d= -f2- | sort -u | sed 's/^/[App] /'

    plocate -i "$HOME" | sed 's/^/[File] /'
}

# Pipe everything asynchronously into fuzzel --dmenu
SELECTION=$(generate_list | fuzzel --dmenu -p "Search: ")

# Exit if cancelled
[ -z "$SELECTION" ] && exit 0

# Route the selection based on its prefix
case "$SELECTION" in
"[Window] "*)
    ADDR=$(echo "$SELECTION" | awk -F'\t' '{print $2}')
    hyprctl dispatch focuswindow "address:$ADDR"
    ;;
"[App] "*)
    APP_NAME="${SELECTION#\[App\] }"
    # Find matching .desktop file and launch via gtk-launch
    DESKTOP_FILE=$(grep -rl "^Name=$APP_NAME$" /usr/share/applications ~/.local/share/applications 2>/dev/null | head -n 1)
    [ -n "$DESKTOP_FILE" ] && gtk-launch "$(basename "$DESKTOP_FILE")"
    ;;
"[File] "*)
    FILE_PATH="${SELECTION#\[File\] }"
    xdg-open "$FILE_PATH" >/dev/null 2>&1 &
    ;;
esac
