{
  lib,
  self,
  self',
  pkgs,
  name,
  config,
  inputs,
  inputs',
  ...
}:

let
  inherit (lib.attrsets) genAttrs;
  inherit (lib.lists) optional;

  hostHome = self + "/hosts/${config.networking.hostName}/home.nix";
in

{
  home-manager = {
    verbose = true;
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "bak";

    users = genAttrs config.pixel.system.users (name: {
      imports = [ ./${name} ] ++ optional (name == self.lib.name && builtins.pathExists hostHome) hostHome;

      home = {
        username = name;
        homeDirectory = if pkgs.stdenv.hostPlatform.isLinux then "/home/${name}" else "/Users/${name}";
      };
    });

    extraSpecialArgs = {
      hostname = config.networking.hostName;

      inherit
        inputs
        inputs'
        name
        self
        self'
        ;

      mkpkg = import ./${name}/pkgs { inherit pkgs; };
    };

    sharedModules = [ (self + /modules/home) ];
  };
}
