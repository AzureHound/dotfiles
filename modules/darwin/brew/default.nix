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
        tag = "7.0.15";
        hash = "sha256-8qp8StbMuOtXNqnfLa2ABjB+pIdHJBax5LJCs2eMhKQ=";
      };

      mutableTaps = false;
      user = config.pixel.system.mainUser;

      # `nix-prefetch-github homebrew homebrew-core --nix`
      taps = {
        "homebrew/homebrew-core" = pkgs.fetchFromGitHub {
          owner = "homebrew";
          repo = "homebrew-core";
          rev = "025dd60440758219ea95bfdc771d83148d3bfc7b";
          hash = "sha256-DJho61R41jJVODW00wxOEFFmVDe3QBOay61vX1EJt0s=";
        };

        "homebrew/homebrew-cask" = pkgs.fetchFromGitHub {
          owner = "homebrew";
          repo = "homebrew-cask";
          rev = "4d673f4a0a7ddac770d4d99b5897bc1cca9708df";
          hash = "sha256-3xAeZ8sikwbWrEPXaKQd0fkJXgTR1f7kHB1OFu2MjxY=";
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
