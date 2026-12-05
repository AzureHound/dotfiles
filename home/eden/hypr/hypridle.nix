{ config, ... }:

let
  term = config.pixel.programs.defaults.terminal;
in

{
  services.hypridle = {
    inherit (config.programs.hyprland) enable;

    settings = {
      # █ █  █▄█  █▀█  █▀█  █ █▀▄ █   █▀▀
      # █▀█   █   █▀▀  █▀▄  █ █▄▀ █▄▄ ██▄

      "$scripts" = "$HOME/.config/hypr/scripts";
      "$screensaver" = "$scripts/screensaver";
      "$lock_cmd" = "qs ipc call shell lock";
      "$suspend_cmd" = "systemctl suspend || loginctl suspend";

      general = {
        lock_cmd = "$lock_cmd";
        before_sleep_cmd = "$lock_cmd";
        after_sleep_cmd = "hyprctl dispatch dpms on";
        on_lock_cmd = "pkill -f \"${term} --class screensaver\"";
        ignore_dbus_inhibit = false;
        ignore_systemd_inhibit = false;
      };

      listener = [
        {
          timeout = 600;
          on-timeout = "$screensaver";
        }
        {
          timeout = 1200;
          on-timeout = "loginctl lock-session";
        }
        {
          timeout = 10800;
          on-timeout = "$suspend_cmd";
        }
      ];
    };
  };
}
