{pkgs}: let
  sources = pkgs.callPackage ../_sources/generated.nix {};
in {
  violentmonkey-mcp = pkgs.callPackage ./violentmonkey-mcp/package.nix {};
  webhid-for-firefox = pkgs.callPackage ./webhid-for-firefox/package.nix {inherit sources;};
}
