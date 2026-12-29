"""do_tre.py <nhật ký máy> <kết quả trang giả> <id>: in độ trễ (mili giây) của nhắc, tính từ giờ WEB đã gửi, không tin số App tự khai."""
import datetime
import json
import re
import sys

nhat_ky, ket, ma = sys.argv[1], sys.argv[2], int(sys.argv[3])
luc = [n['luc'] for d in open(ket) for n in json.loads(d).get('daGui') or [] if n['id'] == ma]
bao = [float(m.group(1)) for d in open(nhat_ky, errors='replace') if (m := re.match(r'\s*(\d+\.\d+) .* bao id=%d ' % ma, d))]
if not luc or not bao:
    sys.exit(1)
hen = datetime.datetime.fromisoformat(luc[-1] + '+07:00').timestamp()
print(round((min(bao) - hen) * 1000))
