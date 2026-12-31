"""Verify tested files against reviewed templates, without sourcing PKGBUILD."""
import json
from pathlib import Path
import re
import sys

base = Path(__file__).resolve().parent
candidate = Path(sys.argv[1])
tag = sys.argv[2]
release = json.load(sys.stdin)
match = re.fullmatch(r'v([0-9]+(?:[.][0-9]+)+)-([0-9]+)', tag)
if not match or release['tag_name'] != tag or release['draft'] or release['prerelease']:
    sys.exit('Not the latest stable release')
values = dict(zip(('VERSION', 'REVISION'), match.groups()))
values['NATIVE_PACKAGE'] = 'fcitx5-wetypex-next'
for arch in ('x86_64', 'aarch64'):
    name = f'fcitx5-wetypex-next-{tag[1:]}-{arch}.pkg.tar.zst'
    asset, = [a for a in release['assets'] if a['name'] == name]
    if asset['state'] != 'uploaded' or not re.fullmatch('sha256:[a-f0-9]{64}', asset['digest']):
        sys.exit('Missing official digest: ' + name)
    values[arch.upper()] = asset['digest'][7:]
files = {'PKGBUILD': 'PKGBUILD.in', '.SRCINFO': 'SRCINFO.in',
         'fcitx5-wetypex.install': 'fcitx5-wetypex.install'}
if {p.name for p in candidate.iterdir()} != set(files):
    sys.exit('Unexpected recipe files')
for filename, template in files.items():
    path = candidate / filename
    expected = (base / template).read_text()
    for key, value in values.items():
        expected = expected.replace('@' + key + '@', value)
    if path.is_symlink() or not path.is_file() or path.read_bytes() != expected.encode():
        sys.exit('Template changed, review required: ' + filename)
print('Verified release files:', tag)
