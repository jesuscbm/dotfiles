# My dotfiles

NixOS + home-manager setup for my ThinkPad T15: **niri** (scrollable tiling Wayland compositor)
with **Dux Shell** for the bar, launcher, notifications and lock screen. Tokyo Night everywhere.

The old Arch + bspwm + polybar setup lives on in the [`arch-bspwm-final`](../../tree/arch-bspwm-final) tag.

## Layout

| Path | What |
|---|---|
| `flake.nix` | Inputs (nixos-26.11, home-manager, sops-nix) and the `t15` host |
| `nix/hosts/t15/` | System config: boot, hardware, desktop, services |
| `nix/home/` | home-manager: packages, theming, mpd/syncthing, and links for the configs below |
| `niri/` | Compositor config and keybinds |
| `kitty/`, `nvim/`, `rofi/`, `btop/`, `fastfetch/`, `rmpc/`, `zathura/` | App configs |
| `.zshrc`, `.lscolors`, `.tmux.conf`, `.clang-format` | Home dotfiles |
| `.custom_commands/` | Small scripts on `$PATH` |
| `applications/` | Extra `.desktop` launchers |

Configs are plain files linked into `~/.config` with `mkOutOfStoreSymlink`, so editing them
takes effect right away. Nix only decides *what is installed*, not how each app is configured.

## Usage

```bash
nh os switch            # apply changes to nix/
nh os test              # try them without making them the boot default
nh os switch --update   # update flake inputs and upgrade
nh search <name>        # find a package
```

Rollback: pick an older generation in the GRUB menu, or `sudo nixos-rebuild switch --rollback`.

Fresh install: see `INSTALL.md` in the migration kit, or in short: boot the NixOS ISO, mount the
target at `/mnt`, clone this repo to `/mnt/home/jesus/dotfiles`, replace
`nix/hosts/t15/hardware-configuration.nix` with `nixos-generate-config --show-hardware-config`,
`git add -A`, then `nixos-install --flake /mnt/home/jesus/dotfiles#t15`.

## Keybinds (niri)

`Super+Shift+/` shows them all. The main ones carry over from bspwm:

| Keys | Action |
|---|---|
| `Super+Return` / `Super+T` | Terminal (kitty) |
| `Super+W` / `Super+F` | Browser / file manager |
| `Super+Space` | Launcher |
| `Super+arrows` / `Super+Shift+arrows` | Focus / move |
| `Super+Ctrl+arrows` | Resize |
| `Super+1..0` / `Super+Shift+1..0` | Go to / send to workspace |
| `Alt+Return` | Maximize column |
| `Super+A` | Overview |
| `Super+L` / `Super+X` | Lock / power menu |
| `Super+C` | Clipboard history |
| `Super+P` / `Super+M` / `Super+N` | Puzzles / calculator / notes (rofi) |

## Credits

- [niri](https://github.com/niri-wm/niri), [DankMaterialShell / Dux Shell](https://github.com/AvengeMedia/DankMaterialShell)
- [Tokyo Night GTK theme](https://github.com/Fausto-Korpsvart/Tokyonight-GTK-Theme), [Flat Remix icons](https://github.com/daniruiz/flat-remix), [BreezeX cursor](https://www.pling.com/p/1538515/)
- [w8ste's Rofi theme](https://github.com/w8ste/Tokyonight-rofi-theme), [ttys3's kitty config](https://github.com/ttys3/my-kitty-config)
- The Arch era took a lot from [gh0stzk's dotfiles](https://github.com/gh0stzk/dotfiles)
