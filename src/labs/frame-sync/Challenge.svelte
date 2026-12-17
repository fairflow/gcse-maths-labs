<script lang="ts">
  import { challengePair, lcm, gcd, factorBag, venn } from '../../lib/maths'
  let { onTry }: { onTry: (a: number, b: number, tab: 'Strip' | 'HCF') => void } = $props()

  const KEY = 'frame-sync-best'
  type Kind = 'lcm' | 'hcf'
  const pick = (): Kind => (Math.random() < 0.5 ? 'lcm' : 'hcf')
  let kind = $state<Kind>(pick())
  let pair = $state(challengePair())
  let guess = $state('')
  let result = $state<'right' | 'wrong' | null>(null)
  let hints = $state(0)
  let streak = $state(0)
  let best = $state(Number(localStorage.getItem(KEY) ?? 0))

  const answer = $derived(kind === 'lcm' ? lcm(pair[0], pair[1]) : gcd(pair[0], pair[1]))
  const v = $derived(venn(pair[0], pair[1]))
  const big = $derived(Math.max(...pair))
  const small = $derived(Math.min(...pair))

  function check() {
    const g = parseInt(guess)
    if (!(g > 0)) return
    if (g === answer) {
      result = 'right'
      streak += 1
      if (streak > best) { best = streak; localStorage.setItem(KEY, String(best)) }
    } else {
      result = 'wrong'
      streak = 0
      hints = Math.min(3, hints + 1)
    }
  }
  function next() { pair = challengePair(); kind = pick(); guess = ''; result = null; hints = 0 }
</script>

{#if kind === 'lcm'}
  <p><span class="tag">LCM</span> Light A flashes every <strong class="a">{pair[0]}</strong> frames, light B every <strong class="b">{pair[1]}</strong>.
    Both flash on frame 0. <strong>On which frame do they next flash together?</strong></p>
{:else}
  <p><span class="tag">HCF</span> Reels of <strong class="a">{pair[0]}</strong> and <strong class="b">{pair[1]}</strong> frames are both cut into
    equal clips with nothing wasted. <strong>What is the longest clip possible?</strong></p>
{/if}

<div class="row">
  <input type="text" inputmode="numeric" bind:value={guess} onkeydown={(e) => e.key === 'Enter' && check()} placeholder={kind === 'lcm' ? 'frame' : 'clip length'} />
  <button class="primary" onclick={check}>Check</button>
  <button onclick={() => (hints = Math.min(3, hints + 1))}>Hint</button>
  <button onclick={next}>Skip</button>
</div>

{#if result === 'right'}
  <p style:color="var(--ok)"><strong>{kind === 'lcm' ? 'Sync!' : 'Clean cut!'}</strong> {answer} is the {kind.toUpperCase()} of {pair[0]} and {pair[1]}.</p>
  <div class="row"><button class="primary" onclick={next}>Next</button>
    <button onclick={() => onTry(pair[0], pair[1], kind === 'lcm' ? 'Strip' : 'HCF')}>See it in the lab</button></div>
{:else if result === 'wrong'}
  <p style:color="var(--bad)">Not quite. Have another go, or take a hint.</p>
{/if}

{#if kind === 'lcm'}
  {#if hints >= 1}<p class="muted">Hint 1: count in {big}s: {Array.from({ length: 6 }, (_, i) => big * (i + 1)).join(', ')}… which is also a multiple of {small}?</p>{/if}
{:else}
  {#if hints >= 1}<p class="muted">Hint 1: list the factors of {small}: {Array.from({ length: small }, (_, i) => i + 1).filter((d) => small % d === 0).join(', ')}. Which is the biggest that also divides {big}?</p>{/if}
{/if}
{#if hints >= 2}<p class="muted">Hint 2: {pair[0]} = {factorBag(pair[0]).join(' × ')}, &nbsp; {pair[1]} = {factorBag(pair[1]).join(' × ')}</p>{/if}
{#if hints >= 3}<p class="muted">Hint 3: shared primes {v.shared.join(' × ') || 'none'}; the rest {[...v.onlyA, ...v.onlyB].join(' × ')}.
  {kind === 'lcm' ? 'Multiply them all.' : 'Multiply just the shared ones.'}</p>{/if}

<p class="muted">Streak: <strong>{streak}</strong> · Best: <strong>{best}</strong></p>

<style>
  .tag { background: #2a2c35; border-radius: 6px; padding: 0.1em 0.45em; font-size: 0.8rem; color: var(--sync); }
  input[type='text'] { font: inherit; color: var(--ink); background: #11131a; border: 1px solid #3a3e4a; border-radius: 10px; padding: 0.5em; width: 7em; min-height: 44px; }
</style>
