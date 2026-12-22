"""Talk to Roblox Studio's own MCP bridge (StudioMCP.exe) from a script.

Use when the Roblox_Studio connector is missing from a session but Studio is open: this starts the same
bridge the connector uses (Roblox's StudioMCP.exe, from %LOCALAPPDATA%\\Roblox\\Versions) and sends the same
tool calls, so every Studio rule in CLAUDE.md still applies (Edit mode only, no playtests you did not start).

  python tools/studio/studio_bridge.py luau  <file.lua> [--place Game|BlackWater] [--dm Edit|Server|Client]
  python tools/studio/studio_bridge.py tool  <name> '<json args>' [--place Game]
  python tools/studio/studio_bridge.py shots <shots.json> <outdir> [--place Game]
      shots.json: [{"id": "name", "cam": [x, y, z], "at": [x, y, z]}]  (screen_capture, saves images)
  python tools/studio/studio_bridge.py list

The place is picked by name from list_roblox_studios (studio ids change on every reconnect).
"""
import base64, glob, json, os, queue, subprocess, sys, threading, time


def find_exe():
    root = os.path.join(os.environ.get("LOCALAPPDATA", ""), "Roblox", "Versions")
    hits = glob.glob(os.path.join(root, "*", "StudioMCP.exe"))
    if not hits:
        raise SystemExit("StudioMCP.exe not found under " + root)
    return max(hits, key=os.path.getmtime)


class Bridge:
    def __init__(self, timeout=120):
        self.timeout = timeout
        self.p = subprocess.Popen([find_exe()], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                  stderr=subprocess.DEVNULL, bufsize=0)
        self.q = queue.Queue()
        threading.Thread(target=self._read, daemon=True).start()
        self.nid = 0
        self.call("initialize", {"protocolVersion": "2025-06-18", "capabilities": {},
                                 "clientInfo": {"name": "blackwater-bridge", "version": "1"}})
        self._send({"jsonrpc": "2.0", "method": "notifications/initialized"})

    def _read(self):
        for line in iter(self.p.stdout.readline, b""):
            line = line.strip()
            if line:
                try:
                    self.q.put(json.loads(line))
                except ValueError:
                    pass
        self.q.put(None)

    def _send(self, obj):
        self.p.stdin.write((json.dumps(obj) + "\n").encode("utf-8"))
        self.p.stdin.flush()

    def call(self, method, params, timeout=None):
        self.nid += 1
        mid = self.nid
        self._send({"jsonrpc": "2.0", "id": mid, "method": method, "params": params})
        end = time.time() + (timeout or self.timeout)
        while time.time() < end:
            try:
                msg = self.q.get(timeout=max(0.1, end - time.time()))
            except queue.Empty:
                break
            if msg is None:
                raise RuntimeError("StudioMCP closed")
            if msg.get("id") == mid:
                return msg
        raise TimeoutError(method)

    def tool(self, name, args, timeout=None):
        """Returns (ok, text, images[(mime, bytes)])."""
        r = self.call("tools/call", {"name": name, "arguments": args}, timeout)
        if r.get("error"):
            return False, json.dumps(r["error"]), []
        res = r.get("result", {})
        text = "\n".join(c.get("text", "") for c in res.get("content", []) if c.get("type") == "text")
        imgs = [(c.get("mimeType", "image/png"), base64.b64decode(c["data"]))
                for c in res.get("content", []) if c.get("type") == "image"]
        return not res.get("isError"), text, imgs

    def studio_id(self, place):
        ok, text, _ = self.tool("list_roblox_studios", {})
        for s in json.loads(text).get("studios", []):
            if (s.get("name") or "").split(" (")[0] == place:
                return s["id"]
        raise SystemExit("no open Studio named " + place + ": " + text[:300])

    def close(self):
        try:
            self.p.stdin.close()
            self.p.terminate()
        except OSError:
            pass


def opt(args, flag, default):
    if flag in args:
        i = args.index(flag)
        val = args[i + 1]
        del args[i:i + 2]
        return val
    return default


def main():
    args = sys.argv[1:]
    if not args:
        raise SystemExit(__doc__)
    place = opt(args, "--place", "Game")
    dm = opt(args, "--dm", "Edit")
    b = Bridge(timeout=float(os.environ.get("BRIDGE_TIMEOUT", "120")))
    try:
        cmd = args[0]
        if cmd == "list":
            print(b.tool("list_roblox_studios", {})[1])
            return
        sid = b.studio_id(place)
        if cmd == "luau":
            code = open(args[1], encoding="utf-8").read()
            ok, text, _ = b.tool("execute_luau", {"code": code, "datamodel_type": dm, "studio_id": sid})
            print(text if ok else "ERROR " + text)
        elif cmd == "tool":
            a = json.loads(args[2]) if len(args) > 2 else {}
            a.setdefault("studio_id", sid)
            ok, text, _ = b.tool(args[1], a)
            print(text if ok else "ERROR " + text)
        elif cmd == "shots":
            shots = json.load(open(args[1], encoding="utf-8"))
            os.makedirs(args[2], exist_ok=True)
            for s in shots:
                ok, text, imgs = b.tool("screen_capture", {"studio_id": sid, "capture_id": s["id"], "datamodel_type": s.get("dm", "Edit"),
                                                           "camera_position": s["cam"], "look_at_position": s["at"]}, 90)
                for mime, data in imgs:
                    path = os.path.join(args[2], s["id"] + (".png" if "png" in mime else ".jpg"))
                    open(path, "wb").write(data)
                    print(s["id"], "->", path)
                if not imgs:
                    print(s["id"], "no image:", text[:200])
        else:
            raise SystemExit(__doc__)
    finally:
        b.close()


if __name__ == "__main__":
    main()
