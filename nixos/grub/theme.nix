# GRUB menu theme: synthwave background, square opaque-ish box, palette colours from
# dms/theme.json, Atkinson Hyperlegible like the rest of the desktop. NixOS copies the result
# to /boot/theme and loads its .pf2 fonts. Only the menu is themed: the LUKS passphrase prompt
# comes before GRUB can read anything from the disk, so it stays plain text.
{ runCommand, grub2, imagemagick, atkinson-hyperlegible }:
let
  palette = builtins.fromJSON (builtins.readFile ../../dms/theme.json);
  font = "${atkinson-hyperlegible}/share/fonts/opentype/AtkinsonHyperlegible";

  # 1920x1080 panel. Menu sits on the grid, below the sun.
  menuW = 720;
  menuX = "50%-${toString (menuW / 2)}";
in
runCommand "grub-theme-synthwave" { nativeBuildInputs = [ grub2 imagemagick ]; } ''
  mkdir -p $out
  cp ${./background.jpg} $out/background.jpg

  grub-mkfont -s 24 -o $out/atkinson-regular-24.pf2 ${font}-Regular.otf
  grub-mkfont -s 24 -o $out/atkinson-bold-24.pf2 ${font}-Bold.otf
  grub-mkfont -s 16 -o $out/atkinson-regular-16.pf2 ${font}-Regular.otf

  # GRUB stretches the _c (centre) piece of each box; edges are left out, so corners are square.
  magick -size 8x8 xc:'${palette.background}e6' $out/menu_c.png
  magick -size 8x8 xc:'${palette.primary}' $out/select_c.png
  magick -size 8x8 xc:'${palette.background}' $out/terminal_box_c.png

  cat > $out/theme.txt <<EOF
  title-text: ""
  desktop-image: "background.jpg"
  desktop-color: "${palette.background}"
  terminal-box: "terminal_box_*.png"

  + boot_menu {
    left = ${menuX}
    top = 61%
    width = ${toString menuW}
    height = 172
    menu_pixmap_style = "menu_*.png"
    item_font = "Atkinson Hyperlegible Regular 24"
    selected_item_font = "Atkinson Hyperlegible Bold 24"
    item_color = "${palette.surfaceText}"
    selected_item_color = "${palette.primaryText}"
    selected_item_pixmap_style = "select_*.png"
    item_height = 44
    item_padding = 16
    item_spacing = 6
    icon_width = 0
    icon_height = 0
    item_icon_space = 0
    scrollbar = false
  }

  + label {
    id = "__timeout__"
    left = ${menuX}
    top = 61%+184
    width = ${toString menuW}
    align = "center"
    font = "Atkinson Hyperlegible Regular 16"
    color = "${palette.outline}"
    text = "Booting in %d s"
  }

  + label {
    left = ${menuX}
    top = 100%-44
    width = ${toString menuW}
    align = "center"
    font = "Atkinson Hyperlegible Regular 16"
    color = "${palette.outline}"
    text = "enter boot   ·   e edit   ·   c console"
  }
  EOF
''
