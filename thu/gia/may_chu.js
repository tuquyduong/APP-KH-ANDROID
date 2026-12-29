// Máy chủ GIẢ cho bài thử: đóng vai https://tuquyduong.com và một trang lạ. Chỉ chạy trên máy thử.
// node may_chu.js <cổng> <tệp ghi kết quả> <tệp khoá> <tệp chứng chỉ>
const https = require('https'), fs = require('fs'), path = require('path');
const [, , cong, tepKet, khoa, chungChi] = process.argv;
const TRANG_LA = 'trang-la.test';
const lenh = []; // lệnh bài thử đặt; trang giả tới lấy, mỗi lệnh phát đúng một lần
const doc = (t) => fs.readFileSync(path.join(__dirname, t));
https.createServer({ key: fs.readFileSync(khoa), cert: fs.readFileSync(chungChi) }, (q, r) => {
  const chu = (q.headers.host || '').split(':')[0];
  const u = new URL(q.url, 'https://x');
  const tra = (ma, loai, than) => { r.writeHead(ma, { 'content-type': loai, 'cache-control': 'no-store' }); r.end(than); };
  if (u.pathname === '/dat') { lenh.push(u.searchParams.get('ca')); return tra(200, 'text/plain', 'ok'); }
  if (u.pathname === '/lenh') return tra(200, 'application/json', JSON.stringify(lenh.splice(0)));
  if (u.pathname === '/ket') {
    let than = '';
    q.on('data', (c) => { than += c; });
    q.on('end', () => { fs.appendFileSync(tepKet, JSON.stringify({ chu, ...JSON.parse(than) }) + '\n'); tra(200, 'text/plain', 'ok'); });
    return undefined;
  }
  if (u.pathname === '/favicon.ico') return tra(200, 'image/x-icon', '');
  if (u.pathname === '/manifest.webmanifest') return tra(200, 'application/manifest+json', '{"name":"Trang gia","start_url":"/","display":"standalone"}');
  if (u.pathname === '/trang.js') return tra(200, 'text/javascript; charset=utf-8', doc('trang.js'));
  return tra(200, 'text/html; charset=utf-8', doc(chu === TRANG_LA ? 'trang_la.html' : 'trang.html'));
}).listen(Number(cong), '0.0.0.0', () => console.log('may chu gia nghe cong ' + cong));
