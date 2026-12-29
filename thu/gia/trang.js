// Trang giả: nhận cửa từ App, đếm tin hai chiều, báo kết quả về máy chủ giả.
const SO_TIN = 100, HAN_MS = 20000;
const lanTai = Math.random().toString(36).slice(2, 8);
const manSo = document.getElementById('so');
const choGui = [];
const thuTra = []; // trả lời theo hợp đồng cầu nối
let cua = null, soCua = 0, dangChay = null;

// Mất mạng thì giữ lại, có mạng gửi tiếp: kết quả không bao giờ rơi.
function bao(o) { choGui.push({ lanTai, ...o }); manSo.textContent = JSON.stringify(o) + '\n' + manSo.textContent.slice(0, 1500); }
let dangXa = false;
async function xaBao() {
  if (dangXa) return;
  dangXa = true;
  try { await xaHet(); } finally { dangXa = false; }
}
async function xaHet() {
  while (choGui.length) {
    try { await fetch('/ket', { method: 'POST', body: JSON.stringify(choGui[0]) }); choGui.shift(); } catch { return; }
  }
}
setInterval(xaBao, 500);

const cho = (ms) => new Promise((x) => setTimeout(x, ms));
async function choToi(dk, ms) { const h = performance.now() + ms; while (performance.now() < h) { if (dk()) return true; await cho(50); } return false; }
const dungThuTu = (ds) => ds.length === SO_TIN && ds.every((v, i) => v === i + 1);

// Tên người gửi do Chrome xác nhận. Chrome 124 ghi kèm tên gói, Chrome mới (đo ở 162) chỉ ghi tên miền. Khác hai tên này thì không nhận.
const GOC_APP = ['android-app://tuquyduong.com/com.tuquyduong.app', 'android-app://tuquyduong.com'];
addEventListener('message', (e) => {
  if (!e.ports[0]) return;
  if (!GOC_APP.includes(e.origin)) { bao({ su: 'cua_la', goc: e.origin }); return; }
  if (cua) cua.close();
  cua = e.ports[0]; soCua += 1;
  cua.onmessage = (t) => {
    let tin; try { tin = JSON.parse(t.data); } catch { return; }
    if (tin.tqd === 1) { thuTra.push(tin); return; }
    if (!dangChay || tin.ca !== dangChay.ca) return;
    if (tin.loai === 'chao') dangChay.chao = true;
    if (tin.loai === 'vong') dangChay.vong.push(tin.so);
    if (tin.loai === 'may') dangChay.may.push(tin.so);
  };
  bao({ su: 'co_cua', goc: e.origin, soCua });
});

// Rời trang thì cửa cũ chết; quay lại phải chờ cửa mới.
addEventListener('pagehide', () => { cua = null; });

// Cửa vừa mở thì Chrome có thể CHƯA nối xong sang phần riêng: tin gửi ngay lúc đó mất im lặng (lượt a3a5e34, mất cả 100 tin). Nên web chào, chưa có trả lời thì chào lại;
// có trả lời rồi mới gửi việc. Đây là luật của hợp đồng cầu nối, web thật cũng phải làm vậy.
async function chaoMay(c) {
  for (c.soLanChao = 1; c.soLanChao <= 20; c.soLanChao += 1) {
    cua.postMessage(JSON.stringify({ loai: 'chao', ca: c.ca, so: c.soLanChao }));
    if (await choToi(() => c.chao, 500)) return true;
  }
  return false;
}

// Một ca: 100 tin web → máy → web, rồi 100 tin máy → web.
async function chayCa(ca) {
  const coCua = await choToi(() => cua, HAN_MS);
  const c = { ca, vong: [], may: [] };
  if (coCua) {
    dangChay = c;
    const dau = performance.now();
    if (await chaoMay(c)) for (let so = 1; so <= SO_TIN; so += 1) cua.postMessage(JSON.stringify({ loai: 'thu', ca, so }));
    await choToi(() => c.vong.length >= SO_TIN, HAN_MS);
    cua.postMessage(JSON.stringify({ loai: 'thu_gui', ca, so: SO_TIN }));
    await choToi(() => c.may.length >= SO_TIN, HAN_MS);
    c.ms = Math.round(performance.now() - dau);
    await cho(500); // tin trùng tới muộn cũng phải đếm
    dangChay = null;
  }
  const du = dungThuTu(c.vong) && dungThuTu(c.may);
  bao({ su: 'xong', ca, du, coCua, vong: c.vong.length, may: c.may.length, soLanChao: c.soLanChao, ms: c.ms, coMang: navigator.onLine });
}

// Hợp đồng cầu nối (Bước 2). `so` nào có trong danh sách trả lời là máy đã nhận; tin rác phải không có.
const tinHam = (so, ham, them) => JSON.stringify({ tqd: 1, so, ham, ...them });
const tinDai = (so, dai) => { const ngan = tinHam(so, 'thongTinKhung', { du_lieu: { dem: '' } }); return tinHam(so, 'thongTinKhung', { du_lieu: { dem: 'x'.repeat(dai - ngan.length) } }); };
const TIN_RAC = [
  'khong phai json', '', '{}', '[]', 'null', '1',
  JSON.stringify({ so: 201, ham: 'thongTinKhung' }), JSON.stringify({ tqd: 2, so: 202, ham: 'thongTinKhung' }), JSON.stringify({ tqd: '1', so: 203, ham: 'thongTinKhung' }),
  tinHam(0, 'thongTinKhung'), tinHam(-1, 'thongTinKhung'), tinHam('204', 'thongTinKhung'), tinHam(1.5, 'thongTinKhung'), tinHam(9e9, 'thongTinKhung'),
  tinHam(205), tinHam(206, 5), tinDai(207, 100001),
];
async function chayHopDong(ca) {
  const coCua = await choToi(() => cua, HAN_MS);
  const gui = (t) => cua && cua.postMessage(t);
  thuTra.length = 0;
  for (let so = 1; so <= 20 && !thuTra.length; so += 1) { gui(tinHam(so, 'thongTinKhung')); await choToi(() => thuTra.length, 500); } // chào, như hợp đồng mục 1
  await cho(600); thuTra.length = 0;
  gui(tinHam(101, 'thongTinKhung', { du_lieu: {} })); gui(tinHam(102, 'hamKhongCo')); gui(tinHam(103, 'thongTinKhung', { du_lieu: 'sai' })); gui(tinHam(104, 'thongTinKhung'));
  TIN_RAC.forEach(gui);
  gui('{"tqd":1,"so":208,"ham":"thongTinKhung","du_lieu":{"a":' + '['.repeat(45000) + ']'.repeat(45000) + '}}');
  gui(tinDai(301, 100000)); gui(tinHam(302, 'thongTinKhung'));
  await choToi(() => thuTra.some((t) => t.so === 302), HAN_MS);
  await cho(1500);
  bao({ su: 'hop_dong', ca, coCua, tra: thuTra.slice() });
}

// Nhắc việc (Bước 3). Lệnh có dạng `nhac.<tên ca>.<id>x<giây nữa>…`, giờ gửi đi là giờ Việt Nam như App web thật.
let soGoi = 1000;
async function goi(ham, du_lieu) {
  const so = ++soGoi;
  cua.postMessage(tinHam(so, ham, { du_lieu }));
  await choToi(() => thuTra.some((t) => t.so === so), 5000);
  return thuTra.find((t) => t.so === so) || { loi: 'HET_GIO' };
}
const gioVN = (giay) => new Date(Date.now() + (7 * 3600 + giay) * 1000).toISOString().slice(0, 19);
const nhac = (id, giay, them) => ({ id, tieu_de: `Viec thu ${id}.`, noi_dung: 'Đến giờ uống trà rồi bạn ơi', luc: gioVN(giay), duong_dan: `/kehoach?ngay=2026-12-29&nhac=${id}`, ...them });
const NHAC_SAI = [
  {}, { ds: null }, { ds: 'x' }, { ds: [5] }, { ds: [nhac(0, 60)] }, { ds: [nhac('7', 60)] }, { ds: [nhac(1.5, 60)] }, { ds: [nhac(7, 60, { tieu_de: undefined })] }, { ds: [nhac(7, 60, { noi_dung: 5 })] },
  { ds: [nhac(7, 60, { luc: '2026-02-30T08:00' })] }, { ds: [nhac(7, 60, { luc: '2027-01-01 08:00' })] }, { ds: [nhac(7, 60, { luc: '2027-01-01T25:00' })] }, { ds: [nhac(7, 60, { luc: '2027-01-01T08:00Z' })] },
  { ds: [nhac(7, 60, { duong_dan: '//trang-la.test' })] }, { ds: [nhac(7, 60, { duong_dan: 'https://trang-la.test' })] }, { ds: [nhac(8, 60), nhac(7, 60, { luc: '' })] },
  { ds: Array.from({ length: 61 }, (_, i) => nhac(100 + i, 3000 + i)) },
];
async function chayNhac(ca) {
  const [loai, , ...ds] = ca.split('.');
  if (!await choToi(() => cua, HAN_MS)) { bao({ su: 'nhac', ca, coCua: false }); return; }
  for (let i = 0; i < 20 && !(await goi('thongTinKhung', {})).ket; i += 1); // chào
  let tra, daGui = [];
  if (loai === 'nhac_sai') { tra = []; for (const d of NHAC_SAI) tra.push((await goi('dongBoNhacMay', d)).loi || 'NHAN'); }
  else {
    let gui;
    if (loai === 'nhac') gui = ds.map((x) => nhac(...x.split('x').map(Number)));
    if (loai === 'nhac_tieng') gui = ds.map((x) => { const [id, giay, lan, tieng] = x.split('x'); return nhac(Number(id), Number(giay), { lan: Number(lan), am_thanh: tieng ? `tqd_tieng_${tieng}` : undefined }); });
    if (loai === 'nhac_nhieu') gui = Array.from({ length: Number(ds[0]) }, (_, i) => nhac(100 + i, 3000 + i * 60));
    if (loai === 'nhac_lai') gui = JSON.parse(localStorage.getItem('ds_cuoi'));
    localStorage.setItem('ds_cuoi', JSON.stringify(gui));
    daGui = gui.map(({ id, luc }) => ({ id, luc }));
    tra = await goi('dongBoNhacMay', { ds: gui });
  }
  bao({ su: 'nhac', ca, tra, daGui });
}

// Quyền (Bước 4). `goi.<tên ca>.<hàm>[.<mục>]`: gọi một hàm của phần riêng rồi báo trả lời.
async function chayGoi(ca) {
  const [, , ham, muc] = ca.split('.');
  if (!await choToi(() => cua, HAN_MS)) { bao({ su: 'goi', ca, coCua: false }); return; }
  for (let i = 0; i < 20 && !(await goi('thongTinKhung', {})).ket; i += 1); // chào
  bao({ su: 'goi', ca, tra: await goi(ham, muc ? { muc } : {}), web: window.Notification && Notification.permission });
}
document.getElementById('xin').addEventListener('click', async (e) => { e.preventDefault(); bao({ su: 'xin_quyen', web: await Notification.requestPermission() }); });

// Chuông của bạn (Bước 5). Tiếng thử do chính trình duyệt ghi (MediaRecorder, như App web thật), chỉ khác là nguồn tiếng do trang tự tạo, không cần micro.
async function ghiTieng(giay) {
  const am = new AudioContext(), ra = am.createMediaStreamDestination(), nguon = am.createBufferSource();
  nguon.buffer = am.createBuffer(1, am.sampleRate, am.sampleRate); nguon.loop = true; // tiếng rào rào: nặng như giọng thật, tiếng đều thì nén còn quá nhỏ
  nguon.buffer.getChannelData(0).forEach((_, i, m) => { m[i] = Math.random() - 0.5; });
  nguon.connect(ra); nguon.start();
  const may = new MediaRecorder(ra.stream, { mimeType: 'audio/webm;codecs=opus' }), manh = [];
  may.ondataavailable = (e) => manh.push(e.data);
  const xong = new Promise((x) => { may.onstop = x; });
  const daGhi = new Promise((x) => { may.onstart = x; });
  may.start(); await daGhi; // máy ảo mở tiếng lần đầu mất cả giây (lượt bc55402: đợi 6 giây mà ghi được 4,5): đếm theo đồng hồ của chính bộ phát, không theo đồng hồ treo tường
  const tu = am.currentTime; await choToi(() => am.currentTime - tu >= giay, giay * 1000 + 20000);
  may.stop(); await xong; am.close();
  return new Uint8Array(await new Blob(manh).arrayBuffer());
}
const DOAN = 72000; // byte mỗi phần, thành 96.000 chữ
const b64 = (u) => { let s = ''; for (const x of u) s += String.fromCharCode(x); return btoa(s); };
const chiaPhan = (id, u, doan = DOAN) => Array.from({ length: Math.ceil(u.length / doan) }, (_, i) => ({ id, phan: i + 1, tong_phan: Math.ceil(u.length / doan), du_lieu: b64(u.slice(i * doan, (i + 1) * doan)) }));
async function guiTieng(ds) { let t; for (const p of ds) { t = await goi('luuTiengNhac', p); if (t.loi) break; } return t.loi || t.ket; }
// `tieng.<tên ca>.luu.<mã>x<giây>` · `tieng.<tên ca>.nhieu.<số>` · `tieng.<tên ca>.sai` · `tieng.<tên ca>.do_dang` · `tieng.<tên ca>.xoa[.<mã>]`
async function chayTieng(ca) {
  const [, , viec, so] = ca.split('.');
  if (!await choToi(() => cua, HAN_MS)) { bao({ su: 'tieng', ca, coCua: false }); return; }
  for (let i = 0; i < 20 && !(await goi('thongTinKhung', {})).ket; i += 1); // chào
  if (viec === 'luu') { const [id, giay] = so.split('x'); const u = await ghiTieng(Number(giay)), ds = chiaPhan(id, u); bao({ su: 'tieng', ca, byte: u.length, soPhan: ds.length, tra: await guiTieng(ds) }); return; }
  if (viec === 'xoa') { const t = await goi('xoaTiengNhac', so ? { id: so } : { tat_ca: true }); bao({ su: 'tieng', ca, tra: t.loi || t.ket }); return; }
  const u = await ghiTieng(1), mot = chiaPhan('sai', u)[0], ba = chiaPhan('sai', u, Math.ceil(u.length / 3));
  if (viec === 'nhieu') { const tra = []; for (let i = 0; i < Number(so); i += 1) tra.push(await guiTieng([{ ...mot, id: `n${i}` }])); bao({ su: 'tieng', ca, tra }); return; }
  if (viec === 'do_dang') { // đổi khách đúng lúc đang gửi dở một tiếng
    const tra = [await guiTieng([ba[0]])]; tra.push((await goi('xoaTiengNhac', { tat_ca: true })).ket); tra.push(await guiTieng([ba[1]])); bao({ su: 'tieng', ca, tra }); return;
  }
  const nang = chiaPhan('sai', new Uint8Array(1600000)), dai = chiaPhan('sai', await ghiTieng(32));
  const tra = {};
  for (const [ten, ds] of Object.entries({
    thieu_id: [{ ...mot, id: undefined }], id_so: [{ ...mot, id: 5 }], id_duong_dan: [{ ...mot, id: '../a' }], id_dai: [{ ...mot, id: 'a'.repeat(41) }], id_rong: [{ ...mot, id: '' }],
    phan_0: [{ ...mot, phan: 0 }], phan_qua: [{ ...mot, phan: 2 }], phan_chu: [{ ...mot, phan: '1' }], thieu_tong: [{ ...mot, tong_phan: undefined }],
    bat_dau_giua: [ba[1]], nhay_phan: [ba[0], ba[2]], doi_id: [ba[0], { ...ba[1], id: 'khac' }], doi_tong: [ba[0], { ...ba[1], tong_phan: 2 }],
    rong: [{ ...mot, du_lieu: '' }], b64_hong: [{ ...mot, du_lieu: 'A' }], khong_phai_tieng: [{ ...mot, du_lieu: btoa('khong phai am thanh '.repeat(50)) }], nang, dai,
  })) tra[ten] = await guiTieng(ds);
  tra.xoa_khong_ro = (await goi('xoaTiengNhac', {})).loi; tra.xoa_id_rong = (await goi('xoaTiengNhac', { id: null })).loi; tra.xoa_id_la = (await goi('xoaTiengNhac', { id: '../a' })).loi;
  for (const [ten, them] of Object.entries({ lan_0: { lan: 0 }, lan_4: { lan: 4 }, lan_chu: { lan: '2' }, tieng_la: { am_thanh: '../a' }, tieng_so: { am_thanh: 5 } })) tra[ten] = (await goi('dongBoNhacMay', { ds: [nhac(9, 60, them)] })).loi;
  bao({ su: 'tieng', ca, tra });
}

async function lamLenh(ca) {
  if (ca.startsWith('tieng.')) { await chayTieng(ca); return; }
  if (ca.startsWith('goi.')) { await chayGoi(ca); return; }
  if (ca.startsWith('nhac')) { await chayNhac(ca); return; }
  if (ca.startsWith('hop_dong')) { await chayHopDong(ca); return; }
  if (ca === 'tai_lai') { bao({ su: 'sap_tai_lai' }); await cho(1200); location.reload(); return; }
  if (ca === 'mat_mang') {
    bao({ su: 'cho_mat_mang' });
    if (!await choToi(() => !navigator.onLine, 60000)) { bao({ su: 'xong', ca: ca, du: false, loi: 'mang khong mat' }); return; }
  }
  await chayCa(ca);
}
addEventListener('click', (e) => { if (e.target.closest('a')) bao({ su: 'cham', nut: e.target.closest('a').textContent }); });
(async () => {
  bao({ su: 'mo', timKiem: location.search, duong: location.pathname + location.search });
  await chayCa('mo_trang');
  for (;;) {
    try { for (const l of await (await fetch('/lenh')).json()) await lamLenh(l); } catch { /* đang mất mạng */ }
    await cho(700);
  }
})();
