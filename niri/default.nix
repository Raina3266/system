{
  pkgs,
  config,
  lib,
  repoRoot,
  repoPackages,
  ...
}:
let
  # Rust preserves playing-first selection and the native player's list order.
  mediactl = pkgs.writeShellScriptBin "mediactl" ''
    exec ${lib.getExe repoPackages.mediaControl} playerctl "$@"
  '';

  # Shared by niri's environment block and environment.d so applications
  # use the KDE-backed file portal however they get started.
  sessionEnvironment =
    let
      inherit (config.home) profileDirectory;
      qtPluginPath = qt: "${profileDirectory}/${qt.qtbase.qtPluginPrefix}";
      qtQmlPath = qt: "${profileDirectory}/${qt.qtbase.qtQmlPrefix}";
    in
    {
      # qt6ct also accepts "qt5ct"; both versions delegate file dialogs to the portal.
      QT_QPA_PLATFORMTHEME = "qt5ct";
      QT_STYLE_OVERRIDE = "kvantum";
      GTK_USE_PORTAL = "1";
      QT_PLUGIN_PATH = "${qtPluginPath pkgs.qt5}:${qtPluginPath pkgs.qt6}";
      QML2_IMPORT_PATH = "${qtQmlPath pkgs.qt5}:${qtQmlPath pkgs.qt6}";
    };
in
{
  imports = [
    repoPackages.mediaPanel.homeManagerModule
    repoPackages.audioPanel.homeManagerModule
    repoPackages.dashboardPanel.homeManagerModule
    repoPackages.networkPanel.homeManagerModule
    repoPackages.appLauncher.homeManagerModule
    repoPackages.clipboardPanel.homeManagerModule
    ./waybar
  ];

  xdg.configFile."niri/config.kdl".source =
    config.lib.file.mkOutOfStoreSymlink "${repoRoot}/niri/config.kdl";

  xdg.configFile."niri/environment.kdl".text = ''
    environment {
    ${lib.concatStringsSep "\n" (
      lib.mapAttrsToList (name: value: "  ${name} \"${value}\"") sessionEnvironment
    )}
    }

    // KDE authentication dialogs in Niri. GNOME starts its own agent when
    // that session is selected, so this remains scoped to Niri.
    spawn-at-startup "${pkgs.kdePackages.polkit-kde-agent-1}/libexec/polkit-kde-authentication-agent-1"

  '';

  programs'.waybar.enable = true;

  # Tools for niri binds and X11 app support
  home.packages = with pkgs; [
    swaybg
    swaylock # Mod+Alt+L in config.kdl
    nwg-displays
    wireplumber # PipeWire/WirePlumber control (wpctl for niri audio binds)
    brightnessctl # Screen brightness control
    xrandr # Display layout info for X11 apps
    mediactl
    repoPackages.panelLauncher
  ];

  # fcitx5 theme: cyberpunk color palette matching Waybar and the panels.
  # The theme file itself is linked from ../themes/default.nix.
  xdg.configFile."fcitx5/conf/classicui.conf".text = ''
    Vertical Center=False
    PerScreenDPI=True
    UseDarkTheme=False
    Theme=cyberpunk
    Font="Sans 14"
    MenuFont="Sans 14"
  '';

  # ../themes/default.nix builds and selects the Daemon GTK widget theme.
  # Leave the icon theme at its default: Waybar's Niri window buttons also
  # use GTK's icon lookup, so selecting Daemon-Icons replaces their app icons.
  gtk = {
    enable = true;

    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
  };

  # GTK and Qt/KDE appearance are both managed from ../themes/default.nix.

  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Original-Classic";
    size = 18;
    gtk.enable = true;
    x11.enable = true;
  };

  systemd.user.sessionVariables = sessionEnvironment;
}
