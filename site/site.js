// A barra de menu de demonstração: quem visita guarda os ícones até o notch não cobrir mais nada.
document.documentElement.classList.add("js");
const $ = (s, el = document) => el.querySelector(s);
const $$ = (s, el = document) => [...el.querySelectorAll(s)];
const still = matchMedia("(prefers-reduced-motion: reduce)").matches;
const phone = matchMedia("(max-width: 720px)");

const GLYPH = {
  moon: ["Foco", '<path d="M20 14.5A8.5 8.5 0 0 1 9.5 4 8.5 8.5 0 1 0 20 14.5Z"/>'],
  head: ["Música", '<path d="M4 15v-3a8 8 0 0 1 16 0v3" fill="none" stroke="currentColor" stroke-width="2"/><rect x="3" y="13" width="4.5" height="7" rx="2"/><rect x="16.5" y="13" width="4.5" height="7" rx="2"/>'],
  cal: ["Agenda", '<rect x="3.5" y="5" width="17" height="15" rx="3" fill="none" stroke="currentColor" stroke-width="1.8"/><path d="M3.5 9.5h17M8 3v4M16 3v4" stroke="currentColor" stroke-width="1.8"/>'],
  shield: ["VPN", '<path d="M12 3 5 6v5c0 4.5 3 8 7 10 4-2 7-5.5 7-10V6l-7-3Z"/>'],
  cloud: ["Nuvem", '<path d="M6 18h11a4 4 0 0 0 .6-7.96A6 6 0 0 0 6.2 9.2 4.4 4.4 0 0 0 6 18Z"/>'],
  mic: ["Microfone", '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5.5 11a6.5 6.5 0 0 0 13 0M12 17.5V21" fill="none" stroke="currentColor" stroke-width="1.8"/>'],
  drop: ["Tela", '<path d="M12 3s6.5 7 6.5 11.5a6.5 6.5 0 0 1-13 0C5.5 10 12 3 12 3Z"/>'],
  key: ["Senhas", '<circle cx="8" cy="12" r="4.5"/><path d="M12 12h9v4M17 12v3" fill="none" stroke="currentColor" stroke-width="2"/>'],
  cup: ["Cafeína", '<path d="M5 8h12v6a6 6 0 0 1-12 0V8Zm12 1.5h1.5a2.5 2.5 0 0 1 0 5H17"/>'],
  cube: ["Docker", '<path d="m12 3 8 4.5v9L12 21l-8-4.5v-9L12 3Z"/>'],
  star: ["Atalhos", '<path d="m12 3 2.700 6 6.300.6-4.800 4.300 1.400 6.300L12 16.900l-5.600 3.300 1.400-6.300L3 9.600 9.300 9 12 3Z"/>'],
  chat: ["Mensagens", '<path d="M4 5h16v11H10l-6 4V5Z"/>']
};
const svg = (g) => `<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">${GLYPH[g][1]}</svg>`;
const SEAT = {
  chevron: '<path d="m6 9 6 6 6-6" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>',
  wifi: '<path d="M3 9.5a13 13 0 0 1 18 0M6.5 13a8 8 0 0 1 11 0M10 16.5a3 3 0 0 1 4 0" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>',
  battery: '<rect x="2" y="7.5" width="18" height="9" rx="2.5" fill="none" stroke="currentColor" stroke-width="1.5"/><rect x="4" y="9.5" width="11" height="5" rx="1"/><path d="M21.5 10.5v3" stroke="currentColor" stroke-width="1.8"/>'
};
const seat = (s) => `<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">${SEAT[s]}</svg>`;

const extras = $("#extras"), inside = $("#inside"), counter = $("#counter"), notch = $("#notch"), menu = $("#menu");
const all = Object.keys(GLYPH);
let bar = [], stored = [];

/** Quantos ícones cabem à direita do notch, fora a seta, o Wi-Fi, a bateria e o relógio. */
function capacity() {
  const free = extras.parentElement.clientWidth - notch.offsetLeft - notch.offsetWidth;
  const item = phone.matches ? 34 : 46, fixed = phone.matches ? 34 * 3 + 12 : 46 * 3 + 90 + 20;
  return Math.max(2, Math.floor((free - fixed) / item));
}
function fill() {
  bar = all.slice(-Math.min(all.length, capacity() + 3));
  stored = [];
  extras.innerHTML =
    bar.map((g) => `<button type="button" class="x" data-g="${g}" aria-label="Guardar ${GLYPH[g][0]}">${svg(g)}</button>`).join("") +
    `<span class="x seta">${seat("chevron")}</span><span class="x">${seat("wifi")}</span><span class="x">${seat("battery")}</span><span class="x clock">dom 15:42</span>`;
  inside.innerHTML = "";
  count();
  align();
}
/** No computador o menu pende da seta, como no app. */
function align() {
  menu.style.transform = "";
  if (innerWidth <= 900) return;
  const seta = $(".seta", extras).getBoundingClientRect(), box = menu.getBoundingClientRect();
  const room = document.documentElement.clientWidth - box.right - 12;
  menu.style.transform = `translateX(${Math.min(room, seta.left + seta.width / 2 - box.left - box.width / 2)}px)`;
}
function count() {
  const hidden = Math.max(0, bar.length - stored.length - capacity());
  $("#count").textContent = hidden;
  counter.textContent = hidden === 0 ? "ícones escondidos: agora todos estão à vista" : hidden === 1 ? "ícone escondido atrás do notch" : "ícones escondidos atrás do notch. Clique num ícone da barra para guardar.";
  if (!stored.length) inside.innerHTML = '<div class="empty">Nada guardado</div>';
}

/** O ícone voa da barra até a seta, ou sai do menu de volta para a barra. */
function fly(glyph, from, to) {
  if (still) return;
  const ghost = document.createElement("span");
  ghost.className = "ghost-icon";
  ghost.innerHTML = svg(glyph);
  ghost.style.left = `${from.left}px`;
  ghost.style.top = `${from.top}px`;
  document.body.append(ghost);
  requestAnimationFrame(() => requestAnimationFrame(() => {
    ghost.style.transform = `translate(${to.left - from.left}px, ${to.top - from.top}px) scale(.4)`;
    ghost.style.opacity = "0";
  }));
  setTimeout(() => ghost.remove(), 620);
}
function store(glyph) {
  const el = $(`.x[data-g="${glyph}"]`, extras);
  if (!el || stored.includes(glyph)) return;
  const from = el.getBoundingClientRect(), seta = $(".seta", extras);
  el.classList.add("stored");
  $(".empty", inside)?.remove();
  stored.push(glyph);
  const item = document.createElement("button");
  item.type = "button";
  item.className = "mi in";
  item.dataset.g = glyph;
  item.setAttribute("aria-label", `Devolver ${GLYPH[glyph][0]} à barra`);
  item.innerHTML = `${svg(glyph)}${GLYPH[glyph][0]}`;
  inside.append(item);
  fly(glyph, from, seta.getBoundingClientRect());
  seta.classList.remove("gulp");
  void seta.offsetWidth;
  seta.classList.add("gulp");
  count();
}
function restore(glyph) {
  const item = $(`.mi[data-g="${glyph}"]`, inside);
  if (!item) return;
  const from = item.getBoundingClientRect();
  item.remove();
  stored = stored.filter((g) => g !== glyph);
  const el = $(`.x[data-g="${glyph}"]`, extras);
  el.classList.remove("stored");
  fly(glyph, from, $(".seta", extras).getBoundingClientRect());
  count();
}

let touched = false;
extras.addEventListener("click", (e) => {
  const el = e.target.closest("button.x");
  if (el) { touched = true; store(el.dataset.g); }
});
inside.addEventListener("click", (e) => {
  const item = e.target.closest("button.mi");
  if (item) { touched = true; restore(item.dataset.g); }
});
fill();
setTimeout(align, 1100);
let width = innerWidth;
addEventListener("resize", () => { if (innerWidth !== width) { width = innerWidth; fill(); } });

const sleep = (ms) => new Promise((ok) => setTimeout(ok, ms));
/** Sem ninguém mexer: mostra o que o notch cobre, guarda alguns e devolve. */
async function demo() {
  while (!touched) {
    await sleep(1400);
    notch.classList.add("xray");
    await sleep(1600);
    notch.classList.remove("xray");
    for (let i = 0; i < 4 && !touched; i++) {
      const next = bar.filter((g) => !stored.includes(g)).at(-1 - (i % 2));
      if (next) store(next);
      await sleep(850);
    }
    await sleep(2800);
    for (const g of [...stored]) {
      if (touched) return;
      restore(g);
      await sleep(260);
    }
  }
}
if (!still) demo();

/* ---------- a janela de escolha ---------- */
const SHELF = ["cloud", "mic", "key", "cup", "cube", "chat"];
const chosen = new Set(["cloud", "cup"]);
const toggles = $("#toggles");
toggles.innerHTML = SHELF.map((g) => `<button type="button" class="tg" role="switch" data-g="${g}">${svg(g)}${GLYPH[g][0]}<span class="sw"></span></button>`).join("");
const paint = () => $$(".tg").forEach((b) => b.setAttribute("aria-checked", chosen.has(b.dataset.g)));
let flipped = false;
toggles.addEventListener("click", (e) => {
  const b = e.target.closest(".tg");
  if (!b) return;
  flipped = true;
  chosen.has(b.dataset.g) ? chosen.delete(b.dataset.g) : chosen.add(b.dataset.g);
  paint();
});
paint();

/* ---------- entrada por rolagem ---------- */
const watch = new IntersectionObserver((entries) => entries.forEach((e) => e.isIntersecting && e.target.classList.add("in")), { threshold: 0.2 });
$$(".reveal").forEach((el) => watch.observe(el));
if (!still) {
  let next = 0;
  setInterval(() => {
    if (flipped || !toggles.closest(".reveal").classList.contains("in")) return;
    const g = SHELF[next++ % SHELF.length];
    chosen.has(g) ? chosen.delete(g) : chosen.add(g);
    paint();
  }, 1500);
}
addEventListener("scroll", () => $(".top").classList.toggle("scrolled", scrollY > 8), { passive: true });
