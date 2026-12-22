// Tokyo Night space - animated pixel-art nebula, ringed planet and black hole.
// Übersicht desktop widget. Everything is drawn into a low-resolution
// canvas that is upscaled with nearest-neighbour filtering.

const PALETTE = {
  bg: "#16161e",
  purple: "#bb9af7",
  blue: "#7aa2f7",
  cyan: "#7dcfff",
  pink: "#f7768e",
  yellow: "#e0af68",
  white: "#c0caf5",
};

export const refreshFrequency = false;

export const className = `
  top: 0;
  left: 0;
  width: 100vw;
  height: 100vh;
  pointer-events: none;
  z-index: 0;
  canvas {
    width: 100vw;
    height: 100vh;
    display: block;
    image-rendering: pixelated;
  }
`;

const PIXEL = 6; // each logical pixel is PIXEL device pixels
const FPS = 15; // retro framerate
const FRAME_MS = 1000 / FPS;

const rand = (min, max) => min + Math.random() * (max - min);
const pick = (arr) => arr[(Math.random() * arr.length) | 0];

function hexToRgba(hex, alpha) {
  const n = parseInt(hex.slice(1), 16);
  return `rgba(${(n >> 16) & 255},${(n >> 8) & 255},${n & 255},${alpha})`;
}

function makeNebula(w, h) {
  const colors = [PALETTE.purple, PALETTE.blue, PALETTE.cyan, PALETTE.pink, PALETTE.blue, PALETTE.purple];
  return Array.from({ length: 6 }, (_, i) => ({
    x: rand(0.1, 0.9) * w,
    y: rand(0.1, 0.9) * h,
    radius: rand(0.07, 0.19) * Math.min(w, h),
    color: colors[i % colors.length],
    speed: rand(0.02, 0.06),
    phase: rand(0, Math.PI * 2),
    points: Array.from({ length: 180 }, () => {
      const a = Math.random() * Math.PI * 2;
      const r = Math.pow(Math.random(), 2);
      return { ox: Math.cos(a) * r, oy: Math.sin(a) * r * 0.6, s: Math.random() };
    }),
  }));
}

function makeStars(w, h) {
  const colors = [PALETTE.white, PALETTE.white, PALETTE.white, PALETTE.cyan, PALETTE.purple, PALETTE.yellow];
  const layers = [
    { density: 2600, speed: 0.6, big: false },
    { density: 2200, speed: 1.4, big: false },
    { density: 4200, speed: 2.6, big: true },
  ];
  return layers.flatMap((layer) =>
    Array.from({ length: Math.max(8, Math.round((w * h) / layer.density)) }, () => ({
      x: Math.random() * w,
      y: Math.random() * h,
      base: rand(0.12, 0.6),
      amp: rand(0.1, 0.3),
      twinkle: rand(0.5, 2.0),
      phase: rand(0, Math.PI * 2),
      speed: layer.speed,
      color: pick(colors),
      big: layer.big && Math.random() < 0.2,
    })),
  );
}

function makePlanet(w, h) {
  return {
    x: w * 0.16,
    y: h * 0.74,
    r: Math.max(3, Math.round(Math.min(w, h) * 0.05)),
  };
}

function makeBlackHole(w, h) {
  return {
    cx: w * 0.74,
    cy: h * 0.56,
    r: Math.max(4, Math.round(Math.min(w, h) * 0.055)),
    disk: Array.from({ length: 320 }, () => ({
      angle: rand(0, Math.PI * 2),
      radius: rand(1.4, 3.6),
      speed: rand(0.25, 0.65),
      size: Math.random() < 0.15 ? 2 : 1,
    })),
  };
}

function drawNebula(ctx, blobs, time) {
  ctx.globalCompositeOperation = "lighter";
  for (const b of blobs) {
    const wx = Math.sin(time * b.speed + b.phase) * b.radius * 0.4;
    const wy = Math.cos(time * b.speed * 0.8 + b.phase) * b.radius * 0.3;
    for (const p of b.points) {
      ctx.fillStyle = hexToRgba(b.color, 0.03 + p.s * 0.05);
      ctx.fillRect(Math.round(b.x + wx + p.ox * b.radius), Math.round(b.y + wy + p.oy * b.radius), 1, 1);
    }
  }
  ctx.globalCompositeOperation = "source-over";
}

function drawStars(ctx, stars, time, w) {
  for (const s of stars) {
    const x = Math.round((s.x + time * s.speed) % w);
    const a = Math.max(0, Math.min(1, s.base + Math.sin(time * s.twinkle + s.phase) * s.amp));
    ctx.fillStyle = hexToRgba(s.color, a);
    ctx.fillRect(x, Math.round(s.y), 1, 1);
    if (s.big && a > 0.5) {
      ctx.fillStyle = hexToRgba(s.color, a * 0.35);
      ctx.fillRect(x - 1, Math.round(s.y), 1, 1);
      ctx.fillRect(x + 1, Math.round(s.y), 1, 1);
      ctx.fillRect(x, Math.round(s.y) - 1, 1, 1);
      ctx.fillRect(x, Math.round(s.y) + 1, 1, 1);
    }
  }
}

function drawPlanet(ctx, p, time) {
  const cx = Math.round(p.x + Math.sin(time * 0.02) * 4);
  const cy = Math.round(p.y + Math.cos(time * 0.017) * 2);
  const r = p.r;

  const ringPixel = (a, alpha) => {
    ctx.fillStyle = hexToRgba(PALETTE.purple, alpha);
    ctx.fillRect(Math.round(cx + Math.cos(a) * r * 2.1), Math.round(cy + Math.sin(a) * r * 0.55), 1, 1);
  };

  // back half of the ring
  for (let a = Math.PI; a < Math.PI * 2; a += 0.04) ringPixel(a, 0.4);

  // planet body, lit from the upper left
  for (let dy = -r; dy <= r; dy++) {
    const span = Math.round(Math.sqrt(Math.max(0, r * r - dy * dy)));
    for (let dx = -span; dx <= span; dx++) {
      const d = Math.sqrt(dx * dx + dy * dy) / r;
      const lit = Math.max(0, -(dx / r) * 0.7 - (dy / r) * 0.5);
      const color = lit > 0.35 ? PALETTE.cyan : lit > 0.08 ? PALETTE.blue : PALETTE.purple;
      ctx.fillStyle = hexToRgba(color, 0.3 + (1 - d) * 0.45);
      ctx.fillRect(cx + dx, cy + dy, 1, 1);
    }
  }

  // front half of the ring
  for (let a = 0; a < Math.PI; a += 0.04) ringPixel(a, 0.55);
}

function drawBlackHole(ctx, bh, time) {
  const { cx, cy, r } = bh;

  // accretion disk
  ctx.globalCompositeOperation = "lighter";
  for (const p of bh.disk) {
    const angle = p.angle + (time * p.speed) / p.radius;
    const x = cx + Math.cos(angle) * r * p.radius * 1.6;
    const y = cy + Math.sin(angle) * r * p.radius * 0.55;
    const t = (p.radius - 1.4) / 2.2; // 0 = inner, 1 = outer
    const color = t < 0.25 ? PALETTE.yellow : t < 0.5 ? PALETTE.pink : t < 0.75 ? PALETTE.purple : PALETTE.blue;
    ctx.fillStyle = hexToRgba(color, 0.5 - t * 0.35);
    ctx.fillRect(Math.round(x), Math.round(y), p.size, p.size);
  }

  // lensing arc above the horizon
  for (let a = Math.PI * 1.05; a < Math.PI * 1.95; a += 0.05) {
    ctx.fillStyle = hexToRgba(PALETTE.cyan, 0.22);
    ctx.fillRect(Math.round(cx + Math.cos(a) * r * 1.35), Math.round(cy + Math.sin(a) * r * 1.2), 1, 1);
  }
  ctx.globalCompositeOperation = "source-over";

  // photon ring
  ctx.fillStyle = hexToRgba(PALETTE.cyan, 0.35);
  for (let a = 0; a < Math.PI * 2; a += 0.05) {
    ctx.fillRect(Math.round(cx + Math.cos(a) * r * 1.15), Math.round(cy + Math.sin(a) * r * 1.15), 1, 1);
  }

  // event horizon
  ctx.fillStyle = "#050508";
  for (let y = -r; y <= r; y++) {
    const span = Math.sqrt(Math.max(0, r * r - y * y));
    ctx.fillRect(Math.round(cx - span), Math.round(cy + y), Math.max(1, Math.round(span * 2)), 1);
  }
}

function drawVignette(ctx, w, h) {
  const g = ctx.createRadialGradient(w / 2, h / 2, Math.min(w, h) * 0.25, w / 2, h / 2, Math.max(w, h) * 0.75);
  g.addColorStop(0, "rgba(5,5,8,0)");
  g.addColorStop(1, "rgba(5,5,8,0.55)");
  ctx.fillStyle = g;
  ctx.fillRect(0, 0, w, h);
}

function start(canvas) {
  if (canvas.dataset.running) return;
  canvas.dataset.running = "1";

  const ctx = canvas.getContext("2d");
  const started = performance.now();
  let w, h, nebula, stars, planet, blackHole;
  let last = started;
  let acc = 0;

  const resize = () => {
    w = Math.max(1, Math.ceil(window.innerWidth / PIXEL));
    h = Math.max(1, Math.ceil(window.innerHeight / PIXEL));
    canvas.width = w;
    canvas.height = h;
    nebula = makeNebula(w, h);
    stars = makeStars(w, h);
    planet = makePlanet(w, h);
    blackHole = makeBlackHole(w, h);
  };

  const frame = (now) => {
    acc += now - last;
    last = now;
    if (acc >= FRAME_MS) {
      acc = 0;
      const time = (now - started) / 1000;
      ctx.fillStyle = PALETTE.bg;
      ctx.fillRect(0, 0, w, h);
      drawNebula(ctx, nebula, time);
      drawStars(ctx, stars, time, w);
      drawPlanet(ctx, planet, time);
      drawBlackHole(ctx, blackHole, time);
      drawVignette(ctx, w, h);
    }
    requestAnimationFrame(frame);
  };

  resize();
  window.addEventListener("resize", resize);
  requestAnimationFrame(frame);
}

export const render = () => <canvas ref={(el) => el && start(el)} />;
