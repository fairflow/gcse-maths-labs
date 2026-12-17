<script lang="ts">
  let { label, value = $bindable(), min = 2, max = 30, cls = '' }: { label: string; value: number; min?: number; max?: number; cls?: string } = $props()
  const clamp = (n: number) => Math.max(min, Math.min(max, n))
</script>

<div class="stepper">
  <span class={cls}>{label}</span>
  <div class="row">
    <button aria-label="less" onclick={() => (value = clamp(value - 1))}>−</button>
    <strong class={cls}>{value}</strong>
    <button aria-label="more" onclick={() => (value = clamp(value + 1))}>+</button>
  </div>
  <input type="range" {min} {max} bind:value />
</div>

<style>
  .stepper { flex: 1 1 140px; }
  strong { font-size: 1.6rem; min-width: 2.2ch; text-align: center; }
</style>
