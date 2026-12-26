# -*- coding: utf-8 -*-
# XP on modern laptops: 3 fixes. Python 2.7 / 3.4+, stdlib only.
#   python xp_fix.py [--check] [--windir D:\WINDOWS] [--boot D:\boot.ini]
#                    [--only acpi,ahci,boot] [--force]
# License: MIT. No third-party binaries are included.
import argparse, ctypes, hashlib, os, re, shutil, struct, sys

def u16(d, o): return struct.unpack_from('<H', bytes(d), o)[0]
def u32(d, o): return struct.unpack_from('<I', bytes(d), o)[0]

# SHA-1 of the exact input files the patches were verified with
VERIFIED = {
    'fd87553386cc381a6de952bb158bc43a25679d5f': 'acpi.sys 6.0.5048.0',
    '7288d37de104677e46c06266f5be09051214c655': 'genahci.sys 6.3.0.1',
}

class Skip(Exception):
    pass

def read(path):
    with open(path, 'rb') as f:
        return bytearray(f.read())

def parse_pe(d):
    if d[:2] != b'MZ': raise Skip('not a PE file')
    pe = u32(d, 0x3C)
    if d[pe:pe + 4] != b'PE\0\0' or u16(d, pe + 4) != 0x14C:
        raise Skip('not a 32-bit x86 PE file')
    table = pe + 24 + u16(d, pe + 20)
    code = []
    for i in range(u16(d, pe + 6)):
        s = table + 40 * i
        size, ptr, flags = u32(d, s + 16), u32(d, s + 20), u32(d, s + 36)
        if flags & 0x20000000:
            code.append((ptr, ptr + size))
    return pe + 24 + 64, code

def checksum(d, field):
    buf = bytearray(d)
    buf[field:field + 4] = b'\0\0\0\0'
    if len(buf) & 1: buf.append(0)
    s = sum(struct.unpack('<%dH' % (len(buf) // 2), bytes(buf)))
    while s >> 16: s = (s & 0xFFFF) + (s >> 16)
    return s + len(d)

# ---------- 1. acpi.sys: hide ECDT from the built-in EC driver ----------
def fix_acpi(d):
    field, code = parse_pe(d)
    def find(sig):
        hits = []
        for start, end in code:
            i = d.find(sig, start, end)
            while i >= 0:
                op = d[i - 1]
                if (0xB8 <= op <= 0xBF or op in (0x68, 0x3D)
                        or (d[i - 2] == 0x81 and 0xF8 <= op <= 0xFF)):
                    hits.append(i)
                i = d.find(sig, i + 1, end)
        return hits
    hits = find(b'ECDT')
    if not hits:
        raise Skip('already patched' if find(b'ECDX') else 'ECDT reference not found')
    if len(hits) > 4: raise Skip('too many matches, check by hand')
    for i in hits: d[i + 3] = ord('X')
    struct.pack_into('<I', d, field, checksum(d, field))
    return d

# ---------- 2. genahci.sys: STANDBY IMMEDIATE on SRB_FUNCTION_SHUTDOWN ----------
def fix_ahci(d):
    field, code = parse_pe(d)
    # cmp cl,2 / je / mov [ebp+x],0 / cmp cl,1 / jne / mov [ebp+x],1
    sig = re.compile(b'\x80\xf9\x02\x74.\xc6\x45.([\x00\x01])\x80\xf9\x01\x75.\xc6\x45.\x01', re.S)
    hits = [m for s, e in code for m in sig.finditer(bytes(d[s:e])) for m in [(s + m.start(1), m.group(1))]]
    if len(hits) != 1: raise Skip('code pattern not found (other driver version?)')
    pos, value = hits[0]
    if value == b'\x01': raise Skip('already patched')
    d[pos] = 1
    struct.pack_into('<I', d, field, checksum(d, field))
    return d

# ---------- 3. boot.ini: /FORCERESETREG ----------
def fix_boot(d):
    lines = bytes(d).splitlines(True)
    m = re.search(b'(?im)^default=(.*?)\r?$', bytes(d))
    if not m: raise Skip('no default= line in boot.ini')
    prefix = m.group(1).strip().lower() + b'='
    for n, line in enumerate(lines):
        body = line.rstrip(b'\r\n')
        if body.lower().startswith(prefix) and b'"' in body:
            if b'/FORCERESETREG' in body.upper(): raise Skip('already patched')
            q = body.rfind(b'"')
            old = body[:q] + b' (old)' + body[q:]
            eol = line[len(body):] or b'\r\n'
            lines[n] = body + b' /FORCERESETREG' + eol
            if not lines[-1].endswith(b'\n'): lines[-1] += eol
            lines.append(old + eol)
            return bytearray(b''.join(lines))
    raise Skip('default entry not found')

def backup_name(path):
    name, n = path + '.bak', 1
    while os.path.exists(name):
        name, n = path + '.bak%d' % n, n + 1
    return name

def get_attr(path):
    if os.name != 'nt': return None
    v = ctypes.windll.kernel32.GetFileAttributesW(u'%s' % path)
    return None if v == -1 else v

def set_attr(path, value):
    if os.name == 'nt' and value is not None:
        ctypes.windll.kernel32.SetFileAttributesW(u'%s' % path, value)

def save(path, data, is_boot):
    bak = backup_name(path)
    attr = get_attr(path)             # restored exactly afterwards
    set_attr(path, 0x80)              # FILE_ATTRIBUTE_NORMAL
    try:
        if is_boot:
            shutil.copyfile(path, bak)
            with open(path, 'wb') as f: f.write(bytes(data))
        else:
            os.rename(path, bak)      # works for a loaded driver too
            try:
                with open(path, 'wb') as f: f.write(bytes(data))
            except Exception:
                if os.path.exists(path): os.remove(path)
                os.rename(bak, path)
                raise
    finally:
        set_attr(path, attr)
    set_attr(bak, attr)
    print('    backup: ' + bak)

def resolve(base, *parts):
    """Join case-insensitively, so an NTFS volume mounted in Linux works too."""
    path = base
    for part in parts:
        found = part
        if os.path.isdir(path):
            for name in os.listdir(path):
                if name.lower() == part.lower(): found = name; break
        path = os.path.join(path, found)
    return path

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--windir', default=os.environ.get('SystemRoot'))
    ap.add_argument('--boot')
    ap.add_argument('--only', default='acpi,ahci,boot')
    ap.add_argument('--check', action='store_true', help='show, do not write')
    ap.add_argument('--force', action='store_true', help='patch drivers with an unverified SHA-1')
    a = ap.parse_args()
    if not a.windir: ap.error('use --windir')
    only = a.only.split(',')
    sys32 = resolve(a.windir, 'system32')
    boot = a.boot or os.path.join(os.path.splitdrive(os.path.abspath(a.windir))[0] + os.sep, 'boot.ini')

    jobs = []
    for key, name, func in (('acpi', 'acpi.sys', fix_acpi), ('ahci', 'genahci.sys', fix_ahci)):
        if key in only:
            # dllcache first, otherwise Windows File Protection may restore the old file
            cache = resolve(sys32, 'dllcache', name)
            if os.path.exists(cache): jobs.append((cache, func))
            jobs.append((resolve(sys32, 'drivers', name), func))
    if 'boot' in only:
        hal = resolve(sys32, 'hal.dll')
        if os.path.exists(hal) and b'FORCERESETREG' in read(hal):
            jobs.append((boot, fix_boot))
        else:
            print('[skip] boot.ini: this hal.dll has no FORCERESETREG option')

    # prepare everything first, write after
    ready = []
    for path, func in jobs:
        try:
            if not os.path.exists(path): raise Skip('file not found')
            data = read(path)
            is_boot = func is fix_boot
            note = ''
            if not is_boot:
                digest = hashlib.sha1(bytes(data)).hexdigest()
                known = digest in VERIFIED
                note = ' (SHA-1 %s, %s)' % (digest, 'verified' if known else 'NOT verified')
            patched = func(bytearray(data))
            if not is_boot and not known and not a.force:
                raise Skip('pattern found, but unverified file; use --force' + note)
            ready.append((path, patched, is_boot))
            print('[ ok ] %s: can be patched%s' % (path, note))
        except Skip as e:
            print('[skip] %s: %s' % (path, e))
    if a.check: return
    for path, data, is_boot in ready:
        print('[write] ' + path)
        save(path, data, is_boot)
    print('Done, patched files: %d. Shut down and power on again.' % len(ready))

if __name__ == '__main__':
    main()
