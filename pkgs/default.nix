_: {
  perSystem = {pkgs, ...}: let
    customPkgs = import ./custom {inherit pkgs;};
    vmVersion = (builtins.fromJSON (builtins.readFile ./custom/violentmonkey-mcp/package-lock.json)).version;
  in {
    packages = customPkgs // {default = customPkgs.webhid-for-firefox;};

    checks.violentmonkey-mcp-stdio =
      pkgs.runCommand "violentmonkey-mcp-stdio-check" {
        nativeBuildInputs = [pkgs.python3];
      } ''
        python3 ${./custom/violentmonkey-mcp/test-stdio.py} ${customPkgs.violentmonkey-mcp}/bin/violentmonkey-mcp ${vmVersion} "$TMPDIR/pair"
        touch "$out"
      '';
  };
}
