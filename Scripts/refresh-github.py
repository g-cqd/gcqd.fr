#!/usr/bin/env python3
"""Fetches all eligible public non-fork, non-archived g-cqd repositories into _data/github.json
and public profile metadata into _data/github-profile.json."""

import json
import os
import pathlib
import subprocess
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "_data"
DATA_DIR.mkdir(exist_ok=True)

token = os.environ.get("GH_TOKEN", "").strip()
if not token:
    try:
        token = subprocess.check_output(["gh", "auth", "token"], text=True, stderr=subprocess.DEVNULL).strip()
    except Exception:
        token = ""

headers = {"Accept": "application/vnd.github+json", "User-Agent": "gcqd-site-refresh"}
if token:
    headers["Authorization"] = f"Bearer {token}"


def get(url: str):
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req, timeout=20) as resp:
        return json.loads(resp.read().decode())


existing_path = DATA_DIR / "github.json"
existing = json.loads(existing_path.read_text(encoding="utf-8")) if existing_path.exists() else {}

discovered = []
page = 1
while True:
    batch = get(f"https://api.github.com/users/g-cqd/repos?per_page=100&type=owner&sort=pushed&page={page}")
    if not batch:
        break
    discovered.extend(batch)
    if len(batch) < 100:
        break
    page += 1

excluded = {"gcqd.fr", "g-cqd", "aemiswift", "aemiutilities", "aemiui", "aemiglass"}
eligible = [
    r
    for r in discovered
    if not r.get("fork")
    and not r.get("archived")
    and (r.get("name") or "").lower() not in excluded
    and (r.get("description") or "").strip()
    and not (r.get("description") or "").startswith("Read-only compatibility mirror")
]

# Fetch detailed languages/releases/participation for the most active + starred candidates,
# and preserve lightweight full catalog metadata for ALL eligible public repos so search/agents index everything.
top_keys = {r["full_name"] for r in eligible[:28]} | {
    r["full_name"] for r in sorted(eligible, key=lambda r: r.get("stargazers_count", 0), reverse=True)[:20]
}

snapshot = {}
for info in sorted(eligible, key=lambda r: r["full_name"].lower()):
    full = info["full_name"]
    prev = existing.get(full, {})
    owner, name = full.split("/", 1)
    langs = prev.get("languages") or ({info["language"]: 1} if info.get("language") else {})
    release = prev.get("release")
    weekly = prev.get("weekly_commits")

    if full in top_keys:
        try:
            langs = get(f"https://api.github.com/repos/{full}/languages")
        except Exception as exc:
            print(f"Skipping languages for {full}: {exc}")
        try:
            rel = get(f"https://api.github.com/repos/{full}/releases/latest")
            release = rel.get("tag_name")
        except Exception:
            pass
        try:
            part = get(f"https://api.github.com/repos/{full}/stats/participation")
            if isinstance(part, dict) and isinstance(part.get("all"), list):
                weekly = part["all"]
        except Exception:
            pass

    homepage = (info.get("homepage") or "").strip() or None
    if name == "apple-docs" and not homepage:
        homepage = "https://apple-docs.everest.mt"

    snapshot[full] = {
        "owner": owner,
        "name": name,
        "description": (info.get("description") or prev.get("description") or "").strip(),
        "homepage": homepage,
        "topics": info.get("topics") or [],
        "license": (info.get("license") or {}).get("spdx_id"),
        "release": release,
        "pushed": info.get("pushed_at", ""),
        "stars": info.get("stargazers_count", prev.get("stars", 0)),
        "weekly_commits": weekly,
        "languages": langs,
    }

if snapshot:
    existing_path.write_text(json.dumps(snapshot, indent=2, sort_keys=True) + "\n", encoding="utf-8")

profile_path = DATA_DIR / "github-profile.json"
try:
    user = get("https://api.github.com/users/g-cqd")
    if isinstance(user.get("public_repos"), int):
        profile_path.write_text(
            json.dumps({"public_repos": user["public_repos"]}, indent=2, sort_keys=True) + "\n",
            encoding="utf-8",
        )
except Exception as exc:
    print(f"Skipping user profile: {exc}")

print(f"Refreshed {len(snapshot)} eligible g-cqd repos (top detail={len(top_keys)})")
