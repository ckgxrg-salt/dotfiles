{ pkgs, ... }:
let
  brightness = pkgs.writeShellScriptBin "brightness-script" ''
    get_backlight() {
      LIGHT=$(brightnessctl -c backlight -m info | cut -d, -f4 | tr -d '%')
      echo $LIGHT
    }
    get_icon() {
      current="$(get_backlight)"
      if [[ ("$current" -ge "0") && ("$current" -le "25") ]]; then
        icon="display-brightness-off-symbolic"
      elif [[ ("$current" -ge "25") && ("$current" -le "50") ]]; then
        icon="display-brightness-low-symbolic"
      elif [[ ("$current" -ge "50") && ("$current" -le "75") ]]; then
        icon="display-brightness-medium-symbolic"
      elif [[ ("$current" -ge "75") && ("$current" -le "100") ]]; then
        icon="display-brightness-high-symbolic"
      fi
    }
    notify_user() {
      notify-send -t 5000 -h string:x-canonical-private-synchronous:sys-notify -u low -i "$icon" "Brightness : $(get_backlight)%"
    }
    inc_backlight() {
      brightnessctl set 5%+ && get_icon && notify_user
    }
    dec_backlight() {
      brightnessctl set 5%- && get_icon && notify_user
    }
    if [[ "$1" == "--get" ]]; then
      get_backlight
    elif [[ "$1" == "--inc" ]]; then
      inc_backlight
    elif [[ "$1" == "--dec" ]]; then
      dec_backlight
    else
      get_backlight
    fi
  '';
in
{
  home.packages = [
    brightness
  ];
}
