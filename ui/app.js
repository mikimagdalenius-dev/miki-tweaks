"use strict";
// Miki Tweaks · interfaz web. Toda la lógica vive en PowerShell (MikiTweaks.ps1):
// la página manda {cmd, ...} con postMessage y PowerShell contesta con mensajes {type, ...}.

const host = window.chrome && window.chrome.webview;
const send = o => host ? host.postMessage(o) : console.log("→", o);
const $ = id => document.getElementById(id);
const el = (tag, cls, html) => { const e = document.createElement(tag); if (cls) e.className = cls; if (html != null) e.innerHTML = html; return e; };
const esc = s => String(s == null ? "" : s).replace(/[&<>"']/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);
window.addEventListener("error", e => send({ cmd: "log", msg: String(e.message) + " @" + e.lineno }));

// ---------- textos (PowerShell devuelve la traducción si la app está en inglés) ----------
let DICT = {};
const T = s => DICT[s] || s;
const F = (s, ...a) => T(s).replace(/\{(\d)\}/g, (m, i) => a[i]);
const STR = ["Escanear mi PC", "Juegos compatibles", "Modo", "Preparando...", "Descartar", "Aplicar cambios", "Listo", "Reiniciar ahora",
  "Siguientes pasos", "Tus juegos", "Tu equipo", "Diagnóstico", "Ver", "Puntuación de tu PC", "Ajustes aplicados", "Optimizar ahora", "Todo optimizado",
  "Volver a escanear", "Ver qué cambia", "Aplicar {0} recomendados", "Aplicar 1 recomendado", "Deshacer lo marcado en esta sección",
  "● Se aplicará", "● Se revertirá", "✓ Activo", "✓ Ya estaba así", "Desactivado", "Ya estaba así antes de usar la app", "Opcional", "Requiere reinicio", "Solo Windows {0}",
  "alto", "medio", "bajo", "Dentro del juego · revísalo en sus ajustes", "Recomendados", "Opcionales · tienen alguna contrapartida",
  "Esta sección todavía está en la versión clásica", "Se está pasando al nuevo diseño. Mientras tanto puedes usarla abriendo la app sin el modo de prueba.",
  "Escaneo completado", "Más tarde", "Activar", "Modo activo", "Activo", "Sí, continuar", "Cancelar", "Midiendo...", "CPU", "GPU", "RAM", "Pantalla", "Windows", "Buscar en esta sección", "Ningún ajuste coincide con la búsqueda."];

function translateStatic() {
  document.querySelectorAll("[data-t]").forEach(n => { if (!n.dataset.src) n.dataset.src = n.textContent; n.textContent = T(n.dataset.src); });
}

// ---------- barra de título ----------
$("bar").addEventListener("mousedown", e => {
  if (e.button !== 0 || e.target.closest("nav a, button, .chip")) return;
  if (e.detail === 2) { send({ cmd: "max" }); return; }
  send({ cmd: "drag" });
});
document.querySelectorAll("[data-cmd]").forEach(b => b.onclick = () => send({ cmd: b.dataset.cmd }));
const win = $("win"), spot = $("spot"), dots = $("dots");
win.addEventListener("mousemove", e => {
  const x = e.clientX / innerWidth * 100, y = e.clientY / innerHeight * 100;
  spot.style.left = x + "%"; spot.style.top = y + "%"; dots.style.setProperty("--mx", x + "%"); dots.style.setProperty("--my", y + "%");
});

// ---------- estado ----------
const S = { tweaks: {}, order: [], nav: [], sec: {}, cats: {}, home: null, cur: "resumen", groupOf: {}, groupLast: {}, score: 0, pend: null, query: "" };

function showView(id) {
  document.querySelectorAll(".view").forEach(v => v.classList.toggle("on", v.id === id));
  const res = id === "vResults";
  $("nav").classList.toggle("hide", !res); $("navRight").classList.toggle("hide", !res);
  $("tick").querySelector(".act").classList.toggle("hide", !res);
}

// ---------- odómetro ----------
function odometer(digits, sm) {
  const wrap = el("div", "odo" + (sm ? " sm" : ""));
  const cols = [];
  for (let d = 0; d < digits; d++) {
    const dig = el("div", "dig"), c = el("div");
    for (let k = 0; k < 3; k++) for (let i = 0; i < 10; i++) c.appendChild(el("span", null, String(i)));
    dig.appendChild(c); wrap.appendChild(dig); cols.push({ dig, c, pos: 0 });
  }
  const of = el("div", "of"); wrap.appendChild(of);
  wrap.set = (n, tail) => {
    n = Math.max(0, Math.round(n)); of.textContent = tail || "";
    const s = String(n).padStart(digits, "0").slice(-digits);
    wrap.classList.toggle("d3", String(n).length >= 3);
    cols.forEach((o, i) => {
      const d = +s[i];
      // siempre hacia delante: si baja, da la vuelta por la tercera tira
      let target = 10 + d; if (target < o.pos) target = 20 + d;
      if (o.pos >= 20) { o.c.style.transition = "none"; o.pos -= 10; o.c.style.transform = `translateY(calc(${-o.pos} * var(--h)))`; void o.c.offsetWidth; o.c.style.transition = ""; target = (target >= 20 ? target - 10 : target); if (target < o.pos) target += 10; }
      o.pos = target; o.c.style.transform = `translateY(calc(${-target} * var(--h)))`; // en --h: sigue bien al cambiar el tamaño de la ventana
      // los ceros a la izquierda no se ven
      o.dig.style.display = (i < digits - 1 && s.slice(0, i + 1).replace(/0/g, "") === "") ? "none" : "";
    });
  };
  return wrap;
}

// ---------- navegación ----------
function buildNav() {
  const nav = $("nav"), right = $("navRight");
  nav.innerHTML = ""; right.innerHTML = "";
  S.groupOf = {};
  S.nav.forEach(g => {
    g.tabs.forEach(t => S.groupOf[t.key] = g.key);
    const a = el("a", null, `<span data-t2="${esc(g.label)}">${esc(g.label)}</span>${g.pend ? `<sup>${g.pend}</sup>` : ""}`);
    a.dataset.g = g.key; a.onclick = () => showGroup(g.key);
    (g.key === "g-ajustes" ? right : nav).appendChild(a);
  });
  nav.appendChild(el("div", "ln")); nav.querySelector(".ln").id = "navLn";
}
function markNav() {
  const g = S.groupOf[S.cur];
  document.querySelectorAll("header nav a").forEach(a => a.classList.toggle("on", a.dataset.g === g));
  const a = document.querySelector(`#nav a[data-g="${g}"]`), ln = $("navLn");
  if (ln) { if (a) { ln.style.opacity = 1; ln.style.left = a.offsetLeft + "px"; ln.style.width = a.offsetWidth + "px"; } else ln.style.opacity = 0; }
}
function showGroup(g) {
  const grp = S.nav.find(x => x.key === g); if (!grp) return;
  let key = S.groupLast[g]; if (!key || S.groupOf[key] !== g) key = grp.tabs[0].key;
  go(key);
}
function go(key) {
  if (!S.groupOf[key]) key = "resumen";
  S.cur = key; S.groupLast[S.groupOf[key]] = key; S.query = "";
  $("left").classList.remove("still"); $("main").classList.remove("still");
  send({ cmd: "nav", key });
  if (key !== "resumen" && !S.cats[key]) send({ cmd: "panel", key });
  if (EXTRA[key]) send({ cmd: "panel", key: EXTRA[key] });
  markNav(); renderLeft(); renderMain();
  $("main").scrollTop = 0;
}

// ---------- columna izquierda ----------
let scoreOdo = null;
function renderLeft() {
  const L = $("left"); L.innerHTML = "";
  const key = S.cur, h = S.home;
  if (key === "resumen" && h) {
    scoreOdo = odometer(3, false); L.appendChild(scoreOdo);
    L.appendChild(el("div", "lbl fade", esc(T("Puntuación de tu PC")))).style.animationDelay = ".5s";
    const words = h.heroTitle.split(" "), cut = Math.ceil(words.length / 2);
    L.appendChild(el("h1", null, `<span class="mask"><span style="animation-delay:.45s">${esc(words.slice(0, cut).join(" "))}</span></span><span class="mask"><span style="animation-delay:.55s">${esc(words.slice(cut).join(" "))}</span></span>`));
    L.appendChild(el("p", "fade", esc([h.heroText, S.pend && S.pend.heroProj].filter(Boolean).join(" · ")))).style.animationDelay = ".8s";
    const pend = S.pend ? S.pend.count : 0;
    const b = el("button", "go fade", `<span>${esc(T(pend ? "Optimizar ahora" : "Todo optimizado"))}</span><span class="ar">→</span>`);
    b.style.animationDelay = ".9s"; b.disabled = !pend; b.onclick = () => send({ cmd: "apply" });
    L.appendChild(b);
    if (!pend && h.recPend) { const s = el("button", "link fade", esc(T("Ver qué cambia"))); s.style.marginTop = "14px"; s.onclick = () => go(h.firstPendCat || "Windows"); L.appendChild(s); }
    footLinks(L);
    requestAnimationFrame(() => scoreOdo.set(S.shownScore != null ? S.shownScore : S.score, "/ 100"));
    return;
  }
  const sec = S.sec[key] || [key, ""];
  L.appendChild(el("h1", "sec", `<span class="mask"><span>${esc(sec[0])}</span></span>`));
  if (sec[1]) L.appendChild(el("p", "fade", esc(sec[1]))).style.animationDelay = ".2s";
  if (!S.cats[key]) panelHero(L, key);
  const all = S.order.filter(id => S.tweaks[id].cat === key);
  if (S.cats[key] && all.length) {
    const odo = odometer(2, true); odo.style.marginTop = "26px"; L.appendChild(odo);
    L.appendChild(el("div", "lbl", esc(T("Ajustes aplicados"))));
    requestAnimationFrame(() => odo.set(all.filter(id => S.tweaks[id].applied).length, "/ " + all.length));
    const rec = all.filter(id => { const t = S.tweaks[id]; return t.tier === "Recomendado" && !t.applied && !locked(t); });
    if (rec.length) {
      const b = el("button", "go", `<span>${esc(rec.length === 1 ? T("Aplicar 1 recomendado") : F("Aplicar {0} recomendados", rec.length))}</span><span class="ar">→</span>`);
      b.onclick = () => send({ cmd: "applyRec", key }); L.appendChild(b);
    }
  }
  const grp = S.nav.find(x => x.key === S.groupOf[key]);
  if (grp && grp.tabs.length > 1) {
    const st = el("div", "subtabs");
    grp.tabs.forEach(t => {
      const a = el("a", t.key === key ? "on" : "", `${esc(t.label)}${t.pend ? `<sup>${t.pend}</sup>` : ""}`);
      a.onclick = () => go(t.key); st.appendChild(a);
    });
    L.appendChild(st);
  }
  if (S.cats[key] && all.some(id => S.tweaks[id].want !== S.tweaks[id].applied)) {
    const u = el("button", "link", esc(T("Deshacer lo marcado en esta sección"))); u.style.marginTop = "18px";
    u.onclick = () => { all.forEach(id => { const t = S.tweaks[id]; if (!locked(t)) t.want = t.applied; }); send({ cmd: "wantMany", items: all.map(id => [id, S.tweaks[id].want]) }); renderMain(); renderLeft(); };
    L.appendChild(u);
  }
  footLinks(L);
}
function footLinks(L) {
  const f = el("div", "lfoot");
  const r = el("button", "link", esc(T("Volver a escanear"))); r.onclick = () => send({ cmd: "scan" }); f.appendChild(r);
  L.appendChild(f);
}

// ---------- columna principal ----------
const locked = t => t.applied && !t.backup;
function renderMain() {
  const M = $("main"); M.innerHTML = "";
  if (S.cur === "resumen") return renderHome(M);
  if (S.cats[S.cur]) return renderCategory(M, S.cur);
  renderPanel(M, S.cur);
}

function renderHome(M) {
  const h = S.home; if (!h) return;
  M.appendChild(el("h2", null, esc(T("Siguientes pasos"))));
  h.next.forEach((s, i) => {
    const r = el("div", "row", `<div class="num">${String(i + 1).padStart(2, "0")}</div><div><b>${esc(s.text)}</b><small>${esc(s.sub)}</small></div><div class="v">${esc(T("Ver"))} <i>→</i></div>`);
    r.style.animationDelay = (0.25 + i * 0.07) + "s"; r.onclick = () => go(s.key); M.appendChild(r);
  });
  M.appendChild(el("h2", "gap", esc(T("Modo"))));
  M.appendChild(modePills(h.modes, "homeDesc"));
  M.appendChild(el("div", "mdesc", esc(h.modes.desc))).id = "homeDesc";
  if (h.games.length) {
    M.appendChild(el("h2", "gap", esc(T("Tus juegos"))));
    const gw = el("div", "games");
    h.games.forEach((g, i) => {
      const r = el("div", "row", `<b>${esc(g.name)}</b><small>${esc(g.sub)}</small><div class="v">${esc(T("Ver"))} <i>→</i></div>`);
      r.style.animationDelay = (0.45 + i * 0.05) + "s"; r.onclick = () => go(g.id); gw.appendChild(r);
    });
    M.appendChild(gw);
  }
  M.appendChild(el("h2", "gap", esc(T("Tu equipo"))));
  h.hw.forEach(x => { const r = el("div", "hw", `<span>${esc(x.label)}</span><div title="${esc(x.tip || x.value)}">${esc(x.value)}<em>${esc(x.sub)}</em></div>`); M.appendChild(r); });
  if (h.diags.length) {
    M.appendChild(el("h2", "gap", esc(T("Diagnóstico"))));
    h.diags.forEach(d => M.appendChild(el("div", "diag " + d.level, `<i></i><div><b>${esc(d.title)}</b><small>${esc(d.text)}</small></div>`)));
  }
}

function modePills(m, descId) {
  const box = el("div", "modes"), fill = el("div", "fill"); box.appendChild(fill);
  const place = b => { if (!b) { fill.style.opacity = 0; return; } fill.style.opacity = 1; fill.style.left = b.offsetLeft + "px"; fill.style.width = b.offsetWidth + "px"; };
  m.order.forEach(x => {
    const b = el("button", x.id === m.cur ? "on" : "", esc(x.short));
    b.onclick = () => { if (x.id === m.cur) return; box.querySelectorAll("button").forEach(o => o.classList.toggle("on", o === b)); place(b); send({ cmd: "mode", id: x.id }); };
    box.appendChild(b);
  });
  requestAnimationFrame(() => place(box.querySelector("button.on")));
  return box;
}

function tweakRow(t, delay) {
  const r = el("div", "tw");
  const tags = [];
  if (t.tier === "Opcional") tags.push(T("Opcional")); if (t.reboot) tags.push(T("Requiere reinicio")); if (t.os) tags.push(F("Solo Windows {0}", t.os));
  const imp = { Alto: "alto", Medio: "medio", Bajo: "bajo" }[t.impact] || "bajo";
  r.innerHTML = `<div><div><span class="nm">${esc(t.name)}</span><span class="imp ${imp}">● ${esc(T(imp))}</span></div><div class="ds">${esc(t.desc)}</div>
    <div class="more"><div>${t.why ? `<div class="why">${esc(t.why)}</div>` : ""}${tags.length ? `<div class="tags">${esc(tags.join("  ·  "))}</div>` : ""}</div></div></div>
    <div class="stt"></div><button class="tg" aria-label="${esc(t.name)}"></button>`;
  r.style.animationDelay = delay + "s";
  r.dataset.id = t.id; r.dataset.q = (t.name + " " + t.desc + " " + t.why).toLowerCase();
  const tg = r.querySelector(".tg");
  if (locked(t)) { tg.disabled = true; tg.title = T("Ya estaba así antes de usar la app"); }
  tg.onclick = e => { e.stopPropagation(); if (tg.disabled) return; t.want = !t.want; paintRow(r, t); send({ cmd: "want", id: t.id, on: t.want }); };
  r.onclick = () => r.classList.toggle("open");
  paintRow(r, t);
  return r;
}
function paintRow(r, t) {
  const st = r.querySelector(".stt"), tg = r.querySelector(".tg");
  tg.classList.toggle("on", !!t.want);
  const pend = t.want !== t.applied;
  r.classList.toggle("pend", pend);
  st.className = "stt" + (pend ? (t.want ? " ap" : " rv") : "");
  st.textContent = pend ? T(t.want ? "● Se aplicará" : "● Se revertirá") : t.applied ? T(t.backup ? "✓ Activo" : "✓ Ya estaba así") : T("Desactivado");
}

function renderCategory(M, key) {
  const c = S.cats[key];
  let d = 0.15;
  c.blocks.forEach((b, i) => {
    const h = el("h2", i ? "gap" : null, esc(b.title)); M.appendChild(h);
    b.ids.forEach(id => { if (S.tweaks[id]) { M.appendChild(tweakRow(S.tweaks[id], d)); d = Math.min(d + 0.04, 0.6); } });
  });
  if (c.tips && c.tips.length) {
    M.appendChild(el("h2", "gap", esc(T("Dentro del juego · revísalo en sus ajustes"))));
    M.appendChild(el("div", "tips", c.tips.map(x => `<div>${esc(x)}</div>`).join("") + `<p>${esc(c.tipsNote)}</p>`));
  }
  if (EXTRA[key]) { const box = el("div"); box.id = "extra"; M.appendChild(box); renderPanel(box, EXTRA[key]); }
}

// ---------- paneles (Modos, Ajustes, Historial, Registro, Caché, Actualizaciones) ----------
// PowerShell manda la lista de bloques; aquí solo se pintan. Los botones devuelven {cmd:"act", key, a, v}.
S.panels = {};
const act = (key, a, v) => key === "setup" ? setupAct(a, v) : send({ cmd: "act", key, a, v });
function renderPanel(M, key) {
  const p = S.panels[key];
  if (!p) return;   // ya se ha pedido: llega enseguida
  if (p.none) { M.appendChild(el("div", "empty", `<b>${esc(T("Esta sección todavía está en la versión clásica"))}</b>${esc(T("Se está pasando al nuevo diseño. Mientras tanto puedes usarla abriendo la app sin el modo de prueba."))}`)); return; }
  let d = 0.1;
  const next = () => (d = Math.min(d + 0.035, 0.5));
  p.blocks.forEach((b, i) => {
    if (b.k === "h") M.appendChild(el("h2", i ? "gap" : null, esc(b.t)));
    else if (b.k === "note") M.appendChild(el("div", "note" + (b.tone ? " st " + b.tone : "") + (b.big ? " hl" : ""), esc(b.t)));
    else if (b.k === "log") { const L = el("div", "logbox"); L.id = "logbox"; L.textContent = b.txt; M.appendChild(L); }
    else if (b.k === "mode") {
      let g = M.lastElementChild; if (!g || !g.classList.contains("mgrid")) { g = el("div", "mgrid"); M.appendChild(g); }
      g.appendChild(modeCard(key, b, next()));
    }
    else if (b.k === "row") M.appendChild(panelRow(key, b, next()));
    else renderBlock3(M, key, b, next());
  });
  if (key === "registro") requestAnimationFrame(() => { M.scrollTop = M.scrollHeight; });
}
function modeCard(key, b, delay) {
  const c = el("div", "mc" + (b.on ? " on" : ""));
  c.style.animationDelay = delay + "s";
  c.innerHTML = `<div class="mt"><b>${esc(b.t)}</b>${b.on ? `<span>${esc(T("Activo"))}</span>` : ""}</div><p>${esc(b.d)}</p>
    <ul>${(b.items || []).map(x => `<li>${esc(x)}</li>`).join("")}</ul><div class="bx"></div>`;
  const btn = el("button", b.on ? "ghost" : "go small", b.on ? esc(T("Modo activo")) : `<span>${esc(T("Activar"))}</span><span class="ar">→</span>`);
  btn.disabled = !!b.on; btn.onclick = () => act(key, "mode", b.id);
  c.querySelector(".bx").appendChild(btn);
  return c;
}
function panelRow(key, b, delay) {
  const r = el("div", "pr");
  r.style.animationDelay = delay + "s";
  const pt = el("div", "pt", `<b>${esc(b.t)}${b.pill ? `<em class="pill ${esc(b.pill.tone || "")}">${esc(b.pill.t)}</em>` : ""}</b>${b.d ? `<small>${esc(b.d)}</small>` : ""}${(b.ps || []).map(x => `<small>${esc(x)}</small>`).join("")}${b.st ? `<div class="st ${esc(b.tone || "")}">${esc(b.st)}</div>` : ""}`);
  if (b.items && b.items.length) pt.appendChild(el("div", "pl", b.items.map(x => `<div class="${esc(x.s || "")}"><i></i><span>${esc(x.t)}${x.s === "opt" ? `<em>${esc(T("Opcional"))}</em>` : ""}</span></div>`).join("")));
  if (b.chk) {
    const box = el("div", "chks");
    b.chk.o.forEach(o => {
      const k = el("button", "ck" + (o.on ? " on" : ""), `${esc(o.t)}${o.l ? `<em>${esc(o.l)}</em>` : ""}`);
      k.onclick = () => { o.on = !o.on; k.classList.toggle("on", o.on); act(key, b.chk.a, { id: o.v, on: o.on }); };
      box.appendChild(k);
    });
    pt.appendChild(box);
  }
  r.appendChild(pt);
  const ctl = el("div", "pctl");
  (b.c || []).forEach(c => ctl.appendChild(control(key, c)));
  r.appendChild(ctl);
  return r;
}
function control(key, c) {
  if (c.k === "btn") {
    const b = el("button", c.p ? "go small" : "ghost", c.p ? `<span>${esc(c.t)}</span>` : esc(c.t));
    b.disabled = !!c.off;
    b.onclick = async () => { if (c.ask && !(await ask(c.ask))) return; act(key, c.a, c.v); };
    return b;
  }
  if (c.k === "tg") {
    const b = el("button", "tg" + (c.on ? " on" : "")); b.disabled = !!c.off; b.setAttribute("aria-pressed", !!c.on);
    b.onclick = () => { c.on = !c.on; b.classList.toggle("on", c.on); b.setAttribute("aria-pressed", c.on); act(key, c.a, c.v != null ? { id: c.v, on: c.on } : c.on); };
    return b;
  }
  if (c.k === "seg") {
    const s = el("div", "seg");
    c.o.forEach(o => {
      const b = el("button", o.v === c.v ? "on" : "", esc(o.t));
      b.onclick = () => { if (o.v === c.v) return; c.v = o.v; s.querySelectorAll("button").forEach(x => x.classList.toggle("on", x === b)); act(key, c.a, o.v); };
      s.appendChild(b);
    });
    return s;
  }
  if (c.k === "sw") {
    const s = el("div", "sws");
    c.o.forEach(o => {
      const b = el("button", "sw" + (o.v === c.v ? " on" : "")); b.style.background = o.hex; b.title = o.t; b.setAttribute("aria-label", o.t);
      b.onclick = () => { c.v = o.v; s.querySelectorAll(".sw").forEach(x => x.classList.toggle("on", x === b)); document.documentElement.style.setProperty("--or", o.hex); act(key, c.a, o.v); };
      s.appendChild(b);
    });
    return s;
  }
  if (c.k === "size") { const s = el("span", "sz" + (c.big ? " big" : ""), esc(c.t)); if (c.id) s.id = "c-" + c.id; return s; }
  if (c.k === "input") {
    const i = el("input", "inp"); i.value = c.v || ""; i.maxLength = c.max || 60; i.spellcheck = false;
    i.onchange = () => act(key, c.a, i.value); i.onkeydown = e => { if (e.key === "Enter") i.blur(); };
    return i;
  }
  return el("span");
}
function panelHero(L, key) {
  const p = S.panels[key], h = p && p.hero; if (!h) return;
  if (typeof h.n === "number") {
    const odo = odometer(Math.max(2, String(h.n).length), true); odo.style.marginTop = "26px"; L.appendChild(odo);
    requestAnimationFrame(() => odo.set(h.n, h.of || ""));
  } else if (h.txt != null) {
    L.appendChild(el("div", "htxt" + (String(h.txt).length > 6 ? " long" : ""), `<span class="mask"><span>${esc(h.txt)}</span></span>`));
  }
  if (h.l) L.appendChild(el("div", "lbl", esc(h.l)));
  if (h.sub) L.appendChild(el("p", "fade", esc(h.sub))).style.animationDelay = ".25s";
  if (h.btns && h.btns.length) { const w = el("div", "hbtns"); h.btns.forEach(c => w.appendChild(control(key, c))); L.appendChild(w); }
}
// Confirmación dentro de la propia ventana (sin cuadros de Windows)
function ask(text) {
  return new Promise(res => {
    $("ovIcon").className = "ovicon warn"; $("ovIcon").innerHTML = '<svg viewBox="0 0 44 44"><path d="M22 12v13M22 31v1"/></svg>';
    $("ovTitle").textContent = text; $("ovSub").textContent = ""; $("ovLog").innerHTML = "";
    $("ovBtns").classList.add("hide"); $("ovAsk").classList.remove("hide"); ov.classList.add("on");
    const end = v => { $("ovAsk").classList.add("hide"); ov.classList.remove("on"); $("btnYes").onclick = $("btnNo").onclick = null; res(v); };
    $("btnYes").onclick = () => end(true); $("btnNo").onclick = () => end(false);
  });
}
function onPanel(m) {
  const old = S.panels[m.key];
  if (old && JSON.stringify(old) === JSON.stringify(m)) return;
  S.panels[m.key] = m;
  if (EXTRA[S.cur] === m.key) { const box = $("extra"); if (box) { box.classList.toggle("still", !!old); box.innerHTML = ""; renderPanel(box, m.key); } return; }
  if (S.cur !== m.key) return;
  // si ya se veía, se repinta sin repetir las animaciones de entrada
  const still = !!old;
  const M = $("main"), top = M.scrollTop;
  $("left").classList.toggle("still", still); M.classList.toggle("still", still);
  renderLeft(); renderMain();
  if (still && m.key !== "registro") M.scrollTop = top;
}

// ---------- bloques de la fase 3: cifras, gráficas, tablas, notas, filas de controles, ajustes y monitor en vivo ----------
const EXTRA = { Red: "nettools" };   // secciones de ajustes con herramientas debajo
function renderBlock3(M, key, b, delay) {
  if (b.k === "stats") {
    const w = el("div", "stats"); w.style.gridTemplateColumns = `repeat(${b.o.length}, minmax(0, 1fr))`;
    b.o.forEach((s, i) => { const t = el("div", "stat " + esc(s.tone || ""), `<span>${esc(s.l)}</span><b>${esc(s.v)}</b>${s.sub ? `<small>${esc(s.sub)}</small>` : ""}`); t.style.animationDelay = (delay + i * 0.05) + "s"; w.appendChild(t); });
    M.appendChild(w); return true;
  }
  if (b.k === "graph") {
    const W = 760, H = 140, n = b.pts.length, mx = b.max || Math.max(...b.pts) * 1.2;
    const pts = b.pts.map((v, i) => `${(W * i / (n - 1)).toFixed(1)},${(H - Math.min(H - 2, (H - 6) * v / mx)).toFixed(1)}`).join(" ");
    const ay = (H - (H - 6) * b.avg / mx).toFixed(1);
    const g = el("div", "graph", `<small>${esc(b.t)}</small><svg viewBox="0 0 ${W} ${H}" preserveAspectRatio="none"><line x1="0" x2="${W}" y1="${ay}" y2="${ay}" class="avg"/><polyline points="${pts}"/></svg>`);
    M.appendChild(g); return true;
  }
  if (b.k === "table") {
    const tb = el("table", "tbl" + (b.al === "r" ? " r" : ""));
    tb.innerHTML = `<thead><tr>${b.cols.map(c => `<th>${esc(c)}</th>`).join("")}</tr></thead>`;
    const body = el("tbody");
    b.rows.forEach(r => {
      const tr = el("tr", null, r.c.map((c, i) => `<td class="${esc((r.tone || [])[i] || "")}">${esc(c)}</td>`).join(""));
      if (r.del) { const td = el("td", "del"), x = el("button", "x", '<svg viewBox="0 0 12 12"><path d="M2.5 3.5h7M5 3.5V2h2v1.5M3.5 3.5l.5 7h4l.5-7"/></svg>'); x.title = r.del.t || ""; x.setAttribute("aria-label", r.del.t || ""); x.onclick = () => act(key, r.del.a, r.del.v); td.appendChild(x); tr.appendChild(td); }
      body.appendChild(tr);
    });
    tb.appendChild(body); M.appendChild(tb); return true;
  }
  if (b.k === "notes") {
    b.o.forEach(n => M.appendChild(el("div", "diag " + (n.tone === "bad" ? "warn bad" : (n.tone || "info")) + (n.big ? " hl" : ""), `<i></i><div><b>${esc(n.t)}</b>${n.d ? `<small>${esc(n.d)}</small>` : ""}</div>`)));
    return true;
  }
  if (b.k === "ctl") {
    const r = el("div", "ctlrow", b.l ? `<span>${esc(b.l)}</span>` : "<span></span>"), box = el("div");
    b.c.forEach(c => box.appendChild(control(key, c))); r.appendChild(box); M.appendChild(r); return true;
  }
  if (b.k === "tweaks") { b.ids.forEach(id => { if (S.tweaks[id]) M.appendChild(tweakRow(S.tweaks[id], delay)); }); return true; }
  if (b.k === "mon") {
    const w = el("div", "mon"); w.id = "mon";
    b.tiles.forEach(t => w.appendChild(el("div", "mt", `<span>${esc(t.l)}</span><b data-v="${t.id}">…</b><small data-s="${t.id}">&nbsp;</small><svg viewBox="0 0 200 40" preserveAspectRatio="none"><polyline data-l="${t.id}"/></svg>`)));
    M.appendChild(w); if (S.monLast) monUpdate(S.monLast); return true;
  }
  if (b.k === "top") { const t = el("div", "top"); t.id = "monTop"; t.textContent = T("Midiendo..."); M.appendChild(t); return true; }
  return false;
}
// Datos del monitor (llegan cada segundo mientras está abierta la página)
const MONH = {};
function monUpdate(m) {
  S.monLast = m;
  Object.entries(m.v || {}).forEach(([id, d]) => {
    if (typeof d.n === "number") { const h = MONH[id] || (MONH[id] = []); if (m !== S.monDrawn) { h.push(d.n); if (h.length > 60) h.shift(); } }
    const V = document.querySelector(`[data-v="${id}"]`); if (!V) return;
    V.textContent = d.v; V.className = d.tone || ""; document.querySelector(`[data-s="${id}"]`).textContent = d.s || "";
    const h = MONH[id] || [], mx = d.max || Math.max(1, ...h) * 1.2;
    document.querySelector(`[data-l="${id}"]`).setAttribute("points", h.map((v, i) => `${(200 * (i + 60 - h.length) / 59).toFixed(1)},${(40 - Math.min(39, 38 * v / mx)).toFixed(1)}`).join(" "));
  });
  S.monDrawn = m;
  const top = $("monTop");
  if (top && m.top && m.top.length) top.innerHTML = m.top.map(x => `<div><span>${esc(x.t)}</span><b>${esc(x.v)}</b></div>`).join("");
}

// ---------- pendientes ----------
function paintPending() {
  const p = S.pend; if (!p) return;
  $("pendText").textContent = p.text;
  $("pendDot").classList.toggle("on", p.count > 0);
  $("btnApply").disabled = !p.count; $("btnDiscard").disabled = !p.count;
  // contadores del menú
  if (p.navPend) document.querySelectorAll("header nav a").forEach(a => {
    const n = p.navPend[a.dataset.g] || 0; let s = a.querySelector("sup");
    if (n && !s) { s = el("sup"); a.appendChild(s); } if (s) { if (n) s.textContent = n; else s.remove(); }
  });
  if (p.tabPend) S.nav.forEach(g => g.tabs.forEach(t => t.pend = p.tabPend[t.key] || 0));
}
$("btnApply").onclick = () => send({ cmd: "apply" });
$("btnDiscard").onclick = () => { Object.values(S.tweaks).forEach(t => { if (!locked(t)) t.want = t.applied; }); send({ cmd: "discard" }); renderLeft(); renderMain(); };

// ---------- capa de aplicar / modo ----------
const ov = $("ov");
function busy(m) {
  $("ovIcon").className = "ovicon"; $("ovIcon").innerHTML = '<i class="spin"></i>';
  $("ovTitle").textContent = m.title; $("ovSub").textContent = m.sub || ""; $("ovLog").innerHTML = "";
  $("ovBtns").classList.add("hide"); ov.classList.add("on");
}
function done(m) {
  $("ovIcon").className = "ovicon" + (m.ok ? "" : " warn");
  $("ovIcon").innerHTML = m.ok ? '<svg viewBox="0 0 44 44"><path d="M12 23l7 7 14-15"/></svg>' : '<svg viewBox="0 0 44 44"><path d="M22 12v13M22 31v1"/></svg>';
  $("ovTitle").textContent = m.title; $("ovSub").textContent = m.sub || "";
  $("btnReboot").classList.toggle("hide", !m.reboot);
  $("btnLater").textContent = T(m.reboot ? "Más tarde" : "Listo");
  $("ovBtns").classList.remove("hide");
  S.afterDone = m;
}
$("btnLater").onclick = async () => {
  ov.classList.remove("on");
  const m = S.afterDone; S.afterDone = null; S.shownScore = null;
  if (m && m.delta > 0 && S.cur === "resumen") await wipe("+" + m.delta);
  if (S.cur === "resumen" && scoreOdo) scoreOdo.set(S.score, "/ 100");
};
$("btnReboot").onclick = () => send({ cmd: "reboot" });
function logLine(s) { const L = $("ovLog"); L.appendChild(el("div", null, esc(s))); L.scrollTop = L.scrollHeight; }

async function wipe(text) {
  const w = $("wipe"); $("wipeText").textContent = text;
  await w.animate([{ clipPath: "inset(0 100% 0 0)" }, { clipPath: "inset(0 0 0 0)" }], { duration: 520, easing: "cubic-bezier(.87,0,.13,1)", fill: "forwards" }).finished;
  $("wipeText").animate([{ transform: "scale(.6)", opacity: 0 }, { transform: "scale(1)", opacity: 1 }], { duration: 380, easing: "cubic-bezier(.16,1,.3,1)", fill: "forwards" });
  await new Promise(r => setTimeout(r, 480));
  await w.animate([{ clipPath: "inset(0 0 0 0)" }, { clipPath: "inset(0 0 0 100%)" }], { duration: 560, easing: "cubic-bezier(.87,0,.13,1)", fill: "forwards" }).finished;
  w.getAnimations().forEach(a => a.cancel()); $("wipeText").getAnimations().forEach(a => a.cancel());
}

// ---------- aviso ----------
let toastT;
function toast(text, kind) {
  const t = $("toast"); t.className = "toast on " + (kind || "ok"); $("toastText").textContent = text;
  clearTimeout(toastT); toastT = setTimeout(() => t.classList.remove("on"), 3600);
}

// ---------- cinta en vivo ----------
let tickBuilt = false;
function live(d) {
  const parts = [[T("CPU"), d.cpu + "%"], [T("GPU"), d.gpuTemp != null ? d.gpuTemp + "°C" : "—"], [T("RAM"), d.ramUsed + " / " + d.ramTotal + " GB"], [T("Pantalla"), d.hz + " Hz"], ["", d.gpu], [T("Windows"), "build " + d.build]];
  const html = parts.map(p => `<span>${esc(p[0])} <b>${esc(p[1])}</b></span>`).join("");
  const mq = $("mq");
  if (!tickBuilt) { mq.innerHTML = html + html; tickBuilt = true; return; }
  const spans = mq.querySelectorAll("span"), tmp = el("div", null, html), kids = [...tmp.children];
  spans.forEach((s, i) => s.innerHTML = kids[i % kids.length].innerHTML);
}

// ---------- bienvenida y escaneo ----------
function renderWelcome(w) {
  $("welcomeGames").innerHTML = w.games.map(g => `<span>${esc(g)}</span>`).join("");
  $("welcomeProfile").textContent = w.profile || "";
  const box = $("welcomeModes"), pills = modePills(w.modes, "welcomeModeDesc");
  box.replaceWith(pills); pills.id = "welcomeModes";
  $("welcomeModeDesc").textContent = w.modes.desc;
}
$("btnScan").onclick = () => send({ cmd: "scan" });
$("btnProfile").onclick = () => send({ cmd: "setup", a: "open" });
// ---------- asistente del perfil ----------
const setupAct = (a, v) => send({ cmd: "setup", a, v });
$("setupBack").onclick = () => setupAct("back"); $("setupNext").onclick = () => setupAct("next");
function renderSetup(m) {
  const fresh = !$("vSetup").classList.contains("on") || S.setupStep !== m.step || S.setupTotal !== m.total;
  S.setupStep = m.step; S.setupTotal = m.total;
  showView("vSetup"); $("vSetup").classList.toggle("still", !fresh);
  $("setupKick").textContent = m.kicker; $("setupStep").textContent = `${m.step} / ${m.total}`;
  $("setupBar").style.width = (100 * m.step / m.total) + "%";
  $("setupQ").innerHTML = `<span class="mask"><span>${esc(m.q)}</span></span>`; $("setupD").textContent = m.d;
  $("setupBack").textContent = m.back; $("setupNext").querySelector("span").textContent = m.next;
  $("setupNext").disabled = !!m.nextOff; $("setupHint").textContent = m.hint || "";
  const R = $("setupR"); R.innerHTML = "";
  if (m.opts.length) {
    const g = el("div", "sopts" + (m.opts.length > 3 ? " two" : ""));
    m.opts.forEach((o, i) => {
      const c = el("button", "sopt" + (o.on ? " on" : ""), `<i>${m.multi ? '<svg viewBox="0 0 12 12"><path d="M2.5 6.2l2.3 2.3 4.7-5"/></svg>' : ""}</i><div><b>${esc(o.t)}${o.badge ? `<em>${esc(o.badge)}</em>` : ""}</b><small>${esc(o.d)}</small></div>`);
      c.setAttribute("aria-pressed", !!o.on); if (m.multi) c.classList.add("multi");
      c.style.animationDelay = (0.08 + i * 0.05) + "s"; c.onclick = () => setupAct("pick", o.v); g.appendChild(c);
    });
    R.appendChild(g);
  }
  if (m.sum) {
    const s = m.sum;
    R.appendChild(el("h2", null, esc(s.lModes)));
    R.appendChild(el("div", "chips", s.modes.map(x => `<span>${esc(x)}</span>`).join("")));
    if (s.notes.length) { R.appendChild(el("h2", "gap", esc(s.lNotes))); R.appendChild(el("div", "pl", s.notes.map(x => `<div><i></i><span>${esc(x)}</span></div>`).join(""))); }
    R.appendChild(el("h2", "gap", esc(s.lAuto)));
    s.rows.forEach((r, i) => R.appendChild(panelRow("setup", { t: r.t, d: r.d, c: [{ k: "tg", a: "tg", on: r.on, v: r.a }] }, 0.1 + i * 0.04)));
  }
}
let scanShown = 0;
function scanProgress(m) {
  showView("vScan");
  $("scanPct").textContent = Math.floor(m.pct); $("scanBar").style.width = m.pct + "%";
  const box = $("scanSteps");
  while (box.children.length < m.steps.length) {
    const i = box.children.length;
    if (i > 0) box.children[i - 1].classList.add("done");
    box.appendChild(el("div", "st", `<i></i><span>${esc(m.steps[i])}</span>`));
    $("scanStep").textContent = m.steps[i] + "...";
  }
  if (m.done && box.lastChild) { box.lastChild.classList.add("done"); $("scanStep").textContent = T("Escaneo completado"); }
}

// ---------- mensajes de PowerShell ----------
function onState(m) {
  // con la capa de «aplicando» delante, el número viejo se queda hasta pulsar Listo (y entonces rueda)
  if (ov.classList.contains("on") && S.home) S.shownScore = S.score;
  S.tweaks = {}; S.order = [];
  m.tweaks.forEach(t => { S.tweaks[t.id] = t; S.order.push(t.id); });
  S.nav = m.nav; S.sec = m.sec; S.cats = m.cats; S.home = m.home; S.score = m.home.score; S.pend = m.pending;
  buildNav(); showView("vResults"); paintPending();
  go(m.cur && S.groupOf[m.cur] ? m.cur : (S.groupOf[S.cur] ? S.cur : "resumen"));
}
host && host.addEventListener("message", e => {
  const m = e.data;
  switch (m.type) {
    case "hola":
      DICT = m.dict || {}; translateStatic();
      document.documentElement.lang = m.lang; $("pc").textContent = m.pc;
      if (m.accent) document.documentElement.style.setProperty("--or", m.accent);
      renderWelcome(m.welcome); modeChip(m.chip);
      if (!S.home) showView("vWelcome");
      break;
    case "scan": scanProgress(m); break;
    case "state": onState(m); break;
    case "pending":
      S.pend = m; if (m.score != null) S.score = m.score; paintPending();
      if (S.cur === "resumen") { const p = $("left").querySelector("p"); if (p && S.home) p.textContent = [S.home.heroText, m.heroProj].filter(Boolean).join(" · "); const b = $("left").querySelector(".go"); if (b) { b.disabled = !m.count; b.querySelector("span").textContent = T(m.count ? "Optimizar ahora" : "Todo optimizado"); } }
      else renderLeft();
      break;
    case "busy": busy(m); break;
    case "log":
      if (ov.classList.contains("on")) logLine(m.line);
      if (S.panels.registro && S.panels.registro.blocks[0]) { const b = S.panels.registro.blocks[0], ts = new Date().toTimeString().slice(0, 8); b.txt = (/^\[/.test(b.txt || "") ? b.txt + "\n" : "") + "[" + ts + "] " + m.line; const L = $("logbox"); if (L && S.cur === "registro") { L.textContent = b.txt; $("main").scrollTop = $("main").scrollHeight; } }
      break;
    case "panel": onPanel(m); break;
    case "setup": renderSetup(m); break;
    case "askClose": ask(m.text).then(ok => { if (ok) send({ cmd: "close", force: true }); }); break;
    case "welcome": renderWelcome(m.welcome); showView("vWelcome"); break;
    case "mon": monUpdate(m); break;
    case "set": { const x = $("c-" + m.id); if (x) x.textContent = m.t; } break;
    case "next": if (S.home) { S.home.next = m.next; if (S.cur === "resumen") { $("main").classList.add("still"); renderMain(); } } break;
    case "accent": document.documentElement.style.setProperty("--or", m.hex); break;
    case "done": done(m); break;
    case "modes":
      modeChip(m.chip);
      if (S.home) { S.home.modes = m.modes; if (S.cur === "resumen") { const d = $("homeDesc"); if (d) d.textContent = m.modes.desc; } }
      { const d = $("welcomeModeDesc"); if (d) d.textContent = m.modes.desc; }
      break;
    case "toast": toast(m.text, m.kind); break;
    case "live": live(m); break;
    case "goto": go(m.key); break;
    case "eval-open": document.querySelectorAll(".tw").forEach((r, i) => { if (i < (m.n || 1)) r.classList.add("open"); }); break;
  }
});
function modeChip(c) { const ch = $("modeChip"); ch.classList.toggle("hide", !c); if (c) $("modeChipText").textContent = c; }

window.addEventListener("resize", () => { markNav(); });
window.addEventListener("keydown", e => {
  if (e.key === "F5") { e.preventDefault(); if ($("vResults").classList.contains("on") && !ov.classList.contains("on")) send({ cmd: "scan" }); }
  else if (e.key === "Escape" && ov.classList.contains("on")) { if (!$("ovAsk").classList.contains("hide")) $("btnNo").click(); else if (!$("ovBtns").classList.contains("hide")) $("btnLater").click(); }
});
document.fonts.ready.then(() => { markNav(); });
const statics = [...document.querySelectorAll("[data-t]")].map(n => n.textContent);
send({ cmd: "listo", strings: [...new Set(STR.concat(statics))] });
