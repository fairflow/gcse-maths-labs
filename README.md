# GCSE Maths Labs

Short, film-themed maths explorations for GCSE (AQA 8300, Foundation tier).
Each lab is a small Svelte app that runs in a browser on a phone or laptop,
with 3D views built on three.js.

**Live site:** published to GitHub Pages from `main` by `.github/workflows/pages.yml`.
Link to a lab directly with `#/<lab>` or a tab with `#/<lab>/<tab>`, e.g. `#/frame-sync/reel`.

## Labs

| Lab | Topics | Spec |
| --- | --- | --- |
| Frame Sync | Primes, prime factorisation, HCF, LCM | [`spec/frame-sync.wl`](spec/frame-sync.wl) |
| Clapping Music | Rotation, HCF/LCM, averages and range | [`spec/clapping.wl`](spec/clapping.wl) |

## How a lab is made

1. **Spec in Mathematica.** Each lab starts as a Wolfram Language file in `spec/`
   (open it in Mathematica). It defines the model, checks it, and sketches each view
   with `Manipulate`. The spec is the source of truth.
2. **App in Svelte.** `src/labs/<lab>/` follows the spec section by section.
   Shared maths lives in `src/lib/maths.ts`.

## Shared pieces from other repos

The Clapping Music lab embeds the **Clapping Music follower**, which is built from Lean in
`fairflow/AI` (`Music/clapping`, branch `music`). It is not copied into this repo:

- CI checks out just that folder into `vendor/ai` using the `AI_DEPLOY_KEY` secret
  (a read-only deploy key on `fairflow/AI`), and `scripts/vendor-clapping.mjs` copies the
  page to `public/clapping/` before each build.
- Locally, `npm run vendor` does the same sparse checkout over SSH.
- Without it, the build still works and shows a placeholder.

## Developing

```bash
npm install
npm run dev      # local server; add --host to open it from a phone on the same Wi-Fi
npm run check    # type check
npm run build    # static site in dist/
```
