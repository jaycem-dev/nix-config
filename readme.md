# Nix Config

My NixOS setup with standalone Home Manager. Each host in `hosts/` has a system configuration and a separate Home Manager profile.

I use Colemak-DH-ISO keyboard layout by default, you can change this in [the system config](./nixos/services/default.nix) and [Hyprland](./home/programs/hyprland/lua/main.lua).

> [!IMPORTANT]
> New NixOS installs usually require copying `/etc/nixos/hardware-configuration.nix` to the host directory or you won't be able to boot.

## Install

Choose a `<host>` from the [host configurations](./hosts):

| Host      | Architecture | Home Manager  |
| --------- | ------------ | ------------- |
| `desktop` | x86_64       | `jay@desktop` |
| `asahi`   | aarch64      | `jay@asahi`   |

```bash
# Clone this repo using nix-shell:
nix-shell -p git neovim --command "git clone https://github.com/jaycem-dev/nix-config ~/Projects/nix-config && cd ~/Projects/nix-config; return"

# Modify the config if necessary, then activate the system and home profiles:
cd ~/Projects/nix-config
./install.sh <host>
```

`install.sh` runs [`nh`](https://github.com/nix-community/nh) through `nix run` for the initial system and home switches.

After the initial rebuild, run `ns` from anywhere to switch the system. To switch Home Manager independently, run `nh home switch --backup-extension backup .#jay@<host>` from the checkout, using the matching profile above.

## Software

- Compositor and desktop shell: Hyprland, Quickshell
- Main programs: Neovim, Emacs, Kitty
