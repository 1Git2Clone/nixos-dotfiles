# Ryzen 5 3600X, RX 5600 XT (Navi 10), 16GB, 512GB NVMe + 960GB SATA SSD (Windows).
# This machine only: its features are its roles in hosts/default.nix.
{ inputs, lib, ... }:
{
  imports = with inputs.nixos-hardware.nixosModules; [
    common-cpu-amd
    common-gpu-amd
    common-pc-ssd
    ./hardware-configuration.nix
    ./filesystems.nix
  ];

  # Not in the initrd: early KMS resets the console mid-passphrase-prompt
  # without redrawing it, and the unlock dies into emergency mode. Stage 2
  # loads it after the unlock instead, as on hutao-laptop.
  hardware.amdgpu.initrd.enable = false;

  # Kernel errors (usbhid probing the keyboard's extra interfaces) otherwise
  # print over the passphrase prompt.
  boot.kernelParams = [ "quiet" ];
  boot.consoleLogLevel = 3;  boot.kernelModules = [ "amdgpu" ];

  # Pin the RX 5600 XT to its highest DPM clocks instead of letting it ramp.
  services.udev.extraRules = ''
    KERNEL=="card[0-9]", SUBSYSTEM=="drm", DRIVERS=="amdgpu", ATTR{device/power_dpm_force_performance_level}="high"
  '';

  boot.supportedFilesystems.ntfs = true;

  # The syncthing folder lives on the Windows disk on this machine.
  services.syncthing.settings.folders."/home/hutao/syncthing".path =
    lib.mkForce "/mnt/windows/Users/user/syncthing";

  services = {
    # My power button was too easy to misclick.
    # NOTE:
    # 1. This *DOESN'T* affect starting the system, only poweroff.
    # 2. The 4+ second hold force off still works (BIOS/firmware enforced)
    logind.settings = {
      Login = {
        HandlePowerKey = "ignore";
      };
    };
  };

  # cupsd on its own only makes the printer *discoverable*; nothing lists a
  # printer until a queue exists, which is why Floorp's dialog came up empty.
  # Declared rather than added once through localhost:631, so a reinstall does
  # not need the click-through.
  #
  # The URI carries the serial because that is verbatim what `lpinfo -v`
  # reports for this unit -- CUPS' usb backend matches on the whole string.
  # Swap the printer and this needs re-reading.
  hardware.printers = {
    ensureDefaultPrinter = "Brother-DCP-1512E";
    ensurePrinters = [
      {
        name = "Brother-DCP-1512E";
        location = "desk";
        deviceUri = "usb://Brother/DCP-1510%20series?serial=E72166E9N125990";
        # From `lpinfo -m`; the .drv ships compiled by cups-driverd.
        model = "drv:///brlaser.drv/br1510.ppd";
      }
    ];
  };

  # Never change after install.
  system.stateVersion = "26.05";
}
