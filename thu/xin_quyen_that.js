// Bấm hộ nút xin quyền thông báo trên trang THẬT đang mở trong App ở máy ảo, qua cổng gỡ lỗi của trình duyệt (adb forward tcp:9222). Chỉ hỏi quyền trên máy ảo, không gửi gì lên web.
(async () => {
  const trang = (await (await fetch('http://127.0.0.1:9222/json')).json()).find((t) => t.type === 'page' && t.url.startsWith('https://tuquyduong.com/'));
  if (!trang) { console.log('khong thay trang'); process.exit(1); }
  const ws = new WebSocket(trang.webSocketDebuggerUrl);
  ws.onopen = () => ws.send(JSON.stringify({ id: 1, method: 'Runtime.evaluate', params: { expression: "Notification.requestPermission().then((x) => console.log(x)), Notification.permission + ' ' + matchMedia('(display-mode: standalone)').matches", userGesture: true } }));
  ws.onmessage = (e) => { console.log(e.data); setTimeout(() => process.exit(0), 1000); };
  ws.onerror = (e) => { console.log('loi', e.message); process.exit(1); };
})();
