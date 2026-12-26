# Known hazards

Things that are not bugs today but will hurt if forgotten.

## One LUKS keyslot, no recovery key

Lose `luks_passphrase` and the disk is gone: there is no second slot and no
escrow. LUKS2 has eight slots, so adding a second passphrase after first boot is
cheap insurance:

```bash
sudo cryptsetup luksAddKey /dev/disk/by-partlabel/<the cryptroot partition>
```

Rotating is `cryptsetup luksChangeKey`. Both are imperative, which is why
neither lives in a module.

## Every declared secret is required

A key declared in a role but missing from `secrets/secrets.yaml`
fails the build, on every host, so adding a declaration means adding the value
in the same change. `install.sh` checks the full list before touching a disk;
see [Secrets](../architecture/secrets.md).

## Suspend and resume on the laptop

The known hazard on that hardware. It was fixed by DMI quirks in Linux 6.6, so
the current kernel is fine, but start there if it misbehaves.

## Tailscale auth key expiry

A used-up or expired `tailscale_authkey` fails `tailscaled-autoconnect` at boot
without blocking anything else. It only matters for a fresh install or a node
that has been removed from the tailnet; `systemctl status tailscaled-autoconnect`
says so.

## The invisible monitor

If the Sunshine disconnect watcher ever stops matching Sunshine's log line, a
disconnected laptop leaves `LAPTOP` behind right of DP-1 and the pointer can get
lost on it. `hyprctl output remove LAPTOP` clears it. See
[The laptop as a third monitor](../architecture/third-monitor.md#the-disconnect-watcher).

## Third-party art is not ours to publish

The cursor packs (including Hutao-Cursor, EbiEbiBeam's artwork: free but not
redistributable), the Hutao-Folders icons, the wallpapers and the greeter
background live in the private `dotfiles-assets` repo, read through
dotfiles-desktop, and were filtered out of this repo's history when they moved.
That is why CI evaluates only the installer, and why the real machines need a
Forgejo token to build. New art goes in that repo.

## `hyprctl dispatch` takes Lua

With the Lua config, `hyprctl dispatch <args>` runs `hl.dispatch(<args>)`, so
the old syntax is a Lua parse error and nothing happens: `hyprctl dispatch exit
0` fails with `')' expected near '0'`. Write the dispatcher as Lua instead,
`hyprctl dispatch 'hl.dsp.exit()'`, as Hyprland's own `example/hyprland.lua`
does. Learned 2026-10-31, when caelestia's and wlogout's logout did nothing.

## Scripts need `#!/usr/bin/env`

NixOS has `/bin/sh` and `/usr/bin/env`, nothing else in `/bin`. cli-utils'
`lib.scriptFiles` reach `~/.local/bin` as plain files, unpatched, so a
`#!/bin/bash` there fails with "bad interpreter"; tmux's `run-shell` reports it
as `returned 126`. That took tmux's colours down until 2026-12-26. cli-utils'
`shebangs` check now fails its build on any other interpreter path.
