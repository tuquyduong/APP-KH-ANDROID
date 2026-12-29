// Trang giả: nhận cửa từ App, đếm tin hai chiều, báo kết quả về máy chủ giả.
const SO_TIN = 100, HAN_MS = 20000;
const lanTai = Math.random().toString(36).slice(2, 8);
const manSo = document.getElementById('so');
const choGui = [];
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

async function lamLenh(ca) {
  if (ca === 'tai_lai') { bao({ su: 'sap_tai_lai' }); await cho(1200); location.reload(); return; }
  if (ca === 'mat_mang') {
    bao({ su: 'cho_mat_mang' });
    if (!await choToi(() => !navigator.onLine, 60000)) { bao({ su: 'xong', ca: ca, du: false, loi: 'mang khong mat' }); return; }
  }
  await chayCa(ca);
}
addEventListener('click', (e) => { if (e.target.closest('a')) bao({ su: 'cham', nut: e.target.closest('a').textContent }); });
(async () => {
  bao({ su: 'mo', timKiem: location.search });
  await chayCa('mo_trang');
  for (;;) {
    try { for (const l of await (await fetch('/lenh')).json()) await lamLenh(l); } catch { /* đang mất mạng */ }
    await cho(700);
  }
})();
