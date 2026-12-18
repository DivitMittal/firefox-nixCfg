{
  inputs,
  lib,
  ...
}: let
  customLib = import (inputs.infra-nixCfg + "/lib/custom.nix") {inherit (inputs.nixpkgs) lib;};
in {
  imports = [inputs.devshell.flakeModule];

  perSystem = {
    pkgs,
    config,
    ...
  }: {
    devshells.default = {
      devshell = rec {
        name = "firefox-nixCfg";
        motd = "{202}Welcome to {91}${name} {202}devshell!{reset} \n $(menu)";
        startup = {
          git-hooks.text = ''
            ${config.pre-commit.installationScript}
          '';
          apm-init.text = customLib.mkApmInit pkgs (customLib.mkApmBin pkgs);
        };
        packages = lib.attrsets.attrValues {
          inherit
            (pkgs)
            ### LSPs & Formatters
            nixd
            alejandra
            prettier
            ### Updaters
            nvfetcher
            ;
          ## AI context
          apm = customLib.mkApmBin pkgs;
        };
      };

      commands = [
        {
          name = "pkgs-update";
          help = "Update custom package sources (pkgs/_sources/) via nvfetcher";
          command = ''
            set -euo pipefail
            TOKEN="''${GH_TOKEN:-$(gh auth token 2>/dev/null || true)}"
            if [ -n "$TOKEN" ]; then
              umask 077
              KEYFILE=$(mktemp /tmp/nvfetcher-keys.XXXXXX.toml)
              # Remove the token even when nvfetcher fails under `set -e`
              trap 'rm -f "$KEYFILE"' EXIT
              # nvchecker reads keys from a `[keys]` table
              printf '[keys]\ngithub = "%s"\n' "$TOKEN" > "$KEYFILE"
              nvfetcher build \
                -c "$PRJ_ROOT/pkgs/nvfetcher.toml" \
                -o "$PRJ_ROOT/pkgs/_sources" \
                --keyfile "$KEYFILE" \
                "$@"
            else
              nvfetcher build \
                -c "$PRJ_ROOT/pkgs/nvfetcher.toml" \
                -o "$PRJ_ROOT/pkgs/_sources" \
                "$@"
            fi
          '';
        }
      ];
    };
  };
}
