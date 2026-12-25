<h1 align='center'>firefox-nixCfg</h1>
<div align='center'>
    <p>A declarative Firefox configuration using Nix home-manager, designed for enhanced performance, a streamlined UI, and powerful automation.</p>
    <div align='center'>
        <a href='https://github.com/DivitMittal/firefox-nixCfg'>
            <img src='https://img.shields.io/github/repo-size/DivitMittal/firefox-nixCfg?&style=for-the-badge&logo=github'>
        </a>
        <a href='https://github.com/DivitMittal/firefox-nixCfg/blob/main/LICENSE'>
            <img src='https://img.shields.io/static/v1.svg?style=for-the-badge&label=License&message=HONCL--1.0&logo=unlicense'/>
        </a>
    </div>
    <br>
</div>

---

<div align='center'>
    <a href="https://github.com/DivitMittal/firefox-nixCfg/actions/workflows/flake-check.yml">
        <img src="https://github.com/DivitMittal/firefox-nixCfg/actions/workflows/flake-check.yml/badge.svg" alt="nix-flake-check"/>
    </a>
    <a href="https://github.com/DivitMittal/firefox-nixCfg/actions/workflows/flake-lock-update.yml">
        <img src="https://github.com/DivitMittal/firefox-nixCfg/actions/workflows/flake-lock-update.yml/badge.svg" alt="flake-lock-update"/>
    </a>
</div>

---

## Contents

- [Surface](#surface)
- [Cross-platform evaluation](#cross-platform-evaluation)
- [Privileged scripting](#privileged-scripting)
- [Modal input](#modal-input)
- [Agent access](#agent-access)
- [Constraints](#constraints)
- [Upstreams](#upstreams)

---

## Surface

One declarative Firefox profile for Linux, macOS and Windows.

| Layer             | Implementation                                                                                                                                      |
| ----------------- | --------------------------------------------------------------------------------------------------------------------------------------------------- |
| Preferences       | [Betterfox](https://github.com/yokoffing/Betterfox) through [betterfox-nix](https://github.com/HeitorAugustoLN/betterfox-nix), with local overrides |
| Enterprise policy | Telemetry, studies, credential capture and updates disabled, tracking protection locked                                                             |
| Add-ons           | XPIs pinned by hash and linked as an exact set, tracked by [nvfetcher](https://github.com/berberman/nvfetcher)                                      |
| Containers        | Typed contextual identities with exact-host assignment, written in Firefox's current schema                                                         |
| Chrome            | `userChrome` and `userContent` over [firefox-csshacks](https://github.com/MrOtherGuy/firefox-csshacks), Stylix-aware                                |
| Autoconfig        | [fx-autoconfig](https://github.com/MrOtherGuy/fx-autoconfig) as a package, with no manual bootstrap                                                 |
| Input             | Modal navigation through Tridactyl, detailed [below](#modal-input)                                                                                  |
| Devices           | [WebHID](https://developer.mozilla.org/docs/Web/API/WebHID_API) through a native host                                                               |

![Custom Firefox UI](assets/ui.png)

## Cross-platform evaluation

```mermaid
flowchart LR
  hm["Home Manager module"] --> nix["Linux · macOS profile"]
  hm -- "nested evaluation" --> lift["lifted artefacts"]
  lift --> win["nix-win module"] --> prof["native Windows profile"]
```

The Windows module does not restate the profile. It evaluates the [Home Manager](https://github.com/nix-community/home-manager)
module internally, lifts out the generated files and policies, and stages them
for a native install through [nix-win](https://github.com/jacobbrugh/nix-win).
Profile registration and default selection stay untouched.

## Privileged scripting

- **[Sidebery](https://github.com/mbnuqw/sidebery)** collapses and expands from chrome context, on hover or a held modifier.
- **Page integrations** run as [JSWindowActors](https://firefox-source-docs.mozilla.org/dom/ipc/jsactors.html) restricted to web content processes and explicit origins, covering GitHub pull-request actions and a sandboxed userscript host with shimmed `GM` APIs.

![Sidebery automation](assets/sidebar.gif)

## Modal input

[Tridactyl](https://github.com/tridactyl/tridactyl) replaces pointer navigation
with a modal keymap. One option gates the add-on, its native messenger, the
`tridactylrc` and the theme together.

- **Hint mode** labels every actionable element with a home-row alphabet ordered for Colemak-mod-DH, with foreground, background and queued variants.
- **Motions** are remapped to the same layout, shared with the [TLTR](https://github.com/DivitMittal/TLTR) keyboard layers.
- **Text fields** open in [Neovim](https://neovim.io/) inside [WezTerm](https://wezterm.org/) over native messaging.
- **Theme** restyles hints, command line and completions to match the browser chrome.

![Tridactyl hint mode labelling every link on a GitHub page](assets/tridactyl.gif)

## Agent access

Opt-in [Violentmonkey MCP](https://github.com/violentmonkey/mcp), built from a
pinned release and registered with the Home Manager [MCP](https://modelcontextprotocol.io/) registry. Pairing is
approved in the browser and persisted with owner-only permissions, a read-only
mode is available, and the packaged binary has a stdio handshake test.

## Constraints

- Undeclared add-ons are removed on activation. Their stored data is kept.
- Tridactyl native messaging and WebHID are not deployed on Windows.
- Windows activation needs Firefox closed and overwrites the files it manages.
- Chrome CSS, autoconfig and the container schema follow Firefox internals and can break on a major release.

## Upstreams

[infra-nixCfg](https://github.com/DivitMittal/infra-nixCfg) consumes this flake.
macOS binaries come from [nixpkgs-firefox-darwin](https://github.com/bandithedoge/nixpkgs-firefox-darwin).

Source-available under [HONCL-1.0](./LICENSE).
