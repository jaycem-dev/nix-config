# Repository Guidelines

## Project Structure & Module Organization

This repository is a Nix flake for NixOS and standalone Home Manager. `flake.nix` defines the hosts, their architectures, and the `jay@<host>` Home Manager profiles. Under `hosts/<host>/`, `default.nix` configures the NixOS system and `home.nix` configures the Home Manager profile; hardware-specific settings also live in the host directory.

Shared system modules, services, and programs live under `nixos/`. Shared user programs and services live under `home/`, where Home Manager modules manage user and XDG configuration. Put shell utilities in `home/scripts/` and package them in `home/scripts/default.nix` with `pkgs.writeShellApplication`. Shared Stylix themes live under `themes/`; hosts select one through `customSettings.theme.name` in `home.nix`. Keep host-only changes in the relevant host directory and reusable configuration in the shared trees.

## Build, Test, and Development Commands

- `nix flake check` evaluates the flake outputs and catches many evaluation errors.
- `nix eval .#nixosConfigurations.<host>.config.system.build.toplevel.drvPath` evaluates a host's system derivation.
- `nix build .#nixosConfigurations.<host>.config.system.build.toplevel` builds a host's system configuration without activating it.
- `nix eval .#homeConfigurations.jay@<host>.activationPackage.drvPath` evaluates a host's standalone Home Manager profile.
- `nix build .#homeConfigurations.jay@<host>.activationPackage` builds a host's Home Manager profile without activating it.

Use `nix-shell -p <package>` to get a tool temporarily without adding it to the configuration; for example, `nix-shell -p stylua`.

## Coding Style & Naming Conventions

Follow `.editorconfig`: use spaces and four-space indentation. Format Nix files with `nixfmt` and Lua files with `stylua` (also configured in `home/programs/neovim/languages.lua`). Use descriptive lower-case filenames (typically `kebab-case.nix`) and group related options into the existing modules. Keep consecutive one-line options together, for example `test.enable = true;` and `test2.enable = true;`. Add a blank line before a multi-line option set such as `test = { ... };`. Shell scripts should remain readable and executable where invoked directly. Avoid unrelated formatting or configuration changes.

## Testing Guidelines

For NixOS module changes, evaluate or build the affected host's system output. For Home Manager module changes, evaluate or build the affected standalone Home Manager profile. Use the commands above.

## Commit & Pull Request Guidelines

Recent commits use short, imperative, mostly lower-case subjects; script and feature changes often include a scope, such as `kitty-sessions: focus or launch tabs by title`. Keep commits focused. A pull request should describe the affected host or shared module, summarize behavior changes, and include the evaluation or manual checks performed. Include screenshots only when a change affects a visual interface.

## GitHub Issues

Use `gh issue create` to create issues. When referencing an issue or pull request in another repository, use `redirect.github.com` in place of `github.com` (for example, `https://redirect.github.com/OWNER/REPO/issues/123`). This keeps the link clickable without creating a backlink on the referenced issue or pull request.

## Herdr Configuration

When asked about Herdr modifications, read `~/.config/herdr-app/AGENTS.md` once at the first Herdr request in a conversation and reuse it for later Herdr requests. Read it again if it may have changed, for example after a Herdr update. Herdr generates that file, and it documents the current commands, arguments, and configuration formats. Treat it as generated documentation and do not edit it.

## Security & Configuration Tips

Do not commit secrets, private keys, or machine-specific credentials. Never edit any `hardware-configuration.nix`; treat those files as host-generated hardware records. Put other host-specific settings in the matching host directory.
