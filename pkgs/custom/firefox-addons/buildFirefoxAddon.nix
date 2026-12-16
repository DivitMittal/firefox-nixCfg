## Packages a signed .xpi in the layout home-manager expects for
## programs.firefox.profiles.<name>.extensions.packages.
{
  lib,
  stdenvNoCC,
  fetchurl,
}:
lib.makeOverridable (
  {
    pname,
    version,
    addonId,
    url,
    hash,
    meta ? {},
  }:
    stdenvNoCC.mkDerivation {
      inherit pname version;
      src = fetchurl {inherit url hash;};
      dontUnpack = true;
      preferLocalBuild = true;
      passthru = {inherit addonId;};
      installPhase = ''
        runHook preInstall
        dst="$out/share/mozilla/extensions/{ec8030f7-c20a-464f-9b0e-13a3a9e97384}"
        mkdir -p "$dst"
        install -m644 "$src" "$dst/${addonId}.xpi"
        runHook postInstall
      '';
      meta = {platforms = lib.platforms.all;} // meta;
    }
)
