#!/bin/bash
# Back to the system's PipeWire camera plugin.
rm -f "$HOME/.config/systemd/user/wireplumber.service.d/camera-restart.conf" \
      "$HOME/.local/lib/panacea-camera/spa-0.2/libcamera/libspa-libcamera.so"
systemctl --user daemon-reload && systemctl --user restart wireplumber && echo "removed"
