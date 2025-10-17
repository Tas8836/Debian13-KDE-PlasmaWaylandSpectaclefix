# Plasma Wayland screenshots on legacy NVIDIA (GT 330M/Tesla) with nouveau

## Symptom
- Spectacle on Wayland didn't save screenshots.
- glxinfo -B showed llvmpipe (software).
- KWin lacked /org/kde/KWin/ScreenShot2.

## Root cause
System configs forced software rendering:
- /etc/X11/xorg.conf.d/20-nouveau-noaccel.conf -> Option "NoAccel" "true"
- /etc/environment.d/kwin-no-atomic.conf -> KWIN_DRM_NO_AMS=1
- /etc/environment.d/kwin-xrender.conf  -> LIBGL_ALWAYS_SOFTWARE=1, QT_QUICK_BACKEND=software, KWIN_USE_BUFFER_AGE=0

## Fix (one-time)
sudo mkdir -p /etc/X11/xorg.conf.d.disabled /etc/environment.d.disabled
sudo mv /etc/X11/xorg.conf.d/20-nouveau-noaccel.conf /etc/X11/xorg.conf.d.disabled/
sudo mv /etc/environment.d/kwin-no-atomic.conf /etc/environment.d.disabled/
sudo mv /etc/environment.d/kwin-xrender.conf  /etc/environment.d.disabled/
sudo reboot

## Verify (each login)
scripts/kwin-verify.sh
# headless capture example:
spectacle -b -n -f -o ~/Pictures/shot.png

Success = nouveau/NVA5 renderer, /org/kde/KWin/ScreenShot2 present, Spectacle saves a PNG.

## Optional guard at login
- scripts/kwin-guard.sh checks for software-forcing env vars and system overrides.

## Notes
- Installed KWin version confirmed working: 4:6.3.6-1 (Debian Trixie).
- Mesa/Xwayland/portal/pipewire via apt; no proprietary NVIDIA.
