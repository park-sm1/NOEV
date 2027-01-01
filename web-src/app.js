/* NOEV 웹앱. 회원가입과 서버가 없고, 모든 내용은 이 브라우저에만 저장된다. */
const $ = (s, r = document) => r.querySelector(s), $$ = (s, r = document) => [...r.querySelectorAll(s)];
const esc = t => String(t ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const uid = () => Date.now().toString(36) + Math.random().toString(36).slice(2, 6);
const pad = n => String(n).padStart(2, '0');
const iso = (d = new Date()) => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
const day = s => { const [y, m, d] = s.split('-').map(Number); return new Date(y, m - 1, d); };
const daysAgo = s => s ? Math.round((day(iso()) - day(s)) / 864e5) : 0;
const shift = n => { const d = new Date(); d.setDate(d.getDate() - n); return iso(d); };
const md = s => { const d = day(s); return (Math.abs(daysAgo(s)) > 300 ? d.getFullYear() + '년 ' : '') + `${d.getMonth() + 1}월 ${d.getDate()}일`; };
const ago = n => n <= 0 ? '오늘' : n === 1 ? '어제' : `${n}일 전`;
const josa = (w, a, b) => { const c = (w || '').charCodeAt((w || '').length - 1); return w + ((c - 0xac00) % 28 > 0 && c >= 0xac00 && c <= 0xd7a3 ? a : b); };
const isDog = sp => sp === 'dog';

/* ───────── 저장 ───────── */
const KEY = 'noev-v2';
let S = { v: 2, pets: [], eps: [], plan: [], draft: null }, canStore = true;
try { const r = JSON.parse(localStorage.getItem(KEY)); if (r && r.v === 2) S = { ...S, ...r }; } catch (e) { canStore = false; }
function save() {
  try { localStorage.setItem(KEY, JSON.stringify(S)); canStore = true; }
  catch (e) { canStore = false; toast('이 브라우저에 저장하지 못했어요. 정리한 내용을 이미지나 글로 먼저 보관해 주세요.'); }
}
const petOf = id => S.pets.find(p => p.id === id);
const epOf = id => S.eps.find(e => e.id === id);

let toastT;
function toast(t) { const b = $('#toast'); b.textContent = t; b.classList.add('on'); clearTimeout(toastT); toastT = setTimeout(() => b.classList.remove('on'), 3200); }

/* ───────── 정리하기 (한 화면에 질문 하나) ───────── */
let D = S.draft, at = D?.at || 0, dir = 1;
const symDet = d => (SYM[d.main].det || []).map(q => ({ ...q, o: q.o.map(o => typeof o === 'string' ? o : isDog(d.sp) ? o.d : o.c).filter(Boolean) }));
function steps(d) {
  const a = ['red', 'since', 'freq', ...symDet(d).map((_, i) => 'det' + i), 'trend', 'daily', 'recent', 'extra'];
  if (d.main === 'etc') a.unshift('name');
  if (!d.pet) a.push('pet');
  return a;
}
function begin(main, sp) {
  const same = S.pets.filter(p => p.sp === sp && !p.gone);
  D = { id: uid(), main, sp, pet: same.length === 1 ? same[0].id : null, ask: same.length > 1, red: null, det: {}, daily: {}, recent: [], photos: [], made: iso() };
  at = 0; dir = 1; S.draft = D; save(); go('ask');
}
const chip = (v, on, k, multi) => `<button type="button" class="opt" data-a="pick" data-k="${k}" data-m="${multi ? 1 : ''}" data-v="${esc(v)}" aria-pressed="${!!on}">${esc(v)}</button>`;
function vAsk() {
  if (!D || !SYM[D.main]) { go(''); return ''; }
  const list = steps(D); at = Math.min(at, list.length - 1);
  const st = list[at], sy = SYM[D.main], p = petOf(D.pet);
  let q = '', h = '', body = '', next = 1, skip = 1;
  if (D.ask) {
    q = '어느 아이인가요?'; skip = 0; next = 0;
    body = S.pets.filter(x => x.sp === D.sp && !x.gone).map(x => `<button type="button" class="opt" data-a="whichpet" data-v="${x.id}">${esc(x.n || '이름 없음')}</button>`).join('') + '<button type="button" class="opt" data-a="whichpet" data-v="">다른 아이</button>';
    body = `<div class="opts">${body}</div>`;
  } else if (st === 'name') {
    q = '어떤 모습이 걱정되세요?'; h = '보이는 대로 짧게 적어 주세요.';
    body = `<input class="inp" id="w-name" maxlength="40" value="${esc(D.name)}" placeholder="예: 머리를 자꾸 흔들어요" autocomplete="off">`; skip = 0;
  } else if (st === 'red') {
    q = '지금 이런 모습이 보이나요?'; h = '하나라도 보이면 눌러 주세요. 정리보다 전화가 먼저입니다.';
    body = `<div class="opts red">${[...(sy.red || []), ...RED].map(r => `<button type="button" class="opt" data-a="red" data-v="${esc(r)}">${esc(r)}</button>`).join('')}</div>`;
    skip = 0; next = '없어요, 계속할게요';
  } else if (st === 'since') {
    q = D.main === 'noeat' ? '언제부터 잘 안 먹었나요?' : '언제 처음 알아챘나요?'; h = '정확하지 않아도 괜찮아요. 산책, 미용, 명절처럼 기억나는 날을 떠올려 보세요.';
    body = `<div class="opts">${SINCE.map(([t, n]) => `<button type="button" class="opt" data-a="since" data-n="${n}" data-v="${t}" aria-pressed="${D.sinceT === t}">${t}</button>`).join('')}</div>
      <label class="date">날짜를 알아요<input type="date" id="w-date" max="${iso()}" value="${D.sinceT === '날짜' ? D.onset : ''}"></label>`;
  } else if (st === 'freq') {
    q = sy.freqQ; body = `<div class="opts">${sy.freq.map(o => chip(o, D.freq === o, 'freq')).join('')}</div>`;
  } else if (st.startsWith('det')) {
    const x = symDet(D)[+st.slice(3)], cur = [].concat(D.det[x.k] || []);
    q = x.q; h = x.m ? '보이는 것을 모두 골라 주세요.' : '';
    body = `<div class="opts">${x.o.map(o => chip(o, cur.includes(o), 'det.' + x.k, x.m)).join('')}</div>`;
  } else if (st === 'trend') {
    q = '처음보다 어떤가요?'; body = `<div class="opts">${TREND.map(o => chip(o, D.trend === o, 'trend')).join('')}</div>`;
  } else if (st === 'daily') {
    q = '평소와 달라진 게 있나요?'; h = '그대로면 바꾸지 않아도 됩니다.';
    body = `<div class="rows">${Object.entries(DAILY).filter(([k]) => !(k === '밥' && D.main === 'noeat')).map(([k, o]) => `<div class="rowq"><b>${k}</b><div class="segs" role="group" aria-label="${k}">${o.map((v, i) => `<button type="button" data-a="daily" data-k="${k}" data-v="${v}" aria-pressed="${(D.daily[k] || o[0]) === v}">${v}</button>`).join('')}</div></div>`).join('')}</div>`; skip = 0;
  } else if (st === 'recent') {
    q = '그 무렵 바뀐 것이 있나요?'; h = `한 달 안에 있었던 일을 모두 골라 주세요. 없으면 다음으로 넘어가세요.`;
    body = `<div class="opts">${RECENT.map(o => chip(o, D.recent.includes(o), 'recent', 1)).join('')}</div>${D.recent.length ? `<div class="when">${D.recent.map(r => `<label class="date">${esc(r)}<input type="date" data-rd="${esc(r)}" max="${iso()}" value="${(D.rd || {})[r] || ''}"></label>`).join('')}<p class="hint">날짜를 알면 적어 주세요. 몰라도 됩니다.</p></div>` : ''}`; skip = 0;
  } else if (st === 'extra') {
    q = '더 전하고 싶은 게 있나요?'; h = '모두 비워 두어도 됩니다.';
    body = `<label class="fld">먹고 있는 약이나 앓는 병<input class="inp" id="w-meds" maxlength="120" value="${esc(D.meds ?? p?.meds)}" placeholder="예: 심장약 하루 두 번"></label>
      <label class="fld">알레르기<input class="inp" id="w-alg" maxlength="80" value="${esc(D.alg ?? p?.alg)}" placeholder="예: 닭고기"></label>
      <label class="fld">수의사에게 하고 싶은 말<textarea class="inp" id="w-memo" maxlength="300" rows="3" placeholder="예: 어제 쓰레기통을 뒤졌어요">${esc(D.memo)}</textarea></label>
      <div class="ph-in">${D.photos.map((u, i) => `<span class="th"><img src="${u}" alt="첨부 사진 ${i + 1}"><button type="button" data-a="rmph" data-v="${i}" aria-label="사진 ${i + 1} 빼기">×</button></span>`).join('')}${D.photos.length < 3 ? '<label class="addph"><input type="file" accept="image/*" id="w-ph" multiple>사진 넣기</label>' : ''}</div>`; skip = 0;
  } else if (st === 'pet') {
    const q0 = D.np || {};
    q = '아이를 알려 주세요.'; h = '다음부터는 묻지 않아요. 모르는 칸은 비워 두세요.';
    body = `<label class="fld">이름<input class="inp" id="n-n" maxlength="14" value="${esc(q0.n)}" placeholder="${isDog(D.sp) ? '예: 콩이' : '예: 보리'}" autocomplete="off"></label>${petFields(q0, D.sp)}`; skip = 0; next = '다 됐어요';
  }
  const last = at === list.length - 1, n = list.length;
  return `<section class="ask" aria-live="polite"><div class="ask-top"><button type="button" class="ghost" data-a="back">${at || D.ask ? '이전' : '그만두기'}</button><p>${esc(D.main === 'etc' ? (D.name || '다른 증상') : sy.n)}</p>${at > 2 ? '<button type="button" class="ghost" data-a="finish">여기까지 정리</button>' : '<span class="ghost" aria-hidden="true"></span>'}</div>
  <div class="path" role="progressbar" aria-valuemin="0" aria-valuemax="${n}" aria-valuenow="${at}" aria-label="정리 진행"><i style="transform:scaleX(${at / (n - 1)})"></i>${list.map((_, k) => `<b class="${k <= at ? 'on' : ''}" style="left:${k / (n - 1) * 100}%"></b>`).join('')}<span class="walker" style="left:${at / (n - 1) * 100}%">${isDog(D.sp) ? MARKS.dog : MARKS.cat}</span></div>
  <div class="q ${dir < 0 ? 'bk' : ''}"><h1 tabindex="-1" id="qh">${esc(q)}</h1>${h ? `<p class="hint">${esc(h)}</p>` : ''}${body}</div>
  ${next ? `<div class="nextbar${st === 'red' ? ' flow' : ''}"><button type="button" class="btn" data-a="next"${skip && !last ? '' : ' data-fix="1"'}>${typeof next === 'string' ? next : last ? '한 장으로 정리하기' : '다음'}</button></div>` : ''}</section>`;
}
function petFields(p, sp) {
  return `<label class="fld">품종<input class="inp" id="n-b" list="breeds" maxlength="24" value="${esc(p.b)}" placeholder="이름 일부를 적어 보세요" autocomplete="off"></label><datalist id="breeds">${DATA[sp].map(d => `<option value="${esc(d.b)}">`).join('')}</datalist>
  <div class="two"><label class="fld">나이 (살)<input class="inp" id="n-age" inputmode="decimal" maxlength="4" value="${esc(p.born ? ageN(p) : p.age)}" placeholder="예: 5"></label><label class="fld">체중 (kg)<input class="inp" id="n-kg" inputmode="decimal" maxlength="5" value="${esc(p.kg)}" placeholder="예: 3.4"></label></div>
  <div class="fld"><span>성별</span><div class="opts sm">${['수컷', '암컷', '중성화한 수컷', '중성화한 암컷'].map(v => `<button type="button" class="opt" data-a="sex" data-v="${v}" aria-pressed="${p.sex === v}">${v}</button>`).join('')}</div></div>`;
}
const ageN = p => p.born ? Math.max(0, Math.round((Date.now() - day(p.born)) / 31557600000 * 10) / 10) : '';
const ageT = p => { if (!p?.born) return ''; const a = ageN(p); return a < 1 ? `${Math.max(1, Math.round(a * 12))}개월` : `${Math.floor(a + .05)}살`; };
const num = s => { const n = parseFloat(String(s).replace(',', '.')); return isFinite(n) && n > 0 ? n : null; };
function readPet(o) {
  const g = i => $(i)?.value.trim();
  if ($('#n-n')) o.n = g('#n-n'); if ($('#n-b')) o.b = g('#n-b');
  if ($('#n-age')) { const a = num(g('#n-age')); if (a && a < 40) { if (!o.born || Math.abs(ageN(o) - a) >= .1) o.born = shift(Math.round(a * 365.25)); } else if (!g('#n-age')) o.born = null; }
  if ($('#n-kg')) { const k = num(g('#n-kg')); o.kg = k && k < 120 ? k : null; }
  return o;
}
function keep() {
  if (!D) return;
  const g = (i, k) => { const e = $(i); if (e) D[k] = e.value.trim(); };
  g('#w-name', 'name'); g('#w-meds', 'meds'); g('#w-alg', 'alg'); g('#w-memo', 'memo');
  if ($('#n-n')) D.np = readPet(D.np || {});
  D.at = at; S.draft = D; save();
}
const answered = st => st === 'since' ? !!D.onset : st === 'freq' ? !!D.freq : st === 'trend' ? !!D.trend : st.startsWith('det') ? [].concat(D.det[symDet(D)[+st.slice(3)].k] || []).length > 0 : true;
function nextUI() { const b = $('.nextbar .btn'); if (!b || b.dataset.fix) return; const ok = answered(steps(D)[at]); b.textContent = ok ? '다음' : '모르겠어요'; b.classList.toggle('line', !ok); }
function move(n) {
  keep(); const list = steps(D);
  if (n > 0 && list[at] === 'name' && !D.name) { $('#w-name').focus(); toast('보이는 모습을 한마디만 적어 주세요.'); return; }
  if (n > 0) { D.seen = { ...D.seen, [list[at]]: 1 }; }
  if (at + n >= list.length) { finish(); return; }
  if (at + n < 0) { if (confirmLeave()) go(''); return; }
  at += n; dir = n; D.at = at; save(); render();
}
const confirmLeave = () => { S.draft = null; D = null; save(); return true; };
function finish() {
  keep(); let p = petOf(D.pet);
  if (!p) { p = { id: uid(), sp: D.sp, ...(D.np || {}) }; S.pets.push(p); }
  if (D.meds !== undefined) p.meds = D.meds; else D.meds = p.meds; if (D.alg !== undefined) p.alg = D.alg; else D.alg = p.alg;
  const e = { ...D, pet: p.id, onset: D.onset || null, days: [], qs: makeQs(D), done: false }; delete e.np; delete e.ask; delete e.at;
  S.eps.unshift(e); S.draft = null; D = null; save(); go('card-' + e.id);
}
function makeQs(e) {
  const q = [...SYM[e.main].ask];
  if (e.recent.includes('예방접종')) q.unshift('예방접종과 관련이 있을까요?');
  else if (e.recent.includes('사료나 간식을 바꿈')) q.unshift('바꾼 사료나 간식과 관련이 있을까요?');
  if (e.meds) q.push('먹고 있는 약은 계속 먹여도 되나요?');
  q.push('집에서 어떤 모습이 보이면 바로 다시 와야 하나요?');
  return q;
}
function urgent(r) {
  return `<section class="ask urgent"><div class="ask-top"><button type="button" class="ghost" data-a="unred">이전</button></div><div class="q"><h1 tabindex="-1" id="qh">지금 바로<br>동물병원에 전화하세요.</h1><p class="lead2">고른 모습: <b>${esc(r)}</b></p><p class="lead2">가는 동안 병원이 준비할 수 있게, 출발 전에 전화로 증상과 도착 시각을 알려 주세요.</p>
  ${petOf(D.pet)?.tel ? `<a class="btn yel" href="tel:${esc(petOf(D.pet).tel)}">다니는 병원 ${esc(petOf(D.pet).tel)}</a>` : ''}
  <div class="acts"><a class="btn yel" href="https://map.kakao.com/link/search/${encodeURIComponent('24시 동물병원')}" target="_blank" rel="noopener">카카오맵에서 24시 병원 찾기</a><a class="btn line" href="https://map.naver.com/p/search/${encodeURIComponent('24시 동물병원')}" target="_blank" rel="noopener">네이버 지도에서 찾기</a></div>
  ${/먹으면 안/.test(r) ? '<p class="hint">먹은 것의 포장지나 사진, 먹은 양과 시각을 챙겨 가세요. 집에서 억지로 토하게 하지 마세요.</p>' : ''}
  <button type="button" class="ghost" data-a="redgo">전화했어요. 이어서 정리할게요</button></div></section>`;
}

/* ───────── 한 장 ───────── */
const rough = e => e.sinceT && !['날짜', '오늘', '어제'].includes(e.sinceT);
const dayT = e => e.sinceT === '한 달 넘게' ? '한 달 넘게' : md(e.onset) + (rough(e) ? '쯤' : '');
const symName = e => e.main === 'etc' ? (e.name || '다른 증상') : SYM[e.main].noun;
function facts(e) {
  const p = petOf(e.pet) || {}, r = [];
  r.push(['시작', !e.onset ? '모름' : e.sinceT === '한 달 넘게' ? `${md(e.made)} 기준 한 달 넘게` : rough(e) ? (e.made === iso() ? `${e.sinceT} (${md(e.onset)}쯤)` : md(e.onset) + '쯤') : `${md(e.onset)} (${ago(daysAgo(e.onset))})`]);
  if (e.freq) r.push([e.main === 'noeat' ? '먹는 양' : e.main === 'pee' ? '달라진 점' : e.main === 'eye' ? '어느 쪽' : e.main === 'weak' ? '정도' : '횟수', e.freq]);
  Object.entries(e.det || {}).forEach(([k, v]) => { const t = [].concat(v).join(', '); if (t) r.push([k, t]); });
  if (e.trend) r.push(['변화', TREND_S[e.trend]]);
  const seen = e.seen || {};
  const dy = Object.entries(DAILY).map(([k, o]) => [k, (e.daily || {})[k] || (k === '밥' && e.main === 'noeat' ? null : o[0])]).filter(x => x[1]);
  const ch = dy.filter(x => x[1] !== '평소대로'), sm = dy.filter(x => x[1] === '평소대로').map(x => x[0]);
  if (seen.daily) r.push(['평소와 비교', [...ch.map(x => `${x[0]} ${x[1]}`), sm.length ? `${josa(sm.join(', '), '은', '는')} 평소대로` : ''].filter(Boolean).join('. ')]);
  if (seen.recent || e.recent.length) r.push(['최근 바뀐 것', e.recent.length ? e.recent.map(x => x + ((e.rd || {})[x] ? ` (${md(e.rd[x])})` : '')).join(', ') : '고른 것 없음']);
  r.push(['약·병', e.meds || '적지 않음']); r.push(['알레르기', e.alg || '적지 않음']);
  if (e.memo) r.push(['보호자 말', e.memo]);
  if (e.days?.length) r.push(['그 뒤', e.days.map(x => `${md(x.d)} ${CHECK[x.v]}${x.t ? `(${x.t})` : ''}`).join(', ')]);
  if (e.visit) { r.push(['병원 다녀옴', `${md(e.visit.on)}${e.visit.t ? '. ' + e.visit.t : ''}`]); if (e.visit.m) r.push(['받은 약', e.visit.m]); }
  return r;
}
const CHECK = { better: '나아짐', same: '비슷함', worse: '심해짐', none: '안 보임' };
const who = p => [p.b, ageT(p), p.sex, p.kg ? p.kg + 'kg' : ''].filter(Boolean).join(', ');
function headline(e) { const n = e.onset ? daysAgo(e.onset) : null; return `${n === null ? '' : e.sinceT === '한 달 넘게' ? '한 달 넘게 ' : rough(e) ? (e.made === iso() ? e.sinceT + '부터 ' : md(e.onset) + '쯤부터 ') : n === 0 ? '오늘부터 ' : n === 1 ? '어제부터 ' : `${n}일 전부터 `}${symName(e)}`; }
function asText(e) {
  const p = petOf(e.pet) || {};
  return [`[${p.n || (isDog(e.sp) ? '강아지' : '고양이')}] ${headline(e)}`, who(p), '', ...facts(e).map(([k, v]) => `${k}: ${v}`), '', '물어볼 것', ...e.qs.map(q => '- ' + q), '', `${md(e.made)} NOEV로 정리`].filter((x, i) => x !== '' || i > 1).join('\n');
}
function line(e) {
  const pts = [];
  Object.entries(e.rd || {}).forEach(([k, d]) => { if (d && e.recent.includes(k)) pts.push([d, k.replace('나 간식을 바꿈', ' 변경').replace('새로 먹인 ', ''), 'v']); });
  if (e.onset) pts.push([e.onset, '처음 ' + (e.main === 'etc' ? '보임' : symName(e)), 's', dayT(e)]);
  (e.days || []).forEach(x => pts.push([x.d, CHECK[x.v], x.v === 'worse' ? 's' : x.v === 'none' ? 'n' : '']));
  pts.sort((a, b) => a[0] < b[0] ? -1 : 1);
  if (pts.length < 2 && !(e.onset && daysAgo(e.onset) > 0)) return '';
  const show = pts.length > 5 ? [...pts.slice(0, 2), ...pts.slice(-3)] : pts;
  return `<ol class="tline">${show.map(p => `<li class="${p[2]}"><time>${p[3] || md(p[0])}</time><b>${esc(p[1])}</b></li>`).join('')}<li class="now"><span>${isDog(e.sp) ? MARKS.dogsit : MARKS.sit}</span><time>오늘</time></li></ol>`;
}
function sheet(e) {
  const p = petOf(e.pet) || {}, why = todayReasons(e);
  return `<article class="sheet"><header><div><h1>${esc(headline(e))}</h1><p><b>${esc(p.n || (isDog(e.sp) ? '강아지' : '고양이'))}</b> ${esc(who(p))}</p></div></header>
  ${e.red ? `<p class="flag hot">보호자가 고른 급한 모습: ${esc(e.red)}</p>` : ''}${why.length ? `<p class="flag">오늘 안에 병원에 연락해 보세요. <span>${why.map(esc).join(', ')}</span></p>` : ''}
  ${line(e)}
  <dl class="facts">${facts(e).map(([k, v]) => `<div><dt>${esc(k)}</dt><dd>${esc(v)}</dd></div>`).join('')}</dl>
  ${e.photos?.length ? `<div class="pics">${e.photos.map((u, i) => `<img src="${u}" alt="보호자가 찍은 사진 ${i + 1}">`).join('')}</div>` : ''}
  <div class="qs"><h2>물어볼 것</h2><ul>${e.qs.map((q, i) => `<li><span>${esc(q)}</span><button type="button" data-a="rmq" data-v="${i}" aria-label="질문 지우기">×</button></li>`).join('')}</ul><form data-f="addq"><input class="inp" name="q" maxlength="80" placeholder="질문 더하기" aria-label="질문 더하기" autocomplete="off"><button class="mini">더하기</button></form></div></article>`;
}
function vCard(e) {
  if (!e) return gone();
  const sy = SYM[e.main], p = petOf(e.pet) || {}, why = todayReasons(e);
  return `<section class="cardpage"><div class="wrap card-grid"><div>${sheet(e)}<p class="hint src">${md(e.made)}에 정리했어요. 보호자가 고른 내용을 모은 것이며 진단이 아닙니다.</p></div>
  <aside><h2>${e.fresh === 0 ? '' : '다 됐어요.<br>'}진료실에서 이대로 보여주세요.</h2>
  <div class="stack"><button type="button" class="btn yel" data-a="big">크게 보여주기</button><button type="button" class="btn" data-a="img">이미지로 저장</button><button type="button" class="btn line" data-a="copy">글로 복사해서 보내기</button></div>
  <div class="tip"><h3>챙겨 가면 좋은 것</h3><ul>${sy.bring.map(b => `<li>${esc(b)}</li>`).join('')}</ul></div>
  ${why.length || e.red ? '' : '<p class="hint">급한 신호로 고른 것은 없지만, 기다려도 되는지는 이 정리만으로 알 수 없어요. 심해지거나 다른 모습이 보이면 병원에 전화하세요. <a class="tl" href="#emergency">급한 신호 보기</a></p>'}
  ${e.done ? '' : `<div class="tip soft"><h3>내일도 확인해 드릴까요?</h3><p>다시 열면 ${esc(josa(p.n || '아이', '이가', '가'))} 어떤지 한 번만 눌러 주세요. 그 기록이 이 한 장에 이어집니다.</p><a class="tl" href="https://calendar.google.com/calendar/render?action=TEMPLATE&text=${encodeURIComponent((p.n || '아이') + ' 상태 확인하기')}&dates=${gcal(shift(-1))}&details=${encodeURIComponent('NOEV를 열어 오늘 상태를 눌러 주세요.')}" target="_blank" rel="noopener">구글 달력에 내일 알림 넣기</a></div>`}
  <div class="row2"><a class="tl" href="#me">내 기록</a><button type="button" class="tl" data-a="visit">다녀온 뒤 들은 말 적기</button><button type="button" class="tl" data-a="del">이 정리 지우기</button></div></aside></div></section>`;
}
const gcal = s => { const d = day(s), e = new Date(d); e.setDate(e.getDate() + 1); return iso(d).replace(/-/g, '') + '/' + iso(e).replace(/-/g, ''); };
const gone = () => `<section class="wrap page"><h1>찾는 정리가 없어요.</h1><p class="lead2">다른 기기나 브라우저에서 만든 정리는 여기에서 보이지 않습니다.</p><a class="btn" href="#">새로 정리하기</a></section>`;
function big(e) {
  const p = petOf(e.pet) || {}, b = $('#big');
  b.innerHTML = `<div class="big-in"><button type="button" class="ghost" data-a="nobig">닫기</button><p class="bw">${esc(p.n || '')} ${esc(who(p))}</p><h1>${esc(headline(e))}</h1>${e.red ? `<p class="flag hot">${esc(e.red)}</p>` : ''}<dl>${facts(e).map(([k, v]) => `<dt>${esc(k)}</dt><dd>${esc(v)}</dd>`).join('')}</dl><div class="bq"><h2>물어볼 것</h2>${e.qs.map(q => `<p>${esc(q)}</p>`).join('')}</div></div>`;
  b.hidden = false; document.body.classList.add('locked'); $('button', b).focus();
}
/* 이미지로 저장: 화면을 찍는 대신 같은 내용을 다시 그린다 */
async function toImage(e) {
  await document.fonts.ready;
  const W = 1080, P = 72, c = document.createElement('canvas'), x = c.getContext('2d'), F = (w, s) => `${w} ${s}px "Wanted Sans","Apple SD Gothic Neo",sans-serif`, p = petOf(e.pet) || {};
  const wrap = (t, w, f) => { x.font = f; const out = []; String(t).split('\n').forEach(l => { let cur = ''; l.split(' ').forEach(word => { const n = cur ? cur + ' ' + word : word; if (x.measureText(n).width <= w) { cur = n; return; } if (cur) out.push(cur); cur = word; while (x.measureText(cur).width > w) { let k = cur.length; while (x.measureText(cur.slice(0, k)).width > w) k--; out.push(cur.slice(0, k)); cur = cur.slice(k); } }); out.push(cur); }); return out; };
  const ops = []; let y = P + 30;
  const text = (t, f, col, lh, w = W - P * 2, px = P) => { wrap(t, w, f).forEach(l => { const yy = y; ops.push(() => { x.font = f; x.fillStyle = col; x.fillText(l, px, yy + lh * .78); }); y += lh; }); };
  text([p.n, who(p)].filter(Boolean).join('   ') || (isDog(e.sp) ? '강아지' : '고양이'), F(600, 34), '#6B5143', 50); y += 6;
  text(headline(e), F(900, 76), '#402A1E', 94); y += 18;
  if (e.red) { text('급한 모습: ' + e.red, F(800, 36), '#B04A08', 52); y += 10; }
  for (const [k, v] of facts(e)) {
    const y0 = y; ops.push(() => { x.fillStyle = '#EBDDCD'; x.fillRect(P, y0, W - P * 2, 3); });
    y += 22; const ys = y; wrap(k, 220, F(600, 32)).forEach((l, i) => ops.push(() => { x.font = F(600, 32); x.fillStyle = '#7E6455'; x.fillText(l, P, ys + 38 + i * 44); }));
    text(v, F(700, 38), '#402A1E', 54, W - P * 2 - 250, P + 250); y += 18;
  }
  y += 20; const qy = y; y += 44; const from = ops.length;
  text('물어볼 것', F(800, 34), '#402A1E', 56, W - P * 2 - 80, P + 40); e.qs.forEach(q => text(q, F(700, 38), '#402A1E', 58, W - P * 2 - 80, P + 40)); y += 34; const qh = y - qy;
  ops.splice(from, 0, () => { x.fillStyle = '#FFB02E'; x.beginPath(); x.roundRect ? x.roundRect(P, qy, W - P * 2, qh, 36) : x.rect(P, qy, W - P * 2, qh); x.fill(); });
  const pics = await Promise.all((e.photos || []).map(u => new Promise(r => { const i = new Image(); i.onload = () => r(i); i.onerror = () => r(null); i.src = u; })));
  const ok = pics.filter(Boolean); if (ok.length) { y += 36; const g = 18, w = (W - P * 2 - g * 2) / 3, yy = y; ok.forEach((im, i) => ops.push(() => { const s = Math.min(im.width, im.height); x.drawImage(im, (im.width - s) / 2, (im.height - s) / 2, s, s, P + i * (w + g), yy, w, w); })); y += w; }
  y += 40; text(`${md(e.made)} 보호자가 NOEV로 정리. 진단이 아닙니다.`, F(500, 28), '#7E6455', 40); y += P - 20;
  c.width = W; c.height = Math.ceil(y); x.fillStyle = '#FFFCF8'; x.fillRect(0, 0, W, c.height); x.textBaseline = 'alphabetic'; ops.forEach(f => f());
  return new Promise(r => c.toBlob(r, 'image/png'));
}
let DL = null; try { DL = window.claude?.use?.('downloads'); } catch (e) { }
async function saveFile(blob, name) {
  try { const d = window.claude?.use && await Promise.race([DL || window.claude.use('downloads'), new Promise(r => setTimeout(() => r(null), 1500))]); if (d) { await d.save({ filename: name, data: blob }); return true; } } catch (e) { return false; }
  const f = new File([blob], name, { type: blob.type });
  if (/iPhone|iPad|Android/i.test(navigator.userAgent) && navigator.canShare?.({ files: [f] })) { try { await navigator.share({ files: [f] }); return true; } catch (e) { if (e.name === 'AbortError') return true; } }
  if (window.claude) return false;
  const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = name; document.body.append(a); a.click(); a.remove(); setTimeout(() => URL.revokeObjectURL(a.href), 4e3); return true;
}
function showImg(blob) { const r = new FileReader(); r.onload = () => { const b = $('#big'); b.innerHTML = `<div class="big-in"><button type="button" class="ghost" data-a="nobig">닫기</button><p class="lead2">이미지를 길게 누르거나 오른쪽 클릭해서 저장하세요.</p><img class="full" alt="정리한 내용 이미지" src="${r.result}"></div>`; b.hidden = false; document.body.classList.add('locked'); }; r.readAsDataURL(blob); }
async function copy(t) {
  try { await navigator.clipboard.writeText(t); toast('복사했어요. 카카오톡이나 문자에 붙여 넣으세요.'); }
  catch (e) { const b = $('#big'); b.innerHTML = `<div class="big-in"><button type="button" class="ghost" data-a="nobig">닫기</button><p class="lead2">아래 글을 선택해서 복사하세요.</p><textarea class="inp tall" readonly>${esc(t)}</textarea></div>`; b.hidden = false; document.body.classList.add('locked'); $('textarea', b).select(); }
}

/* ───────── 내 기록 ───────── */
function checkBox(e) {
  const p = petOf(e.pet) || {}, t = e.days.find(x => x.d === iso());
  return `<div class="check"><p><b>${esc(p.n || '아이')}</b> ${esc(symName(e))}${e.onset && !rough(e) ? `, ${daysAgo(e.onset) + 1}일째` : ''}</p><h2>${t ? '오늘은 ' + CHECK[t.v] : '오늘은 어때요?'}</h2><div class="opts">${Object.entries(CHECK).map(([k, v]) => `<button type="button" class="opt" data-a="check" data-e="${e.id}" data-v="${k}" aria-pressed="${t?.v === k}">${v === '안 보임' ? '오늘은 안 보여요' : v === '비슷함' ? '비슷해요' : v === '나아짐' ? '나아졌어요' : '심해졌어요'}</button>`).join('')}</div>${t?.v === 'worse' ? `<p class="flag">심해지고 있다면 기다리지 말고 병원에 전화하세요. <a class="tl" href="#emergency">급한 신호 보기</a></p>` : ''}${t?.v === 'none' ? `<button type="button" class="tl" data-a="done" data-e="${e.id}">다 나은 것 같아요. 지켜보기 끝내기</button>` : ''}<a class="tl" href="#card-${e.id}">정리한 한 장 보기</a></div>`;
}
function vMe() {
  const live = S.eps.filter(e => !e.done), old = S.eps.filter(e => e.done), pl = [...S.plan].sort((a, b) => a.d < b.d ? -1 : 1);
  return `<section class="wrap page"><h1>내 기록</h1>${canStore ? '' : '<p class="flag">이 브라우저에서는 저장이 막혀 있어요. 창을 닫으면 사라집니다.</p>'}
  ${!S.eps.length && !S.pets.length ? `<div class="empty">${MARKS.sleep}<p>아직 정리한 것이 없어요.<br>걱정되는 모습이 생겼을 때 오시면 됩니다.</p><a class="btn" href="#">정리 시작하기</a></div>` : ''}
  ${S.draft ? `<p class="flag">정리하다 만 것이 있어요. <button type="button" class="tl" data-a="resume">이어서 하기</button></p>` : ''}
  ${live.map(checkBox).join('')}
  <div class="me-grid"><div><div class="hd"><h2>아이</h2><button type="button" class="tl" data-a="newpet">더하기</button></div>${S.pets.map(p => `<a class="petrow" href="#pet-${p.id}">${isDog(p.sp) ? MARKS.dog : MARKS.cat}<span><b>${esc(p.n || '이름 없음')}</b><small>${esc(who(p) || (isDog(p.sp) ? '강아지' : '고양이'))}</small></span></a>`).join('') || '<p class="hint">정리를 한 번 하면 아이 정보가 여기 남아요.</p>'}
  <div class="hd"><h2>지난 정리</h2></div>${old.map(e => `<a class="eprow" href="#card-${e.id}"><b>${esc(symName(e))}</b><small>${esc(petOf(e.pet)?.n || '')} ${md(e.onset || e.made)}${e.visit?.t ? ' · ' + esc(e.visit.t) : ''}</small></a>`).join('') || '<p class="hint">끝난 정리가 여기 모여요. 다음에 비슷한 일이 생기면 지난번 날짜를 바로 볼 수 있어요.</p>'}</div>
  <div><div class="hd"><h2>다가오는 일정</h2></div>${pl.map(x => { const n = -daysAgo(x.d); return `<div class="planrow${n < 0 ? ' late' : ''}"><div><b>${esc(x.t)}</b><small>${esc(petOf(x.pet)?.n || '')} ${md(x.d)}, ${n === 0 ? '오늘' : n > 0 ? `${n}일 남음` : `${-n}일 지남`}</small></div><div><a class="tl" target="_blank" rel="noopener" href="https://calendar.google.com/calendar/render?action=TEMPLATE&text=${encodeURIComponent((petOf(x.pet)?.n || '') + ' ' + x.t)}&dates=${gcal(x.d)}">달력에 넣기</a><button type="button" class="tl" data-a="pdone" data-v="${x.id}">했어요</button></div></div>`; }).join('') || '<p class="hint">접종이나 다음 진료 날짜를 적어 두세요.</p>'}
  ${S.pets.length ? `<form class="planform" data-f="plan"><label class="fld">무엇을<input class="inp" name="t" list="plans" maxlength="30" required placeholder="예: 종합백신"></label><datalist id="plans"><option value="종합백신"><option value="광견병 접종"><option value="심장사상충 약"><option value="건강검진"><option value="다시 진료"></datalist><div class="two"><label class="fld">언제<input class="inp" type="date" name="d" required></label><label class="fld">되풀이<select class="inp" name="r"><option value="">한 번만</option><option value="1">매달</option><option value="12">매년</option></select></label></div>${S.pets.length > 1 ? `<label class="fld">누구<select class="inp" name="p">${S.pets.map(p => `<option value="${p.id}">${esc(p.n || '이름 없음')}</option>`).join('')}</select></label>` : ''}<button class="btn line">일정 더하기</button></form>` : ''}</div></div>
  <div class="data"><p>모든 내용은 이 브라우저에만 저장됩니다. 방문 기록을 지우거나 기기를 바꾸면 사라져요.</p><div class="row2"><button type="button" class="tl" data-a="export">내 기록 파일로 보관</button><label class="tl">보관한 파일 불러오기<input type="file" id="imp" accept=".json,application/json"></label>${S.eps.length || S.pets.length ? '<button type="button" class="tl" data-a="wipe">모두 지우기</button>' : ''}</div></div></section>`;
}
function vPet(p) {
  if (!p) return gone(); const d = DATA[p.sp].find(x => x.b === p.b);
  return `<section class="wrap page narrow"><a class="tl" href="#me">내 기록</a><h1>${esc(p.n || '아이 정보')}</h1><form data-f="pet" data-id="${p.id}"><label class="fld">이름<input class="inp" id="n-n" maxlength="14" value="${esc(p.n)}"></label>${petFields(p, p.sp)}<label class="fld">먹고 있는 약이나 앓는 병<input class="inp" name="meds" maxlength="120" value="${esc(p.meds)}"></label><label class="fld">알레르기<input class="inp" name="alg" maxlength="80" value="${esc(p.alg)}"></label><label class="fld">다니는 병원 전화<input class="inp" name="tel" inputmode="tel" maxlength="16" value="${esc(p.tel)}" placeholder="급할 때 바로 누를 수 있어요"></label><button class="btn">저장</button></form>${d ? `<h2 class="mt">${esc(d.b)}에게 자주 보고되는 질환</h2>${risks(d)}` : ''}<p class="row2 mt"><button type="button" class="tl" data-a="rmpet" data-v="${p.id}">이 아이 정보 지우기</button><a class="tl" href="#farewell">아이를 떠나보냈어요</a></p></section>`;
}

/* ───────── 알아보기 ───────── */
function risks(d) { return `<ul class="risks">${d.r.map(r => { const c = condOf(r[0]); return `<li><details${c ? '' : ' class="no"'}><summary><b>${esc(r[0])}</b><span>${esc(r[1])}</span></summary>${c ? `<dl><dt>병원에서 확인하는 방법</dt><dd>${c.d}</dd><dt>치료와 관리</dt><dd>${c.t}</dd></dl>` : ''}</details></li>`; }).join('')}</ul><p class="askbox"><b>병원에서 물어볼 것</b>${esc(d.a)}</p><p class="hint">품종에서 자주 보고되는 경향이며, 아직 수의사 감수를 받지 않은 자료입니다.</p>`; }
let bSp = 'dog', bQ = '', bPick = null;
const norm = t => t.replace(/[\s·()]/g, '').toLowerCase();
function breedBox() {
  const d = bPick && DATA[bSp].find(x => x.b === bPick);
  const seg = `<div class="segs two-s" role="group" aria-label="종 고르기"><button type="button" data-a="bsp" data-v="dog" aria-pressed="${bSp === 'dog'}">강아지 ${DATA.dog.length}종</button><button type="button" data-a="bsp" data-v="cat" aria-pressed="${bSp === 'cat'}">고양이 ${DATA.cat.length}종</button></div>`;
  if (d) return `${seg}<button type="button" class="tl" data-a="bback">다른 품종 보기</button><h3 class="bn">${esc(d.b)}</h3><p class="hint">${d.m}, 기대 수명 ${d.l}</p>${risks(d)}`;
  return `${seg}<input class="inp" id="b-q" value="${esc(bQ)}" placeholder="품종 이름" aria-label="품종 이름으로 찾기" autocomplete="off"><div class="blist" tabindex="0">${breedRows()}</div>`;
}
const breedRows = () => { const r = DATA[bSp].filter(d => !bQ || norm(d.b).includes(norm(bQ))); return r.map(d => `<button type="button" data-a="bpick" data-v="${esc(d.b)}"><b>${esc(d.b)}</b><small>${esc(d.r.map(x => x[0]).slice(0, 2).join(', '))}</small></button>`).join('') || '<p class="hint">그 이름은 아직 없어요. 비슷한 이름으로 찾아보세요.</p>'; };
let vSp = 'dog';
const won = n => n.toLocaleString('ko-KR') + '원';
const PAGES = {
  breed: () => `<h1>품종마다 조심할 것</h1><p class="lead2">강아지 ${DATA.dog.length}종, 고양이 ${DATA.cat.length}종에서 자주 보고되는 질환과 병원에서 물어볼 질문입니다.</p><div class="bbox" id="bbox">${breedBox()}</div>`,
  vaccine: () => `<h1>예방접종</h1><p class="lead2">접종은 품종이 아니라 종과 나이로 정합니다.</p><div class="segs two-s" role="group" aria-label="종 고르기"><button type="button" data-a="vsp" data-v="dog" aria-pressed="${vSp === 'dog'}">강아지</button><button type="button" data-a="vsp" data-v="cat" aria-pressed="${vSp === 'cat'}">고양이</button></div>
    <div class="vlist">${VAX[vSp].rows.map(r => `<div><h2>${esc(r[0])}<em class="${r[1]}">${r[1] === 'core' ? '필수' : '선택'}</em></h2><p>${esc(r[2])}</p><p>${esc(r[3])}</p></div>`).join('')}</div><p class="hint">${esc(VAX[vSp].src)}</p>
    <h2 class="mt">맞고 나서 살펴볼 것</h2><dl class="facts wide"><div><dt>30분까지</dt><dd>병원에 머무르며 지켜봅니다. 급한 반응은 이때 가장 많이 나타납니다.</dd></div><div><dt>2시간까지</dt><dd>집에 와서도 곁에서 지켜봅니다.</dd></div><div><dt>그날</dt><dd>격한 운동과 목욕은 피합니다. 조금 처지는 것은 흔합니다.</dd></div><div><dt>며칠 뒤</dt><dd>가려움이나 피부 변화가 천천히 나타나기도 합니다. 날짜를 적어 두세요.</dd></div></dl>
    <p class="askbox hot"><b>바로 병원에 전화하세요</b>얼굴이나 눈, 입 주위가 부을 때. 반복해서 토하거나 설사할 때. 숨쉬기 힘들어할 때. 잇몸이 창백하고 늘어질 때. 늘 맞던 백신에도 갑자기 반응이 나타날 수 있습니다.</p>`,
  fees: () => `<h1>진료비</h1><p class="lead2">농림축산식품부가 전국 동물병원 3,950곳을 조사한 금액입니다 (2025년 12월 발표). NOEV가 계산하거나 짐작한 금액은 없습니다.</p>${FEES.map(([c, rows]) => `<h2 class="mt">${esc(c.replace(' · ', '·'))}</h2><div class="ftab"><div class="fh"><span>항목</span><span>평균</span><span>가장 낮은 곳</span><span>가장 높은 곳</span></div>${rows.map(r => `<div><b>${esc(r[0])}</b><span data-l="평균">${won(r[1])}</span><span data-l="낮은 곳">${won(r[2])}</span><span data-l="높은 곳">${won(r[3])}</span></div>`).join('')}</div>`).join('')}
    <h2 class="mt">조사된 값이 없는 것</h2><p class="lead2">슬개골 같은 수술, 마취, 스케일링과 발치, 중성화, 응급 처치는 공개된 조사값이 없습니다.</p><p class="askbox"><b>병원에서 물어볼 것</b>“예상 비용을 미리 알려주실 수 있나요?” 전신마취 수술처럼 큰 진료는 병원이 예상 비용을 먼저 알려야 합니다 (수의사법 제19조).</p><p class="hint">우리 동네 금액은 <a class="tl" href="https://www.animalclinicfee.or.kr" target="_blank" rel="noopener">동물병원 진료비 공개 시스템</a>에서 시·군·구별로 볼 수 있습니다.</p>`,
  emergency: () => `<h1>이럴 때는<br>바로 전화하세요.</h1><p class="lead2">하나라도 보이면 지켜보지 말고 동물병원에 전화하세요. 가기 전에 전화하면 병원이 미리 준비할 수 있습니다.</p><ul class="elist">${[...RED, ...Object.values(SYM).flatMap(s => s.red || [])].map(r => `<li>${esc(r.replace(/어요$|해요$|아요$|파래요$|같아요$/, m => m))}${/소변이 거의/.test(r) ? '<small>수컷 고양이는 특히 위험합니다. 소변길이 막힌 것일 수 있습니다.</small>' : /배가 부풀/.test(r) ? '<small>위가 꼬였을 수 있는 급한 신호입니다.</small>' : ''}</li>`).join('')}</ul><div class="acts"><a class="btn yel" href="https://map.kakao.com/link/search/${encodeURIComponent('24시 동물병원')}" target="_blank" rel="noopener">카카오맵에서 24시 병원 찾기</a><a class="btn line" href="https://map.naver.com/p/search/${encodeURIComponent('24시 동물병원')}" target="_blank" rel="noopener">네이버 지도에서 찾기</a></div>
    <h2 class="mt">오늘 안에 연락할 것</h2><p class="lead2">하루 넘게 먹지 않을 때, 토하거나 설사하기를 되풀이할 때, 물도 마시지 못할 때, 발을 디디지 못할 때, 눈을 뜨지 못할 때. 어린 아이와 나이 든 아이, 앓는 병이 있는 아이는 더 일찍 연락하세요.</p><p class="hint">미국동물병원협회(AAHA), 미국수의사회(AVMA), Banfield, Merck 수의학 매뉴얼의 보호자 안내를 바탕으로 정리했습니다. 여기 없는 모습이라도 걱정되면 전화하세요.</p>`,
  farewell: () => `<h1>서두르지 않으셔도 됩니다.</h1><p class="lead2">오늘 안에 다 하지 않아도 괜찮습니다. 나중에 곤란하지 않도록 알아두실 것만 적었습니다.</p><h2 class="mt">법으로 정해진 방법은 세 가지입니다</h2><dl class="facts wide"><div><dt>장묘 시설</dt><dd>등록된 동물장묘업체에서 화장 등을 합니다. 등록 업체인지 국가동물보호정보시스템에서 확인하세요.</dd></div><div><dt>동물병원</dt><dd>병원에 맡겨 의료폐기물로 처리합니다.</dd></div><div><dt>종량제 봉투</dt><dd>법으로 허용된 방법입니다. 받아들이기 어려우시다면 다른 방법을 고르셔도 됩니다.</dd></div></dl><p class="lead2">마당이나 산에 묻는 것은 내 땅이라도 금지되어 있습니다.</p><h2 class="mt">등록한 아이라면</h2><p class="lead2">떠난 날부터 30일 안에 말소신고를 해야 합니다. 정부24나 시·군·구청에서 할 수 있습니다.</p><p class="row2"><a class="tl" href="https://www.animal.go.kr" target="_blank" rel="noopener">국가동물보호정보시스템</a><a class="tl" href="https://www.gov.kr" target="_blank" rel="noopener">정부24</a></p>`,
  guide: () => `<h1>알아보기</h1><p class="lead2">급하지 않을 때 한 번 봐 두세요.</p>`,
  links: () => `<h1>공식 사이트</h1><p class="lead2">등록, 진료비, 제도는 여기에서 확인하세요.</p><div class="lks">${LINKS.flatMap(g => g[1]).map(l => `<a href="${l[0]}" target="_blank" rel="noopener"><b>${esc(l[1])}</b><span>${esc(l[2])}</span></a>`).join('')}</div>`
};

/* ───────── 화면 바꾸기 ───────── */
const view = $('#view'), home = $('#home');
const go = h => { if (location.hash.slice(1) === h) render(); else location.hash = h; };
let urg = null;
function render(focus = true) {
  const h = decodeURIComponent(location.hash.slice(1)); let html = null, t = '';
  closeBig();
  if (h === 'ask') { html = urg ? urgent(urg) : vAsk(); t = '정리하기'; if (!D) return; }
  else if (h.startsWith('card-')) { html = vCard(epOf(h.slice(5))); t = '한 장 정리'; }
  else if (h === 'me') { html = vMe(); t = '내 기록'; }
  else if (h.startsWith('pet-')) { html = vPet(petOf(h.slice(4))); t = '아이 정보'; }
  else if (PAGES[h]) { html = `<section class="wrap page info">${PAGES[h]()}<nav class="more" aria-label="다른 안내">${[['breed', '품종마다 조심할 것'], ['vaccine', '예방접종'], ['fees', '진료비'], ['emergency', '급한 신호'], ['links', '공식 사이트']].filter(x => x[0] !== h).map(x => `<a href="#${x[0]}">${x[1]}</a>`).join('')}</nav></section>`; t = { breed: '품종', vaccine: '예방접종', fees: '진료비', emergency: '급한 신호', farewell: '떠나보낸 뒤', links: '공식 사이트', guide: '알아보기' }[h]; }
  document.body.dataset.v = html === null ? 'home' : h.split('-')[0];
  document.title = t ? `${t} | NOEV` : TITLE;
  home.hidden = html !== null; view.hidden = html === null; view.innerHTML = html || '';
  $$('.hdr nav a').forEach(a => a.hash.slice(1) === h ? a.setAttribute('aria-current', 'page') : a.removeAttribute('aria-current'));
  if (html === null) { heroNow(); window.noevMeasure?.(); const el = h && document.getElementById(h); scrollTo(0, el ? el.getBoundingClientRect().top + scrollY - 76 : 0); }
  else { if (h === 'ask' && !urg && !D.ask) nextUI(); scrollTo(0, 0); if (focus) { const q = $('#qh', view); q && q.focus({ preventScroll: true }); } const d = $('#n-b'); }
}
const TITLE = document.title;
const keepScroll = f => { const y = scrollY; f(); scrollTo(0, y); };
function heroNow() {
  const b = $('#now'); const live = S.eps.filter(e => !e.done);
  b.innerHTML = S.draft ? `<div class="check"><h2>정리하다 만 것이 있어요.</h2><div class="opts"><button type="button" class="opt" data-a="resume">이어서 하기</button><button type="button" class="opt" data-a="drop">새로 시작하기</button></div></div>` : live.length ? checkBox(live[0]) : '';
  b.hidden = !b.innerHTML; $('#me-n').hidden = !live.length;
}
let hSp = S.pets[0]?.sp || 'dog';
function heroSp() { $$('#hero-sp button').forEach(b => b.setAttribute('aria-pressed', b.dataset.v === hSp)); $('#hero-sym').innerHTML = Object.entries(SYM).map(([k, s]) => `<button type="button" class="opt" data-a="start" data-v="${k}">${s.n}</button>`).join(''); $('.hero').dataset.sp = hSp; }
function closeBig() { const b = $('#big'); if (!b.hidden) { b.hidden = true; b.innerHTML = ''; document.body.classList.remove('locked'); } }
async function shrink(f) { const u = URL.createObjectURL(f), i = new Image(); await new Promise((r, j) => { i.onload = r; i.onerror = j; i.src = u; }); const k = Math.min(1, 720 / Math.max(i.width, i.height)), c = document.createElement('canvas'); c.width = i.width * k; c.height = i.height * k; c.getContext('2d').drawImage(i, 0, 0, c.width, c.height); URL.revokeObjectURL(u); return c.toDataURL('image/jpeg', .72); }
const curEp = () => epOf(location.hash.slice(6));

const ACT = {
  start: b => begin(b.dataset.v, hSp), hsp: b => { hSp = b.dataset.v; heroSp(); },
  whichpet: b => { D.pet = b.dataset.v || null; D.ask = false; keep(); dir = 1; render(); },
  back: () => { if (D.ask) { confirmLeave(); go(''); } else move(-1); }, next: () => move(1), finish,
  red: b => { D.red = urg = b.dataset.v; keep(); render(); }, unred: () => { urg = null; D.red = null; render(); }, redgo: () => { urg = null; move(1); },
  since: b => { D.sinceT = b.dataset.v; D.onset = shift(+b.dataset.n); auto(b); },
  pick: b => {
    const { k, v, m } = b.dataset, set = (o, key) => { if (m) { const a = o[key] = [].concat(o[key] || []), i = a.indexOf(v), none = /모르겠음|^없음$|평소와 같음|멀쩡함/; if (i >= 0) a.splice(i, 1); else { if (none.test(v)) a.length = 0; else { const j = a.findIndex(x => none.test(x)); if (j >= 0) a.splice(j, 1); } a.push(v); } } else o[key] = v; };
    k.startsWith('det.') ? set(D.det, k.slice(4)) : set(D, k);
    if (m) { const cur = [].concat(k.startsWith('det.') ? D.det[k.slice(4)] : D[k]); if (k === 'recent') keepScroll(() => { keep(); render(false); }); else $$(`[data-k="${k}"]`).forEach(x => x.setAttribute('aria-pressed', cur.includes(x.dataset.v))); nextUI(); } else auto(b);
  },
  daily: b => { D.daily[b.dataset.k] = b.dataset.v; $$('button', b.parentNode).forEach(x => x.setAttribute('aria-pressed', x === b)); },
  sex: b => { const o = D && location.hash === '#ask' ? (D.np = D.np || {}) : petOf(location.hash.slice(5)); o.sex = b.dataset.v; $$('[data-a=sex]').forEach(x => x.setAttribute('aria-pressed', x === b)); },
  rmph: b => { D.photos.splice(+b.dataset.v, 1); keep(); render(false); },
  big: () => big(curEp()), nobig: closeBig,
  img: async b => { const e = curEp(); b.disabled = true; try { const bl = await toImage(e); if (!await saveFile(bl, `NOEV_${(petOf(e.pet)?.n || '정리').replace(/[^\w가-힣]/g, '')}_${e.made}.png`)) showImg(bl); else toast('이미지를 저장했어요.'); } finally { b.disabled = false; } },
  copy: () => copy(asText(curEp())),
  rmq: b => { const e = curEp(); e.qs.splice(+b.dataset.v, 1); save(); keepScroll(() => render(false)); },
  check: b => { const e = epOf(b.dataset.e), i = e.days.findIndex(x => x.d === iso()); i >= 0 ? e.days[i].v = b.dataset.v : e.days.push({ d: iso(), v: b.dataset.v }); save(); location.hash === '#me' ? keepScroll(() => render(false)) : heroNow(); },
  done: b => { epOf(b.dataset.e).done = true; save(); toast('다행이에요. 이 기록은 지난 정리에 남겨 둘게요.'); location.hash === '#me' ? render(false) : heroNow(); },
  visit: () => { const e = curEp(), b = $('#big'); b.innerHTML = `<form class="big-in" data-f="visit"><button type="button" class="ghost" data-a="nobig">닫기</button><h1>다녀오셨어요?</h1><p class="lead2">들은 말을 그대로 적어 두면 다음에 다른 병원에 가도 이어서 설명할 수 있어요.</p><label class="fld">수의사가 한 말<textarea class="inp" name="t" rows="3" maxlength="300">${esc(e.visit?.t)}</textarea></label><label class="fld">받은 약<input class="inp" name="m" maxlength="100" value="${esc(e.visit?.m)}"></label><label class="fld">다음에 오라는 날<input class="inp" type="date" name="d" min="${iso()}" value="${e.visit?.d || ''}"></label><button class="btn">저장</button></form>`; b.hidden = false; document.body.classList.add('locked'); },
  del: () => twice('del', '한 번 더 누르면 지워집니다.', () => { S.eps = S.eps.filter(x => x !== curEp()); save(); go('me'); }),
  rmpet: b => twice('rmpet', '한 번 더 누르면 이 아이와 정리한 기록이 지워집니다.', () => { S.pets = S.pets.filter(p => p.id !== b.dataset.v); S.eps = S.eps.filter(e => e.pet !== b.dataset.v); S.plan = S.plan.filter(x => x.pet !== b.dataset.v); save(); go('me'); }),
  wipe: () => twice('wipe', '한 번 더 누르면 모든 기록이 지워지고 되돌릴 수 없습니다.', () => { S = { v: 2, pets: [], eps: [], plan: [], draft: null }; save(); render(); }),
  newpet: () => { const b = $('#big'); b.innerHTML = `<div class="big-in"><button type="button" class="ghost" data-a="nobig">닫기</button><h1>어떤 아이인가요?</h1><div class="opts"><button type="button" class="opt" data-a="addpet" data-v="dog">강아지</button><button type="button" class="opt" data-a="addpet" data-v="cat">고양이</button></div></div>`; b.hidden = false; document.body.classList.add('locked'); },
  addpet: b => { const p = { id: uid(), sp: b.dataset.v }; S.pets.push(p); save(); go('pet-' + p.id); },
  pdone: b => { const x = S.plan.find(p => p.id === b.dataset.v); if (x.r) { const d = day(x.d), want = d.getDate(); do { d.setDate(1); d.setMonth(d.getMonth() + +x.r); d.setDate(Math.min(want, new Date(d.getFullYear(), d.getMonth() + 1, 0).getDate())); } while (iso(d) <= iso()); x.d = iso(d); toast(`다음은 ${md(x.d)}입니다.`); } else S.plan = S.plan.filter(p => p !== x); save(); keepScroll(() => render(false)); },
  resume: () => { D = S.draft; urg = null; at = D.at || 0; go('ask'); }, drop: () => { confirmLeave(); heroNow(); },
  export: async () => { const bl = new Blob([JSON.stringify({ ...S, draft: null }, null, 1)], { type: 'application/json' }); if (!await saveFile(bl, `NOEV_기록_${iso()}.json`)) copy(JSON.stringify(S)); else toast('파일로 보관했어요.'); },
  bsp: b => { bSp = b.dataset.v; bPick = null; bQ = ''; redrawB(); }, bpick: b => { bPick = b.dataset.v; redrawB(); }, bback: () => { bPick = null; redrawB(); }, vsp: b => { vSp = b.dataset.v; keepScroll(() => render(false)); },
  fee: b => feeBar(+b.dataset.v)
};
const redrawB = () => $$('.bbox').forEach(x => { x.innerHTML = breedBox(); });
let tw = {}; function twice(k, msg, f) { if (tw[k] > Date.now()) { tw = {}; f(); } else { tw[k] = Date.now() + 4000; toast(msg); } }
function auto(b) { $$('.opt', b.parentNode).forEach(x => x.setAttribute('aria-pressed', x === b)); keep(); const a0 = at, d0 = D; setTimeout(() => { if (D === d0 && at === a0 && location.hash === '#ask') move(1); }, 190); }

document.addEventListener('click', ev => { const b = ev.target.closest('[data-a]'); if (b && ACT[b.dataset.a]) { ACT[b.dataset.a](b); } });
document.addEventListener('submit', ev => {
  const f = ev.target.closest('[data-f]'); if (!f) return; ev.preventDefault(); const g = n => f.elements[n]?.value.trim() || '';
  if (f.dataset.f === 'addq') { if (!g('q')) return; const e = curEp(); e.qs.push(/[?？.]$/.test(g('q')) ? g('q') : g('q') + '?'); save(); keepScroll(() => render(false)); }
  if (f.dataset.f === 'plan') { S.plan.push({ id: uid(), t: g('t'), d: g('d'), r: g('r'), pet: g('p') || S.pets[0].id }); save(); keepScroll(() => render(false)); toast('일정을 적어 두었어요. 알림은 달력에 넣으면 받을 수 있어요.'); }
  if (f.dataset.f === 'pet') { const p = petOf(f.dataset.id); readPet(p); ['meds', 'alg', 'tel'].forEach(k => p[k] = g(k)); save(); toast('저장했어요.'); go('me'); }
  if (f.dataset.f === 'visit') { const e = curEp(); e.visit = { t: g('t'), m: g('m'), d: g('d'), on: iso() }; S.plan = S.plan.filter(x => x.ep !== e.id); if (g('d')) S.plan.push({ id: uid(), ep: e.id, t: '다시 진료', d: g('d'), r: '', pet: e.pet }); if (g('m')) { const p = petOf(e.pet); if (p && !(p.meds || '').includes(g('m'))) p.meds = [p.meds, g('m')].filter(Boolean).join(', '); } save(); render(false); toast('적어 두었어요.'); }
});
document.addEventListener('input', ev => { if (ev.target.id === 'b-q') { bQ = ev.target.value; $('.blist', ev.target.parentNode).innerHTML = breedRows(); } });
document.addEventListener('change', async ev => {
  const t = ev.target;
  if (t.id === 'w-date' && t.value && t.value <= iso()) { D.onset = t.value; D.sinceT = '날짜'; keep(); $$('[data-a=since]').forEach(x => x.setAttribute('aria-pressed', false)); nextUI(); }
  if (t.dataset.rd) { (D.rd = D.rd || {})[t.dataset.rd] = t.value && t.value <= iso() ? t.value : ''; keep(); }
  if (t.id === 'w-ph') { keep(); for (const f of [...t.files].slice(0, 3 - D.photos.length)) { try { D.photos.push(await shrink(f)); } catch (e) { toast('이 사진은 열 수 없어요. 다른 사진을 골라 주세요.'); } } keep(); keepScroll(() => render(false)); }
  if (t.id === 'imp' && t.files[0]) { try { const r = JSON.parse(await t.files[0].text()); if (r.v !== 2 || !Array.isArray(r.pets) || !Array.isArray(r.eps)) throw 0; const has = a => x => !S[a].some(y => y.id === x.id); ['pets', 'eps', 'plan'].forEach(a => S[a].push(...(r[a] || []).filter(has(a)))); save(); render(); toast('불러왔어요.'); } catch (e) { toast('NOEV에서 보관한 파일이 아니에요.'); } }
});
document.addEventListener('keydown', ev => { if (ev.key === 'Escape') closeBig(); if (ev.key === 'Enter' && ev.target.matches?.('.ask input.inp')) { ev.preventDefault(); move(1); } });
addEventListener('hashchange', () => { if (location.hash !== '#ask') { urg = null; if (D && document.body.dataset.v === 'ask') keep(); } render(); });

/* ───────── 첫 화면: 진료비 막대 ───────── */
const FB = [['강아지 종합백신', 26337, 7500, 60000, 'dog'], ['고양이 종합백신', 39478, 8000, 75000, 'cat'], ['초진 진찰료', 10520, 1000, 61000, 'dog'], ['엑스레이', 46917, 10000, 250000, 'cat'], ['초음파', 65610, 10000, 325000, 'dog']];
function feeBar(i) {
  const [n, a, l, h, sp] = FB[i], t = Math.min(.9, Math.max(.1, (a - l) / (h - l))), r = $('.rng');
  $('.fsel').innerHTML = FB.map((f, j) => `<button type="button" class="opt" data-a="fee" data-v="${j}" aria-pressed="${i === j}">${f[0]}</button>`).join('');
  $('.av', r).style.transform = `translateX(${t * 100}%)`; $('.fill', r).style.transform = `scaleX(${t})`; $('.av span', r).textContent = '평균 ' + won(a); $('.av i', r).innerHTML = MARKS[sp];
  const m = $$('.mm b', r); m[0].textContent = won(l); m[1].textContent = won(h); const x = h / l; $('.fx').textContent = `${n}, 가장 비싼 곳은 가장 싼 곳의 ${x % 1 ? x.toFixed(1) : x}배입니다.`;
}
heroSp(); feeBar(0); redrawB(); render(false);
