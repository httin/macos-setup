{ config, pkgs, lib, ... }:

{
  nixpkgs.overlays = [
    # acr-cli 0.19 in nixpkgs 26.05 fails a date-based test, so it has no
    # cached build and does not build. Skip the test the same way nixpkgs
    # master does (NixOS/nixpkgs#590289). Remove this overlay when 26.05 gets
    # that fix.
    (final: prev: {
      acr-cli = prev.acr-cli.overrideAttrs {
        checkFlags = [ "-skip=^TestParseDuration|^TestPurgeDanglingManifestsWithAgoAndKeep" ];
      };
    })
  ];

  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
    "obsidian"
  ];

  # List packages installed in system profile. To search by name, run:
  # $ nix-env -qaP | grep curl
  environment.systemPackages = with pkgs; [
    aria2
    bat
    cargo
    colima
    coreutils
    curl
    codex
    docker
    fd
    fzf
    gh
    ghstack
    git
    git-lfs
    gnupg
    go
    htop
    imagemagick
    inetutils
    jq
    k9s
    kube-capacity
    kubectl
    kubectl-tree
    kubectx
    kubernetes-helm
    kustomize
    lima
    mosh
    neovim
    nnn
    obsidian
    pinentry-tty
    python314
    rbw
    ripgrep
    ruby
    sapling
    tmux
    tree
    unzip
    uv
    watch
    wget
    zoxide
    python312
    python312Packages.pip

    # Language servers
    gopls
    lua-language-server
    nil
    typescript-language-server
    pyright
    rust-analyzer
    terraform-ls

    (pass.withExtensions (ext: [ ext.pass-otp ]))
  ];

  environment.systemPath = [
    "${config.homebrew.prefix}/bin"
  ];

  fonts = {
    packages = with pkgs; [
      nerd-fonts.fira-code
    ];
  };

  # Homebrew packages
  homebrew = {
    enable = true;
    onActivation.cleanup = "zap";
    taps = [
      # { name = "homebrew/foobar"; }
      { name = "nklmilojevic/sofka"; }
      { name = "snyk/tap"; }
    ];
    brews = [
      # "ollama"
      "sofka"
    ];
    casks = [
      "kitty"
      "linearmouse"
      "secretive"
      "utm"
    ];
  };

  system.defaults = {
    dock = {
      autohide = true;
      expose-group-apps = true;
      minimize-to-application = true;
      mru-spaces = false;
      showhidden = true;
    };
    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";
      AppleKeyboardUIMode = 3;
      ApplePressAndHoldEnabled = false;
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticDashSubstitutionEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;
      NSAutomaticQuoteSubstitutionEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;
    };
    CustomUserPreferences = {
      "com.apple.Safari" = {
        AlwaysRestoreSessionAtLaunch = true;
        AutoOpenSafeDownloads = false;
        EnableNarrowTabs = false;
        IncludeDevelopMenu = true;
        NeverUseBackgroundColorInToolbar = true;
        ShowFullURLInSmartSearchField = true;
        ShowOverlayStatusBar = true;
        ShowStandaloneTabBar = false;
      };
    };
  };

  services = {
    # TODO some machine have the driver blocked, needs to install from the web
    # And Karabiner on nix-darwin is currently broken https://github.com/nix-darwin/nix-darwin/issues/1041
    # karabiner-elements.enable = true;
    tailscale.enable = true;
  };

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      allowed-users = [
        "@admin"
      ];
    };
    optimise = {
      automatic = true;
    };
  };

  # Create /etc/zshrc that loads the nix-darwin environment.
  programs = {
    zsh = {
      enable = true;
      enableBashCompletion = false;
      enableCompletion = false;
      promptInit = "";
    };
    direnv = {
      enable = true;
      silent = true;
    };
  };

  security.pam.services.sudo_local.touchIdAuth = true;

  # Used for backwards compatibility, please read the changelog before changing.
  # $ darwin-rebuild changelog
  system.stateVersion = 6;
}
