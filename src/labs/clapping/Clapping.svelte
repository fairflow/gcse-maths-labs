<script lang="ts">
  // Steve Reich, Clapping Music (1972), as a maths lab.
  // The follower itself (tap-to-sync, built from Lean) lives in fairflow/AI and is
  // copied in at build time: see scripts/vendor-clapping.mjs. This page adds the maths.
  // Spec: spec/clapping.wl
  import { untrack } from 'svelte'
  let { start }: { start?: string } = $props()
  const tabs = ['Listen', 'Shift', 'Stats'] as const
  const slug: Record<string, (typeof tabs)[number]> = { listen: 'Listen', shift: 'Shift', stats: 'Stats' }
  let tab = $state<(typeof tabs)[number]>(slug[untrack(() => start) ?? ''] ?? 'Listen')

  const REICH = 'XXX.XX.X.XX.'
  let bar = $state(REICH.split('').map((c) => c === 'X'))
  let shift = $state(1)

  // live simulation: one section per step, nothing worked out ahead
  let section = $state(0)
  let offset = $state(0) // how far player 2 has moved
  let overlaps = $state<number[]>([])
  let back = $state<number | null>(null)
  let auto = $state(false)

  const n = $derived(bar.length)
  const rot = (k: number) => bar.map((_, i) => bar[(i + k) % n])
  const p2 = $derived(rot(offset))
  const together = $derived(bar.filter((x, i) => x && p2[i]).length)
  const claps = $derived(bar.filter(Boolean).length)

  function reset() { section = 0; offset = 0; overlaps = [together0()]; back = null; auto = false }
  function together0() { return bar.filter(Boolean).length }
  $effect(() => { bar.join(); shift; untrack(reset) })

  function nextSection() {
    if (back != null) return
    section += 1
    offset = (offset + shift) % n
    const same = rot(offset).every((x, i) => x === bar[i])
    overlaps = [...overlaps, rot(offset).filter((x, i) => x && bar[i]).length]
    if (same) { back = section; auto = false }
  }
  $effect(() => {
    if (!auto) return
    const id = setInterval(nextSection, 700)
    return () => clearInterval(id)
  })

  function toggle(i: number) { bar[i] = !bar[i] }
  function setLen(m: number) {
    m = Math.max(2, Math.min(24, m))
    bar = Array.from({ length: m }, (_, i) => bar[i] ?? false)
  }

  // stats of the together-counts found so far (sections before the return)
  const data = $derived(back != null ? overlaps.slice(0, back) : overlaps)
  const mean = $derived(data.reduce((s, x) => s + x, 0) / Math.max(1, data.length))
  const sorted = $derived([...data].sort((x, y) => x - y))
  const median = $derived(sorted.length ? (sorted[(sorted.length - 1) >> 1] + sorted[sorted.length >> 1]) / 2 : 0)
  const mode = $derived.by(() => {
    const c = new Map<number, number>(); data.forEach((x) => c.set(x, (c.get(x) ?? 0) + 1))
    const top = Math.max(0, ...c.values()); return [...c].filter(([, v]) => v === top).map(([k]) => k).sort((x, y) => x - y)
  })
</script>

<h1>Clapping Music</h1>
<p class="muted">Steve Reich, 1972. Two people clap the same 12-beat bar. Every few bars the second clapper jumps
  one beat ahead, until, twelve jumps later, they are back together. It's the Frame Sync idea, made into music.</p>

<nav class="row">{#each tabs as t}<button class:on={tab === t} onclick={() => (tab = t)}>{t}</button>{/each}</nav>

{#if tab === 'Listen'}
  <section class="panel">
    <p>Play a recording, then tap along to lock the picture to it. <a href="./clapping/index.html" target="_blank" rel="noopener">Open full screen ↗</a></p>
    <iframe src="./clapping/index.html" title="Clapping Music follower" loading="lazy"></iframe>
  </section>
{:else}
  <section class="panel">
    <h2>The bar</h2>
    <p class="muted">Tap beats to change the pattern. Reich's is <code>{REICH}</code>.</p>
    <div class="lane" style:--n={n}>
      {#each bar as on, i}<button class="beat p1" class:clap={on} onclick={() => toggle(i)} aria-label="beat {i + 1}"><i></i></button>{/each}
    </div>
    <div class="lane" style:--n={n}>
      {#each p2 as on, i}<div class="beat p2" class:clap={on} class:both={on && bar[i]}><i></i></div>{/each}
    </div>
    <div class="row" style="margin-top:0.5rem">
      <span class="muted">Beats</span>
      <button onclick={() => setLen(n - 1)}>−</button><strong>{n}</strong><button onclick={() => setLen(n + 1)}>+</button>
      <span class="muted">Shift each time</span>
      <button onclick={() => (shift = Math.max(1, shift - 1))}>−</button><strong>{shift}</strong><button onclick={() => (shift = Math.min(n - 1, shift + 1))}>+</button>
      <button onclick={() => (bar = REICH.split('').map((c) => c === 'X'))}>Reich's bar</button>
    </div>
  </section>

  <section class="panel">
    <div class="row">
      <button class="primary" onclick={nextSection} disabled={back != null}>Next section</button>
      <button onclick={() => (auto = !auto)} disabled={back != null}>{auto ? 'Stop' : 'Auto'}</button>
      <button onclick={reset}>Back to unison</button>
    </div>
    <p>Section <strong>{section + 1}</strong>: clapper 2 is <strong>{offset}</strong> beat{offset === 1 ? '' : 's'} ahead.
      Claps together: <strong class="sync">{together}</strong> of {claps}.</p>
    {#if back != null}
      <p class="sync"><strong>Back in unison after {back} shift{back === 1 ? '' : 's'}</strong> ({back * shift} beats moved in all).</p>
    {/if}

    {#if tab === 'Shift'}
      <p class="muted">Questions to try:</p>
      <ul class="muted">
        <li>With Reich's bar and a shift of 1, how many shifts until unison? What about a shift of 2, 3, 4, 5?</li>
        <li>Predict before pressing Auto. How do the beats ({n}) and the shift connect to the answer? (Look back at HCF in Frame Sync.)</li>
        <li>Make a bar that comes back into unison <em>early</em>, even with a shift of 1. What's special about it? Why did Reich avoid that?</li>
      </ul>
    {:else}
      <h2 style="margin-top:0.8rem">How many claps land together?</h2>
      <svg viewBox="0 0 {Math.max(n, data.length) * 22 + 10} 120" width="100%" style="max-height:160px">
        {#each data as v, i}
          <rect x={5 + i * 22} y={105 - (v / Math.max(1, claps)) * 90} width="16" height={(v / Math.max(1, claps)) * 90} rx="2" fill="var(--sync)" fill-opacity={i === data.length - 1 ? 1 : 0.55} />
          <text x={13 + i * 22} y="117" font-size="8" text-anchor="middle" fill="#888">{i + 1}</text>
          <text x={13 + i * 22} y={100 - (v / Math.max(1, claps)) * 90} font-size="8" text-anchor="middle" fill="var(--ink)">{v}</text>
        {/each}
      </svg>
      <p>Mean <strong>{mean.toFixed(2)}</strong> · median <strong>{median}</strong> · mode <strong>{mode.join(', ')}</strong>
        · range <strong>{sorted.length ? sorted[sorted.length - 1] - sorted[0] : 0}</strong>
        <span class="muted">({data.length} section{data.length === 1 ? '' : 's'} so far)</span></p>
      <p class="muted">Step through a whole cycle. Which section has the fewest claps together? Is the mean a whole number? Can you explain
        why the mean is {claps} × {claps} ÷ {n} when the shift is 1? (Hint: each of clapper 1's claps meets each of clapper 2's exactly once.)</p>
    {/if}
  </section>
{/if}

<style>
  nav { margin: 0.5rem 0; }
  iframe { width: 100%; height: 78vh; min-height: 620px; border: 0; border-radius: 12px; background: #0f1514; }
  .lane { display: grid; grid-template-columns: repeat(var(--n), 1fr); gap: 3px; margin: 4px 0; }
  .beat { aspect-ratio: 1; min-height: 0; padding: 0; border-radius: 6px; display: grid; place-items: center; background: #1d1f27; border: 1px solid #2c2f3a; }
  .beat i { display: block; width: 22%; aspect-ratio: 1; border-radius: 50%; background: #444; }
  .beat.clap i { width: 64%; }
  .p1.clap i { background: var(--a); }
  .p2.clap i { background: var(--b); }
  .p2.both { border-color: var(--sync); }
  button:disabled { opacity: 0.4; }
  code { color: var(--a); }
</style>
