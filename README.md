# Deploy and Host a Linux Desktop (Ubuntu LXQt) on Railway

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/new/template/linux-desktop-lxqt?referralCode=sLjDXb&utm_medium=integration&utm_source=button&utm_campaign=linux-desktop-lxqt) <!-- off-railway -->[![Deploy on Hostinger](https://assets.hostinger.com/vps/deploy.svg)](https://www.hostinger.com/docker-hosting?compose_url=https://raw.githubusercontent.com/two-workspaces/webtop-lxqt/refs/heads/main/docker-compose.yml&REFERRALCODE=GZOBDYMETYN9)<!-- /off-railway -->

This template runs a full Ubuntu desktop with the LXQt environment in the cloud, streamed to any device through the [linuxserver.io Webtop](https://docs.linuxserver.io/images/docker-webtop/) Selkies web interface. Open your Railway domain, log in, and you have a real Linux desktop with a terminal, file manager, browser and `sudo`. Installed packages, files and settings under the home directory persist between visits.

## About Hosting a Linux Desktop

The service streams a GPU-less LXQt desktop over WebSockets with the linuxserver.io Selkies stack. Access is gated by HTTP basic auth (`CUSTOM_USER` / generated `PASSWORD`), and the user's home persists on a volume at `/config`. Set `TITLE` to change the browser tab name.

## Common Use Cases

- A persistent Linux workstation reachable from an iPad, Chromebook, phone or locked-down work laptop
- Run GUI apps in the cloud: a browser with extensions, an editor, a chat client, an IDE
- Disposable sandbox for opening untrusted files or links away from your real machine
- Shared desktop for a team: one URL, one login, same session state

## Dependencies for Linux Desktop Hosting

- None. Single service, no database.

### Deployment Dependencies

- [linuxserver.io Webtop image docs](https://docs.linuxserver.io/images/docker-webtop/)
- [Selkies project](https://github.com/selkies-project)

### Implementation Details

**First use:** open your Railway domain, log in with `CUSTOM_USER` and the generated `PASSWORD` (service Variables tab), and the desktop appears. On touch devices, use the sidebar for keyboard and gestures. The desktop user `abc` has passwordless `sudo`, so `sudo apt install` works from the built-in terminal.

Notes and limits:

- Keep the login strong: the password gate is the whole security model for a desktop with sudo.
- Only `/config` (the home directory) persists. Packages installed with `apt` live outside it and are gone after a redeploy; reinstall them or keep a setup script in your home.
- Rendering is CPU-based (no GPU on Railway). Fine for desktop apps and light video; not for 3D or heavy media work.
- It boots on the 0.5 GB Free plan (about 360 MB idle with the desktop open), but there the desktop is locked at 1920x1080 and scaled to your window, because a large or HiDPI screen would run it out of memory. With 1 GB or more it resizes to your browser window. Give it 1-2 GB if you run a browser or an IDE inside. Under 1 GB, Chromium warns you before it opens, because most websites crash there.
- When memory runs out and the desktop stalls, the largest app is closed so the desktop keeps answering, and the deploy log says which one. Give the service more memory to run more.
- No Docker daemon inside the desktop.
- Prefer another desktop? The same author publishes [Ubuntu XFCE](https://railway.com/deploy/linux-desktop?referralCode=sLjDXb), [KDE Plasma](https://railway.com/deploy/linux-desktop-kde?referralCode=sLjDXb), [MATE](https://railway.com/deploy/linux-desktop-mate?referralCode=sLjDXb), [i3](https://railway.com/deploy/linux-desktop-i3?referralCode=sLjDXb), [Arch](https://railway.com/deploy/linux-desktop-arch?referralCode=sLjDXb), [Debian](https://railway.com/deploy/linux-desktop-debian?referralCode=sLjDXb) and [Alpine](https://railway.com/deploy/linux-desktop-alpine?referralCode=sLjDXb) flavours.
- Looking for just a browser? The same author publishes [Chromium](https://railway.com/deploy/chromium?referralCode=sLjDXb), [Google Chrome](https://railway.com/deploy/google-chrome?referralCode=sLjDXb), [Firefox](https://railway.com/deploy/firefox-browser?referralCode=sLjDXb), [Brave](https://railway.com/deploy/brave-browser?referralCode=sLjDXb) and [Microsoft Edge](https://railway.com/deploy/microsoft-edge?referralCode=sLjDXb) templates.

## Why Deploy a Linux Desktop on Railway?

Railway is a singular platform to deploy your infrastructure stack. Railway will host your infrastructure so you don't have to deal with configuration, while allowing you to vertically and horizontally scale it.

By deploying a Linux desktop on Railway, you are one step closer to supporting a complete full-stack application with minimal burden. Host your servers, databases, AI agents, and more on Railway.

<!-- off-railway -->
## Run it on your own server

The same image runs anywhere Docker does. [`docker-compose.yml`](docker-compose.yml) starts the desktop with one volume for `/config` and puts [Caddy](https://caddyserver.com/) in front for HTTPS, which the desktop stream needs: browsers refuse its video decoder on plain HTTP.

```sh
curl -fsSLO https://raw.githubusercontent.com/two-workspaces/webtop-lxqt/main/docker-compose.yml
DOMAIN=desktop.example.com PASSWORD='a strong password' docker compose up -d
```

`DOMAIN` is a hostname that points at the server (your own domain, or the hostname your provider gave the server); Caddy gets a certificate for it, so ports 80 and 443 must be free. `PASSWORD` is the only gate in front of a desktop with sudo. Both are required. Then open `https://<DOMAIN>` and log in as `admin`.

On a Hostinger VPS, the Deploy on Hostinger button at the top opens Docker Manager with this file loaded; set the two variables there. The button is a referral link.
<!-- /off-railway -->
