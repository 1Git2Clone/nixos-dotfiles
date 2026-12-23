{
  lib,
  config,
  inputs,
  pkgs,
  ...
}:
let
  hyprcapture = import ../../pkgs/hyprcapture.nix { inherit inputs pkgs; };
in
{
  config = lib.mkIf config.dotfiles.roles.desktop {
    # Official upstream binaries for the separately pinned compositor stack.
    nix.settings = {
      substituters = [ "https://hyprland.cachix.org" ];
      trusted-public-keys = [ "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=" ];
    };

    programs.hyprland = {
      enable = true;
      xwayland.enable = true;
      package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
      portalPackage =
        inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
    };

    programs.hyprlock.enable = true;

    # dotfiles-desktop's capture.lua loads the plugin from here; built against
    # this exact compositor, so it is the system's, not the home's.
    environment.sessionVariables.HYPRCAPTURE_PLUGIN = "${hyprcapture}/lib/libhyprcapture.so";
    environment.systemPackages = [ hyprcapture ];

    # No hypridle: caelestia's general.idle.timeouts owns this, and running both
    # locks the session twice. programs.hyprlock turns it on by default.
    services.hypridle.enable = lib.mkForce false;
  };
}
