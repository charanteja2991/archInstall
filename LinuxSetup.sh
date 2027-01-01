#!/bin/sh
# ─────────────────────────────────────────
# Arch Bootstrap Script
# ─────────────────────────────────────────

#(this was if pendrive was used instead of github) cp -r /run/media/$USER/Ventoy/archlinux /tmp #annintini oka temporary place lo pedthadi

# systemctl enable NetworkManager
# systemctl start NetworkManager, this was when installing through pendrive.. but github doesnt need this.

sudo pacman -Syu --noconfirm git base-devel

# ── Install yay ───────────

git clone https://aur.archlinux.org/yay.git /tmp/yay
cd /tmp/yay && makepkg -si --noconfirm

# ── Installing apps ──────────────────

sudo pacman -Rns vim # to install conflicting package gvim... (gvim supports ctrl shift v, p; unlike vim)

yay -S --noconfirm --needed ark clang cmake cmake-format curl darkly-bin dolphin fastfetch firefox fzf gcc gdb gvim htop hyprcap hyprland hyprshot kate kaze-icon-theme-git kdeconnect kitty konsole libreoffice-fresh nautilus neovim nerd-fonts ninja obsidian okular pavucontrol plymouth ripgrep rofi sddm-kcm strawberry swaybg swaync ttf-jetbrains-mono-nerd ttf-font-awesome ttf-nerd-fonts-symbols unzip vlc waybar-git waybar-module-music-git wget zram-generator zsh zsh-autosuggestions zsh-syntax-highlighting
## --- removed packages ---
# plasma-x11-session [unsupported :_( ]
# arandr
# clang
# helium-browser-bin
# replaced 'elisa' with 'strawberry' (music player)
# replaced 'brave-bin' with 'firefox'

# ── Kitty.conf, background opacity ──────────────────

mkdir -p ~/.config/kitty
cat >~/.config/kitty/kitty.conf <<'EOF'
font_family CaskaydiaMono Nerd Font
background_opacity 0.8
cursor_trail 3
cursor_trail_decay 0.1 0.4
cursor_trail_start_threshold 2
EOF

# ── configuring arch linux dot files ──────────────────

cd ~/archInstall
bsdtar -xf ~/archInstall/Hyprland.zip # extract chestunnam
cp -r ~/archInstall/hypr ~/.config    # ivi copy chestai .config loki
cp -r ~/archInstall/rofi ~/.config
cp -r ~/archInstall/waybar ~/.config
cp -r ~/archInstall/nvim ~/.config
cp ~/archInstall/.clang-format ~/
cd ~/

## login screen 1080p resolution kosam ##
#sudo rm /usr/share/sddm/scripts/Xsetup
#sudo cp /run/media/$USER/Ventoy/archlinux/Xsetup /usr/share/sddm/scripts
#sudo chmod +x /usr/share/sddm/scripts/Xsetup

## templates lo files (nautilus hyprland kosam) ##
cd ~/Templates
touch 'Empty md File.md'
touch 'Empty Text File.txt'
touch 'Empty File'

chmod +x ~/.config/waybar/scripts/archmenu.sh
chmod +x ~/.config/rofi/launchers/type-7/launcher.sh
chmod +x ~/.config/rofi/launchers/type-6/launcher.sh
chmod +x ~/.config/rofi/launchers/type-6/menulauncher.sh

chmod +x ~/archInstall/diskclean
sudo cp ~/archInstall/diskclean /usr/bin

cp ~/archInstall/Notification_Deamon_Problem_swaync.txt ~/Desktop
cp ~/archInstall/Post_Installation.txt ~/Desktop
cp ~/archInstall/Wayland1080pfix.txt ~/Desktop
cp ~/archInstall/Neovim_plugins.txt ~/Desktop

sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
cp ~/archInstall/.zshrc ~/.zshrc

mkdir -p ~/.vim/pack/plugins/start
git clone https://github.com/bfrg/vim-c-cpp-modern ~/.vim/pack/plugins/start/vim-c-cpp-modern

cp ~/archInstall/vim_notes.txt ~/Documents

sudo g++ ~/archInstall/autogit.cpp -o /usr/bin/autogit

cp ~/archInstall/directories.txt ~/

# ── customising vim/neovim to be C++ ide ──────────────────
cd ~/.vim/pack/plugins/start

git clone https://github.com/prabirshrestha/vim-lsp
git clone https://github.com/mattn/vim-lsp-settings
git clone https://github.com/prabirshrestha/asyncomplete.vim
git clone https://github.com/prabirshrestha/asyncomplete-lsp.vim
git clone https://github.com/junegunn/fzf
git clone https://github.com/junegunn/fzf.vim

git clone https://github.com/LazyVim/starter ~/.config/nvim
rm -rf ~/.config/nvim/
git clone https://github.com/charanteja2991/nvim.git ~/.config/nvim


cp ~/archInstall/.vimrc ~/.vimrc

systemctl reboot
