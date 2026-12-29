{pkgs}: let
  buildFirefoxAddon = pkgs.callPackage ./buildFirefoxAddon.nix {};

  # Pinned AMO release URLs are immutable per version. To update an add-on,
  # bump `version` and `url`, then prefetch the new hash with:
  #   nix store prefetch-file --json --hash-type sha256 <url>
  mkAddon = buildFirefoxAddon;
in {
  allow-right-click = mkAddon {
    pname = "allow-right-click";
    version = "0.7.1";
    addonId = "{278b0ae0-da9d-4cc6-be81-5aa7f3202672}";
    url = "https://addons.mozilla.org/firefox/downloads/file/5407245/re_enable_right_click-0.7.1.xpi";
    hash = "sha256-69WFbjnWGnojxzm8QaA8P6vTG4i/a2Oq/uySFwaqErE=";
    meta.description = "Re-enable right-click context menu on restrictive websites";
  };

  aria2-extension = mkAddon {
    pname = "aria2-extension";
    version = "5.0.1";
    addonId = "baptistecdr@users.noreply.github.com";
    url = "https://addons.mozilla.org/firefox/downloads/file/5319887/aria2_extension-5.0.1.xpi";
    hash = "sha256-D+gftJsOHvRM+WLQiY/P6MBhj8EEkLiI875nKFM5sC0=";
    meta.description = "Aria2 Integration";
  };

  auto-tab-discard = mkAddon {
    pname = "auto-tab-discard";
    version = "0.7.7";
    addonId = "{c2c003ee-bd69-42a2-b0e9-6f34222cb046}";
    url = "https://addons.mozilla.org/firefox/downloads/file/5111461/auto_tab_discard-0.7.7.xpi";
    hash = "sha256-zdTURn5+CRRp9u2tAhNGHZBzb25/yCNGZlJcynY3U8M=";
    meta.description = "Automatically discard inactive tabs to save memory";
  };

  bitwarden = mkAddon {
    pname = "bitwarden";
    version = "2026.11.1";
    addonId = "{446900e4-71c2-419f-a6a7-df9c091e268b}";
    url = "https://addons.mozilla.org/firefox/downloads/file/5382183/bitwarden_password_manager-2026.11.1.xpi";
    hash = "sha256-74v3nw3rAD/0saiIMn5NxRItTm+MwU5JIOgkYmbIFe4=";
    meta.description = "Bitwarden Password Manager";
  };

  # Pairs with the native messaging host from programs.firefox-nixCfg.enableBruvtab.
  bruvtab = mkAddon {
    pname = "bruvtab";
    version = "2.2.0";
    addonId = "bruvtab_mediator@example.org";
    url = "https://github.com/pschmitt/bruvtab/releases/download/v2.2.0/bruvtab-firefox-2.2.0.xpi";
    hash = "sha256-n4n7XFNcsk6JPBWVchWRiGMr5l1c5z/qENfI6DNg7Dw=";
    meta.description = "Control your browser's tabs from the terminal";
  };

  canvasblocker = mkAddon {
    pname = "canvasblocker";
    version = "1.12";
    addonId = "CanvasBlocker@kkapsner.de";
    url = "https://addons.mozilla.org/firefox/downloads/file/4691016/canvasblocker-1.12.xpi";
    hash = "sha256-BpjZLEvS0ZCy9AJWE79L09ukCRDVirTPGzLzZjeiRMk=";
    meta.description = "Block canvas fingerprinting";
  };

  chameleon = mkAddon {
    pname = "chameleon";
    version = "0.22.89.1";
    addonId = "{3579f63b-d8ee-424f-bbb6-6d0ce3285e6a}";
    url = "https://addons.mozilla.org/firefox/downloads/file/5180024/chameleon_ext-0.22.89.1.xpi";
    hash = "sha256-uvNTq2oHwmJHQFIKT6U4CHorpXiLgvGQGOOiWJZx6qo=";
    meta.description = "Chameleon anti-fingerprinting extension";
  };

  clearurls = mkAddon {
    pname = "clearurls";
    version = "1.28.0";
    addonId = "{74145f27-f039-47ce-a470-a662b129930a}";
    url = "https://addons.mozilla.org/firefox/downloads/file/5286652/clearurls-1.28.0.xpi";
    hash = "sha256-aTYBuh8hxpQDdPdqzC3UvTIBhpsP4QqxuSe1k+4lCNE=";
    meta.description = "Strip tracking elements from URLs";
  };

  consent-o-matic = mkAddon {
    pname = "consent-o-matic";
    version = "1.1.5";
    addonId = "gdpr@cavi.au.dk";
    url = "https://addons.mozilla.org/firefox/downloads/file/4515369/consent_o_matic-1.1.5.xpi";
    hash = "sha256-ohGavDKWONbnrxq05VSKNIRl4C7sEd4I3uCvhJGZI9w=";
    meta.description = "Automatically handle GDPR cookie consent popups";
  };

  cookie-autodelete = mkAddon {
    pname = "cookie-autodelete";
    version = "3.8.2";
    addonId = "CookieAutoDelete@kennydo.com";
    url = "https://addons.mozilla.org/firefox/downloads/file/4040738/cookie_autodelete-3.8.2.xpi";
    hash = "sha256-sCQ4ql3yp563Q9obYpuA2MSBFMnQMKu1U4tZF1TjD3Q=";
    meta.description = "Automatically delete unused cookies from closed tabs";
  };

  enhancer-for-youtube = mkAddon {
    pname = "enhancer-for-youtube";
    version = "2.0.136";
    addonId = "enhancerforyoutube@maximerf.addons.mozilla.org";
    url = "https://addons.mozilla.org/firefox/downloads/file/4933627/enhancer_for_youtube-2.0.136.xpi";
    hash = "sha256-OKBCCATQgiT8ROg4rsQy6UfraIsTAPQj7uy7RNMwN/o=";
    meta.description = "Enhancer for YouTube";
  };

  imagus = mkAddon {
    pname = "imagus";
    version = "0.9.8.74";
    addonId = "{00000f2a-7cde-4f20-83ed-434fcb420d71}";
    url = "https://addons.mozilla.org/firefox/downloads/file/3547888/imagus-0.9.8.74.xpi";
    hash = "sha256-K3VKpPyhyZ6G183G2DleU079hMOU1dYqFlP57VGfOE4=";
    meta.description = "Enlarge images, videos and GIFs on hover";
  };

  localcdn = mkAddon {
    pname = "localcdn";
    version = "2.6.87";
    addonId = "{b86e4813-687a-43e6-ab65-0bde4ab75758}";
    url = "https://addons.mozilla.org/firefox/downloads/file/5189789/localcdn_fork_of_decentraleyes-2.6.87.xpi";
    hash = "sha256-5aHdAhZsSH8ECc0J343dsEqw5K60Mu6uUzBQHGFeLcg=";
    meta.description = "Serve popular web libraries locally instead of from CDNs";
  };

  material-icons-for-github = mkAddon {
    pname = "material-icons-for-github";
    version = "1.19.0";
    addonId = "{eac6e624-97fa-4f28-9d24-c06c9b8aa713}";
    url = "https://addons.mozilla.org/firefox/downloads/file/5372002/material_icons_for_github-1.19.0.xpi";
    hash = "sha256-40tjz06ZG0QW2+X3UtFiYzMsyTkfB3etaKqnrQBz4eA=";
    meta.description = "Material file icons for GitHub repositories";
  };

  medium-parser = mkAddon {
    pname = "medium-parser";
    version = "1.6.6";
    addonId = "medium-parser@example.com";
    url = "https://addons.mozilla.org/firefox/downloads/file/5288470/medium_parser-1.6.6.xpi";
    hash = "sha256-R7LzobA6FfcYuQ4LO19NDpGOgFs7VyehNeLBXSJFMS4=";
    meta.description = "Medium Parser";
  };

  mullvad = mkAddon {
    pname = "mullvad";
    version = "0.9.11";
    addonId = "{d19a89b9-76c1-4a61-bcd4-49e8de916403}";
    url = "https://cdn.mullvad.net/browser-extension/0.9.11/mullvad-browser-extension-0.9.11.xpi";
    hash = "sha256-Riy0O36Hu65uo3dTjJaGbczBk9ZX+fQwBi/burh4gf0=";
    meta.description = "Mullvad Browser Extension";
  };

  phantom = mkAddon {
    pname = "phantom";
    version = "25.16.0";
    addonId = "{7c42eea1-b3e4-4be4-a56f-82a5852b12dc}";
    url = "https://addons.mozilla.org/firefox/downloads/file/4488518/phantom_app-25.16.0.xpi";
    hash = "sha256-HeG5v4MaVyBWdIY46TtLieB9/8wlwPcfX1wZhUbD9T4=";
    meta.description = "Phantom web3 wallet";
  };

  port-authority = mkAddon {
    pname = "port-authority";
    version = "2.2.0";
    addonId = "{6c00218c-707a-4977-84cf-36df1cef310f}";
    url = "https://addons.mozilla.org/firefox/downloads/file/4516988/port_authority-2.2.0.xpi";
    hash = "sha256-QyzeiYIwxtQyzwih7npgX8rIxiC4Mn0/jaTwiUQ5JzE=";
    meta.description = "Block port scanning from web pages";
  };

  refined-github = mkAddon {
    pname = "refined-github";
    version = "26.12.12";
    addonId = "{a4c4eda4-fb84-4a84-b4a1-f7c1cbf2a1ad}";
    url = "https://addons.mozilla.org/firefox/downloads/file/5392743/refined_github-26.12.12.xpi";
    hash = "sha256-OJCAjyixzvLf4cD5BDSkvdD5e03QAj+2tCsmiaTc0tU=";
    meta.description = "Refined GitHub";
  };

  rsshub-radar = mkAddon {
    pname = "rsshub-radar";
    version = "2.4.0";
    addonId = "i@diygod.me";
    url = "https://addons.mozilla.org/firefox/downloads/file/5267272/rsshub_radar-2.4.0.xpi";
    hash = "sha256-5o+6C3eUQ+956qd22UJKqf/68L7GycfMf1RrpF2/Uv8=";
    meta.description = "RSSHub Radar";
  };

  ruffle = mkAddon {
    pname = "ruffle";
    version = "0.8.0.65535";
    addonId = "{b5501fd1-7084-45c5-9aa6-567c2fcf5dc6}";
    url = "https://addons.mozilla.org/firefox/downloads/file/5279201/ruffle_rs-0.8.0.65535.xpi";
    hash = "sha256-qiigE0PL0y7eLCwz9Q8Tr5g2IxEEXjFWRNQpn9QGAX8=";
    meta.description = "Ruffle Flash Player emulator";
  };

  search-by-image = mkAddon {
    pname = "search-by-image";
    version = "8.5.3";
    addonId = "{2e5ff8c8-32fe-46d0-9fc8-6b8986621f3c}";
    url = "https://addons.mozilla.org/firefox/downloads/file/4840197/search_by_image-8.5.3.xpi";
    hash = "sha256-umBEeLUPXEbhMBHqfj4pBqvHsbcst+h7AsT73vpkrjc=";
    meta.description = "Reverse image search across multiple search engines";
  };

  # Powers the Gemini search engine (?prompt= deep link) in profiles/default.nix.
  search-with-gemini = mkAddon {
    pname = "search-with-gemini";
    version = "0.1.0";
    addonId = "search-with-gemini@example.com";
    url = "https://addons.mozilla.org/firefox/downloads/file/4547039/search_with_gemini-0.1.0.xpi";
    hash = "sha256-Mmi+rZuzpIRqFx69zA1VRZa6tdl9PMqPfxzoXG2Kw34=";
    meta.description = "Search with Gemini and auto-fill prompts";
  };

  # Required by chrome/JS/collapse_sideberry.uc.js.
  sidebery = mkAddon {
    pname = "sidebery";
    version = "5.7.0";
    addonId = "{3c078156-979c-498b-8990-85f7987dd929}";
    url = "https://addons.mozilla.org/firefox/downloads/file/5326602/sidebery-5.7.0.xpi";
    hash = "sha256-oG8jTYDrf95YSxSK4IT4rqhPFlXUbLujQnHBPxD0T6U=";
    meta.description = "Sidebery vertical tabs and sidebar";
  };

  sponsorblock = mkAddon {
    pname = "sponsorblock";
    version = "6.1.7";
    addonId = "sponsorBlocker@ajay.app";
    url = "https://addons.mozilla.org/firefox/downloads/file/4897574/sponsorblock-6.1.7.xpi";
    hash = "sha256-DVDhYyxvFe4VpUPmcOHFcpdGBaXAJiKRbgjgJoA9+D8=";
    meta.description = "Skip sponsorships and other segments on YouTube";
  };

  stylus = mkAddon {
    pname = "stylus";
    version = "2.4.19";
    addonId = "{7a7a4a92-a2a0-41d1-9fd7-1e92480d612d}";
    url = "https://addons.mozilla.org/firefox/downloads/file/5307848/styl_us-2.4.19.xpi";
    hash = "sha256-MmG3SC/zUngxOCITh62UlbPY0925DMuZRUoPzT9HlB8=";
    meta.description = "Stylus userstyles manager";
  };

  tab-session-manager = mkAddon {
    pname = "tab-session-manager";
    version = "7.4.0";
    addonId = "Tab-Session-Manager@sienori";
    url = "https://addons.mozilla.org/firefox/downloads/file/4905104/tab_session_manager-7.4.0.xpi";
    hash = "sha256-EN3DvCcXnLMpYvqGKeh9nSw4l6YEujR2ZuvhahSIdRs=";
    meta.description = "Save and restore window and tab sessions";
  };

  translate-web-pages = mkAddon {
    pname = "translate-web-pages";
    version = "10.2.1.0";
    addonId = "{036a55b4-5e72-4d05-a06c-cba2dfcc134a}";
    url = "https://addons.mozilla.org/firefox/downloads/file/4962745/traduzir_paginas_web-10.2.1.0.xpi";
    hash = "sha256-Z/S5AnlCZZDM+I+FrvFFCZSLTmYWgtk4qTwLzOlMUjs=";
    meta.description = "Translate Web Pages (TWP)";
  };

  tridactyl = mkAddon {
    pname = "tridactyl";
    version = "1.25.2";
    addonId = "tridactyl.vim@cmcaine.co.uk";
    url = "https://addons.mozilla.org/firefox/downloads/file/5404885/tridactyl_vim-1.25.2.xpi";
    hash = "sha256-d6Dc3wtq/hcI+72QxVWOxLk7gcVWgDVMory24+zZa/k=";
    meta.description = "Tridactyl Vim-like keybindings for Firefox";
  };

  ublock-origin = mkAddon {
    pname = "ublock-origin";
    version = "1.77.4";
    addonId = "uBlock0@raymondhill.net";
    url = "https://addons.mozilla.org/firefox/downloads/file/5316374/ublock_origin-1.77.4.xpi";
    hash = "sha256-X/1SuGPVoCpjlCPpAlL3p/iGbFWZ42CXD00fad/Et0o=";
    meta.description = "uBlock Origin ad and content blocker";
  };

  user-agent-switcher = mkAddon {
    pname = "user-agent-switcher";
    version = "0.7.3";
    addonId = "{a6c4a591-f1b2-4f03-b3ff-767e5bedf4e7}";
    url = "https://addons.mozilla.org/firefox/downloads/file/5275336/user_agent_string_switcher-0.7.3.xpi";
    hash = "sha256-srz8mnVCMaGsL971RSEnqMPqd08vP6XCK45IWyUAnFw=";
    meta.description = "User-Agent Switcher and Manager";
  };

  violentmonkey = mkAddon {
    pname = "violentmonkey";
    version = "2.50.0";
    addonId = "{aecec67f-0d10-4fa7-b7c7-609a2db280cf}";
    url = "https://addons.mozilla.org/firefox/downloads/file/5170937/violentmonkey-2.50.0.xpi";
    hash = "sha256-XgdEZcf90xk05bRmTj0urFQmnfV1oMDbUshD/pr9gd8=";
    meta.description = "Violentmonkey userscript manager";
  };

  web-search-navigator = mkAddon {
    pname = "web-search-navigator";
    version = "0.5.2";
    addonId = "{ffadac89-63bb-4b04-be90-8cb2aa323171}";
    url = "https://addons.mozilla.org/firefox/downloads/file/4117463/web_search_navigator-0.5.2.xpi";
    hash = "sha256-g4xebhUgIycWJ1waKE++rrPV7yrhamfuVf2+II9OQ5s=";
    meta.description = "Keyboard shortcuts for search engine results";
  };

  # Pairs with the native server from programs.firefox-nixCfg.enableWebHID.
  webhid-for-firefox = mkAddon {
    pname = "webhid-for-firefox";
    version = "0.2.6";
    addonId = "{8badf7fe-c0e0-464b-a329-1411c3b3651a}";
    url = "https://addons.mozilla.org/firefox/downloads/file/4989676/webhid_for_firefox-0.2.6.xpi";
    hash = "sha256-uJEx+w0+O6/WPHoUbOAMIlP+ZmEFD6neOB5rQ3zW7jU=";
    meta.description = "WebHID for Firefox browser extension";
  };
}
