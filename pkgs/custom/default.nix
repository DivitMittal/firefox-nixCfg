{pkgs}: let
  sources = pkgs.callPackage ../_sources/generated.nix {};
in {
  bruvtab = pkgs.callPackage ./bruvtab/package.nix {};
  violentmonkey-mcp = pkgs.callPackage ./violentmonkey-mcp/package.nix {};
  webhid-for-firefox = pkgs.callPackage ./webhid-for-firefox/package.nix {inherit sources;};
}
