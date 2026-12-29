// Lái App web đang mở trong App ở máy ảo, qua cổng gỡ lỗi của trình duyệt (adb forward tcp:9222). node lai_web.js '<biểu thức>' → in kết quả dạng JSON.
const fs = require('fs'), path = require('path');
const [, , bieuThuc, cong = '9222'] = process.argv;
(async () => {
  const trang = (await (await fetch(`http://127.0.0.1:${cong}/json`)).json()).find((t) => t.type === 'page' && t.url.startsWith('https://tuquyduong.com'));
  if (!trang) throw new Error('khong thay trang');
  const ws = new WebSocket(trang.webSocketDebuggerUrl);
  const ham = fs.readFileSync(path.join(__dirname, 'web_ham.js'), 'utf8');
  ws.onopen = () => ws.send(JSON.stringify({ id: 1, method: 'Runtime.evaluate', params: { expression: `(async () => { ${ham}\n return (${bieuThuc}); })()`, awaitPromise: true, returnByValue: true, userGesture: true } }));
  ws.onmessage = (e) => { const t = JSON.parse(e.data); if (t.id !== 1) return; if (t.error || t.result.exceptionDetails) { console.error(JSON.stringify(t).slice(0, 600)); process.exit(1); } console.log(JSON.stringify(t.result.result.value)); process.exit(0); };
  ws.onerror = (e) => { console.error('loi', e.message); process.exit(1); };
})().catch((e) => { console.error(e.message); process.exit(1); });
