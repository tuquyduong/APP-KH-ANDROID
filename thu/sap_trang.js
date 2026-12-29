// Làm sập tiến trình vẽ của mọi trang tuquyduong.com đang có, như lúc máy thiếu bộ nhớ dọn trang nằm nền. node sap_trang.js → in số trang đã làm sập.
(async () => {
  const ds = (await (await fetch('http://127.0.0.1:9222/json')).json()).filter((t) => t.type === 'page' && t.url.startsWith('https://tuquyduong.com'));
  let so = 0;
  for (const t of ds) await new Promise((xong) => {
    const ws = new WebSocket(t.webSocketDebuggerUrl), het = setTimeout(xong, 8000);
    ws.onopen = () => { ws.send(JSON.stringify({ id: 1, method: 'Inspector.enable' })); ws.send(JSON.stringify({ id: 2, method: 'Page.crash' })); };
    ws.onmessage = (e) => { if (JSON.parse(e.data).method === 'Inspector.targetCrashed') { so++; clearTimeout(het); ws.close(); xong(); } };
    ws.onerror = () => { clearTimeout(het); xong(); };
  });
  console.log(so); process.exit(0);
})();
