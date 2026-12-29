"""Khách có NHÌN THẤY nút không: thay_nut.py <tệp chữ trên màn .xml> <ảnh thô> '<chữ trên nút>'. Thoát 0 khi chỗ của nút trên ẢNH có nền đỏ / hồng của App.
Chữ trên màn lấy từ trang nên có trước khi màn vẽ xong: ảnh b7_cham_luc_mo lượt f53f104 vẫn là Trang chủ mà bài báo đạt."""
import gzip
import re
import struct
import sys

chu = open(sys.argv[1], encoding='utf-8', errors='replace').read()
m = re.search(r'(?:text|content-desc)="(?:%s)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]' % sys.argv[3], chu)
if not m:
    sys.exit(1)
x1, y1, x2, y2 = map(int, m.groups())
d = (gzip.open if sys.argv[2].endswith('.gz') else open)(sys.argv[2], 'rb').read()
rong, cao = struct.unpack('<II', d[:8])
dau = len(d) - rong * cao * 4
diem = [d[o:o + 3] for y in range(y1, min(y2, cao), 2) for x in range(x1, min(x2, rong), 2) for o in (dau + (y * rong + x) * 4,)]
do = sum(p[0] > 140 and p[1] < 80 and p[2] < 140 for p in diem)
sys.exit(0 if diem and do >= 0.4 * len(diem) else 1)
