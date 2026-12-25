"""Whose turn it is in Roblox Studio on this PC.

One Studio is shared by several agents. Take the turn before a playtest, a change, a save, a camera move or a capture,
and give it back as soon as that block is done. Reading data in Edit mode needs no turn. Rules: tasks/STUDIO_TURNS.md

  python tools/studio/turn.py status
  python tools/studio/turn.py join NAME "what for"     join the line (keeps your place, returns at once)
  python tools/studio/turn.py take NAME "what for"     take it now, or exit 1 and say who has it
  python tools/studio/turn.py wait NAME "what for" 50  wait up to 50 minutes (run this in the background)
  python tools/studio/turn.py renew NAME               still working (do this at least every 45 minutes)
  python tools/studio/turn.py release NAME "state left behind"
  python tools/studio/turn.py leave NAME               drop out of the line

Nobody's turn is ever taken away by the script. If a turn is marked STALE, check get_studio_state and the holder's
session first, then clear it with: release HOLDER "cleared by NAME, reason".
"""
import json
import os
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
STATE = ROOT / ".studio_turn.json"
LOCK = ROOT / ".studio_turn.lock"
STALE = 60 * 60


class Locked:
    def __enter__(self):
        for _ in range(200):
            try:
                self.fd = os.open(LOCK, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
                return self
            except (FileExistsError, PermissionError):
                try:
                    if time.time() - LOCK.stat().st_mtime > 30:
                        LOCK.unlink()  # a crashed call; each real one holds this for milliseconds
                except OSError:
                    pass
                time.sleep(0.05)
        raise SystemExit("The turn file is locked. Try again.")

    def __exit__(self, *_):
        os.close(self.fd)
        LOCK.unlink()


def load():
    for _ in range(40):
        if not STATE.is_file():
            break
        try:
            return json.loads(STATE.read_text(encoding="utf-8"))
        except PermissionError:  # Windows refuses the read for a moment while another session replaces the file
            time.sleep(0.05)
    else:
        raise SystemExit("The turn file cannot be read. Try again.")
    return {"holder": None, "line": [], "log": []}


def save(s):
    s["log"] = s["log"][-40:]
    tmp = STATE.with_suffix(".tmp")
    tmp.write_text(json.dumps(s, indent=1), encoding="utf-8")
    os.replace(tmp, STATE)


def clock(t):
    return time.strftime("%H:%M", time.localtime(t))


def show(s):
    h = s["holder"]
    if h:
        stale = " STALE" if time.time() - h["seen"] > STALE else ""
        print(f"TURN: {h['name']} since {clock(h['since'])}, last seen {clock(h['seen'])}{stale} | {h['what']}")
    else:
        print("TURN: free")
    for i, w in enumerate(s["line"], 1):
        print(f"  {i}. {w['name']} | {w['what']}")
    if s["log"]:
        print("last:", s["log"][-1])


def join(s, name, what):
    for w in s["line"]:
        if w["name"] == name:
            w["what"] = what or w["what"]
            return
    s["line"].append({"name": name, "what": what, "at": time.time()})


def take(s, name, what):
    h, now = s["holder"], time.time()
    if h and h["name"] != name:
        return False
    if not h:
        if s["line"] and s["line"][0]["name"] != name:
            return False
        s["line"] = [w for w in s["line"] if w["name"] != name]
        s["holder"] = {"name": name, "what": what, "since": now, "seen": now}
        s["log"].append(f"{clock(now)} {name} took the turn: {what}")
    else:
        h["seen"] = now
        h["what"] = what or h["what"]
    return True


def main(cmd="status", name="", what="", minutes="50"):
    if cmd == "status":
        return show(load())
    if not name or name.startswith("-"):
        raise SystemExit(__doc__)
    if cmd == "wait":
        end = time.time() + float(minutes) * 60
        while True:
            with Locked():
                s = load()
                if s["holder"] is None or s["holder"]["name"] != name:
                    join(s, name, what)
                ok = take(s, name, what)
                save(s)
            if ok:
                print(f"YOUR TURN, {name}")
                return
            if time.time() > end:
                show(s)
                raise SystemExit(1)
            time.sleep(10)
    with Locked():
        s = load()
        ok = True
        if cmd == "join":
            join(s, name, what)
        elif cmd == "take":
            ok = take(s, name, what)
        elif cmd == "renew":
            ok = bool(s["holder"]) and s["holder"]["name"] == name
            if ok:
                s["holder"]["seen"] = time.time()
        elif cmd == "release":
            ok = bool(s["holder"]) and s["holder"]["name"] == name
            if ok:
                s["holder"] = None
                s["log"].append(f"{clock(time.time())} {name} released: {what}")
        elif cmd == "leave":
            s["line"] = [w for w in s["line"] if w["name"] != name]
        else:
            raise SystemExit(__doc__)
        save(s)
    show(s)
    if not ok:
        raise SystemExit(1)


if __name__ == "__main__":
    main(*sys.argv[1:])
