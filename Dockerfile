FROM linuxserver/webtop:ubuntu-lxqt-7c6722ff-ls9

# Force a new apt layer for the Chromium security release. Keep the image launcher
# when the package reinstalls its own copy. Fail if the mirror is still behind.
ARG CHROMIUM_MIN=156.0.8078.159-1xtradeb1.2604.1
RUN apt-get update \
 && apt-get install -y --only-upgrade chromium chromium-common chromium-l10n \
 && rm -rf /var/lib/apt/lists/* \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' chromium)" ge "$CHROMIUM_MIN" \
 && mv /usr/bin/chromium /usr/bin/chromium-browser \
 && sed -i 's#^Exec=[^ ]*#Exec=/usr/local/bin/wrapped-chromium#g' /usr/share/applications/chromium.desktop

# The LXQt image asks for Selkies' Wayland backend (PIXELFLUX_WAYLAND=true), which nests labwc
# inside Selkies 2.3's capture compositor. That pairing streams a black 1280x720 rectangle over
# flat grey (labwc's first, empty output buffer) on connect, clicks and menus, often for good.
# Selkies' X11 backend (its own Xvfb, openbox, the same LXQt session) is what the XFCE image runs,
# and shows none of it. SELKIES_WAYLAND wins over PIXELFLUX_WAYLAND.
ENV SELKIES_WAYLAND=false

# MAX_RES capped the old base's Xvfb; Selkies 2.3 sizes the screen to the viewer's window and
# ignores it. On small plans 15-small-plan-resolution locks the size instead. Kept for older bases.
ENV MAX_RES=3840x2160

# The Selkies 2.3 base has no nginx: Selkies serves the desktop itself, asking for
# CUSTOM_USER / PASSWORD (basic auth) on everything but its own GET /api/health, the template's
# healthcheck path. It listens on loopback :3002 here, behind railway-proxy on Railway's port, which
# relays it untouched and keeps answering the old /healthcheck path that services deployed from
# this repo still probe after an update.
ENV CUSTOM_PORT=3002 SELKIES_ADDR=127.0.0.1
COPY root/ /
RUN chmod +x /custom-cont-init.d/15-small-plan-resolution /custom-services.d/drop-file-cache /custom-services.d/railway-proxy /usr/local/bin/drop-file-cache /usr/local/bin/railway-proxy /usr/local/bin/chromium-memory-notice

# Ask before opening Chromium on a service too small for it. Fail the build if the base
# renames or rewrites its launcher, so the notice can't silently disappear.
RUN sed -i '0,/^BIN=/s##/usr/local/bin/chromium-memory-notice "$@" || exit 0\n&#' /usr/local/bin/wrapped-chromium \
 && grep -q '^/usr/local/bin/chromium-memory-notice "$@" || exit 0$' /usr/local/bin/wrapped-chromium \
 && bash -n /usr/local/bin/wrapped-chromium
