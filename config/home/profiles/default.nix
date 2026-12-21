{
  config,
  lib,
  pkgs,
  ...
}: let
  profileName = "custom-default";
  svgIcon = file: "data:image/svg+xml,${lib.escapeURL (builtins.readFile file)}";
  profiles = {
    clean-profile = {
      id = 0;
      isDefault = false;
    };

    ${profileName} = {
      id = 1;
      isDefault = true;
      path = profileName;

      bookmarks = {
        force = true;
        settings = [];
      };

      # containers = {
      #   second = {
      #     color = "blue";
      #     icon = "tree";
      #     id = 1;
      #   };
      #   finance = {;
      #     color = "green";
      #     icon = "dollar";
      #     id = 2;
      #   };
      # };
      # containersForce = true;

      search = {
        force = true;
        default = "google";
        privateDefault = "google";

        engines = {
          "bing".metaData.hidden = true;
          # built-in engines only support specifying one additional alias
          "google".metaData.alias = "@g";
          "wikipedia".metaData.alias = "@w";
          "ddg".metaData.alias = "@d";

          "Youtube" = {
            urls = [
              {
                template = "https://www.youtube.com/results";
                params = [
                  {
                    name = "search_query";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];
            definedAliases = ["@yt"];
          };

          "Github" = {
            urls = [
              {
                template = "https://github.com/search";
                params = [
                  {
                    name = "q";
                    value = "{searchTerms}";
                  }
                  {
                    name = "type";
                    value = "repositories";
                  }
                ];
              }
            ];
            definedAliases = ["@gh"];
          };

          "Startpage" = {
            urls = [
              {
                template = "https://www.startpage.com/sp/search";
                params = [
                  {
                    name = "query";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];
            definedAliases = ["@sp"];
          };

          "Unduck" = {
            urls = [
              {
                template = "https://unduck.link";
                params = [
                  {
                    name = "q";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];
            definedAliases = ["@ud"];
          };

          # AI assistant search engines. The ?q= deep-link mechanism mirrors
          # how wisprflow.ai wires these services, so typing in the URL bar
          # opens a fresh chat pre-filled with the search terms. ChatGPT uses
          # its canonical chatgpt.com domain (chat.openai.com redirects here).
          # Embed vendored Simple Icons (CC0) so the search file is portable.
          "ChatGPT" = {
            urls = [
              {
                template = "https://chatgpt.com/";
                params = [
                  {
                    name = "q";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];
            icon = svgIcon ./icons/chatgpt.svg;
            definedAliases = ["@cg"];
          };

          "Claude" = {
            urls = [
              {
                template = "https://claude.ai/new";
                params = [
                  {
                    name = "q";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];
            icon = svgIcon ./icons/claude.svg;
            definedAliases = ["@cl"];
          };

          "Perplexity" = {
            urls = [
              {
                template = "https://www.perplexity.ai/search/new";
                params = [
                  {
                    name = "q";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];
            icon = svgIcon ./icons/perplexity.svg;
            definedAliases = ["@p"];
          };

          # Gemini uses ?prompt= via an external extension that injects the
          # query into the prompt editor, so the URL stays at the bare host
          # (no /app path component).
          "Gemini" = {
            urls = [
              {
                template = "https://gemini.google.com";
                params = [
                  {
                    name = "prompt";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];
            icon = svgIcon ./icons/gemini.svg;
            definedAliases = ["@ge"];
          };

          # Grok exposes the prompt via ?q= on the bare host, mirroring the
          # ChatGPT/Claude/Perplexity contract natively.
          "Grok" = {
            urls = [
              {
                template = "https://grok.com/";
                params = [
                  {
                    name = "q";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];
            icon = svgIcon ./icons/grok.svg;
            definedAliases = ["@gr"];
          };

          # Duck.ai exposes the prompt via ?q= on its standalone domain,
          # mirroring the ChatGPT/Claude/Perplexity/Grok contract natively.
          "Duck.ai" = {
            urls = [
              {
                template = "https://duck.ai/";
                params = [
                  {
                    name = "q";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];
            icon = svgIcon ./icons/duckai.svg;
            definedAliases = ["@da"];
          };

          # Nix-related search engines
          "Nix Packages" = {
            urls = [
              {
                template = "https://search.nixos.org/packages";
                params = [
                  {
                    name = "type";
                    value = "packages";
                  }
                  {
                    name = "query";
                    value = "{searchTerms}";
                  }
                  {
                    name = "channel";
                    value = "unstable";
                  }
                ];
              }
            ];
            icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
            definedAliases = ["@np"];
          };

          "Searchix" = {
            urls = [
              {
                template = "https://searchix.alanpearce.eu";
                params = [
                  {
                    name = "query";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];
            definedAliases = ["@sx"];
          };

          "Home-Manager-Options" = {
            urls = [
              {
                template = "https://home-manager-options.extranix.com";
                params = [
                  {
                    name = "query";
                    value = "{searchTerms}";
                  }
                  {
                    name = "release";
                    value = "master";
                  }
                ];
              }
            ];
            definedAliases = ["@hm"];
          };
        };
      };

      settings = {
        ## disables the user-facing override toggle, keeping the traditional URL bar.
        "browser.urlbar.scotchBonnet.enableOverride" = false;
      };
      userContent = lib.strings.readFile ./chrome/userContent.css;
      userChrome = lib.strings.readFile ./chrome/userChrome.css;
    };
  };
  cfg = config.programs.firefox-nixCfg;
  currentProfileDir = "${config.programs.firefox.profilesPath}/${config.programs.firefox.profiles.${profileName}.path}";
  inherit (lib) mkIf;
in {
  imports = [./chrome];
  config = mkIf cfg.enable {
    _module.args = {
      inherit currentProfileDir;
    };
    programs.firefox = {
      betterfox = {
        enable = true;
        profiles.${profileName}.enableAllSections = true;
      };
      inherit profiles;
    };
  };
}
