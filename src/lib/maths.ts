// Number helpers shared by the labs. Mirrors spec/frame-sync.wl section 2.

export function gcd(a: number, b: number): number {
  while (b) [a, b] = [b, a % b]
  return Math.abs(a)
}

export function lcm(a: number, b: number): number {
  return (a / gcd(a, b)) * b
}

/** 12 -> [2, 2, 3] */
export function factorBag(n: number): number[] {
  const out: number[] = []
  let p = 2
  while (n > 1) {
    while (n % p === 0) {
      out.push(p)
      n /= p
    }
    p++
  }
  return out
}

function removeOnce(list: number[], items: number[]): number[] {
  const rest = [...list]
  for (const x of items) {
    const i = rest.indexOf(x)
    if (i >= 0) rest.splice(i, 1)
  }
  return rest
}

export interface Venn {
  onlyA: number[]
  shared: number[]
  onlyB: number[]
  hcf: number
  lcm: number
}

export function venn(a: number, b: number): Venn {
  const fa = factorBag(a)
  const fb = factorBag(b)
  const shared: number[] = []
  const rest = [...fb]
  for (const p of fa) {
    const i = rest.indexOf(p)
    if (i >= 0) {
      shared.push(p)
      rest.splice(i, 1)
    }
  }
  const onlyA = removeOnce(fa, shared)
  const onlyB = removeOnce(fb, shared)
  const prod = (xs: number[]) => xs.reduce((x, y) => x * y, 1)
  return { onlyA, shared, onlyB, hcf: prod(shared), lcm: prod([...onlyA, ...shared, ...onlyB]) }
}

/** A pair worth predicting: different, share a factor, LCM <= 120. Spec section 5. */
export function challengePair(rand = Math.random): [number, number] {
  for (;;) {
    const a = 4 + Math.floor(rand() * 27)
    const b = 4 + Math.floor(rand() * 27)
    if (a !== b && gcd(a, b) > 1 && lcm(a, b) <= 120) return a < b ? [a, b] : [b, a]
  }
}

/** Any pair for exploring: a mix of shared-factor pairs and coprime ones like (8, 23). */
export function randomPair(rand = Math.random): [number, number] {
  const r = (lo: number, hi: number) => lo + Math.floor(rand() * (hi - lo + 1))
  if (rand() < 0.6) {
    const g = r(2, 9)
    for (;;) {
      const x = r(1, 8), y = r(1, 8)
      if (x !== y && gcd(x, y) === 1) return [g * x, g * y]
    }
  }
  for (;;) {
    const x = r(3, 40), y = r(3, 40)
    if (x !== y) return [x, y]
  }
}
