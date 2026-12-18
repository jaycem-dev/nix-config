# Nix Config

My NixOS setup with Home Manager integrated as a NixOS module. Each host's `home.nix` is applied with its system configuration.

I use Colemak-DH-ISO keyboard layout by default, you can change this in [keyboard.nix](./nixos/services/default.nix) and [hyprland](./home/programs/hyprland/lua/main.lua).

> [!IMPORTANT]
> New NixOS installs usually require copying `/etc/nixos/hardware-configuration.nix` to the host directory or you won't be able to boot.

## Install

Choose a `<host>` from the [host configurations](./hosts):

| Host      | Architecture |
| --------- | ------------ |
| `desktop` | x86_64       |
| `asahi`   | aarch64      |

```bash
# Clone this repo using nix-shell:
nix-shell -p git neovim --command "git clone https://github.com/jaycem-dev/nix-config ~/Projects/nix-config && cd ~/Projects/nix-config; return"

# Modify the config if necessary, then rebuild the system and home together:
sudo nixos-rebuild switch --flake .#<host>
```

After the initial rebuild, run `ns` from anywhere to rebuild and switch. The [`ns` script](./home/scripts/ns.sh) uses the configured flake at `~/Projects/nix-config` with [nh](https://github.com/nix-community/nh) and sends a desktop notification when the switch succeeds or fails.

## Software

- Compositors and desktop tools: Hyprland, Waybar, Fuzzel, Mako
- Main programs: Neovim, Emacs, Kitty
- Theming: Stylix
