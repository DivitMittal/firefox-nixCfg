# Usage

## Flakes Usage

Add the flake input and import `homeManagerConfigurations.default` directly into your home-manager modules list. The module is automatically imported — no extra wiring needed:

```nix
## flake.nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager.url = "github:nix-community/home-manager";
    firefox-nixCfg.url = "github:DivitMittal/firefox-nixCfg";
  };

  outputs = { nixpkgs, home-manager, firefox-nixCfg, ... }: {
    homeConfigurations.your-user = home-manager.lib.homeManagerConfiguration {
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      modules = [
        firefox-nixCfg.homeManagerConfigurations.default
        ./home.nix
      ];
    };
  };
}
```

Then configure the available options in your `home.nix`:

```nix
## home.nix
{
  programs.firefox-nixCfg = {
    enableTridactyl = true;          # optional: enables Tridactyl vim keybindings
    enableViolentmonkeyMcp = true;   # optional: registers the Violentmonkey MCP server
    package = pkgs.firefox-bin;      # optional: override the Firefox package
    # Add-ons are declarative and pinned in pkgs/custom/firefox-addons:
    # addons = [ ... ];              # replace the default set
    # extraAddons = with config.programs.firefox-nixCfg.availableAddons; [ ruffle mullvad ];
  };
}
```

Add-ons not listed are removed on the next activation, because home-manager owns the profile `extensions/` directory. Their settings and data stay in the profile.

**macOS Support:** For macOS, this module defaults to using a pre-built Firefox binary from the [nixpkgs-firefox-darwin](https://github.com/bandithedoge/nixpkgs-firefox-darwin) overlay, ensuring a native and optimized experience.

### Windows (nix-win)

`winModules.default` reuses the Home Manager profile for Betterfox preferences, search engines, `userChrome`/`userContent`, fx-autoconfig scripts, and enterprise policies. The browser itself is a native Windows install. Tridactyl native messaging and WebHID services are not deployed on Windows.

In your own flake, add `firefox-nixCfg.url = "github:DivitMittal/firefox-nixCfg";` and set `nix-win.follows = "firefox-nixCfg/nix-win";` in `inputs` to use the compatible `win.*` API. Then add this to your outputs:

```nix
winConfigurations.my-pc = nix-win.lib.winSystem {
  pkgs = nixpkgs.legacyPackages.x86_64-linux; # use aarch64-linux on an ARM Linux builder
  modules = [
    firefox-nixCfg.winModules.default
    {
      programs.firefox-nixCfg = {
        enable = true;
        # installWithScoop = true;          # default: scoop extras/firefox
        # installWithScoop = false;        # use an existing install instead
        # installDir = "C:\\Program Files\\Mozilla Firefox";
        # profileDir = "C:\\Users\\alice\\AppData\\Roaming\\Mozilla\\Firefox\\Profiles\\xyz.default-release";
        # homeModules = [ { programs.firefox.profiles.custom-default.settings."foo" = 1; } ];
        # extraPolicies = { };
      };
    }
  ];
};
```

Run activation as the target Windows user with Firefox closed. Install Scoop first if using the default setup. The module targets an existing `custom-default` profile, falling back to Scoop's persistent profile. For other profiles, find the **Root Directory** in `about:profiles` and set `profileDir`. Activation does not change the default profile or rewrite `profiles.ini`, but it does overwrite managed files such as `user.js`, `search.json.mozlz4`, and `distribution\policies.json`. Back up any local versions you want to keep. For a system-wide Firefox install, the deployment account needs write access to the installation directory. Reapply after browser updates if they replace the fx-autoconfig files.

- **From WSL:** Run the pinned nix-win PowerShell CLI from Windows with `switch -FlakeAttr winConfigurations.my-pc` (or `winConfigurations.default` for the ready-made config in this repo).
- **From another Linux machine:** Build and archive the Firefox-only bundle, then transfer `firefox-win.tar` to Windows. No `infra-nixCfg` checkout or Windows-side Nix is needed.

  ```sh
  nix build .#winConfigurations.default.config.system.build.toplevel
  tar -chf firefox-win.tar -C result .
  ```

  In PowerShell as the target user, assuming `firefox-win.tar` is in the current directory:

  ```powershell
  $bundle = Join-Path $PWD.Path 'firefox-win'
  New-Item -ItemType Directory -Path $bundle -Force | Out-Null
  tar.exe -xf firefox-win.tar -C $bundle
  $share = Join-Path $env:USERPROFILE '.local\share'
  New-Item -ItemType Directory -Path $share -Force | Out-Null
  Copy-Item -LiteralPath (Join-Path $bundle 'home\.local\share\firefox-nixCfg') -Destination $share -Recurse -Force
  $env:NIX_WIN_STORE_PATH = $bundle
  & (Join-Path $bundle 'activate.ps1')
  ```

## Violentmonkey MCP

Opt-in support for [Violentmonkey MCP](https://github.com/violentmonkey/mcp) lets MCP-capable AI agents list, read, edit, and manage your [Violentmonkey](https://violentmonkey.github.io/) userscripts.

- **Packaged Server:** Builds `@violentmonkey/mcp` from its pinned npm release (`nix build .#violentmonkey-mcp`) and installs `violentmonkey-mcp` on `PATH`, so no runtime `npx`/`bunx` download is needed.
- **MCP Registration:** Registers `programs.mcp.servers.violentmonkey` (stdio transport) and enables `programs.mcp`, writing `~/.config/mcp/mcp.json` for agents that read it.
- **Persistent Pairing:** Stores the approved extension pairing key in `~/.local/state/violentmonkey-mcp/pairing` (mode `0600`) so reconnects survive server restarts.

**Prerequisite:** Install [Violentmonkey](https://addons.mozilla.org/en-US/firefox/addon/violentmonkey/) **2.50.0 or newer** in Firefox, then enable the integration:

```nix
{
  programs.firefox-nixCfg.enableViolentmonkeyMcp = true;

  # Optional defaults (shown for reference):
  programs.firefox-nixCfg.violentmonkeyMcp = {
    port = 5678;                 # localhost WebSocket port
    pairFile = "\${config.xdg.stateHome}/violentmonkey-mcp/pairing"; # null = ask every restart
    readOnly = false;            # true = expose only read-only tools
    # browser = "open -a Firefox {url}"; # macOS default (Linux: "firefox {url}")
  };
}
```

To connect, ask your agent to call `vm_status`. It returns a `https://violentmonkey.github.io/mcp_connect.html?...` link (and a `connectCommand` using `browser`). Open it in Firefox and approve the authorization page; the remaining `scripts_*` tools then become available. Tab-scoped tools (`tabs_list`, `tab_reload`, `script_logs`, etc.) additionally require granting a tab in the Violentmonkey dashboard.
