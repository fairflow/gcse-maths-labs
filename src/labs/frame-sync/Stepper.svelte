<script lang="ts">
  let { label, value = $bindable(), min = 1, max = 999, cls = '' }: { label: string; value: number; min?: number; max?: number; cls?: string } = $props()
  const clamp = (n: number) => Math.max(min, Math.min(max, Math.round(n) || min))
  let text = $state(String(value))
  $effect(() => { text = String(value) })
  function commit() { value = clamp(Number(text)); text = String(value) }
</script>

<div class="stepper">
  <span class={cls}>{label}</span>
  <div class="row">
    <button aria-label="less" onclick={() => (value = clamp(value - 1))}>−</button>
    <input class={cls} type="text" inputmode="numeric" pattern="[0-9]*" style:width="{Math.max(2, String(text).length) + 1.6}ch" bind:value={text} onchange={commit} onkeydown={(e) => e.key === 'Enter' && commit()} />
    <button aria-label="more" onclick={() => (value = clamp(value + 1))}>+</button>
  </div>
  <input type="range" min={min} max="60" bind:value />
</div>

<style>
  .stepper { flex: 1 1 150px; }
  .stepper .row { flex-wrap: nowrap; gap: 0.35rem; }
  input[type='text'] { font: inherit; font-size: 1.4rem; font-weight: 700; text-align: center; background: #11131a; border: 1px solid #3a3e4a; border-radius: 10px; min-height: 44px; padding: 0 0.3em; }
  input.a { color: var(--a); } input.b { color: var(--b); }
</style>
