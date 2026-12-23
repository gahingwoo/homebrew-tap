#!/usr/bin/env python3
"""Checks the casks without Homebrew and without a Mac.

    python3 tests/check_casks.py              the files alone; no network
    python3 tests/check_casks.py --releases   also: the DMGs are on GitHub with these SHA-256, and no
                                              newer release is waiting (GH_TOKEN, if set, is used)

The casks are written by scripts/bump-cask.mjs of the apps' repositories, so
a fault found here is usually fixed there, or this tap waits for the pull
request of a release.
"""
import datetime
import json
import os
import re
import sys
import urllib.error
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
problems = []


def bad(cask, what):
    problems.append(f'{cask}: {what}')


def first(pattern, text):
    m = re.search(pattern, text, re.M)
    return m[1] if m else None


def conflicts(text):
    m = re.search(r'^  conflicts_with cask: (?:"([^"]+)"|\[(.*?)\])', text, re.M | re.S)
    return [] if not m else [m[1]] if m[1] else re.findall(r'"([^"]+)"', m[2])


def check_file(name, text, casks):
    if not text.startswith(f'cask "{name}" do\n'):
        bad(name, f'the first line must be: cask "{name}" do')
    for stanza in ('version', 'sha256', 'url', 'name', 'desc', 'homepage', 'app'):
        if not re.search(rf'^  {stanza} ', text, re.M):
            bad(name, f'has no {stanza}')
    # brew style (Cask/ArrayAlphabetization): each element on its own line, in order.
    for m in re.finditer(r'^  (conflicts_with cask|zap trash): \[(.*?)\]', text, re.M | re.S):
        items = re.findall(r'"([^"]+)"', m[2])
        if len(items) > 1 and m[2].count('\n') < len(items):
            bad(name, f'{m[1]}: each element on its own line (brew style)')
        if items != sorted(items):
            bad(name, f'{m[1]}: not in alphabetical order (brew style)')
    version, sums = first(r'^  version (.+)$', text), re.findall(r'"([0-9a-f]{64})"', text)
    if version == ':latest':
        if 'sha256 :no_check' not in text:
            bad(name, 'version :latest needs sha256 :no_check')
    elif len(sums) != 2 or sums[0] == sums[1]:
        bad(name, 'needs two different SHA-256, one for each processor')
    if 'arch arm: "arm64", intel: "x86_64"' not in text or '#{arch}' not in (first(r'^  url "([^"]+)"', text) or ''):
        bad(name, 'the url must have #{arch}')
    app = first(r'^  app "([^"]+)"', text)
    if app and f'{{{{appdir}}}}/{app}' not in text:
        bad(name, f'the quarantine step is not for {app}')
    # Two casks that install the same app must say so, on both sides.
    for other, theirs in casks.items():
        if other != name and first(r'^  app "([^"]+)"', theirs) == app and other not in conflicts(text):
            bad(name, f'installs {app} as {other} does, but has no conflicts_with "{other}"')


def get(url, api=False):
    headers = {'User-Agent': 'homebrew-tap-check'}
    if api and os.environ.get('GH_TOKEN'):
        headers['Authorization'] = 'Bearer ' + os.environ['GH_TOKEN']
    with urllib.request.urlopen(urllib.request.Request(url, headers=headers), timeout=60) as r:
        return json.load(r)


def check_release(name, text):
    url = first(r'^  url "([^"]+)"', text)
    version = (first(r'^  version "([^"]+)"', text) or '')
    m = re.fullmatch(r'https://github\.com/([^/]+/[^/]+)/releases/(?:download/([^/]+)|latest/download)/(.+)', url)
    if not m:
        return bad(name, f'the url is not a GitHub release: {url}')
    repo, tag, file = m[1], (m[2] or '').replace('#{version}', version), m[3].replace('#{version}', version)
    api = f'https://api.github.com/repos/{repo}/releases/'
    try:
        release = get(api + (f'tags/{tag}' if tag else 'latest'), api=True)
    except urllib.error.HTTPError as e:
        # The rolling "ci" release is deleted and made again by every build of main.
        if tag == 'ci' and e.code == 404:
            return print(f'note: {name}: {repo} has no "ci" release right now; a build may be replacing it')
        return bad(name, f'{repo} has no release {tag or "(latest)"} (HTTP {e.code})')
    assets = {a['name']: a for a in release['assets']}
    for arch, dmg in (('arm', file.replace('#{arch}', 'arm64')), ('intel', file.replace('#{arch}', 'x86_64'))):
        if dmg not in assets:
            what = f'release {release["tag_name"]} of {repo} has no {dmg}: brew install gets a 404'
            # The DMGs of a "ci" build come later than the rest when no Mac runner is free. A day is too long.
            built = datetime.datetime.fromisoformat(release['published_at'].replace('Z', '+00:00'))
            if tag == 'ci' and datetime.datetime.now(datetime.timezone.utc) - built < datetime.timedelta(days=1):
                print(f'note: {name}: {what} (the build is from {release["published_at"]}; a fault after 24 hours)')
            else:
                bad(name, what)
            continue
        want, have = first(rf'\b{arch}:\s+"([0-9a-f]{{64}})"', text), (assets[dmg].get('digest') or '')
        if version and have and have != f'sha256:{want}':
            bad(name, f'{dmg} has {have}, the cask says {want}')
    if version and '-' not in version:
        newest = get(api + 'latest', api=True)['tag_name'].lstrip('v')
        if newest != version:
            bad(name, f'is {version}, the newest release is {newest}: merge its pull request here, or run scripts/bump-cask.mjs v{newest} there')


def main(argv):
    folder = os.path.join(ROOT, 'Casks')
    casks = {}
    for f in sorted(os.listdir(folder)):
        with open(os.path.join(folder, f), encoding='utf-8') as h:
            casks[f[:-3]] = h.read()
    with open(os.path.join(ROOT, 'README.md'), encoding='utf-8') as h:
        readme = h.read()
    for name, text in casks.items():
        check_file(name, text, casks)
        if name.split('@')[0] not in readme:
            bad(name, 'is not in README.md')
        if '--releases' in argv:
            check_release(name, text)
    for token in re.findall(r'gahingwoo/tap/([\w@-]+)', readme):
        if token not in casks:
            problems.append(f'README.md: brew install of {token}, which is not in Casks/')
    for p in problems:
        print(f'::error::{p}' if os.environ.get('GITHUB_ACTIONS') else f'FAIL {p}')
    print(f'{len(casks)} casks, {len(problems)} problem(s)')
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
