{
  config,
  lib,
  ...
}: let
  cfg = config.programs.firefox-nixCfg;
in {
  config = lib.mkIf cfg.enable {
    stylix.targets.firefox.profileNames = ["custom-default"];
  };
}
