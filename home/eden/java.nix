{ pkgs, config, ... }:

let
  cfg = config.xdg;
in

{
  # programs.java.package = pkgs.jdk17;

  home.sessionVariables = {
    GRADLE_USER_HOME = "${cfg.dataHome}/gradle";
    M2_HOME = "${cfg.dataHome}/m2";
    _JAVA_OPTIONS = "-Djava.util.prefs.userRoot='${cfg.configHome}/java'";
  };
}
