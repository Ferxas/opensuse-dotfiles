sudo zypper in git

git clone https://github.com/guillaumeboehm/Nordzy-hyprcursors
bash ./Nordzy-hyprcursors/install.sh

git clone https://github.com/alvatip/Nordzy-icon
bash ./Nordzy-icon/install.sh

sudo zypper in hyprland waybar swaync rofi hyprlock kitty nemo xdg-desktop-portal-gtk sddm wget

mv ./config/* ~/.config

wget https://github.com/Vencord/Vesktop/releases/download/v1.6.3/vesktop-1.6.3.aarch64.rpm

sudo zypper in vesktop-1.6.3.aarch64.rpm


sudo zypper in sddm-qt6 libQt6Svg6 qt6-virtualkeyboard qt6-virtualkeyboard-imports qt6-multimedia qt6-multimedia-imports

bash -c "$(curl -fsSL https://raw.githubusercontent.com/keyitdev/sddm-astronaut-theme/master/setup.sh)"


echo "visit https://github.com/Keyitdev/sddm-astronaut-theme to know how to customize your sddm"