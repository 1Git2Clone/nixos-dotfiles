# The home's packages and user services, per role: dotfiles-term and
# dotfiles-desktop own the config of the same roles and never install
# anything, so this is what makes them work on NixOS. One file per role,
# plus the roles only this repo has.
#
# `flake` is this flake's inputs, `osConfig` the host's NixOS config.
{ lib, ... }:
{
  imports = [
    ./base.nix
    ./agents.nix
    ./terminals.nix
    ./hyprland.nix
    ./apps.nix
    ./browsers.nix
    ./wallpaper-engine.nix
    ./flatpak.nix
  ];

  options.term.roles.browsers = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Whether this machine gets the browsers role.";
  };

  options.term.roles.wallpaper-engine = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Whether this machine gets the wallpaper-engine role.";
  };
}
