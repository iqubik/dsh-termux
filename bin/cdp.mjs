#!/usr/bin/env node
// Минимальный CLI для Chrome DevTools Protocol (CDP) на телефоне.
// Требует Node 22+ (глобальный WebSocket) и проброшенный порт (cdp-connect).
// Использование:
//   cdp.mjs version
//   cdp.mjs list
//   cdp.mjs eval <подстрока title/url> <JS-выражение>
const BASE = process.env.CDP_URL || 'http://127.0.0.1:9222';
const cmd = process.argv[2] || 'help';

async function getJson(path) {
  const res = await fetch(BASE + path);
  if (!res.ok) throw new Error(`HTTP ${res.status} на ${BASE}${path}`);
  return res.json();
}

async function listTargets() {
  return (await getJson('/json/list')).filter((t) => t.type === 'page');
}

function findTarget(targets, needle) {
  return targets.find((t) => (t.url || '').includes(needle) || (t.title || '').includes(needle));
}

async function evalInTarget(target, expression) {
  return await new Promise((resolve, reject) => {
    const ws = new WebSocket(target.webSocketDebuggerUrl);
    let done = false;
    const timer = setTimeout(() => {
      if (!done) { done = true; try { ws.close(); } catch {} reject(new Error('CDP timeout')); }
    }, 15000);
    ws.onopen = () => {
      ws.send(JSON.stringify({
        id: 1,
        method: 'Runtime.evaluate',
        params: { expression, returnByValue: true, awaitPromise: true },
      }));
    };
    ws.onmessage = (ev) => {
      let msg;
      try { msg = JSON.parse(ev.data); } catch { return; }
      if (msg.id !== 1) return;
      done = true;
      clearTimeout(timer);
      try { ws.close(); } catch {}
      if (msg.error) return reject(new Error(msg.error.message || JSON.stringify(msg.error)));
      const r = msg.result || {};
      if (r.exceptionDetails) {
        return reject(new Error(r.exceptionDetails.text + ' ' + JSON.stringify(r.exceptionDetails.exception || {})));
      }
      const val = r.result?.value;
      if (val !== undefined) return resolve(val);
      resolve(r.result?.description ?? '(undefined)');
    };
    ws.onerror = () => { if (!done) { done = true; clearTimeout(timer); reject(new Error('WebSocket error')); } };
  });
}

try {
  if (cmd === 'version') {
    const v = await getJson('/json/version');
    console.log('Browser:', v.Browser || '?');
    console.log('Package:', v['Android-Package'] || '?');
    console.log('User-Agent:', v['User-Agent'] || '?');
  } else if (cmd === 'list' || cmd === 'tabs') {
    const targets = await listTargets();
    targets.forEach((t, i) => console.log(`${i}: ${t.title}\n   ${t.url}`));
  } else if (cmd === 'eval') {
    const needle = process.argv[3];
    const expr = process.argv[4];
    if (!needle || !expr) throw new Error('Использование: cdp.mjs eval <подстрока title/url> <JS>');
    const target = findTarget(await listTargets(), needle);
    if (!target) throw new Error(`Вкладка не найдена по «${needle}»`);
    const out = await evalInTarget(target, expr);
    console.log(typeof out === 'string' ? out : JSON.stringify(out, null, 2));
  } else {
    console.log(`Использование:
  cdp.mjs version
  cdp.mjs list
  cdp.mjs eval <подстрока title/url> <JS-выражение>

Переменная CDP_URL (по умолчанию ${BASE}).`);
  }
} catch (e) {
  console.error('Ошибка:', e.message);
  process.exit(1);
}
