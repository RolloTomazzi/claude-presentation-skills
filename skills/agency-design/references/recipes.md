---
type: workflow
updated: 2026-10-30
---

# Рецепты: код приёмов для сайтов и презентаций

Справочник к скиллу `agency-design` (исходник — `skills/agency-design/SKILL.md` в корне вики).
Всё ниже проверено 30.10.2026 в Chromium через Playwright с GSAP 3.15.0: без ошибок
в консоли, на 1440 и 390 px без горизонтального скролла, с `prefers-reduced-motion`
контент виден. Сниппеты опираются на токены каркаса (раздел 1): `--bg`, `--fg`, `--acc`,
`--muted`, `--line`, `--ease`, `--gutter`.

**Разделы 6–14 — меню, а не набор:** на странице одно сигнатурное взаимодействие.
Всё остальное движение — лесенка, появления и отклик кнопок.

1. Каркас артефакта · 2. Русская типографика скриптом · 3. Лесенка первого экрана ·
4. Появления ниже первого экрана · 5. GSAP, CustomEase, Lenis · 6. Строки из-под маски ·
7. Фото раскрывается clip-path · 8. Закреплённая горизонтальная галерея · 9. Стопка липких
карточек · 10. Индекс-список с превью за курсором · 11. Фото на весь экран по скроллу ·
12. Шейдерный градиент с зерном · 13. Вес шрифта от скролла · 14. Магнитная кнопка ·
15. Кнопки CTA · 16. Зерно · 17. Текст на фото без плашки · 18. View Transitions ·
19. Поповер на @starting-style · 20. Счётчик реального числа · 21. Презентация 1920×1080 ·
22. Картинки · 23. Проверка скриншотами

---

## 1. Каркас артефакта

Тема по контракту артефактов: токены в `:root`, тёмная — под
`@media (prefers-color-scheme: dark)` с `:root:not([data-theme="light"])` и ещё раз под
`:root[data-theme="dark"]`, у `body` явный фон. Значения цветов ниже — заглушки:
заменить цветами из мира предмета. Класс `motion` на `<html>` ставится, только если
движение разрешено, — им прячутся элементы до анимации (если скрипт не загрузится,
класс снимается и всё видно).

```html
<!doctype html>
<html lang="ru">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Два-четыре слова</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Onest:wght@100..900&display=swap">
<script>if (!matchMedia('(prefers-reduced-motion: reduce)').matches) document.documentElement.classList.add('motion')</script>
<style>
:root {
  --bg: oklch(97% 0.006 250);          /* ЗАМЕНИТЬ: цвета из предмета */
  --fg: oklch(21% 0.02 250);
  --acc: oklch(58% 0.19 25);
  --on-acc: oklch(99% 0 0);
  --muted: color-mix(in oklch, var(--fg) 56%, var(--bg));
  --surface: color-mix(in oklch, var(--fg) 5%, var(--bg));
  --line: color-mix(in oklch, var(--fg) 14%, transparent);
  --ease: cubic-bezier(.22, 1, .36, 1);
  --font-display: "Onest", system-ui, sans-serif;
  --font-text: "Onest", system-ui, sans-serif;
  --gutter: clamp(16px, 4.5vw, 64px);
  --section: clamp(96px, 14vw, 220px);
  --r: 12px;
  color-scheme: light;
}
@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) { --bg: oklch(17% 0.012 250); --fg: oklch(94% 0.008 250); --acc: oklch(70% 0.16 25); --on-acc: oklch(15% 0.01 250); color-scheme: dark; }
}
:root[data-theme="dark"] { --bg: oklch(17% 0.012 250); --fg: oklch(94% 0.008 250); --acc: oklch(70% 0.16 25); --on-acc: oklch(15% 0.01 250); color-scheme: dark; }
*, *::before, *::after { box-sizing: border-box; }
html { -webkit-text-size-adjust: 100%; }
body { margin: 0; background: var(--bg); color: var(--fg); font: 400 17px/1.6 var(--font-text); -webkit-font-smoothing: antialiased; }
img, video, canvas, svg { display: block; max-width: 100%; }
h1, h2, h3 { font-family: var(--font-display); font-weight: 400; margin: 0; text-wrap: balance; hyphens: none; }
h1 { font-size: clamp(2.6rem, 8vw, 9rem); line-height: .92; letter-spacing: -.04em; }
h2 { font-size: clamp(2rem, 5vw, 4.5rem); line-height: .96; letter-spacing: -.03em; }
p { margin: 0; text-wrap: pretty; max-width: 62ch; }
.wrap { padding-inline: var(--gutter); }
.section { padding-block: var(--section); }
.muted { color: var(--muted); }
.num { font-variant-numeric: tabular-nums; }
:focus-visible { outline: 2px solid var(--acc); outline-offset: 3px; }
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after { animation-duration: 1ms !important; animation-delay: 0ms !important; transition-duration: 1ms !important; scroll-behavior: auto !important; }
}
</style>
</head>
<body>
  <!-- контент -->
</body>
</html>
```

Для сайта на своём хостинге (по AI-RULES) — то же, но разнести на `index.html`,
`styles.css`, `script.js` и без инлайновых `style=`.

## 2. Русская типографика скриптом

В заголовках, кнопках и лидах неразрывные пробелы ставить руками (`&nbsp;`). Функция —
страховка для длинного текста: после коротких предлогов и союзов, перед «же/ли/бы»,
между числом и единицей, внутри групп разрядов, перед тире, после «№». Обходит только
текстовые узлы, пропускает `code`, `pre`, `textarea` и всё с `data-notypo`.

```js
function typo(root = document.body) {
  const PRE = /(?<=^|[\s(«„"'])(в|во|без|до|из|изо|к|ко|на|по|о|об|обо|от|при|про|с|со|у|за|над|под|для|и|а|но|да|или|не|ни)\s+(?=\S|$)/giu;
  const POST = /\s+(?=(?:же|ли|бы)(?![\p{L}\d]))/giu;
  const UNIT = /(?<=\d)\s+(?=(?:₽|%|руб|коп|тыс|млн|млрд|сек|мин|ч|дн|мес|г|гг|лет|кг|км|м|см|мм|л|шт|чел|ГБ|МБ|ТБ|°)(?![\p{L}]))/gu;
  const THOUSANDS = /(?<=\d)\s(?=\d{3}(?!\d))/g;
  const DASH = /\s+(?=[—–]\s)/g;
  const NUMSIGN = /(№|§)\s+(?=\d)/g;
  const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, {
    acceptNode: n => n.parentElement?.closest('script, style, code, pre, textarea, [data-notypo]') ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT
  });
  for (let n; (n = walker.nextNode());) {
    const t = n.nodeValue.replace(PRE, '$1 ').replace(POST, ' ').replace(UNIT, ' ')
      .replace(THOUSANDS, ' ').replace(DASH, ' ').replace(NUMSIGN, '$1 ');
    if (t !== n.nodeValue) n.nodeValue = t;
  }
}
typo();
```

Проверено: «в 2026 г. это 49 ₽ в месяц и 170 000 пользователей — и в другой строке» →
все пробелы после «в», «и», внутри «170 000», перед «г.», «₽» и «—» стали неразрывными.

## 3. Лесенка первого экрана (CSS, работает при загрузке)

```css
.rise { animation: rise 900ms var(--ease) both; animation-delay: var(--d, 0ms); }
.rise.l1 { --d: 300ms; }  /* лого */
.rise.l2 { --d: 420ms; }  /* меню */
.rise.l3 { --d: 900ms; }  /* заголовок (если не SplitText) */
.rise.l4 { --d: 1040ms; } /* подзаголовок */
.rise.l5 { --d: 1200ms; } /* кнопки */
@keyframes rise { from { opacity: 0; transform: translateY(28px); filter: blur(14px); } }
```

Внутри группы шаг 50 мс: `style="--d: 470ms"` у второго пункта меню и т. д.

## 4. Появления ниже первого экрана

**Вариант для артефакта — чистый CSS, привязка к скроллу.** Где не поддерживается
(Firefox), элементы просто видны.

```css
@media (prefers-reduced-motion: no-preference) {
  @supports (animation-timeline: view()) {
    .reveal { animation: reveal both var(--ease); animation-timeline: view(); animation-range: entry 0% entry 70%; }
    @keyframes reveal { from { opacity: 0; transform: translateY(40px); filter: blur(10px); } }
  }
}
```

**Вариант для своего сайта — GSAP, классическая лесенка по входу в экран.**

```css
.motion .reveal { opacity: 0; } /* до запуска скрипта не мигает */
```
```js
ScrollTrigger.batch('.reveal', {
  start: 'top 88%', once: true,
  onEnter: els => gsap.fromTo(els,
    { autoAlpha: 0, y: 28, filter: 'blur(14px)' },
    { autoAlpha: 1, y: 0, filter: 'blur(0px)', duration: .9, ease: 'agency', stagger: .05, clearProps: 'filter' })
});
```

## 5. Подключение GSAP, CustomEase, Lenis

Перед `</body>`. Все плагины GSAP бесплатны с 3.13; версии точные.

```html
<script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/ScrollTrigger.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/SplitText.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/CustomEase.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/lenis@1.3.26/dist/lenis.min.js"></script>
<script>
const REDUCE = matchMedia('(prefers-reduced-motion: reduce)').matches;
if (!window.gsap) document.documentElement.classList.remove('motion');
if (window.gsap) {
  gsap.registerPlugin(ScrollTrigger, SplitText, CustomEase);
  CustomEase.create('agency', '.22,1,.36,1');   // та же кривая, что --ease в CSS
}
let lenis = null;
if (!REDUCE && window.Lenis && window.gsap) {
  lenis = new Lenis({ lerp: .1 });
  lenis.on('scroll', ScrollTrigger.update);
  gsap.ticker.add(t => lenis.raf(t * 1000));
  gsap.ticker.lagSmoothing(0);
  document.querySelectorAll('a[href^="#"]').forEach(a => a.addEventListener('click', e => {
    const t = a.hash.length > 1 && document.querySelector(a.hash);
    if (t) { e.preventDefault(); lenis.scrollTo(t, { offset: -24 }); }
  }));
}
</script>
```

CSS Lenis (из `lenis.css` 1.3.26) — инлайном в `<style>`:

```css
html.lenis, html.lenis body { height: auto; }
.lenis:not(.lenis-autoToggle).lenis-stopped { overflow: clip; }
.lenis [data-lenis-prevent], .lenis [data-lenis-prevent-wheel], .lenis [data-lenis-prevent-touch],
.lenis [data-lenis-prevent-vertical], .lenis [data-lenis-prevent-horizontal] { overscroll-behavior: contain; }
.lenis.lenis-smooth iframe { pointer-events: none; }
.lenis.lenis-autoToggle { transition-property: overflow; transition-duration: 1ms; transition-behavior: allow-discrete; }
```

## 6. Строки заголовка выезжают из-под маски (SplitText)

`mask: 'lines'` оборачивает каждую строку в `.line-mask` с `overflow: clip`;
`autoSplit` пересобирает строки после загрузки шрифта и при ресайзе, анимация из
`onSplit` синхронизируется сама. Хвосты букв (р, у, д) маска не режет даже при
`line-height: .92`.

```html
<h1 class="split" data-delay=".9">Заголовок первого экрана</h1>
```
```css
.motion .split { visibility: hidden; }
```
```js
if (window.gsap && !REDUCE) document.querySelectorAll('.split').forEach(el => {
  SplitText.create(el, {
    type: 'lines', mask: 'lines', linesClass: 'line', autoSplit: true,
    onSplit(self) {
      gsap.set(el, { visibility: 'visible' });
      return gsap.from(self.lines, {
        yPercent: 110, duration: 1.1, ease: 'agency', stagger: .08,
        delay: +(el.dataset.delay || 0)
        // на своём сайте для заголовков ниже первого экрана вместо delay:
        // scrollTrigger: { trigger: el, start: 'top 85%', once: true }
      });
    }
  });
});
```

## 7. Фото раскрывается clip-path по скроллу

```html
<figure class="clip-reveal"><img src="…" alt="…"></figure>
```
```css
.clip-reveal { margin: 0; overflow: hidden; aspect-ratio: 16 / 9; }
.clip-reveal img { width: 100%; height: 100%; object-fit: cover; }
```
```js
if (window.gsap && !REDUCE) gsap.utils.toArray('.clip-reveal').forEach(fig => {
  gsap.timeline({ scrollTrigger: { trigger: fig, start: 'top 90%', end: 'top 30%', scrub: .6 } })
    .fromTo(fig, { clipPath: 'inset(14% 10% 14% 10%)' }, { clipPath: 'inset(0% 0% 0% 0%)', ease: 'none' })
    .fromTo(fig.querySelector('img'), { scale: 1.2 }, { scale: 1, ease: 'none' }, 0);
});
```

Без JS — то же на `animation-timeline: view()` с `@keyframes` по `clip-path` и `scale`
(обернуть в `@supports` и `prefers-reduced-motion: no-preference`, как в разделе 4).

## 8. Закреплённая горизонтальная галерея

От 768 px секция закрепляется и лента едет вбок; на телефоне и при reduced motion —
нативный горизонтальный скролл со snap.

```html
<section class="hgal" aria-label="Галерея">
  <div class="hgal-track">
    <figure class="hgal-item"><img src="…" alt="…"><figcaption>…</figcaption></figure>
    <!-- 3–8 кадров -->
  </div>
</section>
```
```css
.hgal { overflow: hidden; }
.hgal-track { display: flex; gap: clamp(16px, 2vw, 32px); width: max-content; padding-inline: var(--gutter); }
.hgal-item { margin: 0; width: clamp(280px, 62vw, 960px); }
.hgal-item img { width: 100%; aspect-ratio: 3 / 2; object-fit: cover; }
.hgal-item figcaption { margin-top: 12px; font-size: 14px; color: var(--muted); }
@media (min-width: 768px) and (prefers-reduced-motion: no-preference) { .hgal { height: 100svh; display: flex; align-items: center; } }
@media (max-width: 767px), (prefers-reduced-motion: reduce) {
  .hgal { overflow-x: auto; scroll-snap-type: x mandatory; scroll-padding-inline: var(--gutter); scrollbar-width: none; }
  .hgal-item { width: 82vw; scroll-snap-align: start; }
}
```
```js
if (window.gsap && !REDUCE) gsap.matchMedia().add('(min-width: 768px)', () => {
  const sec = document.querySelector('.hgal'), track = sec.querySelector('.hgal-track');
  const dist = () => Math.max(0, track.scrollWidth - sec.clientWidth);
  gsap.to(track, { x: () => -dist(), ease: 'none',
    scrollTrigger: { trigger: sec, start: 'top top', end: () => '+=' + dist(), pin: true, scrub: .5, invalidateOnRefresh: true, anticipatePin: 1 } });
});
```

## 9. Стопка липких карточек

Без JS карточки просто прилипают друг на друга; GSAP добавляет уход предыдущей вглубь.

```html
<section class="stack wrap">
  <article class="stack-card" style="--i:0">…</article>
  <article class="stack-card" style="--i:1">…</article>
  <article class="stack-card" style="--i:2">…</article>
</section>
```
```css
.stack { display: grid; gap: 6vh; padding-bottom: 10vh; }
.stack-card { position: sticky; top: calc(8vh + var(--i) * 28px); min-height: 72svh; padding: clamp(24px, 4vw, 64px);
  border-radius: var(--r); transform-origin: 50% 0;
  background: color-mix(in oklch, var(--fg) calc(4% + var(--i) * 4%), var(--bg)); }
```
```js
if (window.gsap && !REDUCE) {
  const cards = gsap.utils.toArray('.stack-card');
  cards.forEach((card, i) => {
    const next = cards[i + 1]; if (!next) return;
    gsap.to(card, { scale: .94, filter: 'brightness(.82)', ease: 'none',
      scrollTrigger: { trigger: next, start: 'top bottom', end: 'top 20%', scrub: true } });
  });
}
```

## 10. Индекс-список с превью за курсором

Только для мыши (`hover: hover`); на тачскрине превью нет, список остаётся списком.
Картинка смещена вправо от курсора, чтобы не закрывать строку.

```html
<ol class="index">
  <li><a href="#…" data-img="…"><span class="index-title">Название</span><span class="index-meta">2026</span></a></li>
</ol>
<div class="peek" aria-hidden="true"><img alt=""></div>
```
```css
.index { list-style: none; margin: 0; padding: 0; }
.index a { display: flex; justify-content: space-between; align-items: baseline; gap: 24px; padding: clamp(18px, 2.4vw, 32px) 0;
  border-top: 1px solid var(--line); color: inherit; text-decoration: none; transition: color 320ms var(--ease); }
.index-title { font: 400 clamp(1.6rem, 4vw, 3.6rem)/1 var(--font-display); letter-spacing: -.03em; transition: transform 520ms var(--ease); }
.index-meta { font-size: 14px; color: var(--muted); font-variant-numeric: tabular-nums; }
@media (hover: hover) {
  .index a:hover .index-title { transform: translateX(16px); }
  .index:has(a:hover) a:not(:hover) { color: var(--muted); }
}
.peek { position: fixed; left: 0; top: 0; z-index: 30; width: clamp(220px, 22vw, 340px); aspect-ratio: 4 / 5; overflow: hidden;
  pointer-events: none; opacity: 0; scale: .92; transition: opacity 320ms var(--ease), scale 620ms var(--ease); }
.peek.on { opacity: 1; scale: 1; }
.peek img { width: 100%; height: 100%; object-fit: cover; }
@media (hover: none) { .peek { display: none; } }
```
```js
const peek = document.querySelector('.peek');
if (window.gsap && peek && matchMedia('(hover: hover) and (pointer: fine)').matches) {
  const img = peek.querySelector('img');
  gsap.set(peek, { xPercent: 10, yPercent: -50 });
  const xTo = gsap.quickTo(peek, 'x', { duration: .55, ease: 'agency' });
  const yTo = gsap.quickTo(peek, 'y', { duration: .55, ease: 'agency' });
  let placed = false;
  addEventListener('pointermove', e => {
    if (!placed) { gsap.set(peek, { x: e.clientX, y: e.clientY }); placed = true; }
    xTo(e.clientX); yTo(e.clientY);
  }, { passive: true });
  document.querySelectorAll('.index a[data-img]').forEach(a => {
    a.addEventListener('pointerenter', () => { img.src = a.dataset.img; peek.classList.add('on'); });
    a.addEventListener('pointerleave', () => peek.classList.remove('on'));
  });
}
```

## 11. Фото раскрывается на весь экран по скроллу

```html
<section class="expand"><div class="expand-media"><img src="…" alt="…"></div></section>
```
```css
.expand { height: 100svh; overflow: hidden; }
.expand-media { height: 100%; }
.expand-media img { width: 100%; height: 100%; object-fit: cover; }
```
```js
if (window.gsap && !REDUCE) gsap.fromTo('.expand-media',
  { clipPath: 'inset(22% 30% 22% 30% round 16px)' },
  { clipPath: 'inset(0% 0% 0% 0% round 0px)', ease: 'none',
    scrollTrigger: { trigger: '.expand', start: 'top top', end: '+=100%', pin: true, scrub: .6 } });
```

## 12. Шейдерный градиент с зерном (WebGL без библиотек)

Три цвета — в `data-colors` (из палитры предмета). Под канвасом CSS-градиент тех же
цветов: если WebGL нет, остаётся он. DPR ≤ 1,5; вне экрана рендер на паузе; при
reduced motion — один статичный кадр.

```html
<header class="hero">
  <canvas class="shader" data-colors="#141a24 #2f4a6b #d8613c" aria-hidden="true"></canvas>
  <!-- контент героя -->
</header>
```
```css
.hero { position: relative; min-height: 100svh; overflow: hidden; color: #f4efe8;
  background: radial-gradient(120% 90% at 20% 10%, #2f4a6b, #141a24); }
.shader { position: absolute; inset: 0; width: 100%; height: 100%; }
.hero > :not(.shader) { position: relative; }
```
```js
(() => {
  const cv = document.querySelector('canvas.shader'); if (!cv) return;
  const gl = cv.getContext('webgl', { antialias: false, alpha: false, powerPreference: 'low-power' });
  if (!gl) return;
  const hex = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16) / 255);
  const [A, B, C] = (cv.dataset.colors || '#141a24 #2f4a6b #d8613c').trim().split(/\s+/).map(hex);
  const VS = 'attribute vec2 p;void main(){gl_Position=vec4(p,0.,1.);}';
  const FS = `#ifdef GL_FRAGMENT_PRECISION_HIGH
precision highp float;
#else
precision mediump float;
#endif
uniform vec2 R; uniform float T; uniform vec3 A, B, C;
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
  return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float v=0.,a=.5;for(int i=0;i<5;i++){v+=a*n(p);p=p*2.03+7.1;a*=.5;}return v;}
void main(){
  vec2 q=gl_FragCoord.xy/R.y*1.4;
  float a=fbm(q+vec2(T*.02,-T*.015));
  float b=fbm(q*1.6+a*2.2+vec2(-T*.018,T*.012));
  vec3 col=mix(A,B,smoothstep(.2,.8,b));
  col=mix(col,C,smoothstep(.62,.95,b*a*1.9));
  col+=(h(gl_FragCoord.xy+floor(T*12.))-.5)*.05;
  gl_FragColor=vec4(col,1.);
}`;
  const sh = (type, src) => { const s = gl.createShader(type); gl.shaderSource(s, src); gl.compileShader(s);
    if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(s)); return s; };
  const pr = gl.createProgram();
  gl.attachShader(pr, sh(gl.VERTEX_SHADER, VS)); gl.attachShader(pr, sh(gl.FRAGMENT_SHADER, FS));
  gl.linkProgram(pr); gl.useProgram(pr);
  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
  const loc = gl.getAttribLocation(pr, 'p'); gl.enableVertexAttribArray(loc); gl.vertexAttribPointer(loc, 2, gl.FLOAT, false, 0, 0);
  const U = k => gl.getUniformLocation(pr, k);
  gl.uniform3fv(U('A'), A); gl.uniform3fv(U('B'), B); gl.uniform3fv(U('C'), C);
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const dpr = Math.min(devicePixelRatio || 1, 1.5), t0 = performance.now();
  let raf = 0, visible = true;
  const frame = now => { gl.uniform1f(U('T'), (now - t0) / 1000 + 12); gl.drawArrays(gl.TRIANGLES, 0, 3); };
  const loop = now => { frame(now); if (visible && !still) raf = requestAnimationFrame(loop); };
  const size = () => { cv.width = Math.round(cv.clientWidth * dpr); cv.height = Math.round(cv.clientHeight * dpr);
    gl.viewport(0, 0, cv.width, cv.height); gl.uniform2f(U('R'), cv.width, cv.height); frame(performance.now()); };
  new ResizeObserver(size).observe(cv); size();
  new IntersectionObserver(([e]) => { visible = e.isIntersecting; cancelAnimationFrame(raf);
    if (visible && !still) raf = requestAnimationFrame(loop); }).observe(cv);
})();
```

Характер меняется параметрами: масштаб `q` (`*1.4` — крупные облака, `*3` — мелкая
рябь), скорость (`T*.02`), порог акцента (`smoothstep(.62,.95,…)` — чем выше, тем
меньше пятен третьего цвета), зерно (`*.05`).

## 13. Вес вариативного шрифта следует за скроллом

Нужен вариативный шрифт с осью `wght` и загруженным диапазоном (`Onest:wght@100..900`).

```css
@media (prefers-reduced-motion: no-preference) {
  @supports (animation-timeline: view()) {
    .vf { animation: vf both linear; animation-timeline: view(); animation-range: cover 10% cover 60%; }
    @keyframes vf { from { font-weight: 250; letter-spacing: -.02em; } to { font-weight: 600; letter-spacing: -.045em; } }
  }
}
```

Так же анимируются другие оси через `font-variation-settings`: `"wdth"` у Tektur и
Martian Mono, `"opsz"` у Playfair и Literata, `"SHRP"`/`"CRSV"` у Geologica, `"FLAR"`/`"VOLM"`
у Commissioner, `"YEAR"` у Climate Crisis.

## 14. Магнитная кнопка

Магнит вешать на обёртку, а не на саму кнопку: у кнопки свой `transform` на ховере.

```html
<span class="magnet" data-magnetic=".35"><a class="btn btn-primary" href="#">…</a></span>
```
```css
.magnet { display: inline-block; }
```
```js
if (window.gsap && !REDUCE && matchMedia('(hover: hover) and (pointer: fine)').matches) {
  document.querySelectorAll('[data-magnetic]').forEach(el => {
    const k = +(el.dataset.magnetic || .35);
    const xTo = gsap.quickTo(el, 'x', { duration: .6, ease: 'agency' });
    const yTo = gsap.quickTo(el, 'y', { duration: .6, ease: 'agency' });
    el.addEventListener('pointermove', e => { const r = el.getBoundingClientRect();
      xTo((e.clientX - r.left - r.width / 2) * k); yTo((e.clientY - r.top - r.height / 2) * k); });
    el.addEventListener('pointerleave', () => { xTo(0); yTo(0); });
  });
}
```

## 15. Кнопки CTA: два типа, рассинхронизированный ховер, строка-снятие страха

Слои: заливка 500 мс, цвет текста 320, стрелка 520, подъём 620. Стрелка — SVG, не глиф.

```html
<div class="cta">
  <a class="btn btn-primary" href="#start">
    <span class="btn-fill" aria-hidden="true"></span>
    <span>Подключить запись</span>
    <svg class="btn-arrow" viewBox="0 0 20 20" aria-hidden="true"><path d="M4 10h11M10.5 5.5 15 10l-4.5 4.5" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/></svg>
  </a>
  <a class="btn btn-ghost" href="#how">Как это работает</a>
  <p class="cta-note">Отключить можно в&nbsp;приложении</p>
</div>
```
```css
.cta { display: flex; flex-wrap: wrap; align-items: center; gap: 12px 16px; }
.cta-note { flex-basis: 100%; font-size: 14px; color: var(--muted); }
.btn { position: relative; isolation: isolate; overflow: hidden; display: inline-flex; align-items: center; gap: 10px;
  min-height: 52px; padding: 0 24px; border: 0; border-radius: 999px; font: 500 16px/1 var(--font-text); text-decoration: none; cursor: pointer;
  transition: transform 620ms var(--ease), box-shadow 500ms var(--ease), color 320ms var(--ease); }
.btn-primary { background: var(--fg); color: var(--bg); }
.btn-fill { position: absolute; inset: 0; z-index: -1; background: var(--acc); border-radius: inherit; transform: translateY(102%); transition: transform 500ms var(--ease); }
.btn-arrow { width: 18px; height: 18px; transition: transform 520ms var(--ease); }
.btn-ghost { background: none; color: inherit; box-shadow: inset 0 0 0 1px var(--line); }
@media (hover: hover) {
  .btn:hover { transform: translateY(-2px); }
  .btn-primary:hover { color: var(--on-acc); }
  .btn:hover .btn-fill { transform: translateY(0); }
  .btn:hover .btn-arrow { transform: translateX(4px); }
  .btn-ghost:hover { box-shadow: inset 0 0 0 1px currentColor; }
}
.btn:active { transform: translateY(0) scale(.98); transition-duration: 120ms; }
```

## 16. Зерно поверх страницы

4–8%. На светлом фоне при необходимости `mix-blend-mode: multiply` и `opacity: .05`.

```css
.grain::after { content: ""; position: fixed; inset: 0; z-index: 90; pointer-events: none; opacity: .06; mix-blend-mode: overlay;
  background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='180' height='180'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='.85' numOctaves='3' stitchTiles='stitch'/%3E%3CfeColorMatrix type='saturate' values='0'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23n)'/%3E%3C/svg%3E"); }
```
`<body class="grain">`.

## 17. Текст на фото без затемняющей плашки

Размытие с маской: снизу кадр мягко расфокусирован, текст читается, фото не «грязнеет».
Контраст проверить на конкретном кадре; на светлом фото — тёмный текст.

```html
<figure class="shot"><img src="…" alt="…"><figcaption class="shot-text"><h2>…</h2></figcaption></figure>
```
```css
.shot { position: relative; overflow: hidden; height: 80svh; margin: 0; }
.shot img { width: 100%; height: 100%; object-fit: cover; }
.shot::after { content: ""; position: absolute; inset: 45% 0 0; pointer-events: none;
  backdrop-filter: blur(22px) saturate(1.1); -webkit-backdrop-filter: blur(22px) saturate(1.1);
  mask-image: linear-gradient(to top, #000 35%, transparent); -webkit-mask-image: linear-gradient(to top, #000 35%, transparent); }
.shot-text { position: absolute; z-index: 1; left: var(--gutter); right: var(--gutter); bottom: clamp(20px, 4vw, 56px);
  color: #fff; text-shadow: 0 1px 24px rgb(0 0 0 / .25); }
```

## 18. View Transitions внутри страницы

Переключение вкладок, фильтров, состояний — морфом. `match-element` даёт каждому
элементу своё имя без ручной разметки (Chrome 137+, Safari 18.4+; где нет — просто
кроссфейд).

```js
function swap(update) {
  if (!document.startViewTransition || REDUCE) { update(); return; }
  document.startViewTransition(update);
}
// filterBtn.addEventListener('click', () => swap(() => applyFilter(filterBtn.dataset.f)));
```
```css
::view-transition-group(*) { animation-duration: 450ms; animation-timing-function: var(--ease); }
.tile { view-transition-name: match-element; }
```

Между страницами многостраничного сайта (свой хостинг): `@view-transition { navigation: auto; }`.

## 19. Поповер и диалог на @starting-style

Появление из `scale(.96)`, выход быстрее входа, без JS.

```html
<button class="btn btn-ghost" popovertarget="terms">Условия</button>
<div id="terms" popover>…</div>
```
```css
[popover] { margin: auto; border: 0; padding: 24px; max-width: min(520px, calc(100vw - 32px)); border-radius: var(--r);
  background: var(--bg); color: var(--fg); box-shadow: 0 24px 64px rgb(0 0 0 / .18);
  opacity: 1; transform: none;
  transition: opacity 220ms var(--ease), transform 220ms var(--ease), overlay 220ms allow-discrete, display 220ms allow-discrete; }
[popover]:not(:popover-open) { opacity: 0; transform: scale(.96); transition-duration: 140ms; }
@starting-style { [popover]:popover-open { opacity: 0; transform: scale(.96); } }
[popover]::backdrop { background: rgb(0 0 0 / .32); }
```

## 20. Счётчик реального числа

Только для настоящих цифр с источником. В разметке — итоговое число (его видно без JS
и при reduced motion), скрипт докручивает от нуля при входе в экран. `ru-RU` сам ставит
неразрывный пробел между разрядами.

```html
<p class="big num"><span data-count="170000">170&nbsp;000</span>&nbsp;₽</p>
```
```js
const fmt = new Intl.NumberFormat('ru-RU');
const io = new IntersectionObserver(es => es.forEach(e => {
  if (!e.isIntersecting) return; io.unobserve(e.target);
  const el = e.target, to = +el.dataset.count, t0 = performance.now(), dur = 1400;
  const tick = now => { const p = Math.min(1, (now - t0) / dur);
    el.textContent = fmt.format(Math.round(to * (1 - Math.pow(1 - p, 4)))); if (p < 1) requestAnimationFrame(tick); };
  requestAnimationFrame(tick);
}), { threshold: .6 });
if (!REDUCE) document.querySelectorAll('[data-count]').forEach(el => io.observe(el));
```

## 21. Презентация: сцена 1920×1080

Когда дека — HTML (концепт-сайт, выступление со своим кодом). Если есть тип артефакта
Slides — сначала он. Сцена масштабируется целиком под окно; навигация стрелками,
пробелом, PageUp/PageDown, Home/End, кликом по половинам экрана и свайпом; номер слайда
в адресе (`#3`); печать в PDF (Ctrl+P → «Сохранить как PDF») даёт страницы 16:9.
Проверено: 3 слайда → 3 страницы PDF.

Три раскладки: обложка (`s-title`), большое число (`s-number`), текст + фото в край
(`s-split`). Тексты в примере — заглушки.

```html
<!doctype html>
<html lang="ru">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Название доклада</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Wix+Madefor+Display:wght@400..600&family=Wix+Madefor+Text:wght@400..600&display=swap">
<style>
:root {
  --bg: oklch(98% 0.004 250); --fg: oklch(20% 0.02 250); --acc: oklch(60% 0.19 25);
  --muted: color-mix(in oklch, var(--fg) 56%, var(--bg));
  --outer: oklch(92% 0.006 250);
  --ease: cubic-bezier(.22, 1, .36, 1);
  --display: "Wix Madefor Display", system-ui, sans-serif;
  --text: "Wix Madefor Text", system-ui, sans-serif;
  color-scheme: light;
}
@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) { --bg: oklch(18% 0.012 250); --fg: oklch(95% 0.006 250); --acc: oklch(70% 0.16 25); --outer: oklch(12% 0.01 250); color-scheme: dark; }
}
:root[data-theme="dark"] { --bg: oklch(18% 0.012 250); --fg: oklch(95% 0.006 250); --acc: oklch(70% 0.16 25); --outer: oklch(12% 0.01 250); color-scheme: dark; }
* { box-sizing: border-box; }
html, body { height: 100%; margin: 0; }
body { background: var(--outer); color: var(--fg); font-family: var(--text); overflow: hidden; -webkit-font-smoothing: antialiased; }
.stage { position: absolute; left: 50%; top: 50%; width: 1920px; height: 1080px; transform: translate(-50%, -50%) scale(var(--k, .5)); }
.slide { position: absolute; inset: 0; overflow: hidden; background: var(--bg); padding: 112px 128px 88px;
  display: grid; grid-template-columns: repeat(12, 1fr); grid-template-rows: auto 1fr auto; column-gap: 32px;
  opacity: 0; visibility: hidden; transition: opacity 360ms var(--ease), visibility 0s linear 360ms; }
.slide.is-on { opacity: 1; visibility: visible; transition: opacity 360ms var(--ease); }
.slide h1, .slide h2 { margin: 0; font-family: var(--display); font-weight: 400; text-wrap: balance; }
.slide h1 { font-size: 120px; line-height: .95; letter-spacing: -.035em; }
.slide h2 { font-size: 80px; line-height: 1; letter-spacing: -.03em; }
.slide p, .slide li { margin: 0; font-size: 32px; line-height: 1.4; text-wrap: pretty; }
.foot { grid-column: 1 / -1; grid-row: 3; align-self: end; display: flex; justify-content: space-between; font-size: 20px; color: var(--muted); font-variant-numeric: tabular-nums; }
.s-title h1 { grid-column: 1 / span 10; grid-row: 2; align-self: end; }
.s-title .meta { grid-column: 1 / span 6; grid-row: 3; margin-top: 48px; color: var(--muted); }
.s-number h2 { grid-column: 1 / span 9; grid-row: 1; }
.s-number .big { grid-column: 1 / span 7; grid-row: 2; align-self: center; font: 400 300px/.85 var(--display); letter-spacing: -.05em; font-variant-numeric: tabular-nums; }
.s-number .why { grid-column: 9 / span 4; grid-row: 2; align-self: center; }
.s-split h2 { grid-column: 1 / span 6; grid-row: 1; }
.s-split ul { grid-column: 1 / span 5; grid-row: 2; align-self: center; list-style: none; padding: 0; margin: 0; }
.s-split li + li { margin-top: 24px; }
.s-split .foot { grid-column: 1 / span 6; }
.s-split .bleed { grid-column: 7 / -1; grid-row: 1 / -1; margin: -112px -128px -88px 0; background: var(--muted); }
.s-split .bleed img { width: 100%; height: 100%; object-fit: cover; }
.slide.is-on .in { animation: in 800ms var(--ease) both; animation-delay: var(--d, 0ms); }
@keyframes in { from { opacity: 0; transform: translateY(24px); filter: blur(10px); } }
@media (prefers-reduced-motion: reduce) {
  .slide, .slide.is-on { transition: none; }
  .slide.is-on .in { animation: none; }
}
@media print {
  @page { size: 1920px 1080px; margin: 0; }
  html, body { height: auto; overflow: visible; background: none; }
  .stage { position: static; transform: none; height: auto; }
  .slide { position: relative; height: 1080px; opacity: 1; visibility: visible; break-after: page; }
}
</style>
</head>
<body>
<main class="stage">
  <section class="slide s-title" aria-label="Слайд 1">
    <h1 class="in">Заголовок-вывод: что доказывает доклад</h1>
    <p class="meta in" style="--d:120ms">Автор, компания, месяц год</p>
  </section>
  <section class="slide s-number" aria-label="Слайд 2">
    <h2 class="in">Вывод, который подтверждает число</h2>
    <p class="big in" style="--d:120ms">00%</p>
    <p class="why in" style="--d:240ms">Что именно посчитано и за какой период.</p>
    <div class="foot"><span>Источник: …</span><span class="n"></span></div>
  </section>
  <section class="slide s-split" aria-label="Слайд 3">
    <h2 class="in">Что меняется для абонента</h2>
    <ul class="in" style="--d:120ms"><li>Пункт первый</li><li>Пункт второй</li><li>Пункт третий</li></ul>
    <figure class="bleed"><!-- <img src="…" alt="…"> --></figure>
    <div class="foot"><span></span><span class="n"></span></div>
  </section>
</main>
<script>
(() => {
  const stage = document.querySelector('.stage');
  const slides = [...stage.querySelectorAll('.slide')];
  slides.forEach((s, k) => s.querySelectorAll('.n').forEach(n => { n.textContent = k + 1; }));
  const fit = () => stage.style.setProperty('--k', Math.min(innerWidth / 1920, innerHeight / 1080));
  addEventListener('resize', fit); fit();
  let i = 0;
  try { i = Math.min(slides.length, Math.max(1, parseInt(location.hash.slice(1), 10) || 1)) - 1; } catch (e) {}
  function go(n) {
    i = Math.max(0, Math.min(slides.length - 1, n));
    slides.forEach((s, k) => { const on = k === i; s.classList.toggle('is-on', on); s.inert = !on; });
    try { history.replaceState(null, '', '#' + (i + 1)); } catch (e) {}
  }
  addEventListener('keydown', e => {
    if (e.metaKey || e.ctrlKey || e.altKey) return;
    if (['ArrowRight', 'ArrowDown', 'PageDown', ' ', 'Enter'].includes(e.key)) { e.preventDefault(); go(i + 1); }
    else if (['ArrowLeft', 'ArrowUp', 'PageUp', 'Backspace'].includes(e.key)) { e.preventDefault(); go(i - 1); }
    else if (e.key === 'Home') go(0);
    else if (e.key === 'End') go(slides.length - 1);
  });
  addEventListener('click', e => { if (e.target.closest('a, button, input, select, textarea, summary')) return;
    go(i + (e.clientX > innerWidth / 2 ? 1 : -1)); });
  let x0 = null;
  addEventListener('touchstart', e => { x0 = e.touches[0].clientX; }, { passive: true });
  addEventListener('touchend', e => { if (x0 === null) return; const dx = e.changedTouches[0].clientX - x0; x0 = null;
    if (Math.abs(dx) > 40) go(i + (dx < 0 ? 1 : -1)); });
  go(i);
})();
</script>
</body>
</html>
```

## 22. Картинки

**Где брать в облачной сессии.** Песочница не ходит на внешние сайты, а артефакт не
грузит картинки по чужим URL (CSP). Поэтому: попросить пользователя приложить фото к
чату или положить в папку на ноутбуке (подключённая папка → `device_stage_files`);
смотреть и подбирать референсы можно через Chrome на ноутбуке, скачивание — только с
его разрешения. Для стоков дать пользователю 3–5 конкретных английских запросов под
нишу (Unsplash, Pexels) и кредит в футере.

**Как встроить.** Сжать и вставить `data:` URI (страница ≤ 16 МБ, одна картинка
80–250 КБ). Много фото — ассеты артефакта (возможность `assets`, скилл
`artifact-capabilities`).

```python
from PIL import Image
import base64, io

def data_uri(path, max_side=1600, q=74):
    im = Image.open(path)
    im = im.convert('RGB')
    im.thumbnail((max_side, max_side))
    buf = io.BytesIO()
    im.save(buf, 'WEBP', quality=q, method=6)
    return 'data:image/webp;base64,' + base64.b64encode(buf.getvalue()).decode()
```

## 23. Проверка скриншотами (Playwright в облачной песочнице)

CDN и Google Fonts из песочницы недоступны: GSAP подставляется из локальной копии с
GitHub, Lenis и шрифты блокируются (страница должна это переживать — так заодно
проверяется запасной путь). Шрифты и итоговый вид смотреть после публикации: открыть
артефакт в Chrome пользователя и снять скриншот.

```bash
# один раз за сессию: локальная копия GSAP 3.15.0
git clone -q --depth 1 --branch 3.15.0 --filter=blob:none --sparse https://github.com/greensock/GSAP "$SCRATCH/libs/gsap" \
  && git -C "$SCRATCH/libs/gsap" sparse-checkout set dist
```
```js
// shot.cjs — node shot.cjs /путь/index.html /путь/libs/gsap/dist out
const { chromium } = require('playwright');
const path = require('path');
const [, , file, gsapDir, out = 'shot'] = process.argv;
(async () => {
  const b = await chromium.launch();
  for (const [w, h, reduce] of [[1440, 900, false], [768, 1024, false], [390, 844, false], [1440, 900, true]]) {
    const ctx = await b.newContext({ viewport: { width: w, height: h }, reducedMotion: reduce ? 'reduce' : 'no-preference', hasTouch: w < 500 });
    const p = await ctx.newPage();
    const errors = [];
    p.on('pageerror', e => errors.push(e.message));
    p.on('console', m => { if (m.type() === 'error' && !/net::|Failed to load resource/.test(m.text())) errors.push(m.text()); });
    if (gsapDir) await p.route(/cdn\.jsdelivr\.net\/npm\/gsap@[\d.]+\/dist\/(.+)$/,
      r => r.fulfill({ path: path.join(gsapDir, r.request().url().split('/dist/')[1]), contentType: 'application/javascript' }));
    await p.route(/(lenis|fonts\.googleapis|fonts\.gstatic)/, r => r.abort());
    await p.goto('file://' + path.resolve(file), { waitUntil: 'load' });
    await p.waitForTimeout(2600);                       // лесенка первого экрана
    const tag = `${out}-${w}${reduce ? '-reduce' : ''}`;
    await p.screenshot({ path: `${tag}-hero.png` });
    const H = await p.evaluate(() => document.documentElement.scrollHeight);
    for (let y = 0; y < H; y += h / 2) { await p.mouse.wheel(0, h / 2); await p.waitForTimeout(140); }
    await p.waitForTimeout(800);
    await p.screenshot({ path: `${tag}-full.png`, fullPage: true });
    const overflow = await p.evaluate(() => document.documentElement.scrollWidth - innerWidth);
    console.log(tag, 'overflow-x:', overflow, 'errors:', errors);
    await ctx.close();
  }
  await b.close();
})();
```

Полностраничный снимок после прокрутки показывает липкие и закреплённые секции в
конечном состоянии — их смотреть отдельными кадрами (`scrollTo` в середину триггера:
`ScrollTrigger.getAll()` отдаёт `start`/`end`).
