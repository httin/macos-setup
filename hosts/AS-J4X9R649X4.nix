{ pkgs, ... }:

let
  username = "tihuynh";
in
{
  imports = [
    ../modules/t3code.nix
  ];

  system.primaryUser = username;
  # TODO https://github.com/nix-darwin/nix-darwin/issues/682
  users.users.${username}.home = "/Users/${username}";

  homebrew = {
    casks = [
      "aws-vpn-client"
      "brave-browser"
      "cursor"
      "royal-tsx"
    ];
  };

  home-manager = {
    useUserPackages = true;
    useGlobalPkgs = true;
    users.${username} = { pkgs, lib, ... }: {
      home.stateVersion = "25.11";
      programs.home-manager.enable = true;
      home.file.".config/karabiner/karabiner.json".source = ../files/karabiner.json;
      home.file.".config/kitty/kitty.d/macos.conf".source = ../files/kitty.conf;
      home.packages = with pkgs; [
        acr-cli
        argocd
        awscli2
        azure-cli
        cmctl
        istioctl
        jira-cli-go
        kubelogin
        sops
        ssm-session-manager-plugin
        tenv
        tflint
        yq-go
        kind
        pre-commit
        terraform-docs
        snyk
        valkey
        gomplate
        cookiecutter
        # Used by the manage-vrr agent skill
        llm-agents.agent-browser
      ];
    };
  };
}
