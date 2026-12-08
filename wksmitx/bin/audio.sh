#!/bin/bash

inc=5
notifID=999942
icon_mute='notification-audio-volume-muted'

get_volume() {
    wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf "%d", $2 * 100 + 0.5}'
}

get_sink_name() {
    wpctl inspect @DEFAULT_AUDIO_SINK@ | grep -m 1 'node.description' | sed -E 's/.*= "(.*)"/\1/'
}

app=$(get_sink_name)

get_icon() {
    if (( $1 < 33 )); then
        echo 'notification-audio-volume-low'
    elif (( $1 <= 66 )); then
        echo 'notification-audio-volume-medium'
    else
        echo 'notification-audio-volume-high'
    fi
}

case "$1" in
    '--volume-up')
        wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ "$inc%+" || exit 1
        volume=$(get_volume)
        dunstify -a "$app" -u low -r "$notifID" -i "$(get_icon "$volume")" "$app" "Volume   UP:  $volume%"
        ;;

    '--volume-down')
        wpctl set-volume @DEFAULT_AUDIO_SINK@ "$inc%-" || exit 1
        volume=$(get_volume)
        dunstify -a "$app" -u low -r "$notifID" -i "$(get_icon "$volume")" "$app" "Volume DOWN:  $volume%"
        ;;

    '--mute')
        wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle || exit 1
        if wpctl get-volume @DEFAULT_AUDIO_SINK@ | grep -q 'MUTED'; then
            dunstify -a "$app" -u normal -r "$notifID" -i "$icon_mute" "$app" "Audio OFF"
        else
            volume=$(get_volume)
            dunstify -a "$app" -u normal -r "$notifID" -i "$(get_icon "$volume")" "$app" "Audio ON:  $volume%"
        fi
        ;;

    '--source-mute')
        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
        ;;

    *)
        echo "Usage: $0 --volume-up | --volume-down | --mute | --source-mute" >&2
        exit 1
        ;;
esac
