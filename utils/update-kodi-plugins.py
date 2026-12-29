#!/usr/bin/env python3
"""Update the Kodi binary add-on packages (package/kodi-audiodecoder-*,
package/kodi-pvr-*, package/kodi-screensaver-*, ...).

Each package builds a GitHub tag such as 22.9.8-Piers
(<PKG>_SITE = $(call github,<owner>,<repo>,$(<PKG>_VERSION))).  This script
lists the repository's tags, keeps those with the same shape and Kodi codename
as the current one (22.9.8-Piers only moves to x.y.z-Piers), picks the highest
and rewrites <PKG>_VERSION and the .hash file (sha256 of the
new tarball and of the license files at the new tag).  Moving to a new Kodi
codename (Piers -> ...) is left to a manual bump, together with Kodi itself.
Packages pinned to a commit sha (kodi-skin-confluence) move to the newest
commit of the branch named in BRANCHES, or of the repository's default branch.
Packages pinned to $(KODI_VERSION) are skipped.

kodi-resource-language-* packages download resource.language.<lang>-<version>.zip
from the Kodi add-on mirror (<PKG>_SITE = https://mirrors.kodi.tv/addons/<repo>/
resource.language.<lang>); the highest version in the mirror listing is used.
The add-on repository in the URL (piers, ...) follows Kodi: change it by hand.

package/kodi (kodi.mk), kodi-jsonschemabuilder and kodi-texturepacker are
never touched.

Usage:
    utils/update-kodi-plugins                      # rewrite .mk and .hash
    utils/update-kodi-plugins -n                   # report only (--dry-run)
    utils/update-kodi-plugins pvr.hts de_de        # only these (add-on, language or package name)

Needs git.  Standard library only.
"""
import argparse
import hashlib
import re
import subprocess
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

UA = {"User-Agent": "buildroot-update-kodi-plugins/1.0"}
SITE_RE = re.compile(r"\$\(call\s+github\s*,\s*([^,\s]+)\s*,\s*([^,\s]+)\s*,")
# 22.9.8-Piers -> numbers (22, 9, 8), suffix "-Piers"
TAG_RE = re.compile(r"^v?(\d+(?:\.\d+)*)(.*)$")
# kodi itself and its host tools: they follow Kodi, not an add-on tag
IGNORE = {"kodi", "kodi-jsonschemabuilder", "kodi-texturepacker"}
# commit-pinned packages: branch to follow (missing or None = default branch)
BRANCHES = {
    "kodi-skin-confluence": None,
}
SHA_RE = re.compile(r"[0-9a-f]{40}")
LANG_PREFIX = "kodi-resource-language-"
MIRROR_HOST = "mirrors.kodi.tv/addons/"
# <a href="resource.language.de_de-11.0.113.zip">
ZIP_RE = r'href="{addon}-([0-9][0-9.]*)\.zip"'


class Pkg:
    def __init__(self, mk_path):
        self.path = Path(mk_path)
        self.name = self.path.stem
        self.hash_path = self.path.with_suffix(".hash")
        self.text = self.path.read_text(encoding="utf-8")
        m = re.search(r"^(\w+)_VERSION\s*=\s*(\S+)\s*$", self.text, re.M)
        self.prefix, self.version = (m.group(1), m.group(2)) if m else (None, None)
        self.site = self.var("SITE") or ""
        m = SITE_RE.search(self.site)
        self.owner, self.repo = (m.group(1), m.group(2)) if m else (None, None)
        self.is_lang = self.name.startswith(LANG_PREFIX) and MIRROR_HOST in self.site
        if self.is_lang:
            self.repo = self.site.rstrip("/").rsplit("/", 1)[-1]  # resource.language.de_de

    def var(self, suffix):
        if not self.prefix:
            return None
        m = re.search(rf"^{self.prefix}_{suffix}\s*=\s*(.*?)\s*$", self.text, re.M)
        return m.group(1) if m else None

    @property
    def url(self):
        return f"https://github.com/{self.owner}/{self.repo}.git"

    def tarball_url(self, ver):
        if self.is_lang:
            return f"{self.site.rstrip('/')}/{self.repo}-{ver}.zip"
        return f"https://github.com/{self.owner}/{self.repo}/archive/{ver}/{self.name}-{ver}.tar.gz"

    def raw_url(self, ver, path):
        return f"https://raw.githubusercontent.com/{self.owner}/{self.repo}/{ver}/{path}"


def find_packages(root, names=()):
    pkgs = []
    for mk in sorted((Path(root) / "package").glob("kodi-*/kodi-*.mk")):
        if mk.stem in IGNORE:
            continue
        pkg = Pkg(mk)
        if not (pkg.version and (pkg.owner or pkg.is_lang)):
            continue
        keys = {mk.stem, pkg.repo, mk.stem[len("kodi-"):], mk.stem[len(LANG_PREFIX):]}
        if names and not (keys & set(names)):
            continue
        pkgs.append(pkg)
    return pkgs


def vkey(v):
    return tuple(int(x) for x in v.split("."))


def latest_tag(url, current):
    """Highest tag with the same suffix (e.g. -Piers) and number of fields as current."""
    cur = TAG_RE.match(current)
    if not cur:
        raise RuntimeError(f"unrecognised tag {current}")
    out = subprocess.run(["git", "ls-remote", "--tags", "--refs", url],
                         capture_output=True, text=True, timeout=120, check=True).stdout
    best = current
    for line in out.splitlines():
        tag = line.rsplit("refs/tags/", 1)[-1]
        m = TAG_RE.match(tag)
        if not m or m.group(2) != cur.group(2) or tag.startswith("v") != current.startswith("v"):
            continue
        if len(m.group(1).split(".")) != len(cur.group(1).split(".")):
            continue
        if vkey(m.group(1)) > vkey(TAG_RE.match(best).group(1)):
            best = tag
    return best


def latest_commit(pkg):
    """Newest commit of the package's branch in BRANCHES (default branch if none)."""
    branch = BRANCHES.get(pkg.name)
    ref = f"refs/heads/{branch}" if branch else "HEAD"
    out = subprocess.run(["git", "ls-remote", pkg.url, ref],
                         capture_output=True, text=True, timeout=120, check=True).stdout.split()
    if not out or not SHA_RE.fullmatch(out[0]):
        raise RuntimeError(f"no {ref} in {pkg.url}")
    return out[0]


def latest_zip(pkg):
    """Highest <addon>-<version>.zip in the mirror's directory listing."""
    req = urllib.request.Request(pkg.site.rstrip("/") + "/", headers=UA)
    with urllib.request.urlopen(req, timeout=60) as r:
        html = r.read().decode("utf-8", "replace")
    vers = re.findall(ZIP_RE.format(addon=re.escape(pkg.repo)), html)
    if not vers:
        raise RuntimeError(f"no {pkg.repo}-<version>.zip in {pkg.site}/")
    return max(vers + [pkg.version], key=vkey)


def sha256_url(url):
    req = urllib.request.Request(url, headers=UA)
    h = hashlib.sha256()
    with urllib.request.urlopen(req, timeout=300) as r:
        for chunk in iter(lambda: r.read(1 << 16), b""):
            h.update(chunk)
    return h.hexdigest()


def check(pkg):
    """Return (status, new_version, detail)."""
    if "$(" in pkg.version:
        return "skip", None, "version is a variable"
    try:
        if pkg.is_lang:
            new = latest_zip(pkg)
        elif SHA_RE.fullmatch(pkg.version):
            new = latest_commit(pkg)
        else:
            new = latest_tag(pkg.url, pkg.version)
    except Exception as e:
        return "error", None, str(e)
    return ("ok" if new == pkg.version else "update"), new, None


def new_hash_text(pkg, new):
    """Return the .hash file content for version new."""
    # the source line is matched by name only: it may name another version than _VERSION
    if pkg.is_lang:
        src_re, new_tar = re.compile(rf"{re.escape(pkg.repo)}-.+\.zip"), f"{pkg.repo}-{new}.zip"
    else:
        src_re, new_tar = re.compile(rf"{re.escape(pkg.name)}-.+\.tar\.gz"), f"{pkg.name}-{new}.tar.gz"
    lines = []
    for line in pkg.hash_path.read_text(encoding="utf-8").splitlines():
        f = line.split()
        if len(f) == 3 and not line.startswith("#"):
            algo, _, fname = f
            if algo != "sha256":
                raise RuntimeError(f"{pkg.hash_path.name}: only sha256 lines are handled ({algo})")
            if src_re.fullmatch(fname):
                line = f"sha256  {sha256_url(pkg.tarball_url(new))}  {new_tar}"
            elif pkg.is_lang:  # license files inside the zip: not fetchable alone
                raise RuntimeError(f"{fname}: cannot hash a file inside the zip, update it by hand")
            else:  # license file inside the source tree
                line = f"sha256  {sha256_url(pkg.raw_url(new, fname))}  {fname}"
        lines.append(line)
    return "\n".join(lines) + "\n"


def apply(pkg, new):
    hash_text = new_hash_text(pkg, new)  # download first: nothing is written on failure
    text = re.sub(rf"^({pkg.prefix}_VERSION\s*=\s*)\S+", lambda m: m.group(1) + new,
                  pkg.text, count=1, flags=re.M)
    pkg.path.write_text(text, encoding="utf-8", newline="\n")
    pkg.hash_path.write_text(hash_text, encoding="utf-8", newline="\n")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("packages", nargs="*", help="add-ons (pvr.hts) or package names; default: all")
    ap.add_argument("-n", "--dry-run", action="store_true", help="only report, change no files")
    ap.add_argument("--root", default=str(Path(__file__).resolve().parents[1]), help="buildroot top directory")
    ap.add_argument("-j", "--jobs", type=int, default=8)
    args = ap.parse_args()

    pkgs = find_packages(args.root, args.packages)
    if not pkgs:
        print("no kodi plugin packages found", file=sys.stderr)
        return 1

    with ThreadPoolExecutor(max_workers=args.jobs) as ex:
        results = list(ex.map(check, pkgs))

    updates = []
    failures = 0
    for pkg, (status, new, detail) in zip(pkgs, results):
        if status == "ok":
            print(f"[ok]     {pkg.name}: {pkg.version}")
        elif status in ("error", "skip"):
            failures += status == "error"
            print(f"[{status}]{' ' * (7 - len(status))}{pkg.name}: {detail}")
        else:
            print(f"[update] {pkg.name}: {pkg.version} -> {new}")
            updates.append((pkg, new))

    if updates and args.dry_run:
        print("Run again without --dry-run to apply.")
    elif not args.dry_run:
        def run(item):
            try:
                apply(*item)
                return None
            except Exception as e:
                return e
        with ThreadPoolExecutor(max_workers=args.jobs) as ex:
            errors = list(ex.map(run, updates))
        for (pkg, _), err in zip(updates, errors):
            if err:
                failures += 1
                print(f"[error]  {pkg.name}: hash update failed, left unchanged: {err}")
        print(f"\nupdated {len(updates) - sum(e is not None for e in errors)} package(s), {failures} failure(s)")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
