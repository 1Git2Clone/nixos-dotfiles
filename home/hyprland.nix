# What dotfiles-desktop's hyprland role runs: caelestia (patched to capture
# with HyprCapture), the session's helpers and the user services autostart
# would otherwise exec by Arch path. The compositor, portals, fcitx5 and
# the capture plugin are the system's (modules/desktop).
{
  config,
  lib,
  pkgs,
  flake,
  osConfig,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  hyprctl = "${osConfig.programs.hyprland.package}/bin/hyprctl";
  caelestia = flake.caelestia-shell;

  # Its area picker hands off to HyprCapture rather than Swappy, and its
  # hyprctl is the system's compositor stack.
  shell =
    (caelestia.packages.${system}.default.override {
      swappy = pkgs.emptyDirectory;
      hyprland = osConfig.programs.hyprland.package;
    }).overrideAttrs
      (old: {
        postPatch = (old.postPatch or "") + ''
          cp ${../pkgs/caelestia-hyprcapture-picker.qml} modules/areapicker/AreaPicker.qml
          substituteInPlace modules/areapicker/AreaPicker.qml \
            --replace-fail '@HYPRCTL@' '${hyprctl}'
        '';
      });

  # `caelestia screenshot` delegates to HyprCapture too. The CLI lists schemes
  # out of its own package and nowhere else, so dotfiles-desktop's are copied
  # in beside upstream's.
  cli =
    (caelestia.inputs.caelestia-cli.packages.${system}.default.override {
      grim = pkgs.emptyDirectory;
      swappy = pkgs.emptyDirectory;
    }).overrideAttrs
      (old: {
        postPatch = (old.postPatch or "") + ''
          cp ${../pkgs/caelestia-hyprcapture-screenshot.py} src/caelestia/subcommands/screenshot.py
          substituteInPlace src/caelestia/subcommands/screenshot.py \
            --replace-fail '@HYPRCTL@' '${hyprctl}'
        '';
        postInstall =
          (old.postInstall or "")
          + "\n"
          + ''
            cp -r ${flake.dotfiles-desktop}/data/caelestia-schemes/. \
              "$(echo $out/lib/python3*/site-packages/caelestia/data)/schemes/"
          '';
      });

  shell-notify = pkgs.callPackage ../pkgs/shell-notify.nix { };
in
{
  config = lib.mkIf config.term.roles.hyprland {
    home.packages = with pkgs; [
      shell
      cli
      app2unit # how caelestia launches everything it launches
      wofi
      wlogout
      hyprpaper
      hyprpicker
      wl-clipboard
      cliphist
      wl-clip-persist # autostart.lua: keeps a copy after its app closes
      libnotify
      tesseract # screenshot-ocr
      playerctl
      brightnessctl
      pavucontrol
      gammastep
      trash-cli
      glib # gsettings
      nautilus
      xcursorgen
      shell-notify
      # GTK starts from adw-gtk3, which caelestia's gtk.css is written
      # against; the icons fall back to Papirus and Adwaita.
      adw-gtk3
      papirus-icon-theme
      adwaita-icon-theme
      qt6Packages.qt6ct
      (callPackage ../pkgs/app-icons.nix { })
      xauth
      xhost
    ];

    # autostart.lua execs the agent by its Arch path; the service is how it
    # runs here.
    services.polkit-gnome.enable = true;

    # `shell-notify watch`: closes the notifications sent from a terminal
    # outside tmux once its window gains focus. A service rather than an exec,
    # so a dropped event socket is restarted.
    systemd.user.services.shell-notify-watch = {
      Unit = {
        Description = "Close terminal notifications when their window gains focus";
        Wants = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Install.WantedBy = [ "graphical-session.target" ];
      Service = {
        ExecStart = "${shell-notify}/bin/shell-notify watch";
        Restart = "on-failure";
        RestartSec = 2;
      };
    };
  };
}
