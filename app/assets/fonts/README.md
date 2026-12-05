# Local web fonts

Drop the font files in this directory. Propshaft adds this folder to the asset
load path automatically, so `url("fonts/<file>")` in CSS resolves to the
digested asset path at runtime.

Expected files (referenced from `app/assets/tailwind/application.css`):

| File | Family | Used for |
| --- | --- | --- |
| `kurdit-regular.woff2` | Kurdit (400) | Kurdish (Sorani / RTL) |
| `kurdit-bold.woff2` | Kurdit (700) | Kurdish headings / bold text |
| `vazirmatn-regular.woff2` | Vazirmatn (400) | Farsi / Persian |
| `vazirmatn-bold.woff2` | Vazirmatn (700) | Farsi headings / bold text |

If your files have different names, either rename them or update the
`@font-face` blocks in `app/assets/tailwind/application.css`.

Until a file exists the browser simply falls back to the next font in the
stack (IBM Plex Sans Arabic, Noto Sans Arabic, Segoe UI, sans-serif), so the
app keeps working; Propshaft only logs a warning for the missing asset.
