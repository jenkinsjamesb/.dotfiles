#!/bin/sh

build_list() {
    wlrctl toplevel list | sed 's/^/🪟 /'

    grep -sh "^Name=" \
        /usr/share/applications/*.desktop \
        ~/.local/share/applications/*.desktop \
        /var/lib/flatpak/exports/share/applications/*.desktop \
        ~/.local/share/flatpak/exports/share/applications/*.desktop \
        2>/dev/null | cut -d= -f2- | sort -u | sed 's/^/🚀 /'

    plocate "$HOME" | sed 's/^/📁 /'
}

selected=$(build_list | fuzzel --dmenu --prompt "Search: ")

# Exit if nothing was selected
[ -z "$selected" ] && exit 0

case "$selected" in
"🪟 "*)
    selected=$(printf %s "$selected" | sed 's/^. //')
    printf "Switching to window: %s\n" "$selected"

    app_id="${selected%%: *}"
    title="${selected#*: }"
    wlrctl toplevel focus app_id:"$app_id" title:"$title"
    ;;
"🚀 "*)
    selected=$(printf %s "$selected" | sed 's/^. //')
    printf "Launching: %s\n" "$selected"

    file=$(
        grep -srl "^Name=$selected$" \
            /usr/share/applications/* \
            ~/.local/share/applications/* \
            /var/lib/flatpak/exports/share/applications/* \
            ~/.local/share/flatpak/exports/share/applications/* \
            2>/dev/null | head -n 1
    )
    [ -n "$file" ] && gtk-launch "$(basename "$file")"
    ;;
"📁 "*)
    printf "Opening: %s\n" "$selected"

    selected=$(printf %s "$selected" | sed 's/^. //')
    xdg-open "$selected"
    ;;
esac
