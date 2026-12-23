# The browsers, built with the native messaging helpers that colour them:
# CaelestiaFox's and caelestia-tab's. Their userChrome.css is
# dotfiles-desktop's (term.browserProfiles, set per host in home.nix).
{
  config,
  lib,
  pkgs,
  flake,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  nativeMessagingHosts = [
    (pkgs.callPackage ../pkgs/caelestia-firefox-theme.nix { })
    (flake.caelestia-tab.packages.${system}.default.overrideAttrs (old: {
      nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.pkg-config ];
      buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.aws-lc ];
    }))
  ];
in
{
  config = lib.mkIf config.term.roles.browsers {
    home.packages = [
      (pkgs.floorp-bin.override { inherit nativeMessagingHosts; })
      (pkgs.firefox.override { inherit nativeMessagingHosts; })
      # Zen ignores the theme API, so caelestia-tab colours it through a Zen
      # mod; wrapZen adds the script that reloads the mod live.
      (flake.caelestia-tab.lib.wrapZen (
        flake.zen-browser.packages.${system}.beta.override { inherit nativeMessagingHosts; }
      ))
    ];
  };
}
