<script lang="ts">
  // HCF two ways, worked out live (spec section 5).
  // 1. Cut two reels of a and b frames into equal clips with nothing left over.
  // 2. Euclid: cut the biggest squares you can off an a-by-b frame until it fits exactly.
  let { a, b }: { a: number; b: number } = $props()

  // ---------- 1. clip cutter ----------
  let k = $state(1)
  let best = $state(0)
  $effect(() => { a; b; k = 1; best = 0; resetEuclid() })
  const leftA = $derived(a % k)
  const leftB = $derived(b % k)
  const works = $derived(leftA === 0 && leftB === 0)
  $effect(() => { if (works && k > best) best = k })
  const BAR = 300
  const scale = $derived(BAR / Math.max(a, b))

  function cuts(n: number) {
    const xs: number[] = []
    if (k * scale < 2.5) return xs // too fine to draw each cut
    for (let x = k; x < n; x += k) xs.push(x)
    return xs
  }

  // ---------- 2. Euclid's squares ----------
  type Cut = { x: number; y: number; s: number; q: number; horiz: boolean }
  let rect = $state({ x: 0, y: 0, w: 0, h: 0 })
  let done: Cut[] = $state([])
  let finished = $state(false)
  let auto = $state(false)
  function resetEuclid() { rect = { x: 0, y: 0, w: a, h: b }; done = []; finished = false; auto = false }
  function nextCut() {
    if (finished) return
    const { x, y, w, h } = rect
    const s = Math.min(w, h)
    const q = Math.floor(Math.max(w, h) / s)
    const horiz = w >= h
    done = [...done, { x, y, s, q, horiz }]
    if (horiz) rect = { x: x + q * s, y, w: w - q * s, h }
    else rect = { x, y: y + q * s, w, h: h - q * s }
    if (rect.w === 0 || rect.h === 0) { finished = true; auto = false }
  }
  $effect(() => {
    if (!auto) return
    const id = setInterval(nextCut, 900)
    return () => clearInterval(id)
  })
  const E = 300
  const es = $derived(E / Math.max(a, b))
  const hcfFound = $derived(finished ? done[done.length - 1].s : null)
</script>

<h2>Clip cutter</h2>
<p>Reel <span class="a">A</span> has <strong class="a">{a}</strong> frames and reel <span class="b">B</span> has
  <strong class="b">{b}</strong>. Cut <em>both</em> into clips of the same length, with no frames wasted.
  What is the <strong>longest</strong> clip you can use?</p>

<div class="row">
  <span>Clip length</span>
  <button onclick={() => (k = Math.max(1, k - 1))}>−</button>
  <input type="text" inputmode="numeric" value={k} oninput={(e) => { const n = parseInt(e.currentTarget.value); if (n > 0) k = Math.min(n, Math.max(a, b)) }} style:width="{String(k).length + 1.6}ch" />
  <button onclick={() => (k = Math.min(Math.max(a, b), k + 1))}>+</button>
  <span class={works ? 'ok' : 'bad'}>{works ? '✓ no waste' : '✗ frames left over'}</span>
</div>

<svg viewBox="0 0 {BAR + 20} 92" width="100%">
  {#each [{ n: a, y: 10, c: 'var(--a)', left: leftA }, { n: b, y: 52, c: 'var(--b)', left: leftB }] as r}
    <rect x="10" y={r.y} width={r.n * scale} height="26" rx="3" fill={r.c} fill-opacity="0.25" stroke={r.c} />
    {#if r.left}<rect x={10 + (r.n - r.left) * scale} y={r.y} width={r.left * scale} height="26" fill="var(--bad)" fill-opacity="0.7" />{/if}
    {#each cuts(r.n) as x}<line x1={10 + x * scale} x2={10 + x * scale} y1={r.y - 3} y2={r.y + 29} stroke="var(--ink)" stroke-width="1.2" />{/each}
    <text x="14" y={r.y + 18} font-size="11" fill="var(--ink)">{Math.floor(r.n / k)} clips{r.left ? `, ${r.left} wasted` : ''}</text>
  {/each}
</svg>
<p class="muted">Longest no-waste clip you've found: <strong class="sync">{best || '—'}</strong>. Can you beat it?</p>

<h2 style="margin-top:1.2rem">Euclid's squares</h2>
<p>A frame {a} wide and {b} high. Keep cutting off the biggest squares you can. The square that finally fits
  exactly is the biggest tile that tiles the whole frame. It's the HCF.</p>
<div class="row">
  <button class="primary" onclick={nextCut} disabled={finished}>Next cut</button>
  <button onclick={() => (auto = !auto)} disabled={finished}>{auto ? 'Stop' : 'Auto'}</button>
  <button onclick={resetEuclid}>Reset</button>
</div>
<svg viewBox="-2 -2 {a * es + 4} {b * es + 4}" width="100%" style="max-height:340px;margin-top:0.5rem">
  <rect x="0" y="0" width={a * es} height={b * es} fill="none" stroke="#555" />
  {#each done as c, i}
    {@const last = finished && i === done.length - 1}
    {#if c.q <= 40}
      {#each Array(c.q) as _, j}
        <rect x={(c.horiz ? c.x + j * c.s : c.x) * es} y={(c.horiz ? c.y : c.y + j * c.s) * es} width={c.s * es} height={c.s * es}
          fill={last ? 'var(--sync)' : i % 2 ? 'var(--b)' : 'var(--a)'} fill-opacity={last ? 0.8 : 0.3} stroke="#0e0f13" stroke-width="1" />
      {/each}
    {:else}
      <rect x={c.x * es} y={c.y * es} width={(c.horiz ? c.q * c.s : c.s) * es} height={(c.horiz ? c.s : c.q * c.s) * es}
        fill={last ? 'var(--sync)' : i % 2 ? 'var(--b)' : 'var(--a)'} fill-opacity="0.3" />
    {/if}
  {/each}
</svg>
<ol class="steps">
  {#each done as c}
    <li>cut {c.q} square{c.q > 1 ? 's' : ''} of side {c.s}</li>
  {/each}
</ol>
{#if hcfFound}<p><strong class="sync">Fits exactly: squares of side {hcfFound}. HCF({a}, {b}) = {hcfFound}.</strong>
  Compare it with the clip cutter, and with the closest near-miss on the strip.</p>{/if}

<style>
  input[type='text'] { font: inherit; font-weight: 700; text-align: center; background: #11131a; color: var(--ink); border: 1px solid #3a3e4a; border-radius: 10px; min-height: 44px; }
  .ok { color: var(--ok); } .bad { color: var(--bad); }
  .steps { margin: 0.4rem 0; padding-left: 1.4rem; color: var(--muted); }
  button:disabled { opacity: 0.4; }
</style>
