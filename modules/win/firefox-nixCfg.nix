## nix-win module: deploys this flake's Firefox configuration to Windows.
##
## Single source of truth: rather than re-implementing the profile, this
## evaluates the *same* home-manager module (`homeManagerModules.default`)
## internally and lifts out what it generates (Betterfox user.js, search
## engines, userChrome/userContent, fx-autoconfig chrome/ tree, profiles.ini,
## enterprise policies). Those are re-targeted at the Windows layout:
##
##   %APPDATA%\Mozilla\Firefox\profiles.ini
##   %APPDATA%\Mozilla\Firefox\Profiles\custom-default\{user.js,chrome\,...}
##   <installDir>\{config.js,defaults\pref\config-prefs.js}   (fx-autoconfig)
##   <installDir>\distribution\policies.json                  (policies)
##
## Evaluation happens on Linux (e.g. WSL, or any Linux box running nix-win),
## so anyone can deploy this config to a Windows machine.
{
  config,
  lib,
  pkgs,
  ffcfgInputs,
  firefox-nixCfg,
  ...
}: let
  inherit (lib) mkOption mkEnableOption types mkIf;
  cfg = config.programs.firefox-nixCfg;

  ## Relative to %APPDATA%; Firefox's Windows "configPath".
  rootRel = "Mozilla/Firefox";
  stageRel = ".local/share/firefox-nixCfg";

  hm = ffcfgInputs.home-manager.lib.homeManagerConfiguration {
    inherit pkgs;
    modules =
      [
        firefox-nixCfg.homeManagerModules.default
        ## config/home/stylix.nix references `stylix.*`; stub it when absent.
        {options.stylix = mkOption {type = types.anything;};}
        {
          home = {
            username = "nix-win";
            homeDirectory = "/home/nix-win";
            stateVersion = "25.05";
          };
          programs.firefox-nixCfg = {
            enable = true;
            ## Windows Firefox comes from scoop, never build the Linux package.
            package = null;
          };
          ## Lay the profiles out the way Windows Firefox does.
          programs.firefox = {
            configPath = lib.mkForce rootRel;
            profiles = {
              custom-default.path = lib.mkForce "Profiles/custom-default";
              clean-profile.path = lib.mkForce "Profiles/clean-profile";
            };
          };
        }
      ]
      ++ cfg.homeModules;
  };
  hmCfg = hm.config;

  ## Every enabled home.file under the Firefox config path, with recursive
  ## directory sources expanded into individual files (win.files is per-file).
  prefix = "${rootRel}/";
  ffFiles = lib.filterAttrs (_: f: f.enable && lib.hasPrefix prefix f.target && !(lib.hasSuffix "/.keep" f.target)) hmCfg.home.file;
  expand = f: let
    rel = lib.removePrefix prefix f.target;
    src = f.source;
  in
    if f.recursive && lib.pathIsDirectory src
    then
      map (p: {
        name = builtins.unsafeDiscardStringContext "${rel}/${lib.removePrefix "${toString src}/" (toString p)}";
        value = p;
      }) (lib.filesystem.listFilesRecursive src)
    else [
      {
        name = rel;
        value = src;
      }
    ];
  profileFiles = lib.listToAttrs (lib.concatMap expand (lib.attrValues ffFiles));

  ## `${home}` is expanded by Firefox's policy engine on every platform.
  policies =
    hmCfg.programs.firefox.policies
    // {DefaultDownloadDirectory = "\${home}\\Downloads";}
    // cfg.extraPolicies;
  policiesJson = pkgs.writeText "policies.json" (builtins.toJSON {inherit policies;});

  autoconfig = ffcfgInputs.fx-autoconfig + "/program";
  programFiles = {
    "config.js" = autoconfig + "/config.js";
    "defaults/pref/config-prefs.js" = autoconfig + "/defaults/pref/config-prefs.js";
    "distribution/policies.json" = policiesJson;
  };
in {
  options.programs.firefox-nixCfg = {
    enable = mkEnableOption "the firefox-nixCfg Firefox configuration on Windows (nix-win)";

    installWithScoop = mkOption {
      type = types.bool;
      default = true;
      description = "Install Firefox from scoop's extras bucket.";
    };

    installDir = mkOption {
      type = types.str;
      default = "$env:USERPROFILE\\scoop\\apps\\firefox\\current";
      description = ''
        Firefox installation directory, as a PowerShell expression. fx-autoconfig
        (config.js, defaults\pref) and distribution\policies.json go here.
      '';
    };

    homeModules = mkOption {
      type = types.listOf types.deferredModule;
      default = [];
      description = ''
        Extra home-manager modules merged into the internal evaluation, to
        customise the profile exactly as on Linux/macOS (e.g. extra
        `programs.firefox.profiles.custom-default.settings`).
      '';
    };

    extraPolicies = mkOption {
      type = types.attrsOf types.anything;
      default = {};
      description = "Extra enterprise policies merged over the shared ones.";
    };
  };

  config = mkIf cfg.enable {
    win.scoop = mkIf cfg.installWithScoop {
      enable = true;
      buckets.extras = lib.mkDefault "https://github.com/ScoopInstaller/Extras";
      packages.firefox.bucket = "extras";
    };

    win.files =
      lib.mapAttrs' (rel: source:
        lib.nameValuePair "${rootRel}/${rel}" {
          inherit source;
          targetRoot = "appdata-roaming";
        })
      profileFiles
      ## Program-dir files can't be placed by win.files (no install-dir root),
      ## so stage them and copy during activation.
      // lib.mapAttrs' (rel: source:
        lib.nameValuePair "${stageRel}/program/${rel}" {
          inherit source;
        })
      programFiles;

    win.activationScripts.firefox-nixCfg = {
      deps = ["files" "scoop"];
      text = ''
        Write-Host "firefox-nixCfg: deploying Firefox program files..." -ForegroundColor Cyan
        $ffStage = Join-Path $env:USERPROFILE "${lib.replaceStrings ["/"] ["\\"] stageRel}\program"
        $ffInstall = "${cfg.installDir}"
        if (Test-Path (Join-Path $ffInstall "firefox.exe")) {
            Copy-Item -Path (Join-Path $ffStage "*") -Destination $ffInstall -Recurse -Force
        } else {
            Write-Warning "firefox-nixCfg: firefox.exe not found in $ffInstall, skipping program files."
        }
        # installs.ini pins a per-install default profile that would override
        # the Default=1 profile from our profiles.ini; Firefox regenerates it.
        $ffInstalls = Join-Path $env:APPDATA "Mozilla\Firefox\installs.ini"
        if (Test-Path $ffInstalls) { Remove-Item $ffInstalls -Force }
      '';
    };
  };
}
