"""Độ sáng trung bình (0–255) phần giữa màn, từ ảnh thô của `adb exec-out screencap` (đọc được cả .gz).
Thêm chữ `dai`: in `hong` khi dải đầu màn đúng màu #C8306C của App, không thì in màu đọc được.
Thêm chữ `mau`: đếm số màu khác nhau phần giữa màn; màn trống chỉ có một hai màu."""
import gzip
import struct
import sys

mo = gzip.open if sys.argv[1].endswith('.gz') else open
d = mo(sys.argv[1], 'rb').read()
rong, cao = struct.unpack('<II', d[:8])
dau = len(d) - rong * cao * 4  # đầu tệp 12 hoặc 16 byte tuỳ bản Android
if sys.argv[2:] == ['dai']:
    o = dau + (cao // 200 * rong + rong // 2) * 4
    mau = tuple(d[o:o + 3])
    print('hong' if all(abs(a - b) <= 6 for a, b in zip(mau, (0xC8, 0x30, 0x6C))) else mau)
    sys.exit()
if sys.argv[2:] == ['mau']:
    print(len({(d[i] >> 4, d[i + 1] >> 4, d[i + 2] >> 4) for y in range(cao // 10, cao * 9 // 10, max(1, cao // 60))
               for i in range(dau + y * rong * 4, dau + (y + 1) * rong * 4, 4 * max(1, rong // 40))}))
    sys.exit()
diem = [sum(d[i:i + 3]) for y in range(cao // 10, cao * 9 // 10, max(1, cao // 60))
        for i in range(dau + y * rong * 4, dau + (y + 1) * rong * 4, 4 * max(1, rong // 40))]
print(sum(diem) // (3 * len(diem)))
