# The system roles: one file (or the desktop/ directory) each, off unless a
# host in hosts/default.nix lists it. Each is a plain module whose settings
# sit under `lib.mkIf config.dotfiles.roles.<name>`. A new role is a file
# here, its import, and its name in the list below.
#
# The upstream modules the roles configure are imported for every host,
# since imports cannot depend on config.
{ lib, inputs, ... }:
{
  imports = [
    inputs.sops-nix.nixosModules.sops
    inputs.disko.nixosModules.disko
    inputs.stylix.nixosModules.stylix
    inputs.nix-flatpak.nixosModules.nix-flatpak

    ./base.nix
    ./desktop
    ./flatpak.nix
    ./gaming.nix
    ./machine.nix
    ./mail.nix
    ./network.nix
    ./peripherals.nix
    ./podman.nix
    ./printing.nix
    ./sunshine.nix
    ./syncthing.nix
  ];

  options.dotfiles.roles = lib.genAttrs [
    "base"
    "desktop"
    "flatpak"
    "gaming"
    "machine"
    "mail"
    "network"
    "peripherals"
    "podman"
    "printing"
    "sunshine"
    "syncthing"
  ] (name: lib.mkEnableOption "the ${name} role");
}
