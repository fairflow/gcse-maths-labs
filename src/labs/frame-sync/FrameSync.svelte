<script lang="ts">
  import { untrack } from 'svelte'
  import Stepper from './Stepper.svelte'
  import Strip from './Strip.svelte'
  import Reel from './Reel.svelte'
  import Venn from './Venn.svelte'
  import ClipCutter from './ClipCutter.svelte'
  import { randomPair } from '../../lib/maths'
  import Challenge from './Challenge.svelte'
  import Exam from './Exam.svelte'

  let { start }: { start?: string } = $props()
  let a = $state(12)
  let b = $state(18)
  const tabs = ['Strip', 'Reel 3D', 'HCF', 'Primes', 'Challenge', 'Exam'] as const
  const slug: Record<string, (typeof tabs)[number]> = { strip: 'Strip', reel: 'Reel 3D', hcf: 'HCF', primes: 'Primes', challenge: 'Challenge', exam: 'Exam' }
  let tab = $state<(typeof tabs)[number]>(slug[untrack(() => start) ?? ''] ?? 'Strip')
</script>

<h1>Frame Sync</h1>
<p class="muted">Two lights on set flash in rhythm. Light <span class="a">A</span> every {a} frames, light
  <span class="b">B</span> every {b}. Both flash on frame 0. When do they flash <span class="sync">together</span> again?</p>

{#if tab !== 'Challenge' && tab !== 'Exam'}
  <div class="row panel">
    <Stepper label="Light A: every … frames" bind:value={a} cls="a" />
    <Stepper label="Light B: every … frames" bind:value={b} cls="b" />
    <button class="dice" onclick={() => ([a, b] = randomPair())}>🎲 Random</button>
  </div>
{/if}

<nav class="row">
  {#each tabs as t}<button class:on={tab === t} onclick={() => (tab = t)}>{t}</button>{/each}
</nav>

<section class="panel">
  {#if tab === 'Strip'}
    <Strip {a} {b} />
    <p class="muted">Try 12 and 18, then 8 and 23, then 20 and 30. When is the first sync just A × B, and when is it sooner? Keep an eye on the closest near-miss too.</p>
  {:else if tab === 'Reel 3D'}
    <Reel {a} {b} />
  {:else if tab === 'HCF'}
    <ClipCutter {a} {b} />
  {:else if tab === 'Primes'}
    <Venn {a} {b} />
  {:else if tab === 'Challenge'}
    <Challenge onTry={(x, y, t) => { a = x; b = y; tab = t }} />
  {:else}
    <Exam />
  {/if}
</section>

<style>
  nav { margin-top: 0.5rem; }
  .dice { align-self: center; }
</style>
