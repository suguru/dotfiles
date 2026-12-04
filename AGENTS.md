# AGENTS.md

Guidance for coding agents working in this repository.

## What this repo is

Personal macOS dotfiles, managed declaratively with Nix flakes. There is no application code, test suite or CI. A change is checked by evaluating or building the flake.

## Layout

- `nix-darwin/`: the private machine.
  - `flake.nix`: the nix-darwin system, `darwinConfigurations."Sugurus-MacBook-Air"`, user `suguru`. home-manager is loaded as a nix-darwin module (`useGlobalPkgs`, `useUserPackages`, `backupFileExtension = "bak"`).
  - Inputs: `nixpkgs` (`nixpkgs-26.05-darwin`), `nixpkgs-unstable`, `nix-darwin` (`nix-darwin-26.05`) and `home-manager` (`release-26.05`).
  - `pkgsUnstable` (unstable nixpkgs, with `allowUnfree`) is passed to `home.nix` through `extraSpecialArgs`. Use it as `pkgsUnstable.<name>` for packages that need a newer version than the stable channel has.
  - `/etc/nix-darwin` is a symlink to this directory.
- `config/nix/`: the work machine.
  - `flake.nix`: `homeConfigurations."suguru.namura"` (standalone home-manager) and `darwinConfigurations."F6W2D1Q4WM"` (`darwin.nix`).
  - It tracks `nixos-unstable`, so there is no `pkgsUnstable` here.
  - `darwin.nix` sets `nix.enable = false`: Nix is installed and managed outside nix-darwin.
- `home.nix` (in both directories): user packages (`home.packages`) and program modules (`programs.*`).
- `lazyvim.lua` (in both directories): the Neovim init file, loaded through `programs.neovim.initLua`.
- `.zshrc` and `tmux.conf` at the root are older, unmanaged dotfiles. zsh is now configured through `programs.zsh` in `home.nix`.

The two `home.nix` files are similar but not identical. When you change one, ask whether the other should change too, and do not assume they are in sync.

## Commands

Private machine:

```sh
darwin-rebuild build --flake ./nix-darwin                   # build only, no activation
sudo darwin-rebuild switch --flake /etc/nix-darwin          # build and activate
nix flake update --flake ./nix-darwin                       # bump the inputs
```

Work machine:

```sh
nix build './config/nix#homeConfigurations."suguru.namura".activationPackage'   # build only
home-manager switch --flake ./config/nix                                         # build and activate
sudo darwin-rebuild switch --flake ./config/nix#F6W2D1Q4WM
```

Check a flake: `nix flake check ./nix-darwin` or `nix flake check ./config/nix`.

## Conventions

- Add CLI tools to `home.packages` in `home.nix`, not to `environment.systemPackages`, unless they are needed system-wide.
- Prefer a home-manager `programs.<name>` module over a bare package when one exists, so its config and shell integration are managed too.
- Keep the `stateVersion` values (`home.stateVersion`, `system.stateVersion`) as they are. They are compatibility markers, not version pins.
- Flakes only see files tracked by git. `git add` new files before building, or the build fails with "path does not exist".
- `result` symlinks are build outputs. Do not commit them.
- Commit messages use a short conventional prefix: `feat: ...`, `fix: ...`.

## Safety

- `switch` (`darwin-rebuild switch`, `home-manager switch`) changes the live system. Use `build` to check a change, and run `switch` only when the user asks.
- Do not run `nix flake update` unless the user asks for it. It changes `flake.lock`.
