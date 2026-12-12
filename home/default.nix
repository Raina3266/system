{
  pkgs,
  inputs,
  ...
}:
let
  wechatPkgs = import inputs.nixpkgs-wechat {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in
{
  imports = [
    ../niri
    (import ../themes).module
    ./shell
    ./cloud.nix
    ./desktop.nix
    ./custom.nix
  ];

  home = {
    username = "raina";
    homeDirectory = "/home/raina";
    stateVersion = "26.05";
  };

  programs = {
    home-manager.enable = true;
    zed-editor.enable = true;
    vscode.enable = true;
    google-chrome.enable = true;
    firefox.enable = true;
  };

  home.packages = with pkgs; [
    inputs.delta.packages.${pkgs.stdenv.hostPlatform.system}.default

    # communication
    discord
    wechatPkgs.wechat
    qq
    whatsie
    telegram-desktop
    zoom-us
    wemeet
    handy
    wtype
    wl-clipboard

    # productivity
    anki
    pdfmixtool
    digikam
    obsidian
    exercism
    pavucontrol
    onlyoffice-desktopeditors
    clash-verge-rev
    proton-vpn
    scantailor-advanced

    # Qt/Kde based.
    qdirstat
    qbittorrent
    kdePackages.kdenlive
    kdePackages.elisa
    kdePackages.dolphin
    kdePackages.gwenview
    kdePackages.ark
    kdePackages.baloo
    kdePackages.baloo-widgets
    kdePackages.kfilemetadata
    kdePackages.kio-fuse
    kdePackages.kompare
    kdePackages.dolphin-plugins
    kdePackages.plasma-integration
    kdePackages.print-manager
    kdePackages.skanpage

    # media
    haruna
    spotube
    puddletag
    obs-studio
    shotcut
    kid3
    gimp
    yt-dlp
    waylyrics
  ];
}
