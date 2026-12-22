"""Run with python tasks/R53_window_removal_test.py. Never edit checkout sources."""
import argparse
import io
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
import zipfile

tasks = Path(__file__).resolve().parent
repo = tasks.parent
src = Path("places/game/src")
server = src / "ServerScriptService/GameServer"
window = server / "Floors/Level3Windows.luau"
checks = server / "Development/Level3Checks.luau"
selene = Path.home() / ".rokit/tool-storage/kampfkarren/selene/0.33.0/selene.exe"
if not selene.exists():
    selene = shutil.which("selene") or "selene"


def verify(scratch):
    def run(*args, expected=None):
        result = subprocess.run(args, cwd=scratch, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        output = result.stdout.decode("utf-8", errors="replace")
        if expected is None:
            if result.returncode:
                raise RuntimeError(output)
            print(output.strip()) if output.strip() else None
        elif not result.returncode or expected not in output:
            raise RuntimeError(f"Expected failure containing {expected!r}, got {output}")
        else:
            print("Detected:", expected)

    def apply(name):
        path = tasks / name
        run("git", "apply", "--check", path)
        run("git", "apply", path)

    def lint():
        r = subprocess.run([selene, window, checks], cwd=scratch, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        if r.returncode not in (0, 1) or b"0 errors" not in r.stdout or b"0 parse errors" not in r.stdout:
            raise RuntimeError(r.stdout)
        return r.stdout

    lifecycle = ["texlua", tasks / "R53_window_lifecycle_test.lua", src]
    apply("R53_marty_landing.patch")
    apply("R53_window_release.patch")
    previous = lint()
    for job in ("Dose", "Scope"):
        run(*lifecycle, job, expected=job+" stale Cancel changed new window")
    apply("R53_window_serial.patch")
    apply("R53_level3checks_followup.patch")
    if previous != lint():
        raise RuntimeError("Selene diagnostics changed")
    print("Selene unchanged")
    run(sys.executable, "tools/check_safety.py")
    run("texlua", tasks / "R53_window_release_test.lua", window)
    run(*lifecycle)

    path = scratch / window
    original = path.read_bytes()
    for label, needle in [
        ("leaving", b"if l.player==p then self:_Release(id) end"),
        ("teardown", b"for id in self._locks do self:_Release(id) end"),
        ("stage", b"if st~=JOBS[id].stage then self:_Release(id) end"),
    ]:
        if original.count(needle) != 1:
            raise RuntimeError(f"Ambiguous or missing {label} release")
        try:
            path.write_bytes(original.replace(needle, needle.replace(b"self:_Release(id)", b"")))
            run(*lifecycle, expected=label+" release")
        finally:
            path.write_bytes(original)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--base", default="45caa13", help="Commit before the landing and window patches")
    base = parser.parse_args().base
    head = subprocess.check_output(["git", "rev-parse", "--verify", "--end-of-options", base+"^{commit}"], cwd=repo, text=True).strip()
    print("Testing", head)
    archive = subprocess.check_output(["git", "archive", "--format=zip", head,
                                       "places", "tools/check_safety.py", "selene.toml", "blackwater.yml"], cwd=repo)
    with TemporaryDirectory() as directory:
        with zipfile.ZipFile(io.BytesIO(archive)) as z:
            z.extractall(directory)
        verify(Path(directory))
