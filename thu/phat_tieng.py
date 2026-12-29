"""Đọc `dumpsys audio` (đầu vào chuẩn): in "<số hiệu> <số giây>" của từng lần máy PHÁT tiếng thông báo. Lần chưa phát xong tính là 0 giây.
Có thêm tên tệp (kết quả một lần chạy trước) thì bỏ qua các lần đã có trong đó."""
import datetime
import re
import sys

GIO = r'(\d\d-\d\d \d\d:\d\d:\d\d)[:.](\d+)'
thong_bao, bat, dai = set(), {}, {}
for dong in sys.stdin:
    moi = re.search(r'player piid:(\d+).*USAGE_NOTIFICATION\b', dong)  # máy phát sinh ra trước, dòng sau mới ghi là tiếng thông báo
    if moi:
        thong_bao.add(moi.group(1))
        continue
    viec = re.search(GIO + r'.* piid:(\d+) event:(\w+)', dong) or re.search(GIO + r'.*(?:releasing|released).* piid:(\d+)()', dong)
    if not viec or viec.group(3) not in thong_bao:
        continue
    luc = datetime.datetime.strptime('2026-' + viec.group(1), '%Y-%m-%d %H:%M:%S') + datetime.timedelta(milliseconds=int(viec.group(2)))
    if viec.group(4) == 'started':
        bat[viec.group(3)] = luc
        dai.setdefault(viec.group(3), 0)
    elif viec.group(3) in bat:
        dai[viec.group(3)] = max(dai[viec.group(3)], (luc - bat[viec.group(3)]).total_seconds())
cu = {d.split()[0] for d in open(sys.argv[1])} if len(sys.argv) > 1 else set()
for ma, d in dai.items():
    if ma not in cu:
        print(ma, round(d, 1))
