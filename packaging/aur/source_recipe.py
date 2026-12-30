"""Render or check the source recipe without executing upstream code."""
from pathlib import Path
import json
import re
import sys

base = Path(__file__).resolve().parent
mode, tag, output = sys.argv[1:]
directory = Path(output)
release = json.load(sys.stdin)
match = re.fullmatch(r'v([0-9]+(?:[.][0-9]+)+)-([0-9]+)', tag)
if not match or release['tag_name'] != tag or release['draft'] or release['prerelease']:
    sys.exit('Not the latest stable release')
version, revision = match.groups()
name = f'fcitx5-wetypex-{version}.tar.gz'
asset, = [a for a in release['assets'] if a['name'] == name]
if asset['state'] != 'uploaded' or not re.fullmatch('sha256:[a-f0-9]{64}', asset['digest']):
    sys.exit('Missing release digest')
digest = asset['digest'][7:]
recipe = (base / 'source.in').read_text().replace('@VERSION@', version).replace(
    '@REVISION@', revision).replace('@SOURCE_SHA256@', digest)
install = 'fcitx5-wetypex.install'
files = {'PKGBUILD': recipe.encode(), install: (base / install).read_bytes()}
if mode == 'render':
    directory.mkdir()
    for filename, data in files.items():
        (directory / filename).write_bytes(data)
elif mode == 'verify':
    if {p.name for p in directory.iterdir()} != set(files) | {'.SRCINFO'}:
        sys.exit('Unexpected files')
    for filename, data in files.items():
        path = directory / filename
        if path.is_symlink() or not path.is_file() or path.read_bytes() != data:
            sys.exit('Recipe mismatch: ' + filename)
    metadata = directory / '.SRCINFO'
    if metadata.is_symlink() or not metadata.is_file() or digest not in metadata.read_text():
        sys.exit('Invalid metadata')
else:
    sys.exit('Expected render or verify')
print(name, digest)
