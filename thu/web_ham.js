// Hàm nạp vào App web thật khi thử (thu/lai_web.js). Khách giả, việc giả, chuông giả.
const cho = (ms) => new Promise((x) => setTimeout(x, ms));
const dau = () => localStorage.getItem('kh_may_nhac_android');
const dai = () => { const x = document.getElementById('androidNhac'); return x ? x.dataset.dai : ''; };
const den = (duong) => { setTimeout(() => { location.href = duong; }, 100); return 'ok'; };
const dangNhapThu = (phien = 'khach-thu') => { localStorage.setItem('kh_token', phien); return den('/trangchu'); };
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
/** Hộp xin quyền thông báo, như lúc khách bấm "Nhắc tôi" mà máy đang chặn. `hop()`: chữ trên nút chính của hộp, '' là hộp đã đóng. */
const moHop = () => { window.dispatchEvent(new CustomEvent('tqd-can-quyen-nhac', { detail: { tuChoi: true } })); return 'ok'; };
const hop = () => { const x = document.querySelector('.bn-cuoi .bn-xong'); return x ? x.textContent.trim() : ''; };
/** Nhớ hộp còn mở không ĐÚNG lúc trang bị che (khách sang Cài đặt). Web cũ đóng hộp ngay khi chạm nút nên ra ''. */
const canhHop = () => { document.addEventListener('visibilitychange', () => { window.hopLucChe = hop(); }, { once: true }); return 'ok'; };
/** Đứng ở /taikhoan/xoa: tích ô đã hiểu, gõ mã, bấm xoá, như khách. */
const xoaTk = async () => {
  const o = document.querySelector('.xtk-hieu input'), ma = document.querySelector('.otp-in');
  if (!o || !ma) return 'khong thay man xoa';
  o.click(); Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set.call(ma, '123456'); ma.dispatchEvent(new Event('input', { bubbles: true }));
  await cho(300);
  return bamChu('Xoá tài khoản vĩnh viễn');
};
/** Khách đã làm trắc nghiệm trước khi phần này bị ẩn: kết quả nằm trên máy, không được mất, không được hiện. */
const KQ_THE_TRANG = JSON.stringify({ gioiTinh: 'nu', ngay: '2026-12-20T09:00:00', diem: { bh: 40, kh: 75, dh: 30, ah: 25, dt: 20, tn: 20, hu: 20, ku: 25, db: 10 }, khiHau: 'deu', phuHop: 'tren80' });
const gieoTheTrang = () => { localStorage.setItem('kh_tracnghiem', KQ_THE_TRANG); return 'ok'; };
const conTheTrang = () => localStorage.getItem('kh_tracnghiem') === KQ_THE_TRANG;
/** Chữ về thể trạng khách đọc được trên màn đang mở. '' là không còn. */
const theTrang = () => [...new Set((document.body.innerText.match(/trắc nghiệm|thể trạng|thể chất|khảo sát/gi) || []).map((x) => x.toLowerCase()))].join(',');
// ----- Bước 7 -----
/** Thứ khách mất là thấy ngay: phiên đăng nhập và các việc đã lưu. */
const viecLuu = () => { const k = JSON.parse(localStorage.getItem('kh_kehoach') || '{}'); return [localStorage.getItem('kh_token'), ...(k.viec || []).map((v) => `${v.id} ${v.tieu} ${v.ngay} ${v.gio}`), ...(k.thuoc || []).map((t) => t.ten)].join('|'); };
/** Tệp mã của bản web đang chạy. */
const banWeb = () => { const s = document.querySelector('script[src*="/assets/index-"]'); return s ? s.src : ''; };
/** Những thứ của trình duyệt mà App đang dựa vào: chạy ở bản 1.0.1 rồi ở bản mới, phải ra y như nhau. */
const nangLuc = async () => {
  const viTri = await new Promise((x) => { setTimeout(() => x('im'), 25000); navigator.geolocation.getCurrentPosition((p) => x(`co ${p.coords.latitude.toFixed(2)}`), (e) => x(`loi ${e.code}`), { enableHighAccuracy: true, timeout: 20000 }); });
  const vanTay = window.PublicKeyCredential ? await PublicKeyCredential.isUserVerifyingPlatformAuthenticatorAvailable() : 'khong co';
  return [viTri, `van tay ${vanTay}`, `hien ${['fullscreen', 'standalone', 'browser'].find((c) => matchMedia(`(display-mode: ${c})`).matches)}`, `push ${'PushManager' in window}`].join(' · ');
};
/** Hiện một thông báo đúng cách App báo đơn (qua service worker), không cần POS. */
const baoDon = async (tieuDe) => { const r = await navigator.serviceWorker.ready; await r.showNotification(tieuDe, { body: 'thu', tag: tieuDe }); return 'ok'; };
const thongBao = () => `thong bao ${Notification.permission}`;
/** Khung và dải nhắc có tràn ngang không. App cuộn bên trong `.screens` nên phải đo cả khung đó, đo trang ngoài cùng thì lúc nào cũng vừa. '' là ổn. */
const tran = () => {
  const loi = [], rong = document.documentElement.clientWidth;
  const khung = [document.documentElement, ...document.querySelectorAll('.phone, .screens, .screen')];
  if (!document.querySelector('.phone .screens')) loi.push('không thấy khung của App');
  for (const k of khung) if (k.clientWidth && k.scrollWidth > k.clientWidth + 1) loi.push(`${k.className || k.tagName} rộng ${k.scrollWidth} > ${k.clientWidth}`);
  const d = document.getElementById('androidNhac');
  if (d) for (const x of [d, ...d.querySelectorAll('*')]) { const r = x.getBoundingClientRect(); if (r.width && (r.left < -1 || r.right > rong + 1)) loi.push(`dải: ${x.tagName} ${Math.round(r.left)}..${Math.round(r.right)}`); }
  return loi.join(', ');
};
const epTran = () => { const x = document.createElement('div'); x.style.cssText = 'width:3000px;height:4px'; document.querySelector('.screens').appendChild(x); const k = tran(); x.remove(); return k; };
/** Chiều cao một dòng chữ của dải nhắc: cỡ chữ của máy có ăn vào trang không. */
const coChu = () => { const x = document.querySelector('#androidNhac span'); if (!x) return 0; const r = document.createRange(); r.selectNodeContents(x); return Math.round((r.getClientRects()[0] || {}).height || 0); };
