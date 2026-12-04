{
  description = "macOS setup";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-26.05-darwin";
    darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # AI coding tools, updated daily. Do not make it follow nixpkgs: it is
    # built and cached against its own nixpkgs-unstable pin.
    llm-agents.url = "github:numtide/llm-agents.nix";
  };

  outputs =
    {
      nixpkgs,
      darwin,
      home-manager,
      llm-agents,
      ...
    }:
    let
      mkHost =
        { host, system }:
        darwin.lib.darwinSystem {
          modules = [
            {
              nixpkgs.hostPlatform = system;
              nixpkgs.overlays = [
                (final: prev: {
                  llm-agents = llm-agents.packages.${final.stdenv.hostPlatform.system};
                })
              ];
              nix.settings = {
                extra-substituters = [ "https://cache.numtide.com" ];
                extra-trusted-public-keys = [
                  "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
                ];
              };
            }
            ./configuration.nix
            home-manager.darwinModules.home-manager
            ./hosts/${host}.nix
          ];
        };
    in
    {
      darwinConfigurations = {
        "AS-J4X9R649X4" = mkHost {
          host = "AS-J4X9R649X4";
          system = "aarch64-darwin";
        };
        "C02FR17BMD6N" = mkHost {
          host = "C02FR17BMD6N";
          system = "x86_64-darwin";
        };
        test = mkHost {
          host = "test";
          system = "aarch64-darwin";
        };
      };
    };
}
