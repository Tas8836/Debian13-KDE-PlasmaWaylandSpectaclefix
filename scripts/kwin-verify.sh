#!/usr/bin/env bash
set -euxo pipefail

echo "=== Session type ==="
echo "XDG_SESSION_TYPE=${XDG_SESSION_TYPE:-unset}"
echo "WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-unset}"

echo "=== Environment (suspect vars must be absent) ==="
env | egrep -i 'LIBGL_ALWAYS_SOFTWARE|QT_QUICK_BACKEND|KWIN_DRM_NO_AMS|KWIN_DRM_NO_MODIFIERS|KWIN_USE_BUFFER_AGE' || true

echo "=== glxinfo (renderer) ==="
glxinfo -B | egrep 'OpenGL renderer|string|version' || true

echo "=== inxi GPU summary ==="
inxi -Gxx || true

echo "=== EGL platforms/drivers (eglinfo) ==="
eglinfo -A 2>/dev/null | egrep -i 'Device|GBM|EGL client extensions|EGL version' || true

echo "=== KWin Wayland journal tail (EGL/GBM/nouveau/llvmpipe) ==="
journalctl --user -b -u plasma-kwin_wayland.service \
  | egrep -i 'egl|gbm|glamor|opengl|nouveau|llvmpipe|xwayland' \
  | tail -n 200 || true

echo "=== ScreenShot2 D-Bus object ==="
busctl --user tree org.kde.KWin | grep -F /org/kde/KWin/ScreenShot2 && echo SCREENSHOT2-PRESENT || echo NO-SCREENSHOT2

echo "=== Spectacle test ==="
mkdir -p "$HOME/Pictures/Screenshots"
QT_LOGGING_RULES="kwin.screenshot=true;xdg.portal*=true" \
spectacle -v -b -n -o "$HOME/Pictures/Screenshots/shot_test.png" || true
ls -lh "$HOME/Pictures/Screenshots/shot_test.png" || true
