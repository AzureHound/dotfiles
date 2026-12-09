import QtQuick
import Quickshell
import Quickshell.Io
import qs.data
import qs.components as Components

Scope {
    id: root

    property var gamesList: []

    function refreshGames(): void {
        scanner.running = true;
    }

    Component.onCompleted: refreshGames()

    Process {
        id: scanner
        command: ["sh", "-c", 'STEAM_DIR="$HOME/.local/share/Steam"; ' + '[ -d "$STEAM_DIR" ] || STEAM_DIR="$HOME/.steam/steam"; ' + '[ -d "$STEAM_DIR" ] || exit 0; ' + 'VDF="$STEAM_DIR/steamapps/libraryfolders.vdf"; ' + 'LIBS="$STEAM_DIR"; ' + 'if [ -f "$VDF" ]; then ' + '  EXTRA=$(awk -F\'"\' \'$2 == "path" { print $4 }\' "$VDF"); ' + '  LIBS=$(printf "%s\\n%s\\n" "$STEAM_DIR" "$EXTRA" | sort -u); ' + 'fi; ' + 'CACHE="$STEAM_DIR/appcache/librarycache"; ' + 'find_art() { ' + '  dir="$1"; pat="$2"; shift 2; ' + '  for p in "$@"; do [ -f "$p" ] && { printf "file://%s" "$p"; return; }; done; ' + '  [ -d "$dir" ] && find "$dir" -maxdepth 3 -type f ! -iname "*blur*" ! -iname "*thumb*" \\( -iname "$pat.jpg" -o -iname "$pat.png" -o -iname "$pat.jpeg" -o -iname "$pat.webp" \\) -printf "%s\\t%p\\n" 2>/dev/null | sort -rn | head -n1 | cut -f2- | sed "s|^|file://|"; ' + '}; ' + 'printf "%s\\n" "$LIBS" | while IFS= read -r lib; do ' + '  [ -d "$lib/steamapps" ] || continue; ' + '  for acf in "$lib"/steamapps/appmanifest_*.acf; do ' + '    [ -f "$acf" ] || continue; ' + '    appid=$(awk -F\'"\' \'$2 == "appid" { print $4; exit }\' "$acf"); ' + '    name=$(awk -F\'"\' \'$2 == "name" { print $4; exit }\' "$acf"); ' + '    state=$(awk -F\'"\' \'$2 == "StateFlags" { print $4; exit }\' "$acf"); ' + '    installdir=$(awk -F\'"\' \'$2 == "installdir" { print $4; exit }\' "$acf"); ' + '    [ -z "$appid" ] || [ -z "$name" ] && continue; ' + '    [ "$state" = "4" ] || continue; ' + '    [ -n "$installdir" ] && [ -d "$lib/steamapps/common/$installdir" ] || continue; ' + '    case "$appid" in 228980|1070560|1391110|1493710|1628350|1826330|2180100|2348590|2805730) continue ;; esac; ' + '    case "$name" in Proton*|Steam\\ Linux\\ Runtime*|Steamworks*) continue ;; esac; ' + '    cover=$(find_art "$CACHE/$appid" "*600x900*" "$CACHE/$appid/library_600x900_2x.jpg" "$CACHE/$appid/library_600x900_2x.png" "$CACHE/$appid/library_600x900.jpg" "$CACHE/$appid/library_600x900.png" "$CACHE/$appid/library_capsule_2x.jpg" "$CACHE/$appid/library_capsule.jpg" "$CACHE/${appid}_library_600x900.jpg" "$CACHE/${appid}_library_capsule.jpg"); ' + '    [ -z "$cover" ] && cover=$(find_art "$CACHE/$appid" "*capsule*"); ' + '    wide=$(find_art "$CACHE/$appid" "*capsule_616x353*" "$CACHE/$appid/capsule_616x353_2x.jpg" "$CACHE/$appid/capsule_616x353.jpg" "$CACHE/$appid/library_header_2x.jpg" "$CACHE/$appid/library_header.jpg" "$CACHE/$appid/header.jpg" "$CACHE/${appid}_capsule_616x353.jpg" "$CACHE/${appid}_header.jpg"); ' + '    [ -z "$wide" ] && wide=$(find_art "$CACHE/$appid" "*header*"); ' + '    hero=$(find_art "$CACHE/$appid" "*library_hero*" "$CACHE/$appid/library_hero_2x.jpg" "$CACHE/$appid/library_hero_2x.png" "$CACHE/$appid/library_hero.jpg" "$CACHE/$appid/library_hero.png" "$CACHE/${appid}_library_hero.jpg" "$CACHE/$appid/page_bg_generated_v6b.jpg"); ' + '    [ -z "$hero" ] && hero=$(find_art "$CACHE/$appid" "*hero*"); ' + '    logo=$(find_art "$CACHE/$appid" "*logo*" "$CACHE/$appid/logo_2x.png" "$CACHE/$appid/logo.png" "$CACHE/${appid}_logo.png"); ' + '    printf "%s\\t%s\\t%s\\t%s\\t%s\\t%s\\n" "$appid" "$name" "$cover" "$wide" "$hero" "$logo"; ' + '  done; ' + 'done | sort -t "\t" -k2,2 -f -u']
        stdout: StdioCollector {
            onStreamFinished: {
                root.gamesList = this.text.split("\n").filter(Boolean).map(line => {
                    const [appid = "", name = "", cover = "", wide = "", hero = "", logo = ""] = line.split("\t");
                    return {
                        appid: appid,
                        label: name,
                        searchText: name.toLowerCase(),
                        coverSource: cover,
                        wideSource: wide,
                        heroSource: hero,
                        logoSource: logo,
                        fallbackIcon: Quickshell.iconPath(`steam_icon_${appid}`, "applications-games")
                    };
                });
            }
        }
    }

    IpcHandler {
        target: "games"
        function toggle(): void {
            if (!loader.active)
                root.refreshGames();
            loader.active = !loader.active;
        }
        function open(): void {
            root.refreshGames();
            loader.active = true;
        }
        function close(): void {
            loader.active = false;
        }
    }

    LazyLoader {
        id: loader
        active: false

        Components.BigPictureMode {
            model: {
                const ignored = new Set((Settings.gaming.blacklist ?? []).map(s => s.toLowerCase()));
                const visible = root.gamesList.filter(g => !ignored.has(g.searchText));
                const q = query.trim().toLowerCase();
                return q === "" ? visible : visible.filter(g => g.searchText.includes(q));
            }
            onDismissed: loader.active = false
            onAccepted: item => {
                loader.active = false;
                if (item.appid !== "")
                    Quickshell.execDetached(["xdg-open", `steam://rungameid/${item.appid}`]);
            }
        }
    }
}
