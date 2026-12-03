import sys
p, needle = sys.argv[1], sys.argv[2].encode()
d = open(p,'rb').read()
i = 0
while True:
    j = d.lower().find(needle.lower(), i)
    if j < 0: break
    lo = max(0, j-200); hi = min(len(d), j+300)
    chunk = d[lo:hi]
    printable = ''.join(chr(c) if 32 <= c < 127 else '.' for c in chunk)
    print('--- at', j)
    print(printable)
    i = j+1
