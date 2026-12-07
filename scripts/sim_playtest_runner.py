#!/usr/bin/env python3
"""Drive the PondHeist simulator playtest from the CI side.

The app (launched with PONDHEIST_SIM_PLAYTEST=1) appends JSON lines to
<data container>/Documents/sim-playtest/log.jsonl. For every checkpoint line this
script takes a simulator screenshot, then writes ack-<n> so the app moves on.
It stops at the `done` line, or fails when the app goes quiet for too long.

Usage: sim_playtest_runner.py --udid UDID --bundle-id ID --out DIR [--timeout SEC] [--idle SEC]
Writes DIR/report.json, DIR/summary.md and DIR/shots/*.png. Exit code 0 only when
the run reached `done` with no failed checks.
"""
import argparse
import json
import pathlib
import subprocess
import sys
import time


def sh(*args, check=True):
    return subprocess.run(list(args), check=check, capture_output=True, text=True)


def app_container(udid, bundle_id):
    try:
        out = sh("xcrun", "simctl", "get_app_container", udid, bundle_id, "data").stdout.strip()
        return pathlib.Path(out) if out else None
    except subprocess.CalledProcessError:
        return None


def app_running(udid, bundle_id):
    res = sh("xcrun", "simctl", "spawn", udid, "launchctl", "list", check=False)
    return bundle_id in res.stdout


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--udid", required=True)
    ap.add_argument("--bundle-id", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--timeout", type=float, default=900)
    ap.add_argument("--idle", type=float, default=150)
    args = ap.parse_args()

    out = pathlib.Path(args.out)
    shots = out / "shots"
    shots.mkdir(parents=True, exist_ok=True)

    start = time.time()
    last_progress = start
    seen = 0
    checkpoints = []
    done = None
    error = None
    log_path = None

    while True:
        now = time.time()
        if now - start > args.timeout:
            error = f"playtest timed out after {int(args.timeout)}s"
            break
        if log_path is None:
            c = app_container(args.udid, args.bundle_id)
            if c is not None:
                log_path = c / "Documents" / "sim-playtest" / "log.jsonl"
        lines = []
        if log_path is not None and log_path.exists():
            lines = [l for l in log_path.read_text(encoding="utf-8", errors="replace").splitlines() if l.strip()]
        new = lines[seen:]
        for raw in new:
            seen += 1
            last_progress = time.time()
            try:
                item = json.loads(raw)
            except json.JSONDecodeError:
                continue
            if item.get("kind") == "checkpoint":
                idx = int(item.get("index", seen))
                name = item.get("name", f"cp{idx}")
                shot = shots / f"{idx:02d}_{name}.png"
                time.sleep(0.35)  # let the frame with this state reach the screen
                res = sh("xcrun", "simctl", "io", args.udid, "screenshot", "--type=png", str(shot), check=False)
                item["screenshot"] = shot.name if res.returncode == 0 else None
                checkpoints.append(item)
                (log_path.parent / f"ack-{idx}").write_text("ok")
                fails = [c for c in item.get("checks", []) if not c.get("pass")]
                print(f"[{idx:02d}] {name}: {len(item.get('checks', [])) - len(fails)} ok, {len(fails)} failed")
                for f in fails:
                    print(f"     FAIL {f.get('name')}: {f.get('detail')}")
            elif item.get("kind") == "done":
                done = item
        if done is not None:
            break
        if time.time() - last_progress > args.idle:
            alive = app_running(args.udid, args.bundle_id)
            error = f"no playtest progress for {int(args.idle)}s (app {'still running' if alive else 'not running: likely crashed'})"
            break
        time.sleep(0.4)

    # Final screenshot of wherever the app ended up
    sh("xcrun", "simctl", "io", args.udid, "screenshot", "--type=png", str(shots / "99_final.png"), check=False)

    failed_checks = [
        {"checkpoint": cp.get("name"), "name": c.get("name"), "detail": c.get("detail")}
        for cp in checkpoints for c in cp.get("checks", []) if not c.get("pass")
    ]
    report = {
        "status": "passed" if (done and not failed_checks and not error) else "failed",
        "error": error,
        "checkpoints": checkpoints,
        "done": done,
        "failed_checks": failed_checks,
        "elapsed_sec": round(time.time() - start, 1),
    }
    (out / "report.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")

    md = ["## iOS Simulator playtest", ""]
    if error:
        md += [f"**Stopped early:** {error}", ""]
    total = sum(len(cp.get("checks", [])) for cp in checkpoints)
    md += [f"{len(checkpoints)} checkpoints, {total - len(failed_checks)} of {total} checks passed.", ""]
    md += ["| # | Checkpoint | Checks | Notes |", "|---|---|---|---|"]
    for cp in checkpoints:
        checks = cp.get("checks", [])
        bad = [c for c in checks if not c.get("pass")]
        mark = "✅" if not bad else "❌"
        note = cp.get("note", "").replace("|", "/")
        if bad:
            note += "<br>" + "<br>".join(f"❌ {c.get('name')}: {str(c.get('detail'))[:120]}".replace("|", "/") for c in bad)
        md.append(f"| {cp.get('index')} | {cp.get('name')} | {mark} {len(checks) - len(bad)}/{len(checks)} | {note} |")
    (out / "summary.md").write_text("\n".join(md) + "\n", encoding="utf-8")
    print("\n".join(md))
    return 0 if report["status"] == "passed" else 1


if __name__ == "__main__":
    sys.exit(main())
