# Ryzen 5 3600X, RX 5600 XT (Navi 10), 16GB, 512GB NVMe + 2TB LUKS ext4 HDD.
# This machine only: its features are its roles in hosts/default.nix.
let
  disk = import ./disk.nix;
in
{ inputs, ... }:
{
  imports = with inputs.nixos-hardware.nixosModules; [
    common-cpu-amd
    common-gpu-amd
    common-pc-ssd
    (import ../disk-layout.nix disk)
    ./hardware-configuration.nix
  ];

  # Not in the initrd: early KMS resets the console mid-passphrase-prompt
  # without redrawing it, and the unlock dies into emergency mode. Stage 2
  # loads it after the unlock instead, as on hutao-laptop.
  hardware.amdgpu.initrd.enable = false;
  boot.kernelModules = [ "amdgpu" ];

  # Left for removable NTFS media; the HDD itself is ext4 now.
  boot.supportedFilesystems.ntfs = true;

  # Formatted by hand, once -- deliberately not in modules/disk-layout.nix, so
  # a reinstall touches the NVMe alone and cannot wipe this. Only the unlock
  # and the mount are declared.
  #
  # In the initrd rather than stage 2 because boot.initrd.systemd is on:
  # systemd-cryptsetup retries the password it already cached for cryptroot,
  # so one prompt opens both. The cost is that a missing disk waits out a
  # 90s timeout before boot carries on.
  boot.initrd.luks.devices.crypthdd = {
    device = "${disk.hddDevice}-part1";
    allowDiscards = false;
    crypttabExtraOpts = [ "x-initrd.attach" ];
  };

  fileSystems.${disk.hddMount} = {
    device = "/dev/mapper/crypthdd";
    fsType = "ext4";
    # nofail, so a disk that is missing or will not open costs a failed mount
    # unit rather than a boot.
    options = [ "nofail" ];
  };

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
