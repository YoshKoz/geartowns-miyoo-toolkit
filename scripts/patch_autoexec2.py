import sys, shutil
src, dst, newcmd = sys.argv[1], sys.argv[2], sys.argv[3]
orig = b'echo off\r\nbreak off\r\nset comspec=c:\\command.com\r\nrun386 wizardry >NUL'
shutil.copyfile(src, dst)
d = bytearray(open(dst,'rb').read())
idx = d.find(orig)
if idx < 0:
    print('original AUTOEXEC not found'); sys.exit(1)
new = b'echo off\r\nbreak off\r\nset comspec=c:\\command.com\r\n' + newcmd.encode('ascii')
if len(new) > len(orig):
    print('too long:', len(new), '>', len(orig)); sys.exit(2)
new = new + b' ' * (len(orig) - len(new))
d[idx:idx+len(orig)] = new
open(dst,'wb').write(bytes(d))
print('AUTOEXEC line set to:', newcmd, '| slot', len(orig), 'bytes')
