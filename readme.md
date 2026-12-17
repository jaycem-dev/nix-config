# Nix Config

My NixOS setup with Home Manager integrated as a NixOS module. Each host's `home.nix` is applied with its system configuration.

I use Colemak-DH-ISO keyboard layout by default, you can change this in [keyboard.nix](./nixos/services/default.nix) and [hyprland](./home/programs/hyprland/lua/main.lua).

> [!IMPORTANT]
> New NixOS installs usually require copying `/etc/nixos/hardware-configuration.nix` to the host directory or you won't be able to boot.

## Install

Choose a `<host>` from the [host configurations](./hosts):

| Host | Architecture | Rebuild notes |
| --- | --- | --- |
| `desktop` | x86_64 | |
| `asahi` | arm64 | Add `--impure` |

```bash
# Clone this repo using nix-shell:
nix-shell -p git neovim --command "git clone https://github.com/jaycem-dev/nix-config ~/Projects/nix-config && cd ~/Projects/nix-config; return"

# Modify the config if necessary, then rebuild the system and home together:
sudo nixos-rebuild switch --flake .#<host>
```

[nh](https://github.com/nix-community/nh) is configured to use `~/Projects/nix-config` automatically. After the initial rebuild, use `nh os switch` from anywhere (`nh os switch --impure` on Asahi).

## Software

- Compositors and desktop tools: Hyprland, Waybar, Fuzzel, Mako
- Main programs: Neovim, Emacs, Kitty
- Theming: Stylix
