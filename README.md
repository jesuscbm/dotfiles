# My dotfiles

NixOS + home-manager setup for my ThinkPad T15: **niri** (scrollable tiling Wayland compositor)
with **Dux Shell** for the bar, launcher, notifications and lock screen. One purple (`#9d7cd8`)
everywhere: `dms/theme.json` is the only palette, and the shell generates the GTK, kitty and niri
colours from it.

![niri with fastfetch and rmpc](./media/desktop.png)

The old Arch + bspwm + polybar setup lives on in the [`arch-bspwm-final`](../../tree/arch-bspwm-final) tag.

## Layout

| Path | What |
|---|---|
| `flake.nix` | Inputs (nixos-26.11, home-manager, sops-nix, nix-index-database) and the `t15` host |
| `nixos/` | System config: boot, hardware, desktop, services |
| `home/` | home-manager: packages, theming, mpd/syncthing, and links for the configs below |
| `niri/` | Compositor config and keybinds |
| `dms/` | Dux Shell settings (the bar is a port of the old polybar) and `theme.json`, the palette for the whole desktop |
| `pkgs/` | Apps not in nixpkgs (QuantumLauncher, Metrolist), pinned to upstream releases; `pkgs/update` bumps them |
| `kitty/`, `nvim/`, `btop/`, `fastfetch/`, `rmpc/`, `zathura/` | App configs (rmpc's theme is a template filled from `theme.json`) |
| `librewolf/` | LibreWolf `userChrome.css` (same palette and corners) and `user.js`, linked into the profile |
| `.zshrc`, `.lscolors`, `.tmux.conf`, `.clang-format` | Home dotfiles |
| `.custom_commands/` | Small scripts on `$PATH` (the `menu-*` pickers, `stocks` for the bar) |
| `applications/` | Extra `.desktop` launchers |

Configs are plain files linked into `~/.config` with `mkOutOfStoreSymlink`, so editing them
takes effect right away. Nix only decides *what is installed*, not how each app is configured.
The exceptions are generated from `dms/theme.json` at rebuild: Qt, rmpc, bat, Telegram
(`home/themes/`), the GRUB menu (`nixos/grub/`) and the text console.

## Usage

```bash
nh os switch            # apply changes to nixos/ or home/
nh os test              # try them without making them the boot default
nh os switch --update   # update flake inputs and upgrade
pkgs/update             # bump the apps in pkgs/ (a weekly timer notifies when there's one)
nh search <name>        # find a package
, <command>             # run any nixpkgs program once without installing it
```

Rollback: pick an older generation in the GRUB menu, or `sudo nixos-rebuild switch --rollback`.

Boot entries: the BIOS has Boot Order Lock on, so it restores its saved UEFI entries every boot
and drops new ones. NixOS therefore installs GRUB into `\EFI\GRUB\` (the saved "GRUB" entry)
and never writes NVRAM; see `boot.loader` in `nixos/configuration.nix`.

Fresh install: see `INSTALL.md` in the migration kit, or in short: boot the NixOS ISO, mount the
target at `/mnt`, clone this repo to `/mnt/home/jesus/dotfiles`, replace
`nixos/hardware-configuration.nix` with `nixos-generate-config --show-hardware-config`,
`git add -A`, then `nixos-install --flake /mnt/home/jesus/dotfiles#t15`.

### Disk key file

`/boot` lives inside the encrypted root, so GRUB asks for the LUKS passphrase. The initrd then
unlocks the disk with a key file embedded in it instead of asking again, and greetd logs in
automatically once per boot. The key file is not in the repo; create it once per install, before
the first rebuild that references it:

```bash
sudo install -d -m 700 /etc/secrets/initrd
sudo dd if=/dev/urandom of=/etc/secrets/initrd/cryptroot.key bs=512 count=8 iflag=fullblock
sudo chmod 400 /etc/secrets/initrd/cryptroot.key
# a fast KDF is fine for 4 KiB of random data, and keeps GRUB's slot scan quick
sudo cryptsetup luksAddKey --pbkdf pbkdf2 --pbkdf-force-iterations 1000 \
  /dev/disk/by-uuid/cf23b7eb-850a-4bf5-aaaf-84afd0229be7 /etc/secrets/initrd/cryptroot.key
```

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
| `Super+P` / `Super+M` / `Super+N` | Puzzles / calculator / notes (`dms dmenu` menus in `.custom_commands/`) |

## Credits

- [niri](https://github.com/niri-wm/niri), [DankMaterialShell / Dux Shell](https://github.com/AvengeMedia/DankMaterialShell)
- [adw-gtk3](https://github.com/lassekongo83/adw-gtk3), [Flat Remix icons](https://github.com/daniruiz/flat-remix), [BreezeX cursor](https://www.pling.com/p/1538515/)
- [ttys3's kitty config](https://github.com/ttys3/my-kitty-config)
- The Arch era took a lot from [gh0stzk's dotfiles](https://github.com/gh0stzk/dotfiles)
