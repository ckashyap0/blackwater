"""Persistent stdio client for Roblox StudioMCP.exe (one process, many calls)."""
import json, subprocess, threading, queue, time

import glob, os
# Studio updates move this file: take the newest one that is installed
EXE = max(glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\StudioMCP.exe")), key=os.path.getmtime)
GAME = "9a5d8bea-475d-4290-a100-bcd4685cd04f"
LOBBY = "0a59131d-a544-44a3-aaed-ebb3f39caabf"


class Client:
    def __init__(self, timeout=120):
        self.timeout = timeout
        self.p = subprocess.Popen([EXE], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                  stderr=subprocess.DEVNULL, bufsize=0)
        self.q = queue.Queue()
        threading.Thread(target=self._reader, daemon=True).start()
        self.nid = 0
        self._call("initialize", {"protocolVersion": "2025-06-18", "capabilities": {},
                                  "clientInfo": {"name": "bw-client", "version": "1"}})
        self._send({"jsonrpc": "2.0", "method": "notifications/initialized"})

    def _reader(self):
        for line in iter(self.p.stdout.readline, b""):
            line = line.strip()
            if line:
                try:
                    self.q.put(json.loads(line))
                except Exception:
                    pass
        self.q.put(None)

    def _send(self, o):
        self.p.stdin.write((json.dumps(o) + "\n").encode("utf-8"))
        self.p.stdin.flush()

    def _call(self, method, params, timeout=None):
        self.nid += 1
        mid = self.nid
        self._send({"jsonrpc": "2.0", "id": mid, "method": method, "params": params})
        end = time.time() + (timeout or self.timeout)
        while time.time() < end:
            try:
                m = self.q.get(timeout=max(0.1, end - time.time()))
            except queue.Empty:
                break
            if m is None:
                raise RuntimeError("server closed")
            if m.get("id") == mid:
                return m
        raise TimeoutError(method)

    def tool(self, name, args, timeout=None):
        """Returns (ok, text)."""
        r = self._call("tools/call", {"name": name, "arguments": args}, timeout)
        if r.get("error"):
            return False, json.dumps(r["error"])
        res = r.get("result", {})
        txt = "\n".join(p.get("text", "") for p in res.get("content", []) if p.get("type") == "text")
        return not res.get("isError"), txt

    def luau(self, code, sid=GAME, dm="Edit", timeout=None):
        return self.tool("execute_luau", {"code": code, "datamodel_type": dm, "studio_id": sid}, timeout)

    def close(self):
        try:
            self.p.stdin.close()
            self.p.terminate()
        except Exception:
            pass
