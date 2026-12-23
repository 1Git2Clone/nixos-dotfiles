# The Brother DCP-1512E: printing and scanning. The queue itself names that
# unit's serial, so it is the host's (hosts/hutao-desktop).
{
  lib,
  config,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.dotfiles.roles.printing {
    # brlaser rather than Brother's own dcp1510 driver: it ships a "DCP-1510
    # series" model whose 1284DeviceID matches what the printer reports, so CUPS
    # picks the PPD up on its own, and it is a real open-source filter rather
    # than a repackaged 32-bit binary. USB only, so no avahi.
    services.printing = {
      enable = true;
      drivers = [ pkgs.brlaser ];
    };

    # brlaser is print-only. brscan4 is the generation Brother ships for the
    # DCP-1510 series -- unfree, and the only thing that drives this scanner.
    hardware.sane = {
      enable = true;
      brscan4.enable = true;
    };

    # sane's udev rules hand the device to the scanner group; lp is CUPS.
    users.users.hutao.extraGroups = [
      "scanner"
      "lp"
    ];

    # SANE's dll backend finds a driver through LD_LIBRARY_PATH, and brscan4's
    # lives in /etc/sane-libs, which only login shells export. Wrapped for the
    # one app that needs it rather than exported session-wide.
    environment.systemPackages = [
      (pkgs.symlinkJoin {
        name = "simple-scan-sane-libs";
        paths = [ pkgs.simple-scan ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = "wrapProgram $out/bin/simple-scan --prefix LD_LIBRARY_PATH : /etc/sane-libs";
      })
    ];
  };
}
