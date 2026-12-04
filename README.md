# dotfiles

My macOS environment, managed with [Nix](https://nixos.org), [nix-darwin](https://github.com/nix-darwin/nix-darwin) and [home-manager](https://github.com/nix-community/home-manager).

## Layout

| Path | What it is |
| --- | --- |
| `nix-darwin/` | Private machine (`Sugurus-MacBook-Air`, user `suguru`). A nix-darwin flake with home-manager as a module. |
| `config/nix/` | Work machine (`F6W2D1Q4WM`, user `suguru.namura`). A standalone home-manager flake, plus a small nix-darwin config. |
| `*/home.nix` | User packages and programs: zsh, starship, neovim, lazygit, mise, and so on. |
| `*/lazyvim.lua` | Neovim init file (LazyVim bootstrap), read by `home.nix`. |
| `.zshrc`, `tmux.conf` | Older standalone dotfiles, not managed by Nix. |

## Private machine (nix-darwin)

### 1. Install Nix

```sh
curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install | sh
nix --version
```

### 2. Clone the repository and link the flake

nix-darwin reads its flake from `/etc/nix-darwin`, so point that at the repo:

```sh
gh repo clone suguru/dotfiles ~/dotfiles
sudo ln -s ~/dotfiles/nix-darwin /etc/nix-darwin
```

### 3. Bootstrap nix-darwin

The first run uses `nix run`, since `darwin-rebuild` is not installed yet:

```sh
sudo nix --extra-experimental-features 'nix-command flakes' run \
  github:nix-darwin/nix-darwin/nix-darwin-26.05#darwin-rebuild -- \
  switch --flake /etc/nix-darwin
```

### 4. Apply changes

After editing `nix-darwin/flake.nix` or `nix-darwin/home.nix`:

```sh
sudo darwin-rebuild switch --flake /etc/nix-darwin
```

Update the pinned inputs:

```sh
nix flake update --flake /etc/nix-darwin
sudo darwin-rebuild switch --flake /etc/nix-darwin
```

## Work machine (home-manager)

Here Nix itself is installed and managed outside nix-darwin (`nix.enable = false` in `darwin.nix`).

Apply the home-manager configuration:

```sh
cd ~/dotfiles/config/nix
home-manager switch --flake .
```

Apply the nix-darwin configuration (Touch ID for `sudo`):

```sh
cd ~/dotfiles/config/nix
sudo darwin-rebuild switch --flake .#F6W2D1Q4WM
```
