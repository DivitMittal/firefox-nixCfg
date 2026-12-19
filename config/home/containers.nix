## Declarative Firefox containers for the custom-default profile.
##
## Firefox 161 reads containers.json version 8. Home Manager's
## `programs.firefox.profiles.<name>.containers` still writes version 5 and
## has no site list, so this module owns the file.
##
## A host is an exact hostname (accounts.google.com does not match
## google.com). Assigning a host forces every visit into that container, so
## sites you sign into from more than one container — Google in Main and
## Family — stay unassigned. Open a tab in the container, then sign in.
{
  config,
  lib,
  currentProfileDir,
  ...
}: let
  inherit (lib) mkIf mkEnableOption mkOption types;
  cfg = config.programs.firefox-nixCfg;
  containerCfg = cfg.containers;

  ## Canonical names from Firefox 161 ContextualIdentityService.sys.mjs.
  ## Legacy aliases (turquoise, toolbar) are not stored.
  colors = [
    "gray"
    "yellow"
    "orange"
    "red"
    "pink"
    "purple"
    "violet"
    "blue"
    "cyan"
    "green"
  ];
  icons = [
    "fingerprint"
    "briefcase"
    "dollar"
    "cart"
    "vacation"
    "gift"
    "food"
    "fruit"
    "pet"
    "tree"
    "chill"
    "circle"
    "fence"
  ];

  normalizeHost = host: let
    lowered = lib.toLower host;
    ## builtins.match anchors the whole string and returns [] when there
    ## are no capture groups. A dot inside the character class is literal.
    valid = lib.match "[a-z0-9.-]+" lowered != null;
  in
    if !valid
    then
      throw ''
        Invalid container site '${host}'.
        Use a bare hostname such as instagram.com. Firefox matches that host
        exactly: no scheme, path, port, or wildcard, and accounts.google.com
        is not covered by google.com.
      ''
    else lowered;

  definitions = lib.mapAttrs (_: container: container // {sites = map normalizeHost container.sites;}) containerCfg.definitions;

  ordered = lib.sort (a: b: a.id < b.id) (lib.attrValues definitions);

  siteEntries = lib.concatMap (container:
    map (host: {
      inherit host;
      inherit (container) id;
    })
    container.sites)
  ordered;

  hostsGrouped = lib.groupBy (entry: entry.host) siteEntries;
  duplicateHosts = lib.filterAttrs (_: entries: lib.length entries > 1) hostsGrouped;

  idsGrouped = lib.groupBy (container: toString container.id) ordered;
  duplicateIds = lib.filterAttrs (_: entries: lib.length entries > 1) idsGrouped;

  reservedIds = [4294967294 4294967295];

  lastUserContextId = lib.foldl' (acc: container: lib.max acc container.id) 0 ordered;

  containersJson = builtins.toJSON {
    version = 8;
    inherit lastUserContextId;
    identities =
      map (container: {
        userContextId = container.id;
        public = true;
        inherit (container) icon color name;
      })
      ordered
      ++ [
        {
          userContextId = 4294967294;
          public = false;
          icon = "";
          color = "";
          name = "userContextIdInternal.thumbnail";
          accessKey = "";
        }
        {
          userContextId = 4294967295;
          public = false;
          icon = "";
          color = "";
          name = "userContextIdInternal.webextStorageLocal";
          accessKey = "";
        }
      ];
    siteAssociations = lib.listToAttrs (map (entry: {
        name = entry.host;
        value = entry.id;
      })
      siteEntries);
  };
in {
  options.programs.firefox-nixCfg.containers = {
    enable = mkEnableOption "declarative Firefox containers" // {default = true;};
    force = mkOption {
      type = types.bool;
      default = true;
      description = ''
        Replace an existing containers.json on activation. Firefox rewrites
        this file in the profile whenever a container changes, which drops
        the symlink Home Manager installed.
      '';
    };
    definitions = mkOption {
      type = types.attrsOf (types.submodule ({name, ...}: {
        options = {
          name = mkOption {
            type = types.str;
            default = name;
            description = "Name shown on the container.";
          };
          id = mkOption {
            type = types.ints.positive;
            description = ''
              Stable userContextId. Cookies already stored for this id stay
              with the container. Do not reuse 4294967294 or 4294967295;
              Firefox reserves those.
            '';
          };
          color = mkOption {
            type = types.enum colors;
            description = "Container color.";
          };
          icon = mkOption {
            type = types.enum icons;
            description = "Container icon.";
          };
          sites = mkOption {
            type = types.listOf types.str;
            default = [];
            description = ''
              Hosts that always open in this container. Each entry is one
              hostname. A host can belong to only one container.
            '';
            example = ["instagram.com" "www.instagram.com"];
          };
        };
      }));
      default = {};
      description = ''
        Containers written to the custom-default profile. The module ships
        Main, Family, Anonymous, Social, and Secure. Add hosts under
        `sites` to open those hosts in one container. A host listed there
        always opens in that container, so list it only when one container
        should own it. Setting `sites` on a shipped container keeps the
        others.
      '';
    };
  };

  config = mkIf (cfg.enable && containerCfg.enable) {
    # Normal priority so another module can add `sites` and still keep these
    # containers. An option default would be dropped as soon as any
    # definition existed.
    programs.firefox-nixCfg.containers.definitions = {
      ## Personal accounts, including a Google login. Google hosts stay
      ## unassigned when another container also signs in there.
      Main = {
        id = 1;
        color = "blue";
        icon = "fingerprint";
      };
      ## A second set of logins, such as family accounts.
      Family = {
        id = 2;
        color = "orange";
        icon = "gift";
      };
      ## Signed-in browsing that should not share cookies with Main or Family.
      Anonymous = {
        id = 3;
        color = "purple";
        icon = "circle";
      };
      ## Social accounts, kept off the other containers when you want that.
      Social = {
        id = 4;
        color = "pink";
        icon = "chill";
      };
      ## Banks and other sensitive logins. Hosts belong in the private config.
      Secure = {
        id = 5;
        color = "green";
        icon = "fence";
      };
    };
    assertions = [
      {
        assertion = (config.programs.firefox.profiles.custom-default.containers or {}) == {};
        message = ''
          programs.firefox.profiles.custom-default.containers writes a version 5
          containers.json and would replace the version 8 file from
          programs.firefox-nixCfg.containers.
        '';
      }
      {
        assertion = duplicateIds == {};
        message = "Firefox container ids must be unique. Duplicates: ${builtins.toJSON duplicateIds}";
      }
      {
        assertion = lib.all (container: !lib.elem container.id reservedIds) ordered;
        message = "Firefox container ids 4294967294 and 4294967295 are reserved.";
      }
      {
        assertion = duplicateHosts == {};
        message = "A host can be assigned to only one Firefox container. Duplicates: ${builtins.toJSON duplicateHosts}";
      }
    ];

    programs.firefox.profiles.custom-default.settings = {
      "privacy.userContext.enabled" = true;
      "privacy.userContext.ui.enabled" = true;
      # Retarget a top-level navigation when the host has a container. Default is false.
      "privacy.containers.switchDuringNavigation.enabled" = true;
    };

    home.file."${currentProfileDir}/containers.json" = {
      text = containersJson;
      inherit (containerCfg) force;
    };
  };
}
