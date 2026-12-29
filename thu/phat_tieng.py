"""Đọc `dumpsys audio` (đầu vào chuẩn): in số giây của từng lần máy PHÁT tiếng thông báo, mỗi lần một dòng. Lần chưa phát xong tính là 0."""
import datetime
import re
import sys

GIO = r'(\d\d-\d\d \d\d:\d\d:\d\d)[:.](\d+)'
thong_bao, bat, dai = set(), {}, {}
for dong in sys.stdin:
    moi = re.search(r'new player piid:(\d+).*USAGE_NOTIFICATION\b', dong)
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
for d in dai.values():
    print(round(d, 1))
