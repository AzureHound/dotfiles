{
  pkgs,
  config,
  inputs,
  ...
}:

{
  imports = [
    inputs.homebrew.darwinModules.nix-homebrew

    ./env.nix
  ];

  config = {
    nix-homebrew = {
      enable = true;

      package = pkgs.fetchFromGitHub {
        owner = "homebrew";
        repo = "brew";
        tag = "7.0.19";
        hash = "sha256-/LbBJzW/AHA5b12oEXrWjcI4poKsE+eaKmRjRtcSHFY=";
      };

      mutableTaps = false;
      user = config.pixel.system.mainUser;

      # `nix-prefetch-github homebrew homebrew-core --nix`
      taps = {
        "homebrew/homebrew-core" = pkgs.fetchFromGitHub {
          owner = "homebrew";
          repo = "homebrew-core";
          rev = "b2dc787dad4d4d2ae65d64bd1bec5c6c78f1427a";
          hash = "sha256-ALLDiHh5rOmcabVBQ5pX3H6z0jMmyocbHQjwnTjiMo8=";
        };

        "homebrew/homebrew-cask" = pkgs.fetchFromGitHub {
          owner = "homebrew";
          repo = "homebrew-cask";
          rev = "defdbba27909f587aeaee5839a8955e367d9295b";
          hash = "sha256-K+uPY92IY85e4R/lQVsjjzlNMtOcuuPI3VVH+yAa1lo=";
        };

        # "abue-ammar/homebrew-tinycast" = pkgs.fetchFromGitHub {
        #   owner = "abue-ammar";
        #   repo = "homebrew-tinycast";
        #   rev = "16a510a98e61b3ff882844c57f5656386735fa8d";
        #   hash = "sha256-2e24I9zGYRK++ff2wBcj11u7KbapzOYYbI/KRpRMsfc=";
        # };
      };
    };

    # https://brew.sh
    homebrew = {
      enable = true;

      caskArgs.require_sha = true;
      global.autoUpdate = false;

      onActivation = {
        # autoUpdate = true; # should be managed by nix-homebrew
        upgrade = true;
        # 'zap': uninstalls all formulae [ & related files ] not listed here.
        cleanup = "zap";
      };

      # https://github.com/mas-cli/mas
      masApps = {
        "Encrypto" = 935235287;
        "iMovie" = 408981434;
        "Keynote" = 361285480;
        "Numbers" = 361304891;
        "Pages" = 361309726;
        "Xcode" = 497799835;
      };

      taps = builtins.attrNames config.nix-homebrew.taps;

      # `brew install`
      brews = [ "mole" ];

      # `brew install --cask`
      casks = [
        # "abue-ammar/tinycast/tinycast"

        "ghostty"
        # "home-assistant"
        # "intellij-idea"
        # "notion"
        "whatsapp"
      ];
    };
  };
}
