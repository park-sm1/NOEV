/* 스크롤 장면. 화면 위치를 부드럽게 따라가서 휠 한 칸에 장면이 뛰지 않는다. */
(() => {
  const root = document.documentElement, X = [.14, .38, .62, .86], cl = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v)), seg = (p, a, b) => cl((p - a) / (b - a)), sm = t => t * t * (3 - 2 * t);
  const story = $('.story'), stage = $('.stage'), caps = $$('.cap'), trk = $('.trk'), dots = $$('.dot'), ents = $$('.ent'), dog = $('.s-dog'), arc = $('.arc'), ap = $('.arc path'), al = $('.arcl'), rep = $('.rep');
  const K = [[0, -.04], [.07, X[0]], [.1, X[0]], [.18, X[1]], [.225, X[1]], [.295, X[2]], [.34, X[2]], [.42, X[3]], [.69, X[3]], [.8, 1.18]], B = [[-.1, .11], [.14, .46], [.49, .68], [.745, 2]];
  let W, H, top0, len, dw, R, cur = scrollY, vel = 0, last = 0, raf = 0, calm = root.classList.contains('calm');
  function measure() {
    if (home.hidden) return; W = stage.clientWidth; H = stage.clientHeight; const o = story.getBoundingClientRect(); top0 = o.top + scrollY; len = o.height - H; dw = dog.offsetWidth; const LY = H * .66, h = Math.min(94, H * .11);
    dots.forEach((d, i) => d.style.left = X[i] * W + 'px'); ents.forEach((e, i) => e.style.left = X[i] * W - e.offsetWidth / 2 + 'px');
    R = X.map(x => [(.5 - x) * W * .8, -H * .2]); const a = X[0] * W, b = X[3] * W; arc.setAttribute('width', W); arc.setAttribute('height', H);
    ap.setAttribute('d', `M${a} ${LY - 24} C${a + W * .1} ${LY - h * 1.5},${b - W * .1} ${LY - h * 1.5},${b} ${LY - 24}`); al.style.left = '50%'; al.style.top = LY - h * 1.13 - 5 + 'px';
  }
  function draw() {
    document.body.classList.toggle('scrolled', scrollY > 20); if (home.hidden || calm || !W) return;
    const p = cl((cur - top0) / len); if (cur < top0 - H || cur > top0 + len + H) return;
    caps.forEach((c, i) => { const o = sm(Math.min(seg(p, B[i][0], B[i][0] + .035), 1 - seg(p, B[i][1], B[i][1] + .03))); c.style.opacity = o; c.style.transform = `translateY(${(1 - o) * 14}px)`; c.style.visibility = o ? 'visible' : 'hidden'; });
    let n = 0; while (n < K.length - 2 && p > K[n + 1][0]) n++; const cx = W * (K[n][1] + (K[n + 1][1] - K[n][1]) * sm(seg(p, K[n][0], K[n + 1][0]))), stop = K[n][1] === K[n + 1][1], scr = stop && n > 1 && p < .48, sit = stop && !scr;
    dog.classList.toggle('scr', scr); [!stop, scr, sit].forEach((v, i) => dog.children[i].style.visibility = v ? 'visible' : 'hidden'); dog.style.transform = `translate3d(${cx - dw / 2}px,0,0) scaleX(-1)`; dog.style.opacity = 1 - seg(p, .77, .8);
    const a = Math.sin(cx / 17) * 15 * cl(Math.abs(vel) / 260); $('.lf', dog).style.transform = `rotate(${a}deg)`; $('.lb', dog).style.transform = `rotate(${-a}deg)`;
    const gone = 1 - sm(seg(p, .69, .74)); trk.style.opacity = gone;
    X.forEach((x, i) => { const on = sm(cl((cx - x * W + 46) / 46)), m = sm(seg(p, .69, .78)); dots[i].style.transform = `scale(${on})`; dots[i].style.opacity = gone; ents[i].style.transform = `translate3d(${R[i][0] * m}px,${R[i][1] * m + (1 - on) * 12}px,0)`; ents[i].style.opacity = on * (1 - seg(m, .05, .55)); });
    const s = sm(seg(p, .49, .6)); ap.style.strokeDashoffset = 1 - s; ap.style.opacity = (s ? 1 : 0) * gone; al.style.opacity = seg(p, .58, .62) * (1 - seg(p, .68, .72));
    const r = sm(seg(p, .73, .85)); rep.style.opacity = sm(seg(p, .745, .8)); rep.style.transform = `translate3d(0,${(1 - r) * 90}px,0) scale(${.95 + .05 * r})`; rep.style.visibility = p > .73 ? 'visible' : 'hidden';
  }
  function loop(t) { const dt = Math.min(50, t - last || 16); last = t; const d = scrollY - cur, st = Math.abs(d) > innerHeight * 2.2 ? d : d * (1 - Math.exp(-dt / 90)); cur += st; vel += (st / dt * 1000 - vel) * .25; if (Math.abs(scrollY - cur) < .3 && Math.abs(vel) < 4) { cur = scrollY; vel = 0; draw(); raf = 0; return; } draw(); raf = requestAnimationFrame(loop); }
  const kick = () => { if (!raf) { last = performance.now(); raf = requestAnimationFrame(loop); } };
  addEventListener('scroll', kick, { passive: true });
  window.noevMeasure = () => { measure(); cur = scrollY; draw(); }; addEventListener('resize', noevMeasure); document.fonts?.ready.then(noevMeasure); addEventListener('load', noevMeasure);

  function reveal() {
    if (calm || root.classList.contains('rv') || !('IntersectionObserver' in window)) return; root.classList.add('rv');
    const io = new IntersectionObserver(es => es.forEach(e => { if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); } }), { threshold: .2, rootMargin: '0px 0px -6% 0px' }), see = (e, c, i) => { if (c) e.classList.add(c); if (i !== undefined) e.style.setProperty('--i', i); io.observe(e); };
    $$('#home .h2').forEach(h => { if (!$('.r-line', h)) h.innerHTML = h.innerHTML.split(/<br\s*\/?>/).map((t, i) => `<span class="r-line" style="--i:${i}"><span>${t}</span></span>`).join(''); io.observe(h); });
    $$('#home .sub').forEach(e => see(e, 'r-up', 1)); $$('.uses article').forEach((e, i) => see(e, 'r-up', i)); see($('#home .bbox'), 'r-up', 1); see($('.demo')); see($('.days')); see($('.rng')); see($('.fx'), 'r-up', 1); $$('.faq details').forEach((e, i) => see(e, 'r-up', Math.min(i, 3)));
    const pl = $('.pals'); [...pl.children].forEach((p, i) => p.style.setProperty('--i', i)); see(pl); see($('.end .btn'), 'r-up', 2);
  }
  /* 브라우저의 부드러운 스크롤이 꺼진 기기에서, 움직임을 켰을 때만 휠을 이어서 굴린다 */
  let to = 0, on = 0, pos = 0, lt = 0; const sysCalm = matchMedia('(prefers-reduced-motion:reduce)').matches;
  const inner = (e, dy) => { for (let n = e.target; n && n !== document.body; n = n.parentElement) { if (n.scrollHeight > n.clientHeight + 1 && /auto|scroll/.test(getComputedStyle(n).overflowY)) return true; } return false; };
  const roll = t => { const dt = Math.min(50, t - lt); lt = t; if (Math.abs(scrollY - pos) > 3) { on = 0; return; } pos += (to - pos) * (1 - Math.exp(-dt / 85)); if (Math.abs(to - pos) < .5) { scrollTo(0, to); on = 0; return; } scrollTo(0, pos); requestAnimationFrame(roll); };
  addEventListener('wheel', e => { if (!sysCalm || calm || e.ctrlKey || e.shiftKey || document.body.classList.contains('locked')) return; const dy = e.deltaMode === 1 ? e.deltaY * 33 : e.deltaY; if (Math.abs(dy) < 60 || inner(e, dy)) return; e.preventDefault(); if (!on) to = pos = scrollY; to = cl(to + dy, 0, root.scrollHeight - innerHeight); if (!on) { on = 1; lt = performance.now(); requestAnimationFrame(roll); } }, { passive: false });

  const mb = $$('.motion'), label = () => mb.forEach(b => b.textContent = calm ? (b.classList.contains('onlycalm') ? '움직이는 장면으로 보기' : '움직임 켜기') : '움직임 끄기'); label();
  const flip = () => { calm = !calm; try { localStorage.setItem('noev-motion', calm ? 'off' : 'on'); } catch (e) { } root.classList.toggle('calm', calm); if (calm) { root.classList.remove('rv'); $$('.cap,.rep').forEach(e => e.removeAttribute('style')); } label(); reveal(); noevMeasure(); toast(calm ? '움직임을 껐어요.' : '움직임을 켰어요.'); };
  mb.forEach(b => b.onclick = flip);
  $('[data-top]').onclick = e => { e.preventDefault(); scrollTo({ top: 0, behavior: calm ? 'auto' : 'smooth' }); };
  reveal(); noevMeasure();
})();
