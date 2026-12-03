import sys, re
p = sys.argv[1]
d = open(p,'rb').read()
# candidate names: printable uppercase/digits/dot, 3..12 chars, preceded by a length byte
out = []
i = 0
pat = re.compile(rb'[A-Z0-9_.]{3,12}')
for m in pat.finditer(d):
    s = m.group(0)
    start = m.start()
    pre = d[start-1]
    if pre == len(s):
        out.append((start, s.decode('ascii', 'replace'), d[start-1:start].hex(), d[start+len(s):start+len(s)+16].hex()))
print('candidates:', len(out))
for row in out[:40]:
    print(row)
