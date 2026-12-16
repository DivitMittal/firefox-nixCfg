## Firefox-only Windows bundle, built on Linux and applied on Windows.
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

  perSystem = {
    system,
    pkgs,
    ...
  }:
    lib.optionalAttrs (system == "x86_64-linux") {
      checks.win-files = let
        bundle = self.winConfigurations.default.config.system.build.toplevel;
      in
        pkgs.runCommand "firefox-nixCfg-win-check" {} ''
          stage=${bundle}/home/.local/share/firefox-nixCfg
          test -s "$stage/profile/user.js"
          test -s "$stage/profile/search.json.mozlz4"
          test -s "$stage/profile/chrome/userChrome.css"
          test -s "$stage/profile/chrome/utils/boot.sys.mjs"
          test -s "$stage/profile/extensions/uBlock0@raymondhill.net.xpi"
          test -s "$stage/program/config.js"
          test -s "$stage/program/defaults/pref/config-prefs.js"
          test -s "$stage/program/distribution/policies.json"
          test ! -e ${bundle}/appdata-roaming/Mozilla/Firefox/profiles.ini
          touch "$out"
        '';
    };
}
