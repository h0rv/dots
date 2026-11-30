# Nordic: a darker, higher-contrast take on Nord. https://github.com/AlexvZyl/nordic.nvim
# Dark only. Nordic has no light variant. Rex's light slot only takes light
# themes, so it's left as is (REX_LIGHT empty).

# Ghostty `theme =` value and the Ghostty theme files Rex imports (ghostty/themes/<name>).
GHOSTTY_THEME="Nordic"
REX_DARK="Nordic"
REX_LIGHT=""

# SketchyBar (0xAARRGGBB). The notch pills stay black on the built-in display.
BAR_PILL=0xff191d24   # pill background on external displays
BAR_FG=0xffc0c8d8
BAR_ACTIVE=0xff88c0d0  # focused workspace
BAR_MUTED=0xff4c566a   # other workspaces
BAR_CLOCK=0xffd8dee9

# JankyBorders around the focused window.
BORDER_ACTIVE=0xff88c0d0
BORDER_INACTIVE=0x00000000

WALLPAPER="$HOME/Pictures/Wallpapers/nordic/murky_peaks.jpg"
