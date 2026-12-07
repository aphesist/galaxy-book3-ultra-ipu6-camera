#!/bin/bash
# Run this yourself (no root). It makes WirePlumber use the patched camera plugin:
#   1. copies build/libspa-libcamera.so to ~/.local/lib/panacea-camera/
#   2. adds one WirePlumber drop-in that searches that folder before /usr/lib/spa-0.2
#   3. restarts WirePlumber (audio blips for a second) and says which plugin got loaded
# Undo with ./uninstall.sh. Rebuild after a pipewire or libcamera update.
set -e
cd "$(dirname "$0")"
[ -f build/libspa-libcamera.so ] || ./build.sh
install -Dm755 build/libspa-libcamera.so "$HOME/.local/lib/panacea-camera/spa-0.2/libcamera/libspa-libcamera.so"
mkdir -p "$HOME/.config/systemd/user/wireplumber.service.d"
printf '[Service]\nEnvironment=SPA_PLUGIN_DIR=%%h/.local/lib/panacea-camera/spa-0.2:/usr/lib/spa-0.2\n' \
    > "$HOME/.config/systemd/user/wireplumber.service.d/camera-restart.conf"
systemctl --user daemon-reload
systemctl --user restart wireplumber
sleep 4
if grep -q panacea-camera "/proc/$(pgrep -x wireplumber)/maps"; then
    echo "OK: WirePlumber loaded the patched camera plugin. Reopen the Meet tab."
else
    echo "NOT loaded: WirePlumber still uses the system plugin. Run ./uninstall.sh and tell Claude."
fi
