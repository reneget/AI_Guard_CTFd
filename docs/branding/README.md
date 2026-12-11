# Branding

| File | Use |
|---|---|
| `banner.svg` / `banner.png` | README header, release notes, social preview (1280 × 360). |
| `logo.svg` / `logo.png` | Avatar, presentation title slide (512 × 512). |
| `logo-256.png` | Smaller avatar / favicon source (256 × 256). |

## Palette

| Colour | Hex | Use |
|---|---|---|
| Ink | `#0a0f1e` → `#101c3a` | Background gradient |
| Teal | `#2dd4bf` | Emblem, radar |
| Green | `#22c55e` | Shield edge, protection |
| Amber | `#f59e0b` | Attention, signals |
| Red | `#ef4444` | Wall of shame, alerts |
| Text | `#f8fafc` | Wordmark |
| Muted | `#9fb3d1` | Subtitle, secondary text |

## Regenerating the PNGs

```bash
rsvg-convert -w 1280 -h 360 docs/branding/banner.svg -o docs/branding/banner.png
rsvg-convert -w 512  -h 512 docs/branding/logo.svg   -o docs/branding/logo.png
rsvg-convert -w 256  -h 256 docs/branding/logo.svg   -o docs/branding/logo-256.png
```

## Licensing

The shield outline in `logo.svg` and `banner.svg` is derived from the
[Lucide](https://lucide.dev) icon set (`shield`), licensed under the
[ISC License](https://github.com/lucide-icons/lucide/blob/main/LICENSE).
The radar, composition, colours and typography are original to this project and are released under the same MIT
license as the plugin.

Fonts in the rendered PNGs are DejaVu Sans (Bitstream Vera license); the SVGs use a generic system font stack, so
GitHub renders them in the viewer's own font.

## Screenshots

`docs/screenshots/` was captured from a demo CTFd 3.8.8 instance with the plugin installed and synthetic teams,
challenges and events. No real competition or participant data is used. To reproduce the look, run CTFd, create
teams and challenges, submit a few flags and open **Admin → AI Guard**.

Screenshots are PNG, 1600 px wide, stripped of metadata. Keep them under ~500 KB each.
