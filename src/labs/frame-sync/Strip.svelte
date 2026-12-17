<script lang="ts">
  // Endless film strip. Nothing is worked out in advance: frames are drawn
  // around the playhead as it moves, and flashes, syncs and near-misses are
  // spotted as they happen. Spec: spec/frame-sync.wl section 3.
  let { a, b }: { a: number; b: number } = $props()

  const W = 30 // px per frame cell
  let width = $state(360)
  let head = $state(0)
  let fps = $state(6)
  let playing = $state(false)

  // live discoveries
  let lastA = $state(0), lastB = $state(0)
  let flashesA = $state(1), flashesB = $state(1)
  let syncs = $state<number[]>([])
  let nearMiss = $state<{ gap: number; at: number } | null>(null)
  let listN = $state<number>(6) // how many syncs to list (0 = all)
  let stopAfter = $state('')     // pause automatically after this many syncs

  const isA = (f: number) => f >= 0 && f % a === 0
  const isB = (f: number) => f >= 0 && f % b === 0

  function reset() {
    head = 0; lastA = 0; lastB = 0; flashesA = 1; flashesB = 1
    syncs = []; nearMiss = null
  }
  $effect(() => { a; b; reset(); playing = false })

  /** Advance one frame and notice what happens there. */
  function step() {
    head += 1
    const fa = isA(head), fb = isB(head)
    if (fa) { flashesA += 1; lastA = head }
    if (fb) { flashesB += 1; lastB = head }
    if (fa && fb) {
      syncs = [...syncs, head]
      if (Number(stopAfter) > 0 && syncs.length >= Number(stopAfter)) playing = false
    }
    else if (fa || fb) {
      const gap = fa ? head - lastB : head - lastA
      if (!nearMiss || gap < nearMiss.gap) nearMiss = { gap, at: head }
    }
  }

  $effect(() => {
    if (!playing) return
    let raf = 0, last = performance.now(), acc = 0
    const loop = (t: number) => {
      acc += ((t - last) / 1000) * fps
      last = t
      while (acc >= 1) { step(); acc -= 1 }
      raf = requestAnimationFrame(loop)
    }
    raf = requestAnimationFrame(loop)
    return () => cancelAnimationFrame(raf)
  })

  // only the frames on screen
  const span = $derived(Math.ceil(width / W / 2) + 1)
  const visible = $derived(Array.from({ length: 2 * span + 1 }, (_, i) => head - span + i))
  const offset = $derived(width / 2 - (span + 0.5) * W)

  // drag to scrub (forward only counts discoveries; backwards just looks)
  let dragX: number | null = null
  let view = $state(0) // extra look-back while paused
  function down(e: PointerEvent) { dragX = e.clientX; (e.target as Element).setPointerCapture?.(e.pointerId) }
  function move(e: PointerEvent) {
    if (dragX == null) return
    const d = Math.trunc((dragX - e.clientX) / W)
    if (d > 0) { for (let i = 0; i < d; i++) step(); dragX -= d * W }
    if (d < 0) { view = Math.max(-head, view + d); dragX -= d * W }
  }
  function up() { dragX = null; view = 0 }
  const shown = $derived(view ? visible.map((f) => f + view) : visible)
</script>

<div class="lights">
  <div class="lamp" style:--c="var(--a)" class:lit={isA(head)}>A</div>
  <div class="frame">frame <strong>{head}</strong><br />
    {#if head === 0}<span class="muted">start</span>{:else if isA(head) && isB(head)}<span class="sync">SYNC!</span>{:else}&nbsp;{/if}</div>
  <div class="lamp" style:--c="var(--b)" class:lit={isB(head)}>B</div>
</div>

<div class="strip" bind:clientWidth={width} onpointerdown={down} onpointermove={move} onpointerup={up} onpointercancel={up} role="slider" aria-valuenow={head} tabindex="0">
  <svg width="100%" height="86">
    <g transform="translate({offset},0)">
      {#each shown as f, i (f)}
        {#if f >= 0}
          {@const s = isA(f) && isB(f)}
          <g transform="translate({i * W},0)">
            <rect x="2" y="8" width={W - 4} height="56" rx="3" fill={f === head ? '#3a3f52' : '#1d1f27'} stroke={s ? 'var(--sync)' : '#444'} stroke-width={s ? 3 : 1} />
            <rect x="4" y="2" width="5" height="4" fill="#444" /><rect x={W - 9} y="2" width="5" height="4" fill="#444" />
            {#if isA(f)}<circle cx={W / 2} cy="24" r="7" fill="var(--a)" />{/if}
            {#if isB(f)}<circle cx={W / 2} cy="48" r="7" fill="var(--b)" />{/if}
            <text x={W / 2} y="80" text-anchor="middle" font-size="9" fill={s ? 'var(--sync)' : '#888'}>{f}</text>
          </g>
        {/if}
      {/each}
    </g>
    <line x1={width / 2} x2={width / 2} y1="0" y2="68" stroke="var(--sync)" stroke-width="1" stroke-dasharray="2 3" />
  </svg>
</div>
<p class="muted small">Drag the strip left to wind on, right to look back.</p>

<div class="row">
  <button class="primary" onclick={() => (playing = !playing)}>{playing ? 'Pause' : 'Play'}</button>
  <button onclick={() => { playing = false; reset() }}>Rewind</button>
  <button onclick={step}>+1 frame</button>
</div>
<div class="row speeds">
  <span class="muted">Speed</span>
  {#each [3, 6, 24, 96] as s}
    <button class:on={fps === s} onclick={() => (fps = s)}>{s === 24 ? '24 (real)' : s === 96 ? '96 (fast)' : s}</button>
  {/each}
</div>

<div class="log">
  <div><span class="a">A</span> flashes: {flashesA} &nbsp; <span class="b">B</span> flashes: {flashesB}</div>
  <div><span class="sync">Syncs found ({syncs.length}):</span>
    {#if syncs.length}{listN && syncs.length > listN ? '… ' : ''}{(listN ? syncs.slice(-listN) : syncs).join(', ')}{:else}none yet, keep winding{/if}</div>
  <div class="row small-row"><span class="muted">List</span>
    {#each [3, 6, 12, 0] as k}<button class:on={listN === k} onclick={() => (listN = k)}>{k || 'all'}</button>{/each}
    <span class="muted">or stop after</span>
    <input type="text" inputmode="numeric" placeholder="∞" bind:value={stopAfter} style:width="{Math.max(2, String(stopAfter).length) + 1.6}ch" />
    <span class="muted">syncs</span></div>
  <div><strong>Closest near-miss:</strong> {nearMiss ? `${nearMiss.gap} frame${nearMiss.gap === 1 ? '' : 's'} apart (at frame ${nearMiss.at})` : '—'}</div>
</div>

<style>
  .lights { display: flex; justify-content: space-between; align-items: center; margin: 0.5rem 0; }
  .lamp { width: 64px; height: 64px; border-radius: 50%; display: grid; place-items: center; font-weight: 700; color: #111; background: #2a2c35; transition: background 40ms, box-shadow 40ms; }
  .lamp.lit { background: var(--c); box-shadow: 0 0 28px 6px var(--c); }
  .frame { font-size: 1.2rem; text-align: center; }
  .strip { overflow: hidden; touch-action: pan-y; cursor: grab; user-select: none; }
  svg { display: block; }
  .small { font-size: 0.85rem; margin: 0.2rem 0 0.6rem; }
  .speeds { margin-top: 0.4rem; }
  .log { margin-top: 0.8rem; line-height: 1.7; }
  .small-row button { min-height: 36px; padding: 0.3em 0.7em; }
  .small-row input { font: inherit; color: var(--ink); background: #11131a; border: 1px solid #3a3e4a; border-radius: 10px; min-height: 36px; text-align: center; }
</style>
