import sys, os
src, dst = sys.argv[1], sys.argv[2]
with open(src, 'rb') as f, open(dst, 'wb') as o:
    while True:
        chunk = f.read(2352 * 256)
        if not chunk:
            break
        out = bytearray()
        for i in range(0, len(chunk) - 2351, 2352):
            out += chunk[i + 16:i + 16 + 2048]
        o.write(out)
print('done', os.path.getsize(dst))
