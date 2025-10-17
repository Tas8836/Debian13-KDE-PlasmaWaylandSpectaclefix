#!/usr/bin/env bash
set -euo pipefail
bad=$(env | egrep -i 'LIBGL_ALWAYS_SOFTWARE=|QT_QUICK_BACKEND=software|KWIN_DRM_NO_AMS=1|KWIN_DRM_NO_MODIFIERS=1|KWIN_USE_BUFFER_AGE=0' || true)
if [ -n "$bad" ]; then
  echo "!! BAD ENV DETECTED:"
  echo "$bad"
  exit 1
fi
# Also check system drop-ins reappeared
hits=$(grep -RInE 'LIBGL_ALWAYS_SOFTWARE|QT_QUICK_BACKEND|KWIN_DRM_NO_AMS|KWIN_DRM_NO_MODIFIERS|KWIN_USE_BUFFER_AGE' \
  /etc/environment.d /etc/plasma-workspace/env /etc/profile.d /etc/X11/Xsession.d 2>/dev/null || true)
if [ -n "$hits" ]; then
  echo "!! BAD SYSTEM OVERRIDES FOUND:"
  echo "$hits"
  exit 2
fi
echo "KWin/Wayland env looks clean."
exit 0
