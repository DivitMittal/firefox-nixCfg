## Packages, including a Firefox profile tree that does not install the Nix
## Firefox binary. Windows (nix-win) copies that tree onto the Scoop profile.
## The Nix wrapper's config.js cannot be injected into firefox.exe, so
## autoconfig user scripts under chrome/ are staged but do not run there.
{
  inputs,
  self,
  ...
}: {
  perSystem = {
    pkgs,
    ...
  }: let
    customPkgs = import ./custom {inherit pkgs;};
    hm = inputs.home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      modules = [
        self.homeManagerModules.profile
        {
          home = {
            username = "firefox-nixCfg";
            homeDirectory = "/home/firefox-nixCfg";
            stateVersion = "24.05";
          };
          programs.firefox-nixCfg = {
            enable = true;
            enableTridactyl = false;
            # WebHID is a user service, not a profile file, and Scoop Firefox
            # has no native-messaging host path for it.
            enableWebHID = false;
          };
          # Profile files are produced only while programs.firefox is
          # enabled. home.packages is cleared so this build does not install
          # the wrapped Firefox binary. Windows uses Scoop.
          programs.firefox.enable = true;
          home.packages = pkgs.lib.mkForce [];
        }
      ];
    };
    activation = "${hm.activationPackage}/home-files";
    firefox-profile = pkgs.runCommand "firefox-nixCfg-profile" {} ''
      mkdir -p "$out/profile" "$out/tridactyl"
      if [ -d ${activation}/.mozilla/firefox/custom-default ]; then
        cp -a ${activation}/.mozilla/firefox/custom-default/. "$out/profile/"
      elif [ -d ${activation}/.config/mozilla/firefox/custom-default ]; then
        cp -a ${activation}/.config/mozilla/firefox/custom-default/. "$out/profile/"
      fi
      if [ -d ${activation}/.config/tridactyl ]; then
        cp -a ${activation}/.config/tridactyl/. "$out/tridactyl/"
      fi
      if [ ! -f "$out/profile/user.js" ]; then
        echo "firefox-nixCfg: profile user.js was not generated" >&2
        find ${activation} -maxdepth 3 -type d >&2 || true
        exit 1
      fi
    '';
  in {
    packages = customPkgs // {
      default = customPkgs.webhid-for-firefox;
      inherit firefox-profile;
    };
  };
}
