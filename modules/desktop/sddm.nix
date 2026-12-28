# Stylix has no sddm target, so the greeter is themed by hand.
{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  inherit (import ./shared.nix { inherit pkgs lib inputs; }) palette cursor;
  # caelestia's pick, copied where the greeter (running as sddm, with no
  # access to the user's home) can read it.
  background = "/var/lib/sddm/wallpaper";
  caelestia = "${config.users.users.hutao.home}/.local/state/caelestia/wallpaper";
  sddm-hu-tao = pkgs.callPackage ../../pkgs/sddm-hu-tao.nix {
    inherit palette background;
  };
in
{
  config = lib.mkIf config.dotfiles.roles.desktop {
    services.displayManager.sddm = {
      enable = true;
      wayland.enable = true;

      # Must match the package directory name and its Theme-Id.
      theme = sddm-hu-tao.themeName;

      # Theme.CursorTheme only reaches the Qt greeter. On Wayland weston draws
      # the pointer and reads [shell] cursor-theme, ignoring XCURSOR_THEME — and
      # the generated ini has no [shell] section, so it draws no cursor at all.
      settings.Theme.CursorTheme = cursor.name;
      # Over its own window the Qt greeter draws the pointer itself, and finds
      # the theme through XCURSOR_PATH -- the weston variable below does not
      # reach it, and the built-in default (/usr/share/icons) does not exist.
      settings.General.GreeterEnvironment = "XCURSOR_PATH=/run/current-system/sw/share/icons";

      wayland.compositorCommand =
        let
          westonIni = pkgs.writeText "weston.ini" ''
            [shell]
            cursor-theme=${cursor.name}
            cursor-size=${toString cursor.size}

            [keyboard]
            keymap_layout=us
            keymap_model=pc104
            keymap_options=terminate:ctrl_alt_bksp

            [libinput]
            enable-tap=true
          '';
        in
        # weston finds cursor themes through XCURSOR_PATH, whose built-in
        # default (/usr/share/icons) does not exist here.
        "${pkgs.coreutils}/bin/env XCURSOR_PATH=/run/current-system/sw/share/icons ${pkgs.weston}/bin/weston --shell=kiosk -c ${westonIni}";

      # Main.qml's Qt imports; systemPackages does not reach the greeter.
      extraPackages = with pkgs.kdePackages; [
        qtsvg
        qtmultimedia
        qtvirtualkeyboard
      ];
    };

    # caelestia rewrites path.txt on every wallpaper change; the copy runs then,
    # and once before the greeter at boot.
    systemd.paths.sddm-wallpaper = {
      wantedBy = [ "multi-user.target" ];
      pathConfig.PathChanged = "${caelestia}/path.txt";
    };
    systemd.services.sddm-wallpaper = {
      wantedBy = [ "display-manager.service" ];
      before = [ "display-manager.service" ];
      unitConfig.RequiresMountsFor = caelestia;
      serviceConfig = {
        Type = "oneshot";
        RuntimeDirectory = "sddm-wallpaper";
        RuntimeDirectoryMode = "0700";
      };
      # Read as the user, so path.txt cannot point root at a file the user
      # could not read themselves.
      script = ''
        as_user="${pkgs.util-linux}/bin/runuser -u hutao --"
        wall=$($as_user cat ${caelestia}/path.txt) || exit 0
        $as_user cat -- "$wall" > /run/sddm-wallpaper/wallpaper || exit 0
        install -T -o sddm -g sddm -m 0600 /run/sddm-wallpaper/wallpaper ${background}
      '';
    };

    # The greeter runs as `sddm`, so none of the per-user profile paths are set
    # for it -- the theme and the cursor it names have to be system-wide.
    environment.systemPackages = [
      sddm-hu-tao
      cursor.package
    ];
  };
}
