import sys, shutil, os
src, dst = sys.argv[1], sys.argv[2]
needle = b'run386 wizardry'
shutil.copyfile(src, dst)
d = bytearray(open(dst,'rb').read())
idx = d.find(needle)
count = d.count(needle)
print('occurrences', count, 'first at', idx)
if count != 1:
    # try with the redirect suffix
    needle2 = b'run386 wizardry >NUL'
    print('with redirect:', d.count(needle2), d.find(needle2))
    sys.exit(0)
# replace the line with a REM of identical length, keep CR/LF intact
line_end = d.find(b'\x0d', idx)
if line_end < 0:
    line_end = d.find(b'\n', idx)
line_len = line_end - idx
repl = b'rem ' + b' ' * (line_len - 4)
d[idx:line_end] = repl
open(dst,'wb').write(bytes(d))
print('patched line len', line_len, '->', repl[:20])
