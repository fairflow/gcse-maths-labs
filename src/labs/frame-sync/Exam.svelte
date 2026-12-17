<script lang="ts">
  const qs = [
    {
      q: 'Two time-lapse cameras start together. Camera P takes a photo every 8 seconds; camera Q every 12 seconds. After how many seconds do they next take a photo at the same time?',
      a: 'LCM of 8 and 12. 8 = 2 × 2 × 2, 12 = 2 × 2 × 3, so LCM = 2 × 2 × 2 × 3 = 24 seconds.',
    },
    {
      q: '(a) Write 60 as a product of its prime factors. (b) Find the highest common factor (HCF) of 60 and 84. (c) Find the lowest common multiple (LCM) of 60 and 84.',
      a: '(a) 60 = 2² × 3 × 5. (b) 84 = 2² × 3 × 7, shared part 2² × 3 = 12. (c) 2² × 3 × 5 × 7 = 420.',
    },
    {
      q: 'Clapperboard stickers come in packs of 6. Battery packs hold 8. A crew wants exactly the same number of stickers and batteries. What is the smallest number of packs of each they can buy?',
      a: 'LCM of 6 and 8 is 24. So 24 ÷ 6 = 4 packs of stickers and 24 ÷ 8 = 3 packs of batteries.',
    },
  ]
  let shown = $state(qs.map(() => false))
</script>

<p class="muted">The same idea as it appears in the AQA Foundation papers.</p>
{#each qs as item, i}
  <div class="panel">
    <p><strong>{i + 1}.</strong> {item.q}</p>
    {#if shown[i]}<p class="sync">{item.a}</p>{:else}<button onclick={() => (shown[i] = true)}>Show answer</button>{/if}
  </div>
{/each}
