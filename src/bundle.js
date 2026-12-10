(function () {
  'use strict';
  var ICONS = __ICONS__;
  var WALL = __WALL__;
  var GODS = __GODS__;   // [{id, name, wall, plate}] in the order of the theme picker, the default first
  var BASE = (document.currentScript && document.currentScript.src) || location.href;
  GODS.forEach(function (g) { try { g.wall = new URL(g.wall, BASE).href; } catch (e) {} });
  var K = {};
  var MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

  K.icons = Object.keys(ICONS);
  K.icon = function (name) {
    return '<svg viewBox="0 0 24 24" aria-hidden="true" data-icon="' + name + '">' + (ICONS[name] || '') + '</svg>';
  };
  K.wallpaper = function () { return WALL; };
  K.reduced = function () {
    return document.documentElement.getAttribute('data-motion') === 'reduced' ||
      (window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);
  };
  function each(root, sel, fn) { Array.prototype.forEach.call(root.querySelectorAll(sel), fn); }
  function emit(el, name, detail) { el.dispatchEvent(new CustomEvent(name, { bubbles: true, detail: detail })); }

  /* Segmented: the thumb glides, labels stay where they are */
  K.segmented = function (el) {
    if (el._k) return el._k;
    var buttons = Array.prototype.slice.call(el.querySelectorAll('button'));
    var thumb = document.createElement('i');
    thumb.className = 'k-seg-thumb';
    el.insertBefore(thumb, el.firstChild);
    el.setAttribute('role', 'tablist');
    el.setAttribute('data-ready', '0');
    var index = Math.max(0, buttons.findIndex(function (b) { return b.getAttribute('aria-selected') === 'true'; }));
    function place() {
      var b = buttons[index];
      thumb.style.width = b.offsetWidth + 'px';
      thumb.style.transform = 'translateX(' + b.offsetLeft + 'px)';
    }
    function select(i, silent) {
      var from = index;
      index = Math.max(0, Math.min(buttons.length - 1, i));
      buttons.forEach(function (b, n) {
        b.setAttribute('role', 'tab');
        b.setAttribute('aria-selected', n === index ? 'true' : 'false');
        b.tabIndex = n === index ? 0 : -1;
      });
      place();
      var target = el.getAttribute('data-for');
      if (target) {
        var tabs = document.querySelector(target);
        if (tabs) {
          tabs.style.setProperty('--dir', index >= from ? 1 : -1);
          Array.prototype.forEach.call(tabs.children, function (s, n) {
            if (n === index) s.setAttribute('data-active', ''); else s.removeAttribute('data-active');
          });
        }
      }
      if (!silent) emit(el, 'change', { index: index, value: buttons[index].value || buttons[index].textContent.trim() });
    }
    buttons.forEach(function (b, n) { b.addEventListener('click', function () { select(n); }); });
    el.addEventListener('keydown', function (e) {
      if (e.key === 'ArrowRight' || e.key === 'ArrowLeft') {
        e.preventDefault();
        select(index + (e.key === 'ArrowRight' ? 1 : -1));
        buttons[index].focus();
      }
    });
    select(index, true);
    requestAnimationFrame(function () { place(); requestAnimationFrame(function () { el.setAttribute('data-ready', '1'); }); });
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(place);
    window.addEventListener('resize', place);
    el._k = { select: select, place: place, get index() { return index; } };
    return el._k;
  };

  /* Slider: keeps the filled part and the output in step */
  K.slider = function (input) {
    if (input._k) return; input._k = true;
    function sync() {
      var min = +input.min || 0, max = +input.max || 100;
      input.style.setProperty('--p', ((input.value - min) / (max - min)) * 100 + '%');
      var out = input.parentNode.querySelector('output');
      if (out) out.textContent = input.value + (input.getAttribute('data-unit') || '');
    }
    input.addEventListener('input', sync);
    sync();
  };

  /* Ring gauge */
  K.ring = function (el, value) {
    var r = 28, c = 2 * Math.PI * r;
    if (!el._k) {
      el.insertAdjacentHTML('afterbegin', '<svg viewBox="0 0 60 60"><circle class="t" cx="30" cy="30" r="' + r + '"/><circle class="v" cx="30" cy="30" r="' + r + '" stroke-dasharray="' + c + '" stroke-dashoffset="' + c + '"/></svg>');
      el._k = el.querySelector('.v');
      if (!el.querySelector('b')) el.insertAdjacentHTML('beforeend', '<b><span class="k-roll"></span>%</b>');
    }
    if (value == null) value = +el.getAttribute('data-value') || 0;
    el.setAttribute('data-value', value);
    var v = el._k;
    requestAnimationFrame(function () { v.style.strokeDashoffset = c * (1 - value / 100); });
    var roll = el.querySelector('.k-roll');
    if (roll) K.roll(roll, String(Math.round(value)));
  };

  /* Rolling numbers: every digit is a column that slides */
  K.roll = function (el, text) {
    if (text == null) text = el.getAttribute('data-value') || el.textContent;
    text = String(text);
    if (el._len !== text.length) {
      el.innerHTML = '';
      text.split('').forEach(function (ch) {
        var col = document.createElement('span');
        col.innerHTML = /\d/.test(ch) ? '<i>0</i><i>1</i><i>2</i><i>3</i><i>4</i><i>5</i><i>6</i><i>7</i><i>8</i><i>9</i>' : '<i>' + ch + '</i>';
        el.appendChild(col);
      });
      el._len = text.length;
    }
    Array.prototype.forEach.call(el.children, function (col, n) {
      var ch = text[n];
      if (/\d/.test(ch) && col.children.length === 10) col.style.transform = 'translateY(' + (-1.2 * +ch) + 'em)';
      else if (col.children.length === 1) col.firstChild.textContent = ch;
    });
    el.setAttribute('aria-label', text);
  };

  /* Text that rolls when it changes: the new text comes up, the old leaves (down when `down`) */
  K.tick = function (el, text, down) {
    text = String(text);
    var now = el.querySelector('.k-tick-now');
    if (!now) { el.classList.add('k-tick'); el.innerHTML = '<span class="k-tick-now"></span>'; now = el.firstChild; now.textContent = text; return; }
    if (now.textContent === text) return;
    Array.prototype.forEach.call(el.querySelectorAll('.k-tick-out'), function (o) { o.remove(); });
    var old = now.cloneNode(true);
    old.className = 'k-tick-out';
    el.insertBefore(old, now);
    now.textContent = text;
    if (down) el.setAttribute('data-down', ''); else el.removeAttribute('data-down');
    now.classList.remove('k-tick-in'); void now.offsetWidth; now.classList.add('k-tick-in');
    setTimeout(function () { old.remove(); }, 500);
  };

  /* The accent bar of the workspaces: one element, the leading edge moves first */
  K.ws = function (el) {
    if (el._ws) return el._ws;
    var pill = document.createElement('i');
    pill.className = 'k-ws-pill';
    el.appendChild(pill);
    el.setAttribute('data-pill', '');
    var last = -1, l = 0, r = 0, raf = 0;
    function target() {
      var b = el.querySelectorAll('button'), cur = 0;
      for (var i = 0; i < b.length; i++) if (b[i].getAttribute('aria-current') === 'true') cur = i;
      return { i: cur, l: cur * 10, r: cur * 10 + 18 };
    }
    function place() { pill.style.left = l + 'px'; pill.style.width = Math.max(5, r - l) + 'px'; }
    function move() {
      var t = target();
      if (last < 0 || K.reduced()) { l = t.l; r = t.r; last = t.i; place(); return; }
      var forward = t.i > last, l0 = l, r0 = r, start = performance.now();
      last = t.i;
      var fast = 140, slow = 220;
      function ease(x) { return 1 - Math.pow(1 - x, 3); }
      cancelAnimationFrame(raf);
      (function frame(now) {
        var a = Math.min(1, (now - start) / (forward ? slow : fast)), b = Math.min(1, (now - start) / (forward ? fast : slow));
        l = l0 + (t.l - l0) * ease(a);
        r = r0 + (t.r - r0) * ease(b);
        place();
        if (a < 1 || b < 1) raf = requestAnimationFrame(frame);
      })(start);
    }
    move();
    new MutationObserver(move).observe(el, { attributes: true, subtree: true, attributeFilter: ['aria-current'] });
    el._ws = { move: move };
    return el._ws;
  };

  /* The selection of a list glides from row to row: list[data-glide], rows with aria-selected or aria-current */
  K.glide = function (list) {
    var g = list.querySelector(':scope > .k-glide');
    if (!g) { g = document.createElement('i'); g.className = 'k-glide'; list.insertBefore(g, list.firstChild); }
    var lastTop = null;
    function place() {
      var row = list.querySelector(':scope > [aria-selected="true"], :scope > [aria-current="page"]');
      if (!row) { g.style.opacity = 0; return; }
      g.style.opacity = 1;
      var top = row.offsetTop;
      if (lastTop === null) { g.style.transition = 'none'; }
      g.style.transform = 'translateY(' + top + 'px)';
      g.style.height = row.offsetHeight + 'px';
      g.style.left = row.offsetLeft + 'px';
      g.style.width = row.offsetWidth + 'px';
      if (lastTop === null) { void g.offsetWidth; g.style.transition = ''; }
      else if (top !== lastTop) { g.classList.remove('k-nudge'); void g.offsetWidth; g.classList.add('k-nudge'); }
      lastTop = top;
    }
    if (!list._glide) {
      list._glide = true;
      new MutationObserver(function () { place(); }).observe(list, { attributes: true, subtree: true, childList: true, attributeFilter: ['aria-selected', 'aria-current'] });
    }
    place();
    return place;
  };

  /* Calendar: one month, Monday first */
  K.calendar = function (el, date) {
    var today = date || (el.getAttribute('data-date') ? new Date(el.getAttribute('data-date')) : new Date());
    var shown = new Date(today.getFullYear(), today.getMonth(), 1);
    function draw() {
      var y = shown.getFullYear(), m = shown.getMonth();
      var first = (new Date(y, m, 1).getDay() + 6) % 7;
      var days = new Date(y, m + 1, 0).getDate(), prev = new Date(y, m, 0).getDate();
      var h = '<header><b>' + MONTHS[m] + ' ' + y + '</b><span><button class="k-iconbtn" aria-label="Previous month" data-step="-1"><i class="k-icon">' + K.icon('chevron-left') + '</i></button><button class="k-iconbtn" aria-label="Next month" data-step="1"><i class="k-icon">' + K.icon('chevron-right') + '</i></button></span></header><div class="k-cal-grid">';
      'Mo Tu We Th Fr Sa Su'.split(' ').forEach(function (d) { h += '<span>' + d + '</span>'; });
      for (var i = 0; i < 42; i++) {
        var d = i - first + 1, out = d < 1 || d > days;
        var label = d < 1 ? prev + d : d > days ? d - days : d;
        var cur = !out && d === today.getDate() && m === today.getMonth() && y === today.getFullYear();
        h += '<button' + (out ? ' data-out tabindex="-1"' : '') + (cur ? ' aria-current="date"' : '') + '>' + label + '</button>';
        if (i >= 34 && d >= days) break;
      }
      el.innerHTML = h + '</div>';
      each(el, '[data-step]', function (b) {
        b.addEventListener('click', function () { shown = new Date(y, m + (+b.getAttribute('data-step')), 1); draw(); });
      });
    }
    draw();
  };

  /* Visualizer: bars driven by a level source; without one it idles on a soft synthetic signal */
  K.visualizer = function (el) {
    if (el._k) return el._k;
    var n = +el.getAttribute('data-bars') || 96, bars = [], t = 0, timer = null;
    for (var i = 0; i < n; i++) { var b = document.createElement('i'); el.appendChild(b); bars.push(b); }
    function frame(levels) {
      t += 1;
      bars.forEach(function (b, i) {
        var x = i / (n - 1), bell = Math.exp(-Math.pow((x - 0.5) / 0.26, 2));
        var v = levels ? levels[i] : bell * (0.45 + 0.4 * Math.sin(t * 0.7 + i * 0.9) * Math.sin(t * 0.23 + i * 0.31)) + 0.06 + 0.05 * Math.sin(t * 0.5 + i);
        v = Math.max(0.03, Math.min(1, v));
        b.style.transform = 'scaleY(' + v.toFixed(3) + ')';
        if (v > 0.72) b.setAttribute('data-peak', ''); else b.removeAttribute('data-peak');
      });
    }
    function start() { if (!timer && !K.reduced()) timer = setInterval(function () { if (!document.hidden) frame(); }, 110); }
    function stop() { clearInterval(timer); timer = null; }
    frame();
    if (el.getAttribute('data-paused') == null) start();
    el._k = { frame: frame, start: start, stop: stop };
    return el._k;
  };

  /* Carousel of slanted cards. Geometry mirrors bundle.css: card 96, selected 420, overlap 37, gap 3 */
  K.carousel = function (el) {
    if (el._k) return el._k;
    var track = el.querySelector('.k-carousel-track');
    var cards = Array.prototype.slice.call(track.children);
    if (!cards.length) return null;
    var index = Math.max(0, cards.findIndex(function (c) { return c.getAttribute('aria-selected') === 'true'; }));
    var STEP = 96 - 37 + 3, WIDE = 420, OVER = 37;
    function select(i, silent) {
      index = Math.max(0, Math.min(cards.length - 1, i));
      cards.forEach(function (c, n) { c.setAttribute('aria-selected', n === index ? 'true' : 'false'); c.tabIndex = n === index ? 0 : -1; });
      track.style.transform = 'translate(' + (-(index * STEP - OVER + WIDE / 2)) + 'px, -50%)';
      if (!silent) emit(el, 'change', { index: index, value: cards[index].getAttribute('data-value') });
    }
    cards.forEach(function (c, n) {
      c.addEventListener('click', function (e) {
        if (n === index) emit(el, 'apply', { index: n, value: c.getAttribute('data-value'), x: e.clientX, y: e.clientY });
        else select(n);
      });
    });
    el.addEventListener('keydown', function (e) {
      if (e.key === 'ArrowRight') { e.preventDefault(); select(index + 1); cards[index].focus(); }
      if (e.key === 'ArrowLeft') { e.preventDefault(); select(index - 1); cards[index].focus(); }
    });
    el.addEventListener('wheel', function (e) { e.preventDefault(); select(index + (e.deltaY > 0 || e.deltaX > 0 ? 1 : -1)); }, { passive: false });
    select(index, true);
    el._k = { select: select, get index() { return index; } };
    return el._k;
  };

  /* Circular reveal from a point. Resolves when the circle covers the layer */
  K.reveal = function (layer, x, y) {
    var r = layer.getBoundingClientRect();
    layer.style.setProperty('--x', (x - r.left) + 'px');
    layer.style.setProperty('--y', (y - r.top) + 'px');
    layer.removeAttribute('data-on');
    void layer.offsetWidth;
    layer.setAttribute('data-on', '');
    return new Promise(function (resolve) {
      var done = false;
      function end() { if (!done) { done = true; resolve(); } }
      layer.addEventListener('transitionend', end, { once: true });
      setTimeout(end, K.reduced() ? 20 : 900);
    });
  };

  /* Dock: a thin tab on the bottom edge. It rises and widens when the pointer reaches the edge,
     and panels grow out of the button that opened them */
  K.dock = function (el) {
    if (el._k) return el._k;
    var edge = el.querySelector('.k-edge'), inner = el.querySelector('.k-edge-in');
    var zone = el.parentNode && el.parentNode.classList.contains('k-dockbar') ? el.parentNode : el;
    var openBtn = null, timer = null, inside = false, pinned = el.hasAttribute('data-pinned');
    function measure() { el.style.setProperty('--w', Math.ceil(inner.scrollWidth) + 2 + 'px'); }
    function show() { clearTimeout(timer); measure(); el.setAttribute('data-out', ''); }
    function hide() {
      clearTimeout(timer);
      timer = setTimeout(function () {
        if (inside || openBtn || pinned || el.contains(document.activeElement)) return;
        el.removeAttribute('data-out');
      }, 420);
    }
    function close() {
      each(el, '.k-panel[data-open]', function (p) { p.removeAttribute('data-open'); });
      each(edge, '[aria-expanded="true"]', function (b) { b.setAttribute('aria-expanded', 'false'); });
      openBtn = null;
      hide();
    }
    function open(btn) {
      var panel = el.querySelector(btn.getAttribute('data-panel'));
      if (!panel) return;
      var same = openBtn === btn;
      each(el, '.k-panel[data-open]', function (p) { p.removeAttribute('data-open'); });
      each(edge, '[aria-expanded="true"]', function (b) { b.setAttribute('aria-expanded', 'false'); });
      openBtn = null;
      if (same) { hide(); return; }
      show();
      var pr = el.getBoundingClientRect(), br = btn.getBoundingClientRect();
      var w = panel.offsetWidth, center = br.left + br.width / 2 - pr.left - (pr.width / 2 - w / 2);
      panel.style.transformOrigin = Math.max(0, Math.min(w, center)) + 'px 100%';
      panel.setAttribute('data-open', '');
      btn.setAttribute('aria-expanded', 'true');
      openBtn = btn;
      var tab = btn.getAttribute('data-tab'), seg = panel.querySelector('.k-seg');
      if (seg && seg._k) { if (tab != null) seg._k.select(+tab, true); setTimeout(seg._k.place, 0); }
      each(panel, '.k-ring', function (r) { K.ring(r, 0); setTimeout(function () { K.ring(r, +r.getAttribute('data-target') || 0); }, 160); });
      emit(el, 'open', { panel: panel });
    }
    each(edge, 'button[data-panel]', function (b) {
      b.setAttribute('aria-expanded', 'false');
      b.addEventListener('click', function (e) { e.stopPropagation(); open(b); });
    });
    zone.addEventListener('mouseenter', function () { inside = true; show(); });
    zone.addEventListener('mouseleave', function () { inside = false; hide(); });
    edge.addEventListener('click', function () { show(); });
    el.addEventListener('focusin', show);
    el.addEventListener('focusout', hide);
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape') close(); });
    document.addEventListener('click', function (e) { if (!el.contains(e.target)) close(); });
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(measure);
    measure();
    if (pinned) show();
    el._k = { open: open, close: close, show: show, hide: hide };
    return el._k;
  };

  /* Fuzzy match. Every query character must appear in order. Word starts and runs score higher,
     so "tp" finds "Theme picker" and "lscs" finds "Lock screen :: Clock style". Returns null or
     { score, hits } where hits are the matched character positions, for highlighting. */
  K.fuzzy = function (query, text) {
    var q = query.toLowerCase().replace(/\s+/g, ''), t = text.toLowerCase();
    if (!q) return { score: 0, hits: [] };
    var hits = [], score = 0, ti = 0, last = -2;
    for (var qi = 0; qi < q.length; qi++) {
      var c = q[qi], found = -1;
      for (var j = ti; j < t.length; j++) {
        if (t[j] !== c) continue;
        var start = j === 0 || /[\s\-_/.:>]/.test(t[j - 1]);
        if (start || found < 0) { found = j; if (start) break; }
      }
      if (found < 0) return null;
      var atStart = found === 0 || /[\s\-_/.:>]/.test(t[found - 1]);
      score += 10 + (atStart ? 14 : 0) + (found === last + 1 ? 9 : 0) - Math.min(found - ti, 8);
      hits.push(found); last = found; ti = found + 1;
    }
    if (t.indexOf(q) === 0) score += 24;
    else if (t.indexOf(q) > 0) score += 10;
    score -= t.length * 0.15;
    return { score: score, hits: hits };
  };

  /* Wraps the matched characters of text in <b>, escaping the rest */
  K.mark = function (text, hits) {
    var out = '', set = {};
    (hits || []).forEach(function (h) { set[h] = 1; });
    for (var i = 0; i < text.length; i++) {
      var ch = text[i].replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
      out += set[i] ? '<b>' + ch + '</b>' : ch;
    }
    return out;
  };

  /* Dismiss with the exit animation, then remove */
  K.dismiss = function (el, cls) {
    el.classList.add(cls || 'k-notif-out');
    var done = false;
    function end() { if (!done) { done = true; if (el.parentNode) el.parentNode.removeChild(el); } }
    el.addEventListener('animationend', end, { once: true });
    setTimeout(end, 500);
  };

  /* The theme the page shows: data-theme on <html> (the design system page sets it), else the default */
  K.gods = GODS;
  K.theme = function () {
    var id = document.documentElement.getAttribute('data-theme');
    return GODS.some(function (g) { return g.id === id; }) ? id : GODS[0].id;
  };
  K.god = function (id) {
    id = id || K.theme();
    for (var i = 0; i < GODS.length; i++) if (GODS[i].id === id) return GODS[i];
    return GODS[0];
  };
  /* Calls fn(id) now and every time the page switches theme */
  K.onTheme = function (fn) {
    fn(K.theme());
    var last = K.theme();
    new MutationObserver(function () { var id = K.theme(); if (id !== last) { last = id; fn(id); } })
      .observe(document.documentElement, { attributes: true, attributeFilter: ['data-theme'] });
  };
  /* Wallpapers that follow the theme: .k-wall[data-follow] and img[data-follow] */
  function follow(root) {
    var walls = [], imgs = [], names = [], plates = [];
    each(root, '.k-wall[data-follow]', function (w) { walls.push(w); });
    each(root, 'img[data-follow]', function (i) { imgs.push(i); });
    each(root, '[data-follow-name]', function (n) { names.push(n); });
    each(root, '[data-follow-plate]', function (n) { plates.push(n); });
    if (!walls.length && !imgs.length && !names.length && !plates.length) return;
    K.onTheme(function (id) {
      var g = K.god(id);
      walls.forEach(function (w) { w.style.backgroundImage = 'url("' + g.wall + '")'; });
      imgs.forEach(function (i) { i.src = g.wall; });
      names.forEach(function (n) { n.textContent = g.name; });
      plates.forEach(function (n) { n.textContent = g.plate; });
    });
  }

  // Direct manipulation (motion.md): what the pointer is on answers where it stands, a press lights
  // the rows and cards it runs past, a panel is cut in like an engraving with K.engrave(el, x, y).
  var REACH = 260, WAVE = 1.8;
  function echoes(root) {
    var doc = root.nodeType === 9 ? root : root.ownerDocument;
    doc.addEventListener('pointerdown', function (e) {
      if (K.reduced()) return;
      each(root, '.k-row, .k-hit, .k-card, .k-chip', function (el) {
        var r = el.getBoundingClientRect();
        var d = Math.hypot(e.clientX - (r.left + r.width / 2), e.clientY - (r.top + r.height / 2));
        if (d > REACH * 1.6) return;
        el.style.setProperty('--k-echo-delay', Math.round(d / WAVE) + 'ms');
        replay(el, 'k-echo');
      });
    });
  }
  /// Cuts el in like an engraving from x, y (pixels in el, or its middle of the top edge)
  K.engrave = function (el, x, y) {
    if (K.reduced()) return;
    el.style.setProperty('--k-ox', x === undefined ? '50%' : x + 'px');
    el.style.setProperty('--k-oy', y === undefined ? '0%' : y + 'px');
    replay(el, 'k-cut');
    el.addEventListener('animationend', function end(ev) { if (ev.animationName === 'k-cut') { el.classList.remove('k-cut'); el.removeEventListener('animationend', end); } });
  };

  /* Table: a header button sorts by its column (numbers as numbers); Up and Down move between rows, Enter opens one */
  K.table = function (table) {
    if (table._k) return table._k;
    var body = table.tBodies[0], heads = table.tHead ? table.tHead.rows[0].cells : [];
    function rows() { return Array.prototype.slice.call(body.rows); }
    function key(td) { return td ? (td.getAttribute('data-sort') || td.textContent.trim()) : ''; }
    function sort(index, dir) {
      var num = heads[index].classList.contains('k-num');
      Array.prototype.forEach.call(heads, function (th, i) { if (i === index) th.setAttribute('aria-sort', dir); else th.removeAttribute('aria-sort'); });
      rows().sort(function (a, b) {
        var x = key(a.cells[index]), y = key(b.cells[index]);
        var c = num ? parseFloat(x) - parseFloat(y) : x.localeCompare(y, undefined, { numeric: true });
        return dir === 'descending' ? -c : c;
      }).forEach(function (r, n) {
        body.appendChild(r);
        if (!K.reduced()) { r.style.setProperty('--i', n); replay(r, 'k-enter'); }
      });
      emit(table, 'k-sort', { column: index, direction: dir });
    }
    Array.prototype.forEach.call(heads, function (th, i) {
      var b = th.querySelector('button');
      if (b) b.addEventListener('click', function () { sort(i, th.getAttribute('aria-sort') === 'ascending' ? 'descending' : 'ascending'); });
    });
    function select(r) {
      rows().forEach(function (x) { x.setAttribute('aria-selected', x === r ? 'true' : 'false'); });
      emit(table, 'k-select', { row: r });
    }
    body.addEventListener('click', function (e) { var r = e.target.closest('tr'); if (r && r.hasAttribute('tabindex')) select(r); });
    body.addEventListener('keydown', function (e) {
      var r = e.target.closest('tr'), list = rows(), i = list.indexOf(r);
      if (i < 0) return;
      if (e.key === 'ArrowDown' && list[i + 1]) { e.preventDefault(); list[i + 1].focus(); }
      if (e.key === 'ArrowUp' && list[i - 1]) { e.preventDefault(); list[i - 1].focus(); }
      if (e.key === 'Enter') { e.preventDefault(); select(r); emit(table, 'k-open', { row: r }); }
    });
    return (table._k = { sort: sort, select: select });
  };

  /* Log stream: stays on the newest line while you are there; scrolled back, a button brings you down. The filter hides what does not match */
  K.log = function (el) {
    if (el._k) return el._k;
    var box = el.querySelector('.k-log-lines'), field = el.querySelector('header input'), jump = el.querySelector(':scope > .k-btn');
    function atEnd() { return box.scrollHeight - box.scrollTop - box.clientHeight < 8; }
    function behind(on) { if (on) el.setAttribute('data-behind', ''); else el.removeAttribute('data-behind'); }
    function filter(q) {
      q = (q || '').toLowerCase();
      each(box, '.k-line', function (l) {
        var span = l.querySelector('span'), text = span.__t || (span.__t = span.textContent), at = q ? text.toLowerCase().indexOf(q) : -1;
        l.hidden = !!q && l.textContent.toLowerCase().indexOf(q) < 0;
        span.textContent = at < 0 ? text : text.slice(0, at);
        if (at < 0) return;
        var m = document.createElement('mark');
        m.textContent = text.slice(at, at + q.length);
        span.appendChild(m);
        span.appendChild(document.createTextNode(text.slice(at + q.length)));
      });
      behind(!atEnd());
    }
    function add(line) {
      var follow = atEnd(), l = document.createElement('div');
      l.className = 'k-line k-enter';
      l.setAttribute('data-level', line.level || 'info');
      ['time', 'b', 'em', 'span'].forEach(function (tag, n) {
        var c = document.createElement(tag);
        c.textContent = [line.time, line.host, line.level || 'info', line.text][n] || '';
        l.appendChild(c);
      });
      box.appendChild(l);
      if (field && field.value) filter(field.value);
      if (follow) box.scrollTop = box.scrollHeight; else behind(true);
    }
    box.addEventListener('scroll', function () { behind(!atEnd()); });
    if (jump) jump.addEventListener('click', function () { box.scrollTo({ top: box.scrollHeight, behavior: K.reduced() ? 'auto' : 'smooth' }); });
    if (field) field.addEventListener('input', function () { filter(field.value); });
    box.scrollTop = box.scrollHeight;
    return (el._k = { add: add, filter: filter });
  };

  /* Metric: its line from data-values (oldest first), the threshold from data-limit; the line draws itself in */
  K.metric = function (el) {
    var vals = (el.getAttribute('data-values') || '').split(',').map(parseFloat).filter(function (v) { return !isNaN(v); });
    var svg = el.querySelector('svg');
    if (vals.length < 2 || !svg) return;
    var limit = parseFloat(el.getAttribute('data-limit')), w = 104, h = 26;
    var all = isNaN(limit) ? vals : vals.concat([limit]);
    var lo = Math.min.apply(null, all.concat([0])), span = (Math.max.apply(null, all) - lo) || 1;
    function y(v) { return (h - (v - lo) / span * h).toFixed(1); }
    var pts = vals.map(function (v, i) { return (i / (vals.length - 1) * w).toFixed(1) + ',' + y(v); });
    var end = pts[pts.length - 1].split(',');
    svg.setAttribute('viewBox', '0 0 ' + w + ' ' + h);
    svg.setAttribute('aria-hidden', 'true');
    svg.innerHTML = (isNaN(limit) ? '' : '<line x1="0" x2="' + w + '" y1="' + y(limit) + '" y2="' + y(limit) + '"></line>') +
      '<polyline pathLength="1" points="' + pts.join(' ') + '"></polyline><circle r="2" cx="' + end[0] + '" cy="' + end[1] + '"></circle>';
  };

  /* Approval: the time left runs down as a line; a decision shows its outcome where the buttons were */
  K.approval = function (el) {
    if (el._k) return el._k;
    var total = parseInt(el.getAttribute('data-seconds'), 10) || 0, left = total, timer = null;
    var time = el.querySelector('header time'), out = el.querySelector('footer output');
    function show() {
      if (time) time.textContent = Math.floor(left / 60) + ':' + ('0' + left % 60).slice(-2) + ' left';
      el.style.setProperty('--left', (left / total * 100) + '%');
    }
    function decide(state, text) {
      clearInterval(timer);
      el.setAttribute('data-state', state);
      if (out) {
        out.innerHTML = '<i class="k-icon">' + K.icon(state === 'approved' ? 'circle-check' : state === 'denied' ? 'circle-x' : 'clock') + '</i>';
        out.appendChild(document.createTextNode(text || ''));
      }
      emit(el, 'k-decide', { state: state });
    }
    each(el, '[data-decide]', function (b) {
      b.addEventListener('click', function () { decide(b.getAttribute('data-decide'), b.getAttribute('data-outcome')); });
    });
    if (total > 0 && el.getAttribute('data-state') === 'pending') {
      show();
      timer = setInterval(function () { left -= 1; show(); if (left <= 0) decide('expired', el.getAttribute('data-expired')); }, 1000);
    }
    return (el._k = { decide: decide });
  };

  K.hydrate = function (root) {
    root = root || document;
    each(root, '.k-icon[data-icon]', function (i) { if (!i.firstChild) i.innerHTML = K.icon(i.getAttribute('data-icon')); });
    each(root, '.k-wall[data-chart]', function (w) { if (!w.firstChild) w.innerHTML = WALL; });
    each(root, '.k-seg', K.segmented);
    each(root, '.k-slider input', K.slider);
    each(root, '.k-ring[data-value]', function (r) { K.ring(r); });
    each(root, '.k-roll[data-value]', function (r) { K.roll(r); });
    each(root, '.k-ws', K.ws);
    each(root, '[data-glide]', K.glide);
    each(root, '.k-cal', function (c) { if (!c.firstChild) K.calendar(c); });
    each(root, '.k-viz', K.visualizer);
    each(root, '.k-carousel', K.carousel);
    each(root, '.k-dock', K.dock);
    each(root, 'table.k-table', K.table);
    each(root, '.k-log', K.log);
    each(root, '.k-metric[data-values]', K.metric);
    each(root, '.k-approval[data-state]', K.approval);
    if (!root.__kFollow) { root.__kFollow = true; follow(root); }
    if (!root.__kEcho) { root.__kEcho = true; echoes(root); }
    if (!root.__kSwap) { root.__kSwap = true; swaps(root); }
  };

  // A symbol replaced in place pops in; a count that changes bumps. Restarting a CSS animation needs the class
  // removed, a reflow, and the class back.
  function replay(el, cls) {
    el.classList.remove(cls);
    void el.offsetWidth;
    el.classList.add(cls);
  }
  function swaps(root) {
    if (!window.MutationObserver) return;
    var node = root.nodeType === 9 ? root.documentElement : root;
    new MutationObserver(function (list) {
      if (K.reduced()) return;
      list.forEach(function (m) {
        var t = m.target.nodeType === 3 ? m.target.parentNode : m.target;
        if (!t || !t.classList) return;
        if (t.classList.contains('k-icon') && m.type === 'childList' && m.removedNodes.length) {
          var svg = t.querySelector('svg');
          if (svg) replay(svg, 'k-symbol-pop');
        }
        var badge = t.closest && t.closest('.k-badge-count');
        if (badge) replay(badge, 'k-count-bump');
      });
    }).observe(node, { childList: true, characterData: true, subtree: true });
  }

  window.Kit = K;
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', function () { K.hydrate(document); });
  else K.hydrate(document);
})();
