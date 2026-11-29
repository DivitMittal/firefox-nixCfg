{
  config,
  lib,
  options,
  ...
}: let
  cfg = config.programs.firefox-nixCfg;
in {
  config = lib.optionalAttrs (options ? stylix.targets.firefox.profileNames) (lib.mkIf cfg.enable {
    stylix.targets.firefox.profileNames = ["custom-default"];
  });
}
