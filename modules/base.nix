# Every host: nix itself, locale, networking, memory and I/O tuning, the
# login shell, and root's floor of tools.
{
  lib,
  config,
  pkgs,
  ...
}:
let
  # Kernel device dumps expire in memory; copy them out on the add event.
  saveDump = pkgs.writeShellApplication {
    name = "save-device-coredump";
    runtimeInputs = [ pkgs.coreutils ];
    text = builtins.readFile ../pkgs/save-device-coredump.sh;
  };
in
{
  config = lib.mkIf config.dotfiles.roles.base {
    nixpkgs.config.allowUnfree = true;

    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
      # Bounded so a rebuild does not starve the desktop.
      max-jobs = 4;
    };

    # 30d with near-daily rebuilds never retired a generation: all 64 were
    # younger than the cutoff, every one of them kept its closure alive, and
    # /nix/store reached 79G. Twice a week at 3d holds at most ~6 days of
    # generations; persistent (the module default) catches a run missed while
    # the machine was off.
    nix.gc = {
      automatic = true;
      dates = "Mon,Thu";
      options = "--delete-older-than 3d";
    };

    # /tmp is swept by systemd's own tmpfiles cleaner rather than by a unit of
    # ours: it already runs daily, and it already knows to leave the X11 and
    # systemd-private sockets alone. What it lacked was a wall clock -- upstream
    # starts it 15min after boot and every 24h after that, so on a machine that
    # is rebooted at all it drifts into the middle of the working day.
    #
    # 00-nixos.conf sorts ahead of the systemd package's tmp.conf, so the age
    # below wins and the sweep logs one "Duplicate line for path /tmp, ignoring"
    # for the 10d rule it skipped. A week outlives any build that legitimately
    # keeps something in /tmp; past that it is a killed nix-shell's leftovers.
    systemd.tmpfiles.rules = [ "q /tmp 1777 root root 7d" ];

    systemd.timers.systemd-tmpfiles-clean = {
      # A drop-in, not a unit of our own -- the packaged one carries the
      # documentation and the initrd condition, and all this changes is when it
      # fires. An empty trigger resets *every* trigger the package set, calendar
      # and boot-relative alike, so it must come immediately before the new
      # value -- as separate keys, alphabetical rendering put
      # `OnUnitActiveSec=` after OnCalendar and left the timer with none.
      # OnCalendar is local time, so this follows time.timeZone below.
      overrideStrategy = "asDropin";
      timerConfig = {
        OnCalendar = [
          ""
          "04:00"
        ];
        Persistent = true;
      };
    };

    # The first-sudo lecture is for new admins, not this one.
    security.sudo.extraConfig = "Defaults lecture = never";

    time.timeZone = "Europe/Sofia";
    i18n.defaultLocale = "en_US.UTF-8";
    # Monday-first weeks (caelestia's calendar follows Qt's locale), A4, metric.
    i18n.extraLocaleSettings = {
      LC_TIME = "en_GB.UTF-8";
      LC_PAPER = "en_GB.UTF-8";
      LC_MEASUREMENT = "en_GB.UTF-8";
    };

    networking.networkmanager.enable = true;

    services.openssh = {
      enable = true;
      hostKeys = [
        {
          path = "/etc/ssh/ssh_host_ed25519_key";
          type = "ed25519";
        }
      ];
      settings = {
        PasswordAuthentication = false;
        PermitRootLogin = "no";
      };
    };

    # Higher priority than the swap LV, which exists only for hibernation.
    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = 40;
      priority = 100;
    };

    boot.kernel.sysctl = {
      "vm.swappiness" = 15;
      # zram is already compressed, so swap read-ahead only wastes work.
      "vm.page-cluster" = 0;
      "vm.dirty_ratio" = 10;
      "vm.dirty_background_ratio" = 3;
      "vm.dirty_writeback_centisecs" = 500;
      "vm.dirty_expire_centisecs" = 3000;

      # Electron apps and browsers exhaust the defaults.
      "fs.file-max" = 2097152;
      "fs.inotify.max_user_watches" = 524288;
      "fs.inotify.max_user_instances" = 1024;

      "net.core.somaxconn" = 65535;
      "net.core.netdev_max_backlog" = 65536;

      "net.ipv4.tcp_fastopen" = 3;
      "net.ipv4.tcp_window_scaling" = 1;
      "net.ipv4.tcp_timestamps" = 1;
      "net.ipv4.tcp_sack" = 1;
      "net.ipv4.tcp_no_metrics_save" = 1;

      # Alt+SysRq+R/E/I/S/U/B.
      "kernel.sysrq" = 1;
    };

    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="devcoredump", TAG+="systemd", ENV{SYSTEMD_WANTS}+="save-device-coredump@%k.service"

      # SSDs: none — the hardware already queues.
      ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="none"
      ACTION=="add|change", KERNEL=="nvme[0-9]*", ATTR{queue/scheduler}="none"

      # HDDs: bfq.
      ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="1", ATTR{queue/scheduler}="bfq"
    '';

    # Start lavd through the scheduler loader.
    services.scx-loader = {
      enable = true;
      config.default_sched = "scx_lavd";
    };

    systemd.services."save-device-coredump@" = {
      description = "Persist kernel device coredump %i";
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${saveDump}/bin/save-device-coredump /sys/class/devcoredump/%i /var/lib/devcoredumps";
        StateDirectory = "devcoredumps";
        StateDirectoryMode = "0700";
        UMask = "0077";
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        NoNewPrivileges = true;
      };
    };

    # The offline NixOS manual, info pages and /share/doc go unread here;
    # man pages stay. Speech is graphical-desktop's default, for a screen
    # reader nobody runs.
    documentation.nixos.enable = false;
    documentation.info.enable = false;
    documentation.doc.enable = false;
    services.speechd.enable = false;

    # The login shell; without this zsh is not in /etc/shells.
    programs.zsh.enable = true;

    # Root's floor, and nothing more: enough to edit and fetch a file on a
    # machine whose home is not in play. The interactive set is the home's
    # (home/), switched with `nix run .#switch`.
    environment.systemPackages = with pkgs; [
      vim
      curl

      # For editing the sops files in place on the machine. sops-nix's own
      # activation does not use these -- it carries its own binary.
      sops
      age
      ssh-to-age
    ];
  };
}
