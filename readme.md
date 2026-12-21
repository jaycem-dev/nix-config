# Nix Config

My NixOS setup. Each host in `hosts/` has its own system configuration.

I use Colemak-DH-ISO keyboard layout by default, you can change this in [keyboard.nix](./nixos/services/default.nix) and [hyprland](./dotfiles/.config/hypr/hyprland.lua).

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

# Modify the config if necessary, then switch the system and stow dotfiles:
cd ~/Projects/nix-config
./install.sh <host>
```

`install.sh` runs [`nh`](https://github.com/nix-community/nh) through `nix run` for the initial switch, then stows `dotfiles/` into the home directory.

After the initial rebuild, run `ns` from anywhere to rebuild and switch. The [`ns` script](./dotfiles/.local/bin/ns) uses the configured flake at `~/Projects/nix-config` with `nh` and sends a desktop notification when the switch succeeds or fails.

## Software

- Compositor and desktop shell: Hyprland, Noctalia
- Main programs: Neovim, Emacs, Kitty
