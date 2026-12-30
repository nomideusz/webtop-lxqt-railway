FROM linuxserver/webtop:ubuntu-lxqt-dc0c24dc-ls11

# Fail the build if a security update has not reached the mirror.
ARG PASSWD_MIN=1:4.17.4-2ubuntu3.2
ARG SUDO_MIN=1.9.17p2-1ubuntu3.4
ARG CHROMIUM_MIN=156.0.8078.159-1xtradeb1.2604.1
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --only-upgrade passwd login.defs sudo \
 && rm -rf /var/lib/apt/lists/* \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' passwd)" ge "$PASSWD_MIN" \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' sudo)" ge "$SUDO_MIN" \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' chromium)" ge "$CHROMIUM_MIN"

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
RUN chmod +x /custom-cont-init.d/15-small-plan-resolution /custom-cont-init.d/16-lxqt-defaults /custom-services.d/drop-file-cache /custom-services.d/railway-proxy /usr/local/bin/drop-file-cache /usr/local/bin/railway-proxy /usr/local/bin/chromium-memory-notice

# Ask before opening Chromium on a service too small for it. Fail the build if the base
# renames or rewrites its launcher, so the notice can't silently disappear.
RUN sed -i '0,/^BIN=/s##/usr/local/bin/chromium-memory-notice "$@" || exit 0\n&#' /usr/local/bin/wrapped-chromium \
 && grep -q '^/usr/local/bin/chromium-memory-notice "$@" || exit 0$' /usr/local/bin/wrapped-chromium \
 && bash -n /usr/local/bin/wrapped-chromium
