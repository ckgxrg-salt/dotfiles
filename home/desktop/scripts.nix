{ pkgs, ... }:
let
  # Thanks for the ArchWiki for this awesome script
  volume = pkgs.writeShellScriptBin "volume-script" ''
    get_volume() {
      volume=$(wpctl get-volume @DEFAULT_SINK@ | awk '{print $2 * 100}')
      echo "$volume"
    }
    get_icon() {
      current=$(get_volume)
      if [[ "$current" -eq "0" ]]; then
        echo audio-volume-muted-symbolic
      elif [[ ("$current" -ge "0") && ("$current" -le "30") ]]; then
        echo audio-volume-low-symbolic
      elif [[ ("$current" -ge "30") && ("$current" -le "60") ]]; then
        echo audio-volume-medium-symbolic
      elif [[ ("$current" -ge "60") && ("$current" -le "100") ]]; then
        echo audio-volume-high-symbolic
      fi
    }
    notify_user() {
      notify-send -t 5000 -h string:x-canonical-private-synchronous:sys-notify -u low -i "$(get_icon)" "Volume : $(get_volume) %"
    }
    inc_volume() {
      wpctl set-volume @DEFAULT_SINK@ 0.05+ && notify_user
    }
    dec_volume() {
      wpctl set-volume @DEFAULT_SINK@ 0.05- && notify_user
    }
    toggle_mute() {
      if [ "$(wpctl get-volume @DEFAULT_SINK@ | awk '{print $3}')" == "" ]; then
        wpctl set-mute @DEFAULT_SINK@ 1 && notify-send -t 5000 -h string:x-canonical-private-synchronous:sys-notify -u low -i audio-volume-muted-symbolic "Muted"
      elif [ "$(wpctl get-volume @DEFAULT_SINK@ | awk '{print $3}')" == "[MUTED]" ]; then
        wpctl set-mute @DEFAULT_SINK@ 0 && notify-send -t 5000 -h string:x-canonical-private-synchronous:sys-notify -u low -i "$(get_icon)" "Unmuted"
      fi
    }
    if [[ "$1" == "--get" ]]; then
      get_volume
    elif [[ "$1" == "--inc" ]]; then
      inc_volume
    elif [[ "$1" == "--dec" ]]; then
      dec_volume
    elif [[ "$1" == "--toggle" ]]; then
      toggle_mute
    elif [[ "$1" == "--get-icon" ]]; then
      get_icon
    else
      get_volume
    fi
  '';

  clipboard = pkgs.writeShellScriptBin "clipboard-history" ''
    selection=$(cliphist list | rofi -dmenu -no-custom -p Clipboard) || exit 0
    cliphist decode <<< "$selection" | wl-copy
    wl-paste
  '';
in
{
  home.packages = [
    volume
    clipboard
  ];
}
