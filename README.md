# Dots installer

    ./install/install.sh --dry-run   # preview, changes nothing
    ./install/install.sh             # real run
    ./install/check.sh               # verify the result, changes nothing
    ./overwrite.sh                   # copy ~/.config into this folder

Keys: up/down (or j/k) move, space select, a all/none, enter run, q quit.

- Put configs in kitty/, fish/, hyprland/, starship/, quickshell/ before running the config step.
- Configs are symlinked, so keep this folder (e.g. ~/dotfiles). Use --copy to copy.
- Replaced configs are moved to ~/.dotfiles-backup/; edited system files get a .bak copy.
- Fonts: add package names to install/fonts.txt, or .ttf/.otf files to fonts/.
