{
  description = "firefox-nixCfg flake";

  outputs = inputs: let
    inherit (inputs.flake-parts.lib) mkFlake;
    isX86Darwin = system: system == "x86_64-darwin";
  in
    mkFlake {inherit inputs;} ({inputs, ...}: {
      systems = import inputs.systems;
      imports = [
        (inputs.import-tree ./flake)
        ./modules
        ./pkgs
        ./config
      ];
      perSystem = {system, ...}: {
        _module.args.pkgs =
          if isX86Darwin system
          then import inputs."nixpkgs-2605" {inherit system;}
          else import inputs.nixpkgs {inherit system;};
      };
    });

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    "nixpkgs-2605".url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    flake-parts.url = "github:hercules-ci/flake-parts";
    # nix-systems/default dropped x86_64-darwin in c29398b5; pin the last
    # revision that still lists it so lock bumps keep x86_64-darwin outputs.
    systems.url = "github:nix-systems/default/da67096a3b9bf56a91d16901293e51ba5b49a27e";
    devshell = {
      url = "github:numtide/devshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    actions-nix = {
      url = "github:nialov/actions.nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        git-hooks.follows = "git-hooks";
      };
    };
    import-tree.url = "github:vic/import-tree";
    ## Used by the nix-win module (modules/win) to evaluate the shared
    ## home-manager profile and re-target it at Windows.
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-win = {
      # The module targets the win.* API at this revision.
      url = "github:jacobbrugh/nix-win/2507b659e15e84f5ac3b48396042e46a766b6634";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ## Firefox
    betterfox-nix = {
      url = "github:heitoraugustoln/betterfox-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
      };
    };
    nixpkgs-firefox-darwin = {
      url = "github:bandithedoge/nixpkgs-firefox-darwin";
      #url = "path:/Users/div/Projects/Forks/nixpkgs-firefox-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    fx-autoconfig = {
      url = "github:MrOtherGuy/fx-autoconfig";
      flake = false;
    };
    fx-csshacks = {
      url = "github:MrOtherGuy/firefox-csshacks";
      flake = false;
    };
    infra-nixCfg = {
      url = "github:DivitMittal/infra-nixCfg";
      flake = false;
    };
  };
}
