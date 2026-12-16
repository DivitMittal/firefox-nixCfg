{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkIf mkDefault;
  cfg = config.programs.firefox-nixCfg;
  vmCfg = cfg.violentmonkeyMcp;
  inherit (pkgs.stdenvNoCC.hostPlatform) isDarwin;
in {
  options.programs.firefox-nixCfg = {
    enableViolentmonkeyMcp = lib.mkEnableOption "Violentmonkey MCP server integration (requires the Violentmonkey >= 2.50.0 browser extension)";

    violentmonkeyMcp = {
      package = lib.mkOption {
        type = lib.types.package;
        default = pkgs.callPackage ../../pkgs/custom/violentmonkey-mcp/package.nix {};
        defaultText = lib.literalExpression "firefox-nixCfg.packages.\${pkgs.stdenv.hostPlatform.system}.violentmonkey-mcp";
        description = "Package providing the `violentmonkey-mcp` executable.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 5678;
        description = "Localhost port for the extension WebSocket connection.";
      };

      pairFile = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = "${config.xdg.stateHome}/violentmonkey-mcp/pairing";
        defaultText = lib.literalExpression ''"''${config.xdg.stateHome}/violentmonkey-mcp/pairing"'';
        description = "File that stores the approved extension pairing key (mode 0600) so Violentmonkey reconnects after server restarts without re-approval. Set to `null` to keep pairings in memory only.";
      };

      readOnly = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Only expose read-only tools (no script writes, edits, enable/disable, or deletion).";
      };

      browser = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default =
          if isDarwin
          then "open -a Firefox {url}"
          else "firefox {url}";
        defaultText = lib.literalExpression ''
          if pkgs.stdenv.hostPlatform.isDarwin
          then "open -a Firefox {url}"
          else "firefox {url}"
        '';
        example = "open {url}";
        description = "Command suggested to the agent for opening the connect URL (`{url}` is substituted). Set to `null` to omit the suggestion.";
      };
    };
  };

  config = mkIf (cfg.enable && cfg.enableViolentmonkeyMcp) {
    assertions = [
      {
        assertion = vmCfg.browser == null || lib.hasInfix "{url}" vmCfg.browser;
        message = "programs.firefox-nixCfg.violentmonkeyMcp.browser must contain the `{url}` placeholder.";
      }
    ];

    home.packages = [vmCfg.package];

    ## Writes $XDG_CONFIG_HOME/mcp/mcp.json for MCP-capable agents (same
    ## programs.mcp.servers registry used by ai-nixCfg).
    programs.mcp = {
      enable = mkDefault true;
      servers.violentmonkey = {
        type = "stdio";
        command = lib.getExe vmCfg.package;
        args =
          ["--port" (toString vmCfg.port)]
          ++ lib.optionals (vmCfg.pairFile != null) ["--pair-file" vmCfg.pairFile]
          ++ lib.optionals vmCfg.readOnly ["--readonly"]
          ++ lib.optionals (vmCfg.browser != null) ["--browser" vmCfg.browser];
      };
    };
  };
}
