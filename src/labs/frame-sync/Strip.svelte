<script lang="ts">
  import { lcm } from '../../lib/maths'
  let { a, b }: { a: number; b: number } = $props()

  const W = 30 // px per frame cell
  const n = $derived(Math.min(3 * lcm(a, b), 150))
  const frames = $derived(Array.from({ length: n + 1 }, (_, f) => f))

  let fps = $state(6)
  let playing = $state(false)
  let head = $state(0)
  let scroller: HTMLDivElement | undefined = $state()

  const isA = (f: number) => f % a === 0
  const isB = (f: number) => f % b === 0

  $effect(() => {
    // reset when the rhythm changes
    a; b
    head = 0
    playing = false
  })

  $effect(() => {
    if (!playing) return
    const id = setInterval(() => {
      if (head >= n) { playing = false; return }
      head += 1
      scroller?.scrollTo({ left: head * W - (scroller.clientWidth / 2), behavior: 'smooth' })
    }, 1000 / fps)
    return () => clearInterval(id)
  })

  function play() {
    if (head >= n) head = 0
    playing = !playing
  }
</script>

<div class="lights">
  <div class="lamp" style:--c="var(--a)" class:lit={isA(head)}>A</div>
  <div class="frame">frame <strong>{head}</strong>{#if head === 0} <span class="muted">· start</span>{:else if isA(head) && isB(head)} <span class="sync">· SYNC!</span>{/if}</div>
  <div class="lamp" style:--c="var(--b)" class:lit={isB(head)}>B</div>
</div>

<div class="scroller" bind:this={scroller}>
  <svg width={(n + 1) * W} height="86" role="img" aria-label="film strip">
    {#each frames as f}
      {@const s = isA(f) && isB(f)}
      <g transform="translate({f * W},0)" onclick={() => (head = f)} role="button" tabindex="-1" onkeydown={() => {}}>
        <rect x="2" y="8" width={W - 4} height="56" rx="3" fill={f === head ? '#3a3f52' : '#1d1f27'} stroke={s ? 'var(--sync)' : '#444'} stroke-width={s ? 3 : 1} />
        <rect x="4" y="2" width="5" height="4" fill="#444" /><rect x={W - 9} y="2" width="5" height="4" fill="#444" />
        {#if isA(f)}<circle cx={W / 2} cy="24" r="7" fill="var(--a)" />{/if}
        {#if isB(f)}<circle cx={W / 2} cy="48" r="7" fill="var(--b)" />{/if}
        <text x={W / 2} y="80" text-anchor="middle" font-size="10" fill={s ? 'var(--sync)' : '#888'}>{f}</text>
      </g>
    {/each}
  </svg>
</div>

<div class="row">
  <button class="primary" onclick={play}>{playing ? 'Pause' : head >= n ? 'Replay' : 'Play'}</button>
  <button onclick={() => { playing = false; head = 0; scroller?.scrollTo({ left: 0 }) }}>Rewind</button>
  <span class="muted">Speed</span>
  {#each [3, 6, 12, 24] as s}
    <button class:on={fps === s} onclick={() => (fps = s)}>{s === 24 ? 'real 24 fps' : s + ' fps'}</button>
  {/each}
</div>

<style>
  .lights { display: flex; justify-content: space-between; align-items: center; margin: 0.5rem 0; }
  .lamp {
    width: 64px; height: 64px; border-radius: 50%; display: grid; place-items: center;
    font-weight: 700; color: #111; background: #2a2c35; transition: background 60ms, box-shadow 60ms;
  }
  .lamp.lit { background: var(--c); box-shadow: 0 0 28px 6px var(--c); }
  .frame { font-size: 1.2rem; text-align: center; }
  .scroller { overflow-x: auto; -webkit-overflow-scrolling: touch; margin: 0.5rem 0; }
  svg { display: block; }
  g { cursor: pointer; }
</style>
