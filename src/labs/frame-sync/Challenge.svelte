<script lang="ts">
  import { challengePair, lcm, factorBag, venn } from '../../lib/maths'
  let { onTry }: { onTry: (a: number, b: number) => void } = $props()

  const KEY = 'frame-sync-best'
  let pair = $state(challengePair())
  let guess = $state<number | null>(null)
  let result = $state<'right' | 'wrong' | null>(null)
  let hints = $state(0)
  let streak = $state(0)
  let best = $state(Number(localStorage.getItem(KEY) ?? 0))

  const answer = $derived(lcm(pair[0], pair[1]))
  const big = $derived(Math.max(...pair))
  const v = $derived(venn(pair[0], pair[1]))

  function check() {
    if (guess == null) return
    if (guess === answer) {
      result = 'right'
      streak += 1
      if (streak > best) { best = streak; localStorage.setItem(KEY, String(best)) }
    } else {
      result = 'wrong'
      streak = 0
      hints = Math.min(3, hints + 1)
    }
  }
  function next() { pair = challengePair(); guess = null; result = null; hints = 0 }
</script>

<p>Light A flashes every <strong class="a">{pair[0]}</strong> frames, light B every <strong class="b">{pair[1]}</strong>.
  Both flash on frame 0. <strong>On which frame do they next flash together?</strong></p>

<div class="row">
  <input type="number" inputmode="numeric" bind:value={guess} onkeydown={(e) => e.key === 'Enter' && check()} placeholder="frame" />
  <button class="primary" onclick={check}>Check</button>
  <button onclick={() => (hints = Math.min(3, hints + 1))}>Hint</button>
</div>

{#if result === 'right'}
  <p style:color="var(--ok)"><strong>Sync!</strong> Frame {answer} is the LCM of {pair[0]} and {pair[1]}.</p>
  <div class="row"><button class="primary" onclick={next}>Next pair</button><button onclick={() => onTry(pair[0], pair[1])}>Watch it on the strip</button></div>
{:else if result === 'wrong'}
  <p style:color="var(--bad)">Not quite. {guess != null && guess % pair[0] === 0 && guess % pair[1] === 0 ? 'Both lights do flash then, but is it the first time?' : `Does ${guess} appear in both lights' patterns?`}</p>
{/if}

{#if hints >= 1}<p class="muted">Hint 1: count in {big}s: {Array.from({ length: 6 }, (_, i) => big * (i + 1)).join(', ')}… which of these is also in the other light's pattern?</p>{/if}
{#if hints >= 2}<p class="muted">Hint 2: {pair[0]} = {factorBag(pair[0]).join(' × ')}, &nbsp; {pair[1]} = {factorBag(pair[1]).join(' × ')}</p>{/if}
{#if hints >= 3}<p class="muted">Hint 3: shared primes {v.shared.join(' × ')}; the others {[...v.onlyA, ...v.onlyB].join(' × ')}. Multiply them all.</p>{/if}

<p class="muted">Streak: <strong>{streak}</strong> · Best: <strong>{best}</strong></p>
