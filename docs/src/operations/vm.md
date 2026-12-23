# The VM and the install rehearsal

Two ways to test without touching a real machine, for two different layers.

| You changed | Use |
| --- | --- |
| the `desktop` role | `nix run .#vm` |
| `install.sh`, `hosts/disk-layout.nix`, the `machine` role, the bootloader | `vm/install-test.sh` |

## `nix run .#vm`

Builds `hosts/hutao-vm`: the `base` and `desktop` roles under QEMU, with no
install; `nix run .#switch` inside it places the home. Log in as `hutao` / `vm`; sshd is forwarded to port 2223.

It has no `machine` or `network` role, so there is no LUKS, no sops, no Tailscale
and no Syncthing. Throwaway accounts stand in for the sops-backed ones. It stops
at the greeter on purpose, since that is usually what you booted it to see.

## `vm/install-test.sh`

`install.sh` end to end against a blank virtual disk: disko, LUKS, LVM, the
sops bootstrap, Limine and first boot. Much slower, and only for the install
path.

```bash
vm/install-test.sh all          # the whole rehearsal
vm/install-test.sh up           # or one stage at a time:
                                # build up install boot unlock shot ssh down clean
```

It reads the real `secrets/secrets.yaml` with your real age key, because
proving that key works is the point. Its only state is `$WORK`
(`~/.cache/nixos-vm-test` by default); `SEED=0` skips seeding the guest store
from the host.
