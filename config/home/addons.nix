## Declarative add-ons for the custom-default profile. XPIs are pinned in
## pkgs/custom/firefox-addons and linked into <profile>/extensions.
{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkIf mkOption types optional;
  cfg = config.programs.firefox-nixCfg;
  addons = import ../../pkgs/custom/firefox-addons {inherit pkgs;};
in {
  options.programs.firefox-nixCfg = {
    addons = mkOption {
      type = types.listOf types.package;
      default = with addons; [
        allow-right-click
        aria2-extension
        auto-tab-discard
        bitwarden
        canvasblocker
        clearurls
        consent-o-matic
        enhancer-for-youtube
        imagus
        localcdn
        material-icons-for-github
        medium-parser
        port-authority
        refined-github
        search-with-gemini
        sidebery
        sponsorblock
        stylus
        tab-session-manager
        translate-web-pages
        ublock-origin
        violentmonkey
        web-search-navigator
      ];
      description = ''
        Add-ons installed into the custom-default profile. BruvTab, Tridactyl,
        and WebHID are appended automatically when
        enableBruvtab/enableTridactyl/enableWebHID are set. Extras (e.g.
        phantom, mullvad, ruffle) live in `availableAddons`.
      '';
    };
    extraAddons = mkOption {
      type = types.listOf types.package;
      default = [];
      description = "Add-ons appended to `addons`.";
    };
    availableAddons = mkOption {
      type = types.attrsOf types.package;
      readOnly = true;
      default = addons;
      description = "All add-ons packaged by firefox-nixCfg.";
    };
  };

  config = mkIf cfg.enable {
    programs.firefox.profiles.custom-default = {
      extensions.packages =
        cfg.addons
        ++ cfg.extraAddons
        ++ optional (cfg.enableBruvtab or false) addons.bruvtab
        ++ optional cfg.enableTridactyl addons.tridactyl
        ++ optional (cfg.enableWebHID or false) addons.webhid-for-firefox;
      ## Sideloaded profile XPIs are disabled by default (scope 1); enable them.
      settings."extensions.autoDisableScopes" = 0;
    };
  };
}
