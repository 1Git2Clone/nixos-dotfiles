# Roles and hosts

A machine is the roles it turns on, the same pattern as dotfiles-term's and
dotfiles-desktop's. `hosts/default.nix` is the whole table:

```nix
hutao-laptop = {
  system = [ "base" "machine" "network" "syncthing" "desktop" ... ];
  home = [ "base" "identity" ... "hyprland" "apps" "browsers" ];
};
```

`hosts/<name>/default.nix` keeps what only that machine has: hardware, the
disk layout, a printer queue that names its serial. `hosts/<name>/home.nix`,
when present, does the same for the home (a browser profile's name, one
app).

## System roles

One file in `modules/` per role (`desktop/` is a directory of them), off
unless a host lists it. Each is an ordinary module whose settings sit under
`lib.mkIf config.dotfiles.roles.<name>`; adding a role is the file, its
import and its name in `modules/default.nix`.

| Role | What |
| --- | --- |
| `base` | nix, locale, NetworkManager, sshd, zram, sysctl, I/O schedulers, scx, device coredumps, zsh |
| `machine` | a real install: Limine, firmware, sops, the immutable accounts, root's git token store |
| `network` | Tailscale and the firewall around it |
| `syncthing` | `~/syncthing` between the machines, over the tailnet |
| `desktop` | Hyprland, the HyprCapture plugin, SDDM, Stylix, portals, audio, fcitx5, fonts |
| `gaming` | Steam, its Proton, gamemode |
| `flatpak` | Sober, RustDesk, Modrinth |
| `peripherals` | Solaar's udev rules, the G502's libinput quirk, the Fifine's monitor switch |
| `printing` | CUPS with brlaser, SANE with brscan4 |
| `sunshine` | this machine streamed to the laptop as a third monitor |
| `podman` | containers |
| `mail` | Evolution with EWS |

Stylix colours what only a rebuild reaches: the bootloader, the TTY and the
greeter, from dotfiles-term's `palette/scheme.json`. Its home-manager side is
never used; the desktop recolours itself live.

## Home roles

The home's roles are dotfiles-term's and dotfiles-desktop's; their docs say
what each writes. They install nothing, so `home/` installs, per role, what
that config calls:

| File | Role | Installs |
| --- | --- | --- |
| `base.nix` | `base` | the shell's tools, neovim and its toolchain |
| `agents.nix` | `agents` | Claude Code, opencode, codex, cursor-agent, pi, grok, workmux, the MCP servers |
| `terminals.nix` | `kitty`, `ghostty` | the terminals |
| `hyprland.nix` | `hyprland` | caelestia (patched for HyprCapture), the session's helpers, the polkit agent |
| `apps.nix` | `apps` | the desktop apps, EasyEffects, the Stremio server |
| `wallpaper-engine.nix` | `apps` | linux-wallpaperengine and its GUI |
| `browsers.nix` | `browsers` (this repo's) | Floorp, Firefox and Zen, with the caelestia helpers registered |

The split: config is the other repos', always; what this repo configures is
the system and its services.
