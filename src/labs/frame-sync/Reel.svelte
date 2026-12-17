<script lang="ts">
  // The film strip wound onto a reel, grown one frame at a time as it plays.
  // Nothing is precomputed: each bead is placed when its frame arrives.
  // Spec: spec/frame-sync.wl section 4.
  import * as THREE from 'three'
  import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js'

  let { a, b }: { a: number; b: number } = $props()
  let perTurn = $state(0) // 0 = follow a
  const turn = $derived(perTurn || a)

  let host: HTMLDivElement | undefined = $state()
  let head = $state(0)
  let fps = $state(24)
  let playing = $state(true)

  const CAP = 4000 // beads kept on screen; older ones recycle
  const R = 1.4
  const rise = 0.45 // height per turn
  const COL = { a: new THREE.Color(0xffd23f), b: new THREE.Color(0x3fd0ff), sync: new THREE.Color(0xff8a3d), plain: new THREE.Color(0x50525c) }

  let renderer: THREE.WebGLRenderer, camera: THREE.PerspectiveCamera, controls: OrbitControls
  let beads: THREE.InstancedMesh
  const m4 = new THREE.Matrix4(), q = new THREE.Quaternion(), pos = new THREE.Vector3(), scl = new THREE.Vector3()

  function place(f: number) {
    const isA = f % a === 0, isB = f % b === 0
    const kind = isA && isB ? 'sync' : isA ? 'a' : isB ? 'b' : 'plain'
    const ang = (2 * Math.PI * f) / turn
    pos.set(R * Math.cos(ang), (rise * f) / turn, R * Math.sin(ang))
    scl.setScalar(kind === 'sync' ? 1.6 : kind === 'plain' ? 0.35 : 1)
    m4.compose(pos, q, scl)
    const slot = f % CAP
    beads.setMatrixAt(slot, m4)
    beads.setColorAt(slot, COL[kind])
    beads.count = Math.min(CAP, Math.max(beads.count, slot + 1))
    beads.instanceMatrix.needsUpdate = true
    if (beads.instanceColor) beads.instanceColor.needsUpdate = true
  }

  /** Re-lay the beads already on the reel (when frames-per-turn changes). */
  function relayout() {
    if (!beads) return
    beads.count = 0
    for (let f = Math.max(0, head - CAP + 1); f <= head; f++) place(f)
  }

  $effect(() => {
    if (!host) return
    const scene = new THREE.Scene()
    camera = new THREE.PerspectiveCamera(45, 1, 0.1, 500)
    renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true })
    renderer.setPixelRatio(Math.min(devicePixelRatio, 2))
    host.appendChild(renderer.domElement)
    controls = new OrbitControls(camera, renderer.domElement)
    controls.enableDamping = true
    controls.autoRotate = true
    controls.autoRotateSpeed = 1
    controls.addEventListener('start', () => (controls.autoRotate = false))
    scene.add(new THREE.AmbientLight(0xffffff, 0.6))
    const sun = new THREE.DirectionalLight(0xffffff, 1.5)
    sun.position.set(4, 8, 6)
    scene.add(sun)
    beads = new THREE.InstancedMesh(new THREE.SphereGeometry(0.1, 14, 10), new THREE.MeshStandardMaterial({ roughness: 0.4 }), CAP)
    beads.count = 0
    beads.frustumCulled = false
    scene.add(beads)
    place(0)
    camera.position.set(6, 3, 6)

    const resize = () => {
      const w = host!.clientWidth, h = Math.min(w, 460)
      renderer.setSize(w, h); camera.aspect = w / h; camera.updateProjectionMatrix()
    }
    const ro = new ResizeObserver(resize); ro.observe(host); resize()

    let raf = 0, last = performance.now(), acc = 0
    const loop = (t: number) => {
      if (playing) {
        acc += ((t - last) / 1000) * fps
        while (acc >= 1) { head += 1; place(head); acc -= 1 }
      }
      last = t
      // follow the top of the reel
      const y = (rise * head) / turn
      const dy = y - controls.target.y
      controls.target.y += dy * 0.05
      camera.position.y += dy * 0.05
      controls.update()
      renderer.render(scene, camera)
      raf = requestAnimationFrame(loop)
    }
    raf = requestAnimationFrame(loop)
    return () => { cancelAnimationFrame(raf); ro.disconnect(); controls.dispose(); renderer.dispose(); renderer.domElement.remove() }
  })

  // new numbers: start a fresh reel
  $effect(() => { a; b; if (!beads) return; head = 0; beads.count = 0; place(0); controls.target.set(0, 0, 0); camera.position.set(6, 3, 6) })
  // new frames per turn: re-wind what's there
  $effect(() => { turn; relayout() })
</script>

<p class="muted">The strip winds onto a reel, <strong>{turn}</strong> frames per turn, one frame at a time. Drag to spin, pinch to zoom.</p>
<div class="host" bind:this={host}></div>
<div class="row">
  <button class="primary" onclick={() => (playing = !playing)}>{playing ? 'Pause' : 'Play'}</button>
  <span>frame <strong>{head}</strong></span>
  {#each [6, 24, 96] as s}<button class:on={fps === s} onclick={() => (fps = s)}>{s} fps</button>{/each}
</div>
<div class="row" style="margin-top:0.4rem">
  <span class="muted">Frames per turn:</span>
  <button class:on={turn === a} onclick={() => (perTurn = a)}><span class="a">A = {a}</span></button>
  <button class:on={turn === b} onclick={() => (perTurn = b)}><span class="b">B = {b}</span></button>
  <button onclick={() => (perTurn = Math.max(1, turn - 1))}>−</button>
  <button onclick={() => (perTurn = turn + 1)}>+</button>
</div>
<p class="muted">
  With <span class="a">{a}</span> per turn, every <span class="a">A</span> flash stacks in one column. Where do the
  <span class="b">B</span> flashes land? Hunt for a number of frames per turn that stacks <em>every</em>
  <span class="sync">sync</span> in one column. Is there a smaller one that also works?
</p>

<style>
  .host { width: 100%; touch-action: none; border-radius: 12px; overflow: hidden; background: radial-gradient(#1b1d26, #0e0f13); }
</style>
