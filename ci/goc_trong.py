"""Góc trên trái của biểu tượng thông báo và ảnh màn chờ phải trong suốt (Android tô kín ô vuông nếu không). Đọc thẳng PNG 8 bit RGBA để không phải cài thêm gì."""
import glob
import struct
import sys
import zlib

ds = [f for ten in ('ic_notification_icon', 'splash') for f in glob.glob(f'app/src/main/res/drawable-*dpi/{ten}.png')]
if len(ds) != 10:
    sys.exit(f'thieu anh: {len(ds)}')
for f in ds:
    d = open(f, 'rb').read()
    assert d[24:26] == b'\x08\x06', f + ' khong phai RGBA 8 bit'
    vi_tri, nen = 8, b''
    while vi_tri < len(d):
        dai, loai = struct.unpack('>I4s', d[vi_tri:vi_tri + 8])
        if loai == b'IDAT':
            nen += d[vi_tri + 8:vi_tri + 8 + dai]
        vi_tri += dai + 12
    if zlib.decompress(nen)[4] != 0:  # điểm đầu tiên: mọi kiểu lọc của PNG đều giữ nguyên số
        sys.exit(f + ' khong trong suot')
