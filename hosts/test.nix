{ pkgs, ... }:

let
  username = "runner";
in
{
  system.primaryUser = username;
  # TODO https://github.com/nix-darwin/nix-darwin/issues/682
  users.users.${username}.home = "/Users/${username}";

  home-manager = {
    useUserPackages = true;
    useGlobalPkgs = true;
    users.${username} = { pkgs, lib, ... }: {
      home.stateVersion = "25.11";
      programs.home-manager.enable = true;
      home.file.".config/karabiner/karabiner.json".source = ../files/karabiner.json;
      home.file.".config/kitty/kitty.d/macos.conf".source = ../files/kitty.conf;
    };
  };
}
