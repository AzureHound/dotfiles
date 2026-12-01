pragma Singleton

import QtQuick
import Quickshell

Singleton {
    property string wallpaper: ""
    property string wallpaper_path: "~/Developer/Wallpapers/"
    property string cache_path: "~/.cache/quickshell/thumbs/"
    property string custom_command: ""
    property var post_apply: ["ln -sf \"$WALLPAPER_STILL\" \"$HOME/.config/hypr/lock\""]
    property bool notify_on_apply: false
    property int number_of_pictures: 7
    property string border_color: "#b7bdf8"
    property int cache_batch_size: 20
    property string stable_copy_path: ""
    property var video_extensions: ["mp4", "webm", "mov", "avi", "mkv", "gif", "m4v", "flv", "wmv", "mpeg", "3gp"]
    property int video_thumbnail_interval: 5
}
