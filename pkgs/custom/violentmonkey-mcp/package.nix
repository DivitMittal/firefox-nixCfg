{
  lib,
  buildNpmPackage,
  fetchurl,
}:
buildNpmPackage rec {
  pname = "violentmonkey-mcp";
  version = "0.4.0";

  ## Upstream ships prebuilt dist/ bundles on npm; the GitHub monorepo uses pnpm
  ## workspaces (workspace:*) and does not commit a package-lock.json.
  src = fetchurl {
    url = "https://registry.npmjs.org/@violentmonkey/mcp/-/mcp-${version}.tgz";
    hash = "sha512-Mf3ZXAy3R/ne4DP+OSohopTxZHknOygvwXvjy06aVS4V1dvyYmr1KmsC3wYXfrM2p5sFwnb0e2Ql98CHYWYEDQ==";
  };

  ## Generated from the published tarball with `npm install --package-lock-only
  ## --ignore-scripts` (npm >= 10) so fetchNpmDeps has a pinned dependency tree.
  postPatch = ''
    cp ${./package-lock.json} package-lock.json
  '';

  npmDepsHash = "sha256-tz4Q6FJyJ4O54m/nmxBCxT1b17fuvbbU2KaUUiXB1F0=";
  dontNpmBuild = true;

  ## Upstream calls the executable `mcp`; expose a non-generic name on PATH.
  postInstall = ''
    mv "$out/bin/mcp" "$out/bin/violentmonkey-mcp"
  '';

  meta = {
    description = "MCP server that lets AI agents manage Violentmonkey userscripts";
    homepage = "https://github.com/violentmonkey/mcp";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [DivitMittal];
    platforms = lib.platforms.unix;
    mainProgram = "violentmonkey-mcp";
  };
}
