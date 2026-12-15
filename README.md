dotfiles
A minimal monochrome Hyprland setup for Arch Linux.
Focused on simplicity, consistency and everyday usability.
Preview
Environment
Component Application
OS Arch Linux
Window Manager Hyprland
Status Bar Waybar
Terminal Kitty
Shell Fish
Launcher Wofi
Notifications Mako
File Manager Yazi
Browser Zen Browser
Editor Visual Studio Code
Notes Obsidian
Audio PipeWire / EasyEffects
Audio Visualizer CAVA
System Monitor Btop
Wallpaper Daemon Awww
Wallpaper Selector Matuwall
Cursor Moga-Black
Font Montserrat
Color palette
Color Hex
Background #141414
Foreground #D9D9D9
Features
Minimal monochrome interface
Rounded Waybar modules
Integrated audio visualizer
Wi-Fi and Bluetooth popups
Wallpaper selection menu
Custom timer
Power profile switching
Transparent terminal
Custom application themes
Interactive installation script
Configuration backups
Installation
[!WARNING]
The installer is experimental and has not been
tested on a clean Arch Linux installation.
Review the script before running it.
Requirements
Arch Linux
Git
An AUR helper: yay or paru
Clone the repository
git clone https://github.com/decouragement/dotfiles.git
cd dotfiles
Run the installer
chmod +x install.sh
./install.sh
The installer allows you to select components
and creates backups of existing configurations.
Review monitor settings before restarting Hyprland.
Keybindings
Keybinding Action
Super + C Terminal
Super + Q Close window
Super + B Browser
Super + E File manager
Super + R Application launcher
Super + O Toggle floating
Super + P Toggle split
Super + N Obsidian
Super + T Telegram
Super + X SoundCloud RPC
Super + Z Vesktop
Super + L Visual Studio Code
Super + U Steam
Super + M Exit Hyprland
Super + 1–0 Switch workspace
Super + Shift + 1–0 Move window
Some keybindings require optional applications.
Customization
Configuration files are located in .config/.
Hyprland: .config/hypr/
Waybar: .config/waybar/
Kitty: .config/kitty/
Wofi: .config/wofi/
Fish: .config/fish/
Yazi: .config/yazi/
Wallpaper directory:
~/Images/wallpapers
Weather coordinates can be changed in the
Waybar configuration.
Credits
Thanks to the developers and maintainers of
Hyprland, Waybar and the other open-source
projects used in this setup.
Third-party components belong to their
respective authors.
Made by decouragement (https://github.com/decouragement).