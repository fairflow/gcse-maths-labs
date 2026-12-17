<script lang="ts">
  import FrameSync from './labs/frame-sync/FrameSync.svelte'
  import Clapping from './labs/clapping/Clapping.svelte'

  const labs = [
    { id: 'frame-sync', title: 'Frame Sync', blurb: 'Two lights, two rhythms. When do they flash together?', topics: 'Primes · HCF · LCM', component: FrameSync },
    { id: 'clapping', title: 'Clapping Music', blurb: 'Steve Reich\'s phase piece: shift a rhythm until it comes back.', topics: 'Rotation · HCF · Averages', component: Clapping },
  ]

  let hash = $state(location.hash.slice(2))
  window.addEventListener('hashchange', () => (hash = location.hash.slice(2)))
  const parts = $derived(hash.split('/'))
  const current = $derived(labs.find((l) => l.id === parts[0]))
</script>

<main>
  {#if current}
    <a href="#/">← All labs</a>
    <current.component start={parts[1]} />
  {:else}
    <h1>Maths Labs</h1>
    <p class="muted">Short explorations for GCSE maths, built around film-making.</p>
    {#each labs as lab}
      <a class="card panel" href={'#/' + lab.id}>
        <h2>{lab.title}</h2>
        <p>{lab.blurb}</p>
        <p class="muted">{lab.topics}</p>
      </a>
    {/each}
  {/if}
</main>

<style>
  .card { display: block; text-decoration: none; color: inherit; }
  .card p { margin: 0.25rem 0; }
</style>
