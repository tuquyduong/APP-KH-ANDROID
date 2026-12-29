// Lái App web đang mở trong App ở máy ảo, qua cổng gỡ lỗi của trình duyệt (adb forward tcp:9222). node lai_web.js '<biểu thức>' → in kết quả dạng JSON.
const fs = require('fs'), path = require('path');
const [, , bieuThuc, cong = '9222'] = process.argv;
(async () => {
  const ds = (await (await fetch(`http://127.0.0.1:${cong}/json`)).json()).filter((t) => t.type === 'page' && t.url.startsWith('https://tuquyduong.com'));
  // QUYEN=geolocation,notifications: cho sẵn quyền của trang trong đúng lần nối này, thay cho khách bấm Cho phép.
  const quyen = (process.env.QUYEN || '').split(',').filter(Boolean);
  const chay = (trang, expression) => new Promise((xong, loi) => {
    const ws = new WebSocket(trang.webSocketDebuggerUrl), hen = setTimeout(() => { ws.close(); loi(new Error('trang khong tra loi')); }, 30000);
    ws.onopen = () => {
      if (quyen.length) ws.send(JSON.stringify({ id: 2, method: 'Browser.grantPermissions', params: { origin: 'https://tuquyduong.com', permissions: quyen } }));
      ws.send(JSON.stringify({ id: 1, method: 'Runtime.evaluate', params: { expression, awaitPromise: true, returnByValue: true, userGesture: true } }));
    };
    ws.onmessage = (e) => { const t = JSON.parse(e.data); if (t.id === 2 && t.error) console.error(`khong cho san duoc quyen: ${t.error.message}`); if (t.id !== 1) return; clearTimeout(hen); ws.close(); if (t.error || t.result.exceptionDetails) loi(new Error(JSON.stringify(t).slice(0, 600))); else xong(t.result.result.value); };
    ws.onerror = (e) => { clearTimeout(hen); loi(new Error(e.message)); };
  });
  // App mở lại có khi để lại trang cũ nằm nền: chỉ lái trang khách đang THẤY (lượt a35fc5b lái nhầm trang cũ).
  let trang = null;
  for (const t of ds) if (await chay(t, 'document.visibilityState').catch(() => '') === 'visible') { trang = t; break; }
  if (!trang) throw new Error(`khong thay trang nao dang hien (${ds.length} trang)`);
  const ham = fs.readFileSync(path.join(__dirname, 'web_ham.js'), 'utf8');
  console.log(JSON.stringify(await chay(trang, `(async () => { ${ham}\n return (${bieuThuc}); })()`)));
  process.exit(0);
})().catch((e) => { console.error(e.message); process.exit(1); });
