"""Đọc `dumpsys alarm` (đầu vào chuẩn): in "<số lần hẹn của App> <giây tới lúc chậm nhất Android được phép gọi>"."""
import re
import sys

DON_VI = {'d': 86400, 'h': 3600, 'm': 60, 's': 1, 'ms': 0.001}


def giay(chu):
    tong = sum(float(so) * DON_VI[dv] for so, dv in re.findall(r'(\d+)(ms|d|h|m|s)', chu))
    return -tong if chu.startswith('-') else tong


hen, ma = {}, None
for dong in sys.stdin:
    dau = re.search(r'Alarm\{(\w+) .*?(\S+)\}\s*$', dong)
    if dau:
        ma = dau.group(1) if dau.group(2) == 'com.tuquyduong.app' else None
        continue
    cuoi = re.search(r'maxWhenElapsed=(\S+)', dong)
    if ma and cuoi:
        hen[ma] = giay(cuoi.group(1))
        ma = None
        continue
    # Android 8 không ghi sẵn lúc chậm nhất, chỉ ghi giờ hẹn rồi tới khoảng cho phép trễ ở dòng sau
    dau_gio = re.search(r'\bwhenElapsed=(\S+)', dong)
    if ma and dau_gio:
        hen[ma] = giay(dau_gio.group(1))
    tre = re.search(r'^\s*window=(\S+)', dong)
    if ma and ma in hen and tre:
        hen[ma] += max(0, giay(tre.group(1)))
        ma = None
print(len(hen), round(max(hen.values())) if hen else -1)
