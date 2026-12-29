"""Độ sáng trung bình (0–255) phần giữa màn, từ ảnh thô của `adb exec-out screencap` (đọc được cả .gz)."""
import gzip
import struct
import sys

mo = gzip.open if sys.argv[1].endswith('.gz') else open
d = mo(sys.argv[1], 'rb').read()
rong, cao = struct.unpack('<II', d[:8])
dau = len(d) - rong * cao * 4  # đầu tệp 12 hoặc 16 byte tuỳ bản Android
diem = [sum(d[i:i + 3]) for y in range(cao // 10, cao * 9 // 10, max(1, cao // 60))
        for i in range(dau + y * rong * 4, dau + (y + 1) * rong * 4, 4 * max(1, rong // 40))]
print(sum(diem) // (3 * len(diem)))
