import sys, collections
p = sys.argv[1]
d = open(p,'rb').read()
print('size', len(d))
def dump(off, n=64):
    print(hex(off), d[off:off+n].hex(), d[off:off+n])
for off in (0, 0x3F0, 0x3FE, 0x400, 0x800, 0x1000, 0x2000):
    dump(off, 32)
print('--- around 8256')
dump(8192, 96)
print('--- around 798672')
dump(798600, 96)
# FAT-like signatures
for pat in (b'\xf0\xff\xff', b'\xf8\xff\xff', b'\xf9\xff\xff'):
    idx = d.find(pat)
    print('pat', pat.hex(), idx)
# byte histogram top
c = collections.Counter(d)
print('top bytes', c.most_common(6))
# how many 32-byte dir entries look like 8.3 names near 8256
ent = d[8256:8256+32]
print('entry@8256', ent)
