"""
Scan a folder of feature specs and print what is done and not done, from the specs themselves.

Usage:  python spec_progress.py <specs_root | spec_folder> [--json] [--git]

A spec folder holds README.md (a "## Status" section), requirements.md (FR/NFR/AC/OQ ids), design.md and
tasks.md, the checklist of record: "- [x]" done, "- [ ]" open, under "## N. Title" sections. Optional extras
(STATUS.md, status-checklist.md, REPORT.md) are snapshots and may be stale.

Per spec it reports: task counts (total and per section), gated sections, the Definition of Done section,
FRs with all / some / no tasks done, open-question and acceptance-criteria counts, the README status text,
a stale-status hint, and (with --git) the last commit date of the folder. Read-only; prints facts, no verdicts.
"""

import json
import re
import subprocess
import sys
from pathlib import Path

TASK = re.compile(r"^\s*[-*]\s+\[( |x|X)\]\s*(.*)$")
HEADING = re.compile(r"^(#{2,3})\s+(.*?)\s*$")
FR = re.compile(r"\bFR\d+\b")
ID_RE = {"FR": re.compile(r"\bFR\d+\b"), "NFR": re.compile(r"\bNFR\d+\b"), "AC": re.compile(r"\bAC\d+\b"), "OQ": re.compile(r"\bOQ\d+\b")}


def read(path: Path) -> str:
    try:
        return path.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return ""


def readme_status(text: str) -> str:
    m = re.search(r"^##\s+Status\s*$(.*?)(?=^##\s|\Z)", text, re.M | re.S)
    if not m:
        m = re.search(r"^\s*Status:\s*(.+)$", text, re.M | re.I)
        return " ".join(m.group(1).split())[:400] if m else ""
    return " ".join(m.group(1).split())[:400]


def status_word(status: str) -> str:
    s = status.lower()
    if re.search(r"nothing (has been |is )?implemented|not (yet )?implemented|^\s*draft", s):
        return "draft"
    if "in progress" in s:
        return "in progress"
    if re.search(r"implemented|done|complete", s):
        return "implemented"
    if "approved" in s:
        return "approved"
    return ""


def parse_tasks(text: str):
    sections, current = [], {"title": "(top)", "level": 2, "checked": 0, "open": 0, "open_items": [], "gated_lines": 0}
    sections.append(current)
    for line in text.splitlines():
        h = HEADING.match(line)
        if h and h.group(1) == "##":
            current = {"title": h.group(2), "level": 2, "checked": 0, "open": 0, "open_items": [], "gated_lines": 0}
            sections.append(current)
            continue
        t = TASK.match(line)
        if t:
            done = t.group(1).lower() == "x"
            current["checked" if done else "open"] += 1
            body = t.group(2)
            if not done:
                current["open_items"].append(body[:140])
                if re.search(r"gated", body, re.I):
                    current["gated_lines"] += 1
    return [s for s in sections if s["checked"] or s["open"]]


def is_gated(sec) -> bool:
    return bool(re.search(r"gated", sec["title"], re.I)) or (sec["open"] and sec["gated_lines"] == sec["open"])


def is_dod(sec) -> bool:
    return bool(re.search(r"definition of done", sec["title"], re.I))


def fr_coverage(req_text: str, tasks_text: str):
    all_frs = sorted(set(FR.findall(req_text)), key=lambda x: int(x[2:]))
    done_frs, open_frs = set(), set()
    in_dod = False
    for line in tasks_text.splitlines():
        h = HEADING.match(line)
        if h and h.group(1) == "##":
            in_dod = bool(re.search(r"definition of done", h.group(2), re.I))
            continue
        t = TASK.match(line)
        if not t or in_dod:
            continue
        ids = set(FR.findall(t.group(2)))
        (done_frs if t.group(1).lower() == "x" else open_frs).update(ids)
    complete = [f for f in all_frs if f in done_frs and f not in open_frs]
    partial = [f for f in all_frs if f in open_frs and f in done_frs]
    only_open = [f for f in all_frs if f in open_frs and f not in done_frs]
    untasked = [f for f in all_frs if f not in done_frs and f not in open_frs]
    return {"total": len(all_frs), "complete": complete, "partial": partial, "only_open": only_open, "no_task": untasked}


def git_date(folder: Path) -> str:
    try:
        out = subprocess.run(["git", "log", "-1", "--format=%cs", "--", str(folder)], cwd=folder, capture_output=True, text=True, timeout=20)
        return out.stdout.strip()
    except Exception:
        return ""


def scan(folder: Path, with_git: bool):
    tasks_text, req_text, readme = read(folder / "tasks.md"), read(folder / "requirements.md"), read(folder / "README.md")
    secs = parse_tasks(tasks_text)
    checked, open_ = sum(s["checked"] for s in secs), sum(s["open"] for s in secs)
    gated_open = sum(s["open"] for s in secs if is_gated(s))
    dod = [s for s in secs if is_dod(s)]
    status = readme_status(readme)
    total = checked + open_
    pct = round(100 * checked / total) if total else None
    hint = ""
    w = status_word(status)
    if total:
        if w == "implemented" and open_ - gated_open > 0:
            hint = f"README says '{w}' but {open_ - gated_open} non-gated task(s) are open"
        elif w == "draft" and checked:
            hint = f"README says 'draft' but {checked} task(s) are checked"
    snapshots = [n for n in ("STATUS.md", "status-checklist.md", "REPORT.md", "poc-results-report.md") if (folder / n).exists()]
    return {
        "spec": folder.name,
        "files": sorted(p.name for p in folder.glob("*.md")),
        "tasks": {"checked": checked, "open": open_, "total": total, "percent": pct, "gated_open": gated_open,
                  "open_outside_gated": open_ - gated_open},
        "sections": [{"title": s["title"], "checked": s["checked"], "open": s["open"], "gated": bool(is_gated(s)),
                      "definition_of_done": is_dod(s)} for s in secs],
        "definition_of_done": {"checked": sum(s["checked"] for s in dod), "open": sum(s["open"] for s in dod)} if dod else None,
        "open_items": [{"section": s["title"], "text": i} for s in secs for i in s["open_items"]],
        "fr_coverage": fr_coverage(req_text, tasks_text) if req_text else None,
        "counts": {k: len(set(r.findall(req_text))) for k, r in ID_RE.items()} if req_text else None,
        "readme_status": status,
        "stale_hint": hint,
        "snapshot_files": snapshots,
        "last_commit": git_date(folder) if with_git else None,
    }


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    if not args:
        print(__doc__)
        return 1
    root = Path(args[0])
    if not root.exists():
        print(f"Not found: {root}")
        return 1
    folders = [root] if (root / "tasks.md").exists() or (root / "README.md").exists() else sorted(p for p in root.iterdir() if p.is_dir())
    folders = [f for f in folders if any(f.glob("*.md"))]
    results = [scan(f, "--git" in sys.argv) for f in folders]
    if "--json" in sys.argv:
        print(json.dumps(results, indent=2, ensure_ascii=False))
        return 0
    print("| Spec | Tasks done | Open | Gated open | README status says | Hint |")
    print("|---|---|---|---|---|---|")
    for r in results:
        t = r["tasks"]
        done = f"{t['checked']}/{t['total']} ({t['percent']}%)" if t["total"] else "no tasks.md checklist"
        say = (r["readme_status"][:70] + "...") if len(r["readme_status"]) > 70 else r["readme_status"]
        print(f"| {r['spec']} | {done} | {t['open']} | {t['gated_open']} | {say or '(none)'} | {r['stale_hint'] or '-'} |")
    return 0


if __name__ == "__main__":
    sys.exit(main())
