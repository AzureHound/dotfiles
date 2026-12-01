pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.data

Singleton {
    id: root

    IpcHandler {
        target: "wallpaper"
        function random(): void {
            root.applyRandom();
        }
        function set(path: string): void {
            root.apply(path);
        }
    }

    function applyRandom(): void {
        const wpDir = expand(Settings.wallpaper_path);
        const current = Settings.wallpaper;
        const script = `
            dir="$1"
            cur="$2"
            pick=$(find "$dir" -maxdepth 1 -type f \\( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" -o -iname "*.mp4" -o -iname "*.webm" -o -iname "*.mkv" -o -iname "*.gif" \\) ! -path "$cur" | shuf -n 1)
            [ -z "$pick" ] && pick=$(find "$dir" -maxdepth 1 -type f | shuf -n 1)
            printf '%s' "$pick"
        `;

        randomProc.command = ["bash", "-c", script, "_", wpDir, current];
        randomProc.running = true;
    }

    Process {
        id: randomProc
        stdout: StdioCollector {
            onStreamFinished: {
                const picked = text.trim();
                if (picked !== "")
                    root.apply(picked);
            }
        }
    }

    function expand(raw: string): string {
        const p = raw.replace("~", Quickshell.env("HOME"));
        return p.endsWith("/") ? p : p + "/";
    }

    function isVideo(path: string): bool {
        if (!path)
            return false;
        const lower = path.toLowerCase();
        const exts = Settings.video_extensions || [];
        for (let i = 0; i < exts.length; i++) {
            if (lower.endsWith("." + exts[i]))
                return true;
        }
        return false;
    }

    function syncCache(): void {
        const wpDir = expand(Settings.wallpaper_path);
        const cacheDir = expand(Settings.cache_path);
        const batchSize = String(Settings.cache_batch_size);
        const interval = String(Settings.video_thumbnail_interval || 5);
        const extPattern = Settings.video_extensions.join("|");

        const script = `
            wallpaper_path="$1"
            cache_path="$2"
            cache_batch_size="$3"
            video_thumbnail_interval="$4"
            VIDEO_EXT_PATTERN="$5"

            mkdir -p "$cache_path"

            while read -r img; do
                out="\${cache_path}$(basename "$img")"
                [[ -f "$out" ]] && continue
                magick "$img" -thumbnail x500 -strip -quality 85 "$out" 2>/dev/null &
                if (( cache_batch_size > 0 )); then
                    while (( $(jobs -rp | wc -l) >= cache_batch_size )); do
                        wait -n
                    done
                fi
            done < <(find "$wallpaper_path" -type f \\( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \\))

            wait

            command -v ffmpeg &>/dev/null || exit 0
            IFS='|' read -ra video_exts <<< "$VIDEO_EXT_PATTERN"
            video_find_expr=()
            for ext in "\${video_exts[@]}"; do
                [ "\${#video_find_expr[@]}" -gt 0 ] && video_find_expr+=(-o)
                video_find_expr+=(-iname "*.\${ext}")
            done

            while read -r video; do
                filename=$(basename "$video")
                base="\${filename%.*}"
                out="\${cache_path}\${base}.jpg"
                out_hq="\${cache_path}\${base}.hq.jpg"
                [[ -f "$out" && -f "$out_hq" ]] && continue

                (
                    ffmpeg -i "$video" -ss "$video_thumbnail_interval" -vframes 1 \
                        -vf "scale='min(3840,iw)':-2:flags=lanczos" -q:v 2 \
                        "$out_hq" -y 2>/dev/null ||
                    ffmpeg -i "$video" -vframes 1 \
                        -vf "scale='min(3840,iw)':-2:flags=lanczos" -q:v 2 \
                        "$out_hq" -y 2>/dev/null

                    [ -f "$out_hq" ] && magick "$out_hq" -thumbnail x500 -strip -quality 85 "$out" 2>/dev/null
                ) &

                if (( cache_batch_size > 0 )); then
                    while (( $(jobs -rp | wc -l) >= cache_batch_size )); do
                        wait -n
                    done
                fi
            done < <(find "$wallpaper_path" -type f \\( "\${video_find_expr[@]}" \\))

            wait
        `;

        Quickshell.execDetached(["bash", "-c", script, "_", wpDir, cacheDir, batchSize, interval, extPattern]);
    }

    function apply(wallpaperPath: string): void {
        if (!wallpaperPath)
            return;
        Settings.wallpaper = wallpaperPath;

        const cacheDir = expand(Settings.cache_path);
        const customCmd = Settings.custom_command || "";
        const notifyEnabled = Settings.notify_on_apply ? "true" : "false";
        const stableCopy = Settings.stable_copy_path || "";
        const isVid = isVideo(wallpaperPath) ? "1" : "0";

        const script = `
            WALLPAPER="$1"
            CACHE_PATH="$2"
            CUSTOM_CMD="$3"
            NOTIFY_ENABLED="$4"
            STABLE_COPY_PATH="$5"
            IS_VIDEO="$6"
            POST_APPLY=("\${@:7}")

            WALLPAPER_STILL="$WALLPAPER"
            pkill mpvpaper 2>/dev/null

            if [ "$IS_VIDEO" = "1" ]; then
                base=$(basename "$WALLPAPER")
                base="\${base%.*}"
                if [ -f "\${CACHE_PATH}\${base}.hq.jpg" ]; then
                    WALLPAPER_STILL="\${CACHE_PATH}\${base}.hq.jpg"
                elif [ -f "\${CACHE_PATH}\${base}.jpg" ]; then
                    WALLPAPER_STILL="\${CACHE_PATH}\${base}.jpg"
                fi

                if command -v mpvpaper &>/dev/null; then
                    MONITOR=$(hyprctl monitors -j 2>/dev/null | jq -r '(map(select(.focused == true)) + .)[0].name')
                    mpvpaper -f -o "no-audio loop" "\${MONITOR:-eDP-1}" "$WALLPAPER"
                fi
            elif [ -n "$CUSTOM_CMD" ]; then
                WALLPAPER="$WALLPAPER" bash -c "$CUSTOM_CMD"
            fi

            mkdir -p "$HOME/.cache/quickshell"
            echo "$WALLPAPER" > "$HOME/.cache/quickshell/current_wallpaper"

            if [ -n "$STABLE_COPY_PATH" ]; then
                EXPANDED="\${STABLE_COPY_PATH/#\\~/$HOME}"
                mkdir -p "$(dirname "$EXPANDED")"
                [ -f "$WALLPAPER_STILL" ] && cp "$WALLPAPER_STILL" "$EXPANDED"
            fi

            if [ "$NOTIFY_ENABLED" = "true" ] && command -v notify-send &>/dev/null; then
                notify-send -t 3000 -a "quickshell" "Wallpaper set" "$(basename "$WALLPAPER")"
            fi

            for CMD in "\${POST_APPLY[@]}"; do
                WALLPAPER="$WALLPAPER" WALLPAPER_STILL="$WALLPAPER_STILL" bash -c "$CMD"
            done
        `;

        const args = ["bash", "-c", script, "_", wallpaperPath, cacheDir, customCmd, notifyEnabled, stableCopy, isVid].concat(Settings.post_apply || []);
        Quickshell.execDetached(args);
    }
}
