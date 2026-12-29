// Hàm nạp vào App web thật khi thử (thu/lai_web.js). Khách giả, việc giả, chuông giả.
const cho = (ms) => new Promise((x) => setTimeout(x, ms));
const dau = () => localStorage.getItem('kh_may_nhac_android');
const dai = () => { const x = document.getElementById('androidNhac'); return x ? x.dataset.dai : ''; };
const den = (duong) => { setTimeout(() => { location.href = duong; }, 100); return 'ok'; };
const dangNhapThu = () => { localStorage.setItem('kh_token', 'khach-thu'); return den('/trangchu'); };
const gioVN = (them) => new Date(Date.now() + 7 * 3600000 + them * 60000).toISOString();
/** Chuông 6 giây dạng WAV (App web thật thì trình duyệt ghi; Bước 5 đã thử tệp trình duyệt ghi). */
const tiengWav = () => {
  const n = 8000 * 6, b = new DataView(new ArrayBuffer(44 + n * 2)), chu = (o, s) => [...s].forEach((c, i) => b.setUint8(o + i, c.charCodeAt(0)));
  chu(0, 'RIFF'); b.setUint32(4, 36 + n * 2, true); chu(8, 'WAVEfmt '); b.setUint32(16, 16, true); b.setUint16(20, 1, true); b.setUint16(22, 1, true); b.setUint32(24, 8000, true); b.setUint32(28, 16000, true); b.setUint16(32, 2, true); b.setUint16(34, 16, true); chu(36, 'data'); b.setUint32(40, n * 2, true);
  for (let i = 0; i < n; i++) b.setInt16(44 + i * 2, Math.sin(i / 3) * 8000, true);
  return new Blob([b.buffer], { type: 'audio/wav' });
};
const catTieng = () => new Promise((xong, loi) => {
  const r = indexedDB.open('kh_tieng_nhac', 1);
  r.onupgradeneeded = () => r.result.createObjectStore('tieng', { keyPath: 'id' });
  r.onerror = () => loi(r.error);
  r.onsuccess = () => { const tx = r.result.transaction('tieng', 'readwrite'); tx.objectStore('tieng').put({ id: 'tthu', ten: 'Chuong thu', giay: 6, mime: 'audio/wav', blob: tiengWav(), luc: 1 }); tx.oncomplete = () => { r.result.close(); xong(); }; };
});
/** Một việc nhắc sau `phut` phút dùng chuông tự ghi, một việc ngày mai, một lịch uống thuốc (không được sang máy). Ghi như App ghi, rồi báo như khách vừa quay lại App. */
const gieo = async (phut) => {
  const g = gioVN(phut), ngay = g.slice(0, 10), gio = g.slice(11, 16), p = +gio.slice(0, 2) * 60 + +gio.slice(3), mai = gioVN(1440).slice(0, 10);
  await catTieng();
  localStorage.setItem('kh_kehoach', JSON.stringify({ v: 1, viec: [{ id: 'v1', ngay, gio, tieu: 'Viec that 1', nhac: p, xong: false, tieng: { id: 'tthu', ten: 'Chuong thu' } }, { id: 'v2', ngay: mai, gio: '09:00', tieu: 'Viec that 2', nhac: 540, xong: false }],
    thuoc: [{ id: 'th1', ten: 'Thuoc thu', gio: ['21:00'], nhac: true, tu: ngay }] }));
  document.dispatchEvent(new Event('visibilitychange'));
  return ngay;
};
const bamChu = (chu) => { const x = [...document.querySelectorAll('button, [role=button]')].filter((e) => e.textContent.trim() === chu).pop(); if (!x) return 'khong thay'; x.click(); return 'ok'; };
