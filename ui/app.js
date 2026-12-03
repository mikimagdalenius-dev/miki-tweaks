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
  "Escaneo completado", "Más tarde", "CPU", "GPU", "RAM", "Pantalla", "Windows", "Buscar en esta sección", "Ningún ajuste coincide con la búsqueda."];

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
    const h = parseFloat(getComputedStyle(wrap).getPropertyValue("--h")) || (sm ? 150 : 250);
    cols.forEach((o, i) => {
      const d = +s[i];
      // siempre hacia delante: si baja, da la vuelta por la tercera tira
      let target = 10 + d; if (target < o.pos) target = 20 + d;
      if (o.pos >= 20) { o.c.style.transition = "none"; o.pos -= 10; o.c.style.transform = `translateY(${-o.pos * h}px)`; void o.c.offsetWidth; o.c.style.transition = ""; target = (target >= 20 ? target - 10 : target); if (target < o.pos) target += 10; }
      o.pos = target; o.c.style.transform = `translateY(${-target * h}px)`;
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
  M.appendChild(el("div", "empty", `<b>${esc(T("Esta sección todavía está en la versión clásica"))}</b>${esc(T("Se está pasando al nuevo diseño. Mientras tanto puedes usarla abriendo la app sin el modo de prueba."))}`));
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
    case "log": if (ov.classList.contains("on")) logLine(m.line); break;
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
document.fonts.ready.then(() => { markNav(); });
const statics = [...document.querySelectorAll("[data-t]")].map(n => n.textContent);
send({ cmd: "listo", strings: [...new Set(STR.concat(statics))] });
