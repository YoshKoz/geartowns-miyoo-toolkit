import sys
src, dst, newtrack1 = sys.argv[1], sys.argv[2], sys.argv[3]
s = open(src, encoding='utf-8', errors='replace').read()
old = 'FILE "Wizardry-V - Heart of the Maelstrom (Japan) (Track 01).bin" BINARY'
assert old in s
s = s.replace(old, 'FILE "' + newtrack1 + '" BINARY', 1)
open(dst, 'w', encoding='utf-8', newline='\r\n').write(s)
print('cue written', dst)
