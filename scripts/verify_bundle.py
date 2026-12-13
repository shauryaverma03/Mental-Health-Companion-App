#!/usr/bin/env python3
"""Inspect every native ELF LOAD segment in an AAB for 16 KB compatibility."""
import hashlib
import json
from pathlib import Path
import struct
import sys
import zipfile

bundle = Path(sys.argv[1])
results = []
with zipfile.ZipFile(bundle) as archive:
    signed = any(n.upper().startswith('META-INF/') and n.upper().endswith(('.RSA', '.DSA', '.EC')) for n in archive.namelist())
    for name in archive.namelist():
        if not name.endswith('.so'):
            continue
        data = archive.read(name)
        if data[:4] != b'\x7fELF':
            raise ValueError(f'Not an ELF library: {name}')
        endian = '<' if data[5] == 1 else '>'
        is64 = data[4] == 2
        phoff = struct.unpack_from(endian + ('Q' if is64 else 'I'), data, 32 if is64 else 28)[0]
        entsize, count = struct.unpack_from(endian + 'HH', data, 54 if is64 else 42)
        loads = []
        for i in range(count):
            pos = phoff + i * entsize
            if struct.unpack_from(endian + 'I', data, pos)[0] != 1:
                continue
            offset, vaddr = struct.unpack_from(endian + ('QQ' if is64 else 'II'), data, pos + (8 if is64 else 4))
            align = struct.unpack_from(endian + ('Q' if is64 else 'I'), data, pos + (48 if is64 else 28))[0]
            loads.append({'alignment': align, 'aligned': align >= 16384 and offset % 16384 == vaddr % 16384})
        passed = bool(loads) and all(p['aligned'] for p in loads)
        results.append({'library': name, 'bits': 64 if is64 else 32, 'segments': loads, 'passes_16kb_elf': passed})
failed = [r['library'] for r in results if r['bits'] == 64 and not r['passes_16kb_elf']]
print(json.dumps({'bundle': str(bundle), 'sha256': hashlib.sha256(bundle.read_bytes()).hexdigest(),
                  'signature_block_present': signed, 'native_libraries': results,
                  'all_64bit_elf_segments_pass': not failed,
                  'note': 'ELF alignment check only. Bundletool configuration, APK zip alignment and 16 KB device testing are separate checks.'}, indent=2))
if failed:
    sys.exit(1)
