// Copies the Clapping Music follower from the fairflow/AI repo into the site.
// The page is built there (from Lean) and is NOT duplicated here: CI checks out
// fairflow/AI (branch `music`, Music/clapping only) into vendor/ai, and so does
// `npm run vendor` locally. If it is missing, a placeholder is written instead.
import { existsSync, mkdirSync, copyFileSync, writeFileSync } from 'node:fs'

const src = 'vendor/ai/Music/clapping/index.html'
const dir = 'public/clapping'
mkdirSync(dir, { recursive: true })
if (existsSync(src)) {
  copyFileSync(src, `${dir}/index.html`)
  console.log(`clapping: copied ${src}`)
} else {
  writeFileSync(`${dir}/index.html`, `<!doctype html><meta charset="utf-8"><body style="font-family:system-ui;padding:2rem;background:#0e0f13;color:#e8e6e1">
<p>The Clapping Music follower isn't in this build. Run <code>npm run vendor</code> (needs read access to fairflow/AI).</p></body>`)
  console.log('clapping: vendor/ai missing, wrote placeholder')
}
