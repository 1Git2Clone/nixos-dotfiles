# The user's Flatpaks, in the user's own installation, through nix-flatpak's
# home-manager module (imported by flake.nix's mkHome): the app list stays in
# the repo, and an activation service reconciles it. The system only enables
# Flatpak (modules/flatpak.nix).
#
# Sober, which VinegarHQ ships as a Flatpak and nothing else -- nixpkgs'
# `vinegar` is the Roblox Studio bootstrapper, a different program. RustDesk:
# nixpkgs' build is not on cache.nixos.org for the pinned nixpkgs, so it would
# compile locally on every bump; Flathub ships a binary. Modrinth likewise:
# unfree, so Hydra never builds it, and compiling its Tauri app swamped the
# desktop.
{ config, lib, ... }:
{
  options.term.roles.flatpak = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Whether this machine gets the flatpak role.";
  };

  config = lib.mkIf config.term.roles.flatpak {
    services.flatpak = {
      enable = true;

      # Flathub is nix-flatpak's default remote, so only the app is named here.
      packages = [
        "org.vinegarhq.Sober"
        "com.rustdesk.RustDesk"
        "com.modrinth.ModrinthApp"
      ];

      # Left false: it would remove anything installed by hand, and a Flatpak
      # installed to try something out should not vanish on the next switch.
      uninstallUnmanaged = false;

      # What Sober prints on first run as a `flatpak override --user` to paste.
      # Declared instead, so it survives a reinstall: Discord's rich presence
      # needs the IPC socket, which the sandbox does not hand over by default.
      overrides."org.vinegarhq.Sober".Context.filesystems = [
        "xdg-run/app/com.discordapp.Discord:create"
        "xdg-run/discord-ipc-0"
      ];
    };
  };
}
