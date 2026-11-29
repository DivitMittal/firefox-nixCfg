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

## Table of Contents

- [Features](#features)
  - [Performance & Security (Betterfox)](#performance--security-betterfox)
  - [UI/UX & CSS Hacks](#uiux--css-hacks)
  - [Automation](#automation)
  - [Sidebery Integration](#sidebery-integration)
  - [Tridactyl Integration](#tridactyl-integration)
- [Flakes Usage](#flakes-usage)
- [Related Repositories](#related-repositories)

---

This Nix flake-based configuration provides a highly customized and declarative Firefox configuration, managed through a [home-manager](https://github.com/nix-community/home-manager) module. It focuses on delivering a superior browsing experience by integrating performance enhancements, UI/UX improvements, and automation scripts.

## Features

### Performance & Security (Betterfox)

The configuration incorporates hardened user preferences from [Betterfox](https://github.com/yokoffing/Betterfox), deployed via [betterfox-nix](https://github.com/HeitorAugustoLN/betterfox-nix). This generates a comprehensive `user.js` file within the Firefox profile, responsible for enhancing performance, removing distracting UI elements, and strengthening security and privacy.

### UI/UX & CSS Hacks

The user interface is heavily customized to be minimal, clean, & efficient, largely based on styles from [MrOtherGuy/firefox-csshacks](https://github.com/MrOtherGuy/firefox-csshacks).

- **Minimalist Design:** The tab bar is hidden, and the URL bar is streamlined for a distraction-free look.
- **Custom Styles:** Additional CSS tweaks are applied to refine margins and element spacing for a polished feel.
- **Declarative Theming:** All `userChrome.css` and `userContent.css` files are managed directly by Nix.

![Custom Firefox UI](assets/ui.png)

### Automation

This module leverages [MrOtherGuy/fx-autoconfig](https://github.com/MrOtherGuy/fx-autoconfig) to automatically load custom user scripts (`*.uc.js`) and CSS at startup. While `fx-autoconfig` normally requires a manual, procedural setup, this module packages it into a declarative, Nix-based configuration, simplifying management and ensuring reproducibility.

### Sidebery Integration

Advanced functionality is added via JavaScript user scripts (`*.uc.js`), enabling powerful UI automation for the [Sidebery](https://addons.mozilla.org/en-US/firefox/addon/sidebery/) extension.

- **Collapsible Sidebar:** The sidebar can be automatically collapsed and expanded on hover or by holding the `Ctrl` key, maximizing screen real estate without sacrificing functionality.

![Sidebery Automation GIF](assets/sidebar.gif)

### Tridactyl Integration

For keyboard-driven power users, the configuration includes a custom theme and setup for the [Tridactyl](https://github.com/tridactyl/tridactyl) extension, providing a seamless Vim-like browsing experience.

![Tridactyl Theme GIF](assets/tridactyl.gif)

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
    enableTridactyl = true;     # optional — enables Tridactyl vim keybindings
    package = pkgs.firefox-bin; # optional — override the Firefox package
  };
}
```

**macOS Support:** For macOS, this module defaults to using a pre-built Firefox binary from the [nixpkgs-firefox-darwin](https://github.com/bandithedoge/nixpkgs-firefox-darwin) overlay, ensuring a native and optimized experience.

### Windows (nix-win)

The same configuration deploys to Windows through [nix-win](https://github.com/jacobbrugh/nix-win), evaluated on any Linux machine (WSL included). `winModules.default` evaluates the home-manager module above internally, so Windows gets the identical Betterfox `user.js`, search engines, `userChrome`/`userContent`, fx-autoconfig scripts and enterprise policies:

```nix
winConfigurations.my-pc = nix-win.lib.winSystem {
  pkgs = nixpkgs.legacyPackages.x86_64-linux;
  modules = [
    firefox-nixCfg.winModules.default
    {
      programs.firefox-nixCfg = {
        enable = true;
        # installWithScoop = true;          # default: scoop extras/firefox
        # installDir = "C:\\Program Files\\Mozilla Firefox"; # PowerShell expr
        # homeModules = [ { programs.firefox.profiles.custom-default.settings."foo" = 1; } ];
        # extraPolicies = { };
      };
    }
  ];
};
```

Profiles land in `%APPDATA%\Mozilla\Firefox\Profiles\custom-default` (registered via `profiles.ini`). fx-autoconfig's `config.js` and `distribution\policies.json` are copied into the install directory during activation. `winConfigurations.default` is a ready-made example.

## Related Repositories

- [DivitMittal/infra-nixCfg](https://github.com/DivitMittal/infra-nixCfg): NixOS/nix-darwin/home-manager configurations that consume this flake and provide `customLib`
- [jacobbrugh/nix-win](https://github.com/jacobbrugh/nix-win): Declarative Windows configuration used by `winModules`
- [HeitorAugustoLN/betterfox-nix](https://github.com/HeitorAugustoLN/betterfox-nix): Nix module generating Betterfox `user.js`
- [yokoffing/Betterfox](https://github.com/yokoffing/Betterfox): Upstream performance and privacy preferences
- [bandithedoge/nixpkgs-firefox-darwin](https://github.com/bandithedoge/nixpkgs-firefox-darwin): Native Firefox binaries for macOS
- [MrOtherGuy/fx-autoconfig](https://github.com/MrOtherGuy/fx-autoconfig): Loader for `userChrome.css` and `*.uc.js` scripts
- [MrOtherGuy/firefox-csshacks](https://github.com/MrOtherGuy/firefox-csshacks): Source of the UI CSS customizations

## For AI Agents

Context files (`AGENTS.md`, `CLAUDE.md`) are generated — not committed. Run `apm compile` before exploring the repo to get directory-level guidance.
