{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  inherit (import ./shared.nix { inherit pkgs lib inputs; }) palette cursor assets;
in
{
  config = lib.mkIf config.dotfiles.roles.desktop {
    stylix = {
      enable = true;
      polarity = palette.mode;

      # The 16 slots read out of dotfiles-term's palette by their semantic
      # names. See palette.nix.
      base16Scheme = palette.base16;

      # Wallpaper only: base16Scheme above is explicit, so nothing derives
      # colours from it. Limine takes it through stylix's limine target, SDDM
      # through sddm.nix. From dotfiles-desktop's private assets input.
      image = "${assets}/assets/Wallpapers/Hu_Tao_1.png";

      fonts = {
        monospace = {
          package = pkgs.nerd-fonts.jetbrains-mono;
          name = "JetBrainsMono Nerd Font";
        };
        sansSerif = {
          package = pkgs.noto-fonts;
          name = "Noto Sans";
        };
        serif = {
          package = pkgs.noto-fonts;
          name = "Noto Serif";
        };
        emoji = {
          package = pkgs.noto-fonts-color-emoji;
          name = "Noto Color Emoji";
        };
        # kitty.conf's font_size.
        sizes = {
          terminal = 9;
          applications = 10;
          desktop = 10;
          popups = 10;
        };
      };

      opacity.terminal = 0.92;

      # The theme env.lua's XCURSOR_THEME names.
      cursor = {
        inherit (cursor) package name size;
      };
    };

    # caelestia owns Qt: every scheme switch rewrites ~/.config/qtengine, which
    # is qtengine's config, and names Darkly as the style. stylix's qt target
    # would point QT_QPA_PLATFORMTHEME at qt5ct instead, whose colours only a
    # rebuild can change. qt.enable, with no platform theme of its own, is what
    # puts each profile's lib/qt-6/plugins on QT_PLUGIN_PATH, which is where
    # both plugins below are found. Qt 6 only: qtengine has no Qt 5 build.
    stylix.targets.qt.enable = false;
    qt.enable = true;
    environment.variables.QT_QPA_PLATFORMTHEME = "qtengine";
    environment.systemPackages = [
      pkgs.qtengine
      pkgs.darkly
    ];
  };
}
