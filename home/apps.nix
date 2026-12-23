# The desktop apps whose config and themes dotfiles-desktop's apps role
# writes, and the rest of the everyday set.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  # ktailctl names no QtQuick Controls style, so Kirigami loads Basic, with
  # hardcoded light colours that never read kdeglobals. org.kde.desktop does
  # read it, and is already in ktailctl's closure. Per app: a global
  # QT_QUICK_CONTROLS_STYLE would drag caelestia's bar into it too.
  ktailctl = pkgs.symlinkJoin {
    name = "ktailctl-${pkgs.ktailctl.version}";
    paths = [ pkgs.ktailctl ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = "wrapProgram $out/bin/ktailctl --set QT_QUICK_CONTROLS_STYLE org.kde.desktop";
  };
in
{
  config = lib.mkIf config.term.roles.apps {
    home.packages = with pkgs; [
      vesktop
      qbittorrent
      heroic
      # Native Qt, ships its own JDKs on PRISMLAUNCHER_JAVA_PATHS.
      prismlauncher
      mangohud
      neovide
      umu-launcher
      osu-lazer-bin
      # spicetify-apply patches a copy of Spotify; ~/.local/bin/spotify runs it.
      spotify
      spicetify-cli
      mpv
      libqalculate # qalc, the launcher's calculator
      libreoffice-fresh
      (callPackage ../pkgs/photocraft.nix { })
      google-chrome
      ente-auth
      kdePackages.kdenlive
      kdePackages.filelight
      stremio-linux-shell
      ktailctl
      # The nixpkgs archive mirror is rate-limited; pin the current upstream deb.
      (viber.overrideAttrs {
        version = "29.4.0.7";
        src = fetchurl {
          url = "https://download.cdn.viber.com/cdn/desktop/Linux/viber.deb";
          hash = "sha256-NLPBj11EGpgTBmgR0DfpceEgfUOcJGdmq9KOGFp+zTc=";
        };
      })
    ];

    # Outside the profile, so two JREs never collide, and the paths stay put
    # while the store hash behind them moves -- Modrinth's "add Java version"
    # dialog keeps them.
    home.file.".local/share/jres/21".source = pkgs.temurin-jre-bin-21;
    home.file.".local/share/jres/25".source = pkgs.temurin-jre-bin-25;
    home.sessionPath = [ "$HOME/.local/share/jres/25/bin" ];

    # Headphone EQ on PipeWire; presets are made in the GUI and stay mutable.
    services.easyeffects.enable = true;

    # The web app talks to a local streaming server, and nothing else starts
    # it: nixpkgs has no services.stremio-service.
    systemd.user.services.stremio-service = {
      Unit = {
        Description = "Stremio streaming server";
        Wants = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Install.WantedBy = [ "graphical-session.target" ];
      Service = {
        ExecStart = "${pkgs.stremio-service}/bin/stremio-service";
        Restart = "on-failure";
      };
    };
  };
}
