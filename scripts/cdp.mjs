// mode: open = page loaded · mark = write a marker · check = marker survived the update
const mode = process.argv[2];
const list = await (await fetch('http://127.0.0.1:9222/json/list')).json();
const page = list.find((t) => t.type === 'page' && t.url.startsWith('http'));
if (!page) { console.error('no app page', list.map((t) => t.url)); process.exit(1); }
console.log('page', new URL(page.url).origin + new URL(page.url).pathname);
const ws = new WebSocket(page.webSocketDebuggerUrl);
await new Promise((ok, no) => { ws.onopen = ok; ws.onerror = no; });
let id = 0;
const send = (method, params) => new Promise((ok) => {
  const n = ++id;
  ws.addEventListener('message', (e) => { const m = JSON.parse(e.data); if (m.id === n) ok(m.result); });
  ws.send(JSON.stringify({ id: n, method, params }));
});
const js = async (expression) => (await send('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true })).result.value;
console.log('server', await js("fetch('/api/version').then(r=>r.json()).then(v=>v.version+' '+String(v.sha).slice(0,9)).catch(e=>'error '+e.message)"));
if (mode === 'mark') await js("localStorage.setItem('ci_marker','1')");
if (mode === 'check') {
  const kept = (await js("localStorage.getItem('ci_marker')")) === '1';
  console.log('data kept after update:', kept);
  if (!kept) process.exit(1);
}
send('Browser.close', {});
setTimeout(() => process.exit(0), 3000);
