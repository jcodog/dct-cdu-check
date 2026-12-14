"""Publish the current main revision once. Run from the repository root in Actions."""
import base64
import json
import os
import re
import subprocess

from pack import MOD, ROOT, pack, test_release_mode

PLAYABLE = True
MANIFEST = f"{MOD}/mod.json"


def run(*args, payload=None):
    return subprocess.check_output(args, text=True, input=payload).strip()


def version_for_push(declared, tags, current_tags):
    pattern = re.compile(re.escape(MOD) + r"-v(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)")
    if not pattern.fullmatch(f"{MOD}-v{declared}"):
        raise ValueError("Invalid manifest version")
    if f"{MOD}-v{declared}" in current_tags:
        return declared
    versions = [tuple(map(int, match.groups())) for tag in tags if (match := pattern.fullmatch(tag))]
    if not versions or tuple(map(int, declared.split("."))) > max(versions):
        return declared
    major, minor, patch = max(versions)
    return f"{major}.{minor}.{patch + 1}"


def commit_version(repo, head, tag, data):
    # Only the manifest changes. Reject a concurrent main push rather than tagging the wrong tree.
    query = """mutation($input: CreateCommitOnBranchInput!) {
      createCommitOnBranch(input: $input) { commit { oid signature { isValid } } }
    }"""
    request = {
        "branch": {"repositoryNameWithOwner": repo, "branchName": "main"},
        "expectedHeadOid": head,
        "message": {"headline": f"Version {tag} [skip ci]"},
        "fileChanges": {"additions": [
            {"path": MANIFEST, "contents": base64.b64encode(data).decode("ascii")}
        ]},
    }
    response = run("gh", "api", "graphql", "--input", "-",
                   payload=json.dumps({"query": query, "variables": {"input": request}}))
    commit = json.loads(response)["data"]["createCommitOnBranch"]["commit"]
    if not (commit["signature"] or {}).get("isValid"):
        raise RuntimeError("Version commit signature could not be verified")
    return commit["oid"]


def main():
    test_release_mode()
    path = ROOT / MANIFEST
    info = json.loads(path.read_text(encoding="utf-8-sig"))
    if not PLAYABLE or "diagnostic" in info["name"].lower():
        print("::notice::Diagnostics only. No tag, ZIP or public release.")
        return
    repo, head = os.environ["GITHUB_REPOSITORY"], os.environ["GITHUB_SHA"]
    if os.environ["GITHUB_REF"] != "refs/heads/main" or run("git", "rev-parse", "HEAD") != head:
        raise RuntimeError("Expected a checkout of the main push")
    if run("gh", "api", f"repos/{repo}/git/ref/heads/main", "--jq", ".object.sha") != head:
        print("A newer push owns the release.")
        return
    tags = run("git", "tag", "--list", f"{MOD}-v*").splitlines()
    current = run("git", "tag", "--points-at", head).splitlines()
    version = version_for_push(info["version"], tags, current)
    tag = f"{MOD}-v{version}"
    if tag in current:
        existing = json.loads(run("gh", "api", "--paginate", "--slurp", f"repos/{repo}/releases"))
        if any(item["tag_name"] == tag for page in existing for item in page):
            print(f"{tag} already has a release.")
            return
    changed = info["version"] != version
    if changed:
        info["version"] = version
        path.write_text(json.dumps(info, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    pack(MOD, tag)
    if changed:
        head = commit_version(repo, head, tag, path.read_bytes())
    run("gh", "release", "create", tag, f"dist/{tag}.zip", "--repo", repo,
        "--target", head, "--prerelease", "--latest=false",
        "--title", f"[Experimental] {info['name']} {version}",
        "--notes-file", "RELEASE_NOTES.md")
    print(f"Published {tag} at {head}")


if __name__ == "__main__":
    main()
