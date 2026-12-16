## nix-win module: deploys this flake's Firefox configuration to Windows.
##
## Single source of truth: rather than re-implementing the profile, this
## evaluates the *same* home-manager module (`homeManagerModules.default`)
## internally and lifts out what it generates (Betterfox user.js, search
## engines, userChrome/userContent, fx-autoconfig chrome/ tree and enterprise
## policies). Activation copies the staged files without changing Firefox's
## profile registrations or default profile selection.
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
            # Do not embed a Unix store path in Windows search metadata.
            profiles.custom-default.search.engines."Nix Packages".icon = lib.mkForce "https://search.nixos.org/favicon.png";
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
  prefix = "${rootRel}/Profiles/custom-default/";
  ffFiles = lib.filterAttrs (_: f: f.enable && lib.hasPrefix prefix f.target && !(lib.hasSuffix "/.keep" f.target) && f.target != "${prefix}extensions") hmCfg.home.file;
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
  ## Add-on XPIs, mapped per package so no import-from-derivation is needed.
  addonFiles = lib.listToAttrs (map (p: {
      name = "extensions/${p.addonId}.xpi";
      value = "${p}/share/mozilla/extensions/{ec8030f7-c20a-464f-9b0e-13a3a9e97384}/${p.addonId}.xpi";
    })
    hmCfg.programs.firefox.profiles.custom-default.extensions.packages);
  profileFiles = lib.listToAttrs (lib.concatMap expand (lib.attrValues ffFiles)) // addonFiles;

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
      default = "";
      description = ''
        Absolute Windows Firefox installation path. Empty uses the target
        user's Scoop installation.
      '';
    };

    profileDir = mkOption {
      type = types.str;
      default = "";
      description = ''
        Absolute path to an existing Windows Firefox profile. Empty uses a
        unique custom-default profile or falls back to the Scoop profile.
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
        lib.nameValuePair "${stageRel}/profile/${rel}" {
          inherit source;
          lineEnding = "lf";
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
        & {
            $ffStage = Join-Path $env:USERPROFILE '${lib.replaceStrings ["/"] ["\\"] stageRel}'
            $scoopRoot = $env:SCOOP
            if (-not $scoopRoot) { $scoopRoot = Join-Path $env:USERPROFILE 'scoop' }
            $ffInstall = '${lib.replaceStrings ["'"] ["''"] cfg.installDir}'
            if (-not $ffInstall) { $ffInstall = Join-Path $scoopRoot 'apps\firefox\current' }
            if (Test-Path -LiteralPath (Join-Path $ffInstall 'firefox.exe') -PathType Leaf) {
                Copy-Item -Path (Join-Path $ffStage 'program\*') -Destination $ffInstall -Recurse -Force
            } else {
                Write-Warning "firefox-nixCfg: firefox.exe not found in $ffInstall, skipping program files."
            }

            $ffProfile = '${lib.replaceStrings ["'"] ["''"] cfg.profileDir}'
            if (-not $ffProfile) {
                $profilesRoot = Join-Path $env:APPDATA 'Mozilla\Firefox\Profiles'
                $candidates = @(Get-ChildItem -LiteralPath $profilesRoot -Directory -ErrorAction SilentlyContinue |
                    Where-Object { $_.Name -eq 'custom-default' -or $_.Name -like '*.custom-default' })
                if ($candidates.Count -gt 1) {
                    Write-Warning 'firefox-nixCfg: multiple custom-default profiles found. Set profileDir explicitly.'
                    return
                }
                $ffProfile = if ($candidates.Count -eq 1) { $candidates[0].FullName } else {
                    Join-Path $scoopRoot 'persist\firefox\profile'
                }
            }
            if (Test-Path -LiteralPath $ffProfile -PathType Container) {
                Copy-Item -Path (Join-Path $ffStage 'profile\*') -Destination $ffProfile -Recurse -Force
            } else {
                Write-Warning "firefox-nixCfg: no profile found at $ffProfile. Set profileDir and redeploy."
            }
        }
      '';
    };
  };
}
