# Boot splash (Plymouth "script" theme): palette near-black, a faint purple glow in the centre
# and a thin spinning arc. Shown from early boot until niri starts. Colours from dms/theme.json.
{ runCommand, imagemagick }:
let
  p = builtins.fromJSON (builtins.readFile ../../dms/theme.json);
  frames = 36;
  # Plymouth scripts take colours as 0..1 floats.
  rgb = hex: let
    h = builtins.substring 1 6 hex;
    byte = i: (builtins.fromTOML "x = 0x${builtins.substring i 2 h}").x;
    f = i: toString ((byte i) / 255.0);
  in "${f 0}, ${f 2}, ${f 4}";
in
runCommand "plymouth-theme-purple" { nativeBuildInputs = [ imagemagick ]; } ''
  d=$out/share/plymouth/themes/purple
  mkdir -p $d

  # Background: flat palette background, glow fading into it so there's no visible edge.
  magick -size 1920x1080 xc:'${p.background}' \
    \( -size 900x900 radial-gradient:'${p.primaryContainer}'-'${p.background}' -channel A -evaluate set 55% +channel \) \
    -gravity center -composite $d/background.png

  # Spinner: a 90-degree arc, one frame per 10 degrees.
  for i in $(seq 0 $((${toString frames} - 1))); do
    a=$((i * 10))
    magick -size 56x56 xc:none -fill none -stroke '${p.primary}' -strokewidth 3 \
      -draw "arc 6,6 50,50 $a,$((a + 90))" $d/spinner-$i.png
  done

  cat > $d/purple.plymouth <<EOF
  [Plymouth Theme]
  Name=purple
  Description=Palette background with a thin spinner
  ModuleName=script

  [script]
  ImageDir=$d
  ScriptFile=$d/purple.script
  EOF

  cat > $d/purple.script <<'EOF'
  Window.SetBackgroundTopColor(${rgb p.background});
  Window.SetBackgroundBottomColor(${rgb p.background});

  sw = Window.GetWidth();
  sh = Window.GetHeight();
  bg = Sprite(Image("background.png").Scale(sw, sh));
  bg.SetZ(-100);

  for (i = 0; i < ${toString frames}; i++)
    frame[i] = Image("spinner-" + i + ".png");
  spinner = Sprite(frame[0]);
  spinner.SetX(Window.GetX() + sw / 2 - frame[0].GetWidth() / 2);
  spinner.SetY(Window.GetY() + sh / 2 - frame[0].GetHeight() / 2);

  tick = 0;
  fun refresh() {
    tick++;
    spinner.SetImage(frame[Math.Int(tick / 2) % ${toString frames}]);
  }
  Plymouth.SetRefreshFunction(refresh);

  # Only seen if the initrd key file ever fails and the disk asks for its passphrase.
  fun show_password(prompt, bullets) {
    stars = "";
    for (i = 0; i < bullets; i++) stars += "•";
    label = Sprite(Image.Text(prompt, ${rgb p.surfaceVariantText}));
    label.SetPosition(sw / 2 - label.GetImage().GetWidth() / 2, sh / 2 + 60, 10);
    dots = Sprite(Image.Text(stars, ${rgb p.primary}));
    dots.SetPosition(sw / 2 - dots.GetImage().GetWidth() / 2, sh / 2 + 90, 10);
    global.pw_label = label;
    global.pw_dots = dots;
    spinner.SetOpacity(0);
  }
  fun show_normal() {
    global.pw_label = NULL;
    global.pw_dots = NULL;
    spinner.SetOpacity(1);
  }
  Plymouth.SetDisplayPasswordFunction(show_password);
  Plymouth.SetDisplayNormalFunction(show_normal);
  EOF
''
