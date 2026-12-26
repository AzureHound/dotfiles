inputs:

let
  inherit (inputs) nixpkgs self;
  inherit (nixpkgs) lib;

  systems = [
    "x86_64-linux"
    "aarch64-linux"
    "aarch64-darwin"
  ];

  pkgsFor = lib.attrsets.genAttrs systems (
    system:
    import nixpkgs {
      inherit system;
      config = import ./nixpkgs.nix;

      overlays = [
        inputs.millennium.overlays.default
        inputs.neru.overlays.default

        (
          final: prev:
          import ./pkgs {
            pkgs = prev;
            inherit inputs;
          }
        )
        (final: prev: {
          neru = prev.neru.overrideAttrs (old: {
            doInstallCheck = false;
          });
        })
      ];
    }
  );

  forAllSystems = fn: lib.attrsets.mapAttrs (_: fn) pkgsFor;

  mkHosts = lib.attrsets.mapAttrs self.lib.mkHost;

  fleet =
    (lib.modules.evalModules {
      modules = [
        {
          options.hosts = lib.options.mkOption {
            type = lib.types.attrsOf (lib.types.submodule "${self}/hosts/fleet.nix");
          };
          config.hosts = lib.trivial.importTOML "${self}/hosts/fleet.toml";
        }
      ];
    }).config.hosts;
  hosts = lib.lists.partition (host: host.value.class == "darwin") (
    lib.lists.filter (host: host.value.class != "unmanaged") (lib.attrsets.attrsToList fleet)
  );
in

{
  legacyPackages = forAllSystems (pkgs: import ./pkgs { inherit pkgs inputs; });

  devShells = forAllSystems (pkgs: {
    default = pkgs.callPackage ./programs/devshell.nix {
      treefmt-wrapped = self.formatter.${pkgs.stdenv.hostPlatform.system};
    };
  });

  lib = import ./lib { inherit lib inputs pkgsFor; };

  checks = forAllSystems (pkgs: import ./checks { inherit pkgs inputs; });

  formatter = forAllSystems (pkgs: pkgs.callPackage ./programs/formatter.nix { });

  nixosConfigurations = mkHosts (lib.attrsets.listToAttrs hosts.wrong);
  darwinConfigurations = mkHosts (lib.attrsets.listToAttrs hosts.right);
}
