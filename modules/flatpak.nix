# Flatpak itself: the system helper and the portals Flatpaks reach. The apps
# are the user's, installed into the user's own installation by the home
# (home/flatpak.nix) -- system-wide copies doubled every app and runtime.
#
# Flatpaks reach the host's portals, which is what modules/desktop's
# xdg.portal and the hyprland session target in autostart.lua provide. Without
# that a Flatpak has no file picker and no screencast.
{
  lib,
  config,
  ...
}:
{
  config = lib.mkIf config.dotfiles.roles.flatpak {
    services.flatpak.enable = true;
  };
}
