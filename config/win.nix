## Example/reference nix-win configuration: `nix build .#winConfigurations.default.config.system.build.files`
## (on Linux). Also exercised by `nix flake check` via checks.<linux>.win-files.
{
  self,
  inputs,
  lib,
  ...
}: {
  flake.winConfigurations = rec {
    Cfg = inputs.nix-win.lib.winSystem {
      pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
      modules = [
        self.winModules.default
        {programs.firefox-nixCfg.enable = true;}
      ];
    };
    default = Cfg;
  };

  perSystem = {system, ...}:
    lib.optionalAttrs (system == "x86_64-linux") {
      checks.win-files = self.winConfigurations.default.config.system.build.files;
    };
}
