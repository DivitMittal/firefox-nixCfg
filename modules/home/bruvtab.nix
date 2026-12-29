{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkEnableOption mkIf mkOption types;
  cfg = config.programs.firefox-nixCfg;
  bruvtabCfg = cfg.bruvtab;
in {
  options.programs.firefox-nixCfg = {
    enableBruvtab = mkEnableOption "BruvTab CLI, native messaging host, and Firefox extension";

    bruvtab = {
      package = mkOption {
        type = types.package;
        default = pkgs.callPackage ../../pkgs/custom/bruvtab/package.nix {};
        defaultText = lib.literalExpression "firefox-nixCfg.packages.\${pkgs.stdenv.hostPlatform.system}.bruvtab";
        description = "Package providing the `bruvtab` CLI and Firefox native messaging host manifest.";
      };
    };
  };

  config = mkIf (cfg.enable && cfg.enableBruvtab) {
    home.packages = [bruvtabCfg.package];
    programs.firefox.nativeMessagingHosts = [bruvtabCfg.package];
  };
}
