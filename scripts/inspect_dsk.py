import sys, collections
p = sys.argv[1]
d = open(p,'rb').read()
print('size', len(d), 'sectors2352', len(d)/2352, 'sectors1024', len(d)/1024, 'sectors512', len(d)/512)
# find first non-0xFF block
i = 0
runs = []
cur = d[0]; start = 0
for i in range(1, len(d)):
    if d[i] != cur:
        runs.append((start, i-start, cur))
        cur = d[i]; start = i
runs.append((start, len(d)-start, cur))
print('runs (first 10):', runs[:10])
print('biggest runs:', sorted(runs, key=lambda r: -r[1])[:5])
for kw in [b'TOWNS', b'FUJITSU', b'FAT', b'CDROM', b'WIZARD']:
    idx = d.find(kw)
    print(kw, idx)
# dump first 3 candidate headers
for off in [0, 0x1000, 0x2000, 0x2400]:
    print(off, d[off:off+16].hex(), d[off:off+32])
