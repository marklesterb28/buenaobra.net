<div align="center">

# buenaobra.net

**A resume site that looks like a terminal, with a plain mode for everyone else.**

Mark Lester Buenaobra: IT support engineer, homelab tinkerer, indie dev.

[![Live](https://img.shields.io/badge/live-buenaobra.net-00ff41?style=flat-square&labelColor=0b0f0b)](https://buenaobra.net)
[![Plain mode](https://img.shields.io/badge/mode-neon%20%2B%20plain-00ff41?style=flat-square&labelColor=0b0f0b)](https://buenaobra.net/?mode=plain)
[![No build step](https://img.shields.io/badge/build%20step-none-00ff41?style=flat-square&labelColor=0b0f0b)](#run-it-locally)
[![Cloudflare Pages](https://img.shields.io/badge/hosting-Cloudflare%20Pages-00ff41?style=flat-square&labelColor=0b0f0b)](https://pages.cloudflare.com)
[![No trackers](https://img.shields.io/badge/trackers-none-00ff41?style=flat-square&labelColor=0b0f0b)](site/_headers)

[Live site](https://buenaobra.net) · [Plain mode](https://buenaobra.net/?mode=plain) · [Resume PDF](https://buenaobra.net/resume.pdf) · [Homelab](https://buenaobra.net/#lab)

</div>

<p align="center">
  <img src="docs/shots/neon.png" alt="The neon terminal look of buenaobra.net" width="860">
</p>

**Contents:** [Features](#features) · [Two looks](#two-looks-one-page) · [The homelab](#the-homelab-section) · [Stack](#stack) · [Run it locally](#run-it-locally) · [Repo map](#repo-map) · [Common tasks](#common-tasks) · [Licence](#about-the-content)

## Features

| | |
| --- | --- |
| 🖥️ **Terminal look** | Phosphor-green, pixel-font, `whoami` and `cat about.md` style sections |
| 📄 **Plain mode** | One click (or `?mode=plain`) gives a clean light page for recruiters, print and screen readers |
| 🧾 **Real CV** | `site/resume.html` is the source of truth and becomes a two-page `resume.pdf` |
| 🗺️ **Homelab diagram** | A public-safe network diagram, generated from code |
| 🧰 **Skills with icons** | A few hundred open-licence tool icons, no icon font, no CDN |
| 🔒 **Private by design** | No trackers, no third-party scripts, strict security headers |
| ⚙️ **Zero-token upkeep** | Releases deploy themselves from a Forgejo Action; no AI model runs in the loop |

## Two looks, one page

| Neon (default) | Plain (`?mode=plain`) | Mobile |
| :---: | :---: | :---: |
| <img src="docs/shots/neon.png" width="360" alt="Neon mode"> | <img src="docs/shots/plain.png" width="360" alt="Plain mode"> | <img src="docs/shots/mobile.png" width="150" alt="Mobile layout"> |
| Terminal prompt, glow, pixel avatar | Same content, readable and printable | Same page, one column |

## The homelab section

A small production environment run at home and managed as code: Proxmox, Docker Compose, Traefik, Pocket ID single sign-on, Cloudflare Tunnels and Tailscale. The diagram is drawn by [`tools/build-diagram.py`](tools/build-diagram.py) into [`site/assets/homelab.svg`](site/assets/homelab.svg), so it stays in step with the lab.

<p align="center">
  <img src="docs/shots/lab.png" alt="Public-safe homelab network diagram" width="860">
</p>

## Stack

| Piece | What it does |
| --- | --- |
| Plain HTML, CSS and JS | The whole site, in `site/` |
| Cloudflare Pages | Hosting (project `buenaobra`, branch `main`); old deployments stay for one-click rollback |
| Wrangler | Command-line deploy, `tools/deploy.ps1` |
| Forgejo Actions | Redeploys when the automated release-version bump lands |
| PowerShell + Python (`uv`) | Helpers for the PDF, icons and diagram |

## Run it locally

```powershell
pwsh tools/serve.ps1
```

Then open <http://localhost:8787>. There is nothing to install or build.

## Repo map

```text
site/                 what gets deployed (index.html, resume.html, resume.pdf, assets/)
  _headers            Cloudflare Pages security headers
  assets/icons/       skill and tool icons
tools/
  serve.ps1           local preview server
  deploy.ps1          publish site/ to Cloudflare Pages
  release-cv.ps1      build the CV PDF (max 2 pages) and list what changed
  build-resume.ps1    HTML to PDF step used by release-cv
  build-icons.ps1     regenerate the skill icons
  build-diagram.py    regenerate the homelab diagram
.forgejo/workflows/   deploy-on-release Action
.claude/skills/       cv-sync, carries CV edits to job profiles
docs/                 decisions (adr/), agent notes, README screenshots (shots/)
```

## Common tasks

- **Change the CV.** Edit `site/resume.html`, then run `pwsh tools/release-cv.ps1`. It builds `site/resume.pdf`, checks the two-page limit and lists what changed.
- **Deploy.** `pwsh tools/deploy.ps1` publishes `site/` to Cloudflare Pages. Needs Node.js and a `CLOUDFLARE_API_TOKEN` scoped to Pages: Edit.
- **Refresh icons or the diagram.** See the top of `tools/build-icons.ps1` and `tools/build-diagram.py`.

## Related projects

- [Glitchwall](https://buenaobra.net/#side): a live desktop wallpaper that shows what a coding agent is doing.
- [Resumecho](https://buenaobra.net/#side): a browser extension that keeps one master resume in sync across job sites.
- The homelab itself (Proxmox, Docker, Ansible) lives in its own repository.

## About the content

The site copy comes from a private fact file that is deliberately not in this repository. The code and layout are free to learn from; the words, photo and CV are personal and not licensed for reuse.

<div align="center">

[marklester@buenaobra.net](mailto:marklester@buenaobra.net) · [buenaobra.net](https://buenaobra.net)

</div>
