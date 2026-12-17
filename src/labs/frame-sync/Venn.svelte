<script lang="ts">
  import { venn } from '../../lib/maths'
  let { a, b }: { a: number; b: number } = $props()
  const v = $derived(venn(a, b))
  const times = (xs: number[]) => (xs.length ? xs.join(' × ') : '1')
</script>

<p>Break both numbers into primes, like we did with big numbers in Mathematica.</p>
<p><span class="a">{a} = {times([...v.onlyA, ...v.shared].sort((x, y) => x - y))}</span><br />
   <span class="b">{b} = {times([...v.shared, ...v.onlyB].sort((x, y) => x - y))}</span></p>

<svg viewBox="0 0 320 190" width="100%" role="img" aria-label="Venn diagram of prime factors">
  <circle cx="120" cy="95" r="80" fill="var(--a)" fill-opacity="0.12" stroke="var(--a)" />
  <circle cx="200" cy="95" r="80" fill="var(--b)" fill-opacity="0.12" stroke="var(--b)" />
  <text x="70" y="22" fill="var(--a)" font-size="13">only in {a}</text>
  <text x="200" y="22" fill="var(--b)" font-size="13">only in {b}</text>
  <text x="160" y="182" fill="var(--sync)" font-size="12" text-anchor="middle">shared</text>
  {#each v.onlyA as p, i}<text x="80" y={80 + i * 22} text-anchor="middle" font-size="18" fill="var(--ink)">{p}</text>{/each}
  {#each v.shared as p, i}<text x="160" y={80 + i * 22} text-anchor="middle" font-size="18" fill="var(--sync)">{p}</text>{/each}
  {#each v.onlyB as p, i}<text x="240" y={80 + i * 22} text-anchor="middle" font-size="18" fill="var(--ink)">{p}</text>{/each}
</svg>

<div class="panel">
  <p><strong>HCF</strong> = multiply the middle = {times(v.shared)} = <strong class="sync">{v.hcf}</strong>
    <span class="muted"> (the biggest number that divides both)</span></p>
  <p><strong>LCM</strong> = multiply everything in the diagram = {times([...v.onlyA, ...v.shared, ...v.onlyB])} = <strong class="sync">{v.lcm}</strong>
    <span class="muted"> (the first frame where both lights flash)</span></p>
  <p class="muted">Check: HCF × LCM = {v.hcf} × {v.lcm} = {v.hcf * v.lcm} = {a} × {b}. Always! Why?</p>
</div>
