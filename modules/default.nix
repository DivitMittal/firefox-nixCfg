{
  inputs,
  self,
  ...
}: {
  flake.homeManagerModules = {
    ## Default import for all modules
    default = {
      _module.args.ffcfgInputs = inputs;
      _module.args.firefox-nixCfg = self;
      imports = [
        (inputs.import-tree ./home)
        (inputs.import-tree (self + "/config/home"))
        inputs.betterfox-nix.modules.homeManager.betterfox
      ];
    };

    ## Profile tree only. Skips config/home/stylix.nix, which needs the
    ## consumer's stylix module. Windows copies this onto Scoop Firefox.
    profile = {
      _module.args.ffcfgInputs = inputs;
      _module.args.firefox-nixCfg = self;
      imports = [
        (inputs.import-tree ./home)
        inputs.betterfox-nix.modules.homeManager.betterfox
        (self + "/config/home/policies.nix")
        (self + "/config/home/profiles")
        (self + "/config/home/tridactyl")
      ];
    };

    ## Individual imports (for selective usage)
    firefox-nixCfg = {
      _module.args.ffcfgInputs = inputs;
      imports = [
        ./home/firefox-nixCfg.nix
        inputs.betterfox-nix.modules.homeManager.betterfox
      ];
    };
  };
}
