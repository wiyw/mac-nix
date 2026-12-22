// Tokyo Night space - animated pixel-art nebula + black hole.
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
  const colors = [PALETTE.purple, PALETTE.blue, PALETTE.cyan, PALETTE.pink];
  return Array.from({ length: 5 }, (_, i) => ({
    x: rand(0.1, 0.9) * w,
    y: rand(0.1, 0.9) * h,
    radius: rand(0.08, 0.18) * Math.min(w, h),
    color: colors[i % colors.length],
    speed: rand(0.02, 0.06),
    phase: rand(0, Math.PI * 2),
    points: Array.from({ length: 160 }, () => {
      const a = Math.random() * Math.PI * 2;
      const r = Math.pow(Math.random(), 2);
      return { ox: Math.cos(a) * r, oy: Math.sin(a) * r * 0.6, s: Math.random() };
    }),
  }));
}

function makeStars(w, h) {
  const colors = [PALETTE.white, PALETTE.white, PALETTE.white, PALETTE.cyan, PALETTE.purple, PALETTE.yellow];
  return Array.from({ length: Math.round((w * h) / 900) }, () => ({
    x: Math.random() * w,
    y: Math.random() * h,
    base: rand(0.15, 0.7),
    amp: rand(0.1, 0.3),
    speed: rand(0.5, 2.0),
    phase: rand(0, Math.PI * 2),
    color: pick(colors),
    big: Math.random() < 0.06,
  }));
}

function makeBlackHole(w, h) {
  return {
    cx: w * 0.72,
    cy: h * 0.58,
    r: Math.min(w, h) * 0.055,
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

function drawStars(ctx, stars, time) {
  for (const s of stars) {
    const a = Math.max(0, Math.min(1, s.base + Math.sin(time * s.speed + s.phase) * s.amp));
    ctx.fillStyle = hexToRgba(s.color, a);
    ctx.fillRect(Math.round(s.x), Math.round(s.y), 1, 1);
    if (s.big && a > 0.55) {
      ctx.fillStyle = hexToRgba(s.color, a * 0.35);
      ctx.fillRect(Math.round(s.x) - 1, Math.round(s.y), 1, 1);
      ctx.fillRect(Math.round(s.x) + 1, Math.round(s.y), 1, 1);
      ctx.fillRect(Math.round(s.x), Math.round(s.y) - 1, 1, 1);
      ctx.fillRect(Math.round(s.x), Math.round(s.y) + 1, 1, 1);
    }
  }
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

function start(canvas) {
  if (canvas.dataset.running) return;
  canvas.dataset.running = "1";

  const ctx = canvas.getContext("2d");
  const started = performance.now();
  let w, h, nebula, stars, blackHole;
  let last = started;
  let acc = 0;

  const resize = () => {
    w = Math.max(1, Math.ceil(window.innerWidth / PIXEL));
    h = Math.max(1, Math.ceil(window.innerHeight / PIXEL));
    canvas.width = w;
    canvas.height = h;
    nebula = makeNebula(w, h);
    stars = makeStars(w, h);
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
      drawStars(ctx, stars, time);
      drawBlackHole(ctx, blackHole, time);
    }
    requestAnimationFrame(frame);
  };

  resize();
  window.addEventListener("resize", resize);
  requestAnimationFrame(frame);
}

export const render = () => <canvas ref={(el) => el && start(el)} />;
