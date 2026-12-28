#!/bin/sh

set -eu
sudo rm -rf /usr/local/bin/mikubeep /etc/miku-concert /etc/initcpio/hooks/miku /etc/initcpio/install/miku

echo "Miku initramfs files removed."
echo "Remove 'miku' hook and regenerate with 'mkinitcpio -P'."
