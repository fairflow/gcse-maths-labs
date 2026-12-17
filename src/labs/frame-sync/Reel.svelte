<script lang="ts">
  import * as THREE from 'three'
  import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js'
  import { lcm } from '../../lib/maths'

  let { a, b }: { a: number; b: number } = $props()
  let perTurn = $state(0) // 0 = follow a
  const turn = $derived(perTurn || a)
  const L = $derived(lcm(a, b))
  const n = $derived(Math.min(4 * L, 400))

  let host: HTMLDivElement | undefined = $state()

  const COL = { a: 0xffd23f, b: 0x3fd0ff, sync: 0xff8a3d, plain: 0x50525c }
  const rise = 0.55 // height gained per turn

  let scene: THREE.Scene, camera: THREE.PerspectiveCamera, renderer: THREE.WebGLRenderer, controls: OrbitControls
  let group: THREE.Group

  $effect(() => {
    if (!host) return
    scene = new THREE.Scene()
    camera = new THREE.PerspectiveCamera(45, 1, 0.1, 200)
    renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true })
    renderer.setPixelRatio(Math.min(devicePixelRatio, 2))
    host.appendChild(renderer.domElement)
    controls = new OrbitControls(camera, renderer.domElement)
    controls.enableDamping = true
    controls.autoRotate = true
    controls.autoRotateSpeed = 1.2
    scene.add(new THREE.AmbientLight(0xffffff, 0.5))
    const sun = new THREE.DirectionalLight(0xffffff, 1.6)
    sun.position.set(4, 8, 6)
    scene.add(sun)
    group = new THREE.Group()
    scene.add(group)

    const resize = () => {
      const w = host!.clientWidth
      const h = Math.min(w, 460)
      renderer.setSize(w, h)
      camera.aspect = w / h
      camera.updateProjectionMatrix()
    }
    const ro = new ResizeObserver(resize)
    ro.observe(host)
    resize()

    let raf = 0
    const loop = () => {
      controls.update()
      renderer.render(scene, camera)
      raf = requestAnimationFrame(loop)
    }
    loop()
    controls.addEventListener('start', () => (controls.autoRotate = false))

    return () => {
      cancelAnimationFrame(raf)
      ro.disconnect()
      controls.dispose()
      renderer.dispose()
      renderer.domElement.remove()
    }
  })

  // Rebuild the beads whenever the numbers change
  $effect(() => {
    const t = turn, aa = a, bb = b, nn = n
    if (!group) return
    group.children.forEach((c) => (c as THREE.Mesh).geometry.dispose())
    group.clear()
    const big = new THREE.SphereGeometry(0.11, 16, 12)
    const small = new THREE.SphereGeometry(0.04, 8, 6)
    const mats = Object.fromEntries(Object.entries(COL).map(([k, c]) => [k, new THREE.MeshStandardMaterial({ color: c, emissive: k === 'plain' ? 0 : c, emissiveIntensity: 0.35 })]))
    const R = 1.4
    for (let f = 0; f <= nn; f++) {
      const isA = f % aa === 0, isB = f % bb === 0
      const kind = isA && isB ? 'sync' : isA ? 'a' : isB ? 'b' : 'plain'
      const m = new THREE.Mesh(kind === 'plain' ? small : big, mats[kind])
      const ang = (2 * Math.PI * f) / t
      m.position.set(R * Math.cos(ang), (rise * f) / t, R * Math.sin(ang))
      if (kind === 'sync') m.scale.setScalar(1.5)
      group.add(m)
    }
    const height = (rise * nn) / t
    group.position.y = -height / 2
    const d = Math.max(5, height * 1.4)
    camera?.position.set(d * 0.8, d * 0.35, d * 0.8)
    controls?.target.set(0, 0, 0)
  })
</script>

<p class="muted">
  The film strip wound onto a reel, <strong>{turn}</strong> frames per turn. Drag to spin it.
</p>
<div class="host" bind:this={host}></div>
<div class="row">
  <span class="muted">Frames per turn:</span>
  <button class:on={turn === a} onclick={() => (perTurn = a)}><span class="a">A = {a}</span></button>
  <button class:on={turn === b} onclick={() => (perTurn = b)}><span class="b">B = {b}</span></button>
  <button class:on={turn === L} onclick={() => (perTurn = L)}><span class="sync">? </span></button>
  <button onclick={() => (perTurn = Math.max(2, turn - 1))}>−</button>
  <button onclick={() => (perTurn = Math.min(120, turn + 1))}>+</button>
</div>
<p class="muted">
  With <span class="a">{a}</span> per turn, every <span class="a">A</span> flash stacks in one column. Watch where the
  <span class="b">B</span> flashes land. Can you find a number of frames per turn that stacks <em>every</em>
  <span class="sync">sync</span> into a single column? (The mystery button does it.)
</p>

<style>
  .host { width: 100%; touch-action: none; border-radius: 12px; overflow: hidden; background: radial-gradient(#1b1d26, #0e0f13); }
</style>
