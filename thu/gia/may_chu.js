// Máy chủ GIẢ cho bài thử: đóng vai https://tuquyduong.com và một trang lạ. Chỉ chạy trên máy thử.
// node may_chu.js <cổng> <tệp ghi kết quả> <tệp khoá> <tệp chứng chỉ>
const https = require('https'), fs = require('fs'), path = require('path');
const [, , cong, tepKet, khoa, chungChi] = process.argv;
const TRANG_LA = 'trang-la.test';
const WEB = process.env.WEB_THAT; // Bước 6: thư mục App web thật đã dựng (liên kết, bài thử đổi được giữa chừng); có thì tuquyduong.com là App web đó + POS giả, không thì là trang giả
const LOAI = { html: 'text/html; charset=utf-8', js: 'text/javascript; charset=utf-8', css: 'text/css; charset=utf-8', json: 'application/json', webmanifest: 'application/manifest+json', svg: 'image/svg+xml', webp: 'image/webp', png: 'image/png', woff2: 'font/woff2' };
const nguoi = (sdt, ten) => ({ sdt, ten, xung_ho: 'chị', ngay_tao: '2026-01-01 00:00:00', qr: 'QR' });
const KHACH = { 'khach-thu': nguoi('0900000000', 'Khach thu'), 'khach-sau': nguoi('0900000001', 'Khach sau') }; // phiên → khách
const XOA_TK = { '/api/kh/toi/truoc-khi-xoa': { so_du_vi: 0, diem: 0 }, '/api/kh/toi/xoa-tai-khoan': { da_xoa: true } }; // khách giả tự xoá tài khoản
/** App web thật: tệp có thì trả, đường dẫn màn thì trả index.html. POS giả chỉ biết hai khách giả; mọi cửa khác báo chưa có. */
function webThat(q, u, tra) {
  if (u.pathname.startsWith('/api/')) {
    if (process.env.POS_TAT && fs.existsSync(process.env.POS_TAT)) return q.socket.destroy(); // bài thử đang giả cảnh mạng rớt: không cửa nào trả lời
    const khach = KHACH[(q.headers.authorization || '').split(' ').pop()];
    if (khach && XOA_TK[u.pathname]) return tra(200, LOAI.json, JSON.stringify(XOA_TK[u.pathname]));
    const dung = u.pathname === '/api/kh/toi' && khach;
    if (dung) fs.appendFileSync(tepKet, JSON.stringify({ su: 'toi', luc: new Date().toISOString() }) + '\n'); // App hỏi "khách là ai": chưa hỏi được thì App không đặt nhắc
    return tra(dung ? 200 : u.pathname === '/api/kh/toi' ? 401 : 404, LOAI.json, JSON.stringify(dung ? { khach } : { error: 'chua gia', code: 'KHONG_TIM_THAY' }));
  }
  const tep = path.join(WEB, path.normalize(decodeURIComponent(u.pathname))), co = tep.startsWith(WEB) && fs.existsSync(tep) && fs.statSync(tep).isFile();
  if (!co && /\.[a-z0-9]+$/.test(u.pathname)) return tra(404, 'text/plain', '');
  const f = co ? tep : path.join(WEB, 'index.html');
  if (!co) fs.appendFileSync(tepKet, JSON.stringify({ su: 'tai', duong: u.pathname, luc: new Date().toISOString() }) + '\n'); // có người mở trang
  return tra(200, LOAI[f.split('.').pop()] || 'application/octet-stream', fs.readFileSync(f));
}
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
  if (WEB && chu !== TRANG_LA) return webThat(q, u, tra);
  if (u.pathname === '/favicon.ico') return tra(200, 'image/x-icon', '');
  if (u.pathname === '/manifest.webmanifest') return tra(200, 'application/manifest+json', '{"name":"Trang gia","start_url":"/","display":"standalone"}');
  if (u.pathname === '/trang.js') return tra(200, 'text/javascript; charset=utf-8', doc('trang.js'));
  return tra(200, 'text/html; charset=utf-8', doc(chu === TRANG_LA ? 'trang_la.html' : 'trang.html'));
}).listen(Number(cong), '0.0.0.0', () => console.log('may chu gia nghe cong ' + cong));
