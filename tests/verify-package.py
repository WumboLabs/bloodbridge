"""Compare the generated package with the frozen Python oracle, after qualify.sh."""
import json
import pathlib
import subprocess
import sys

repo = pathlib.Path(__file__).resolve().parents[1]
work = pathlib.Path(sys.argv[1]).resolve()
native = pathlib.Path(sys.argv[2]).resolve()
cc = sys.argv[3] if len(sys.argv) > 3 else "cc"
oracle = repo / "tests/oracle/bloodbridge.py"
names = ["bridge_add", "bridge_count", "bridge_div", "bridge_equal", "bridge_value"] + [
    "bridge_echo_" + t for t in ("i8", "u8", "i16", "u16", "i32", "u32", "i64", "u64")
]
args = ["--header", "bridge.h", "--library", "libbridge.so", "--cc", cc,
        "--go-module", "example.local/native/component"]
for name in names:
    args += ["--function", name]
subprocess.run([sys.executable, "-B", str(oracle), *args, "--out", "oracle"],
               cwd=work, check=True, stdout=subprocess.DEVNULL)
old = work / "oracle"
new = work / "exported/blood_component"
assert {f.name for f in old.iterdir()} == {f.name for f in new.iterdir() if f.name != "__pycache__"}
for f in old.iterdir():
    if f.name == "bloodbridge.json":
        a, b = json.loads(f.read_bytes()), json.loads((new/f.name).read_bytes())
        assert b.pop("version") == "0.2.0"
        assert a.pop("version") == "0.1.1"
        assert a == b
    else:
        assert f.read_bytes() == (new/f.name).read_bytes(), f.name
print(f"Exact {len(list(old.iterdir()))}-file generated package comparison PASS (manifest version only differs)")

(work/"dangling").symlink_to("never-created")
(work/"libfake.so").write_text("not ELF")
cmd = [str(native), "--header=bridge.h", "--library=libbridge.so", "--function=bridge_add"]
for extra, target in [
    (["--out=dangling"], "dangling"),
    (["--out=bad-module", "--go-module=a/../b"], "bad-module"),
    (["--out=bad-file", "--library=libfake.so"], "bad-file"),
    (["--out=bad-cc", "--cc=/does-not-exist"], "bad-cc"),
]:
    proc = subprocess.run(cmd+extra, cwd=work, capture_output=True)
    assert proc.returncode == 2, (target, proc)
    assert not (work/target).exists()
    assert not list(work.glob(".bloodbridge-*"))
assert (work/"dangling").is_symlink()
assert not (work/"never-created").exists()
print("Four deployment refusal/cleanup cases PASS including dangling output symlink")
subprocess.run(cmd+["--out=eq args", "--cc="+cc], cwd=work, check=True,
               stdout=subprocess.DEVNULL)
assert (work/"eq args/bloodbridge.json").is_file()
print("Equals options and output path with spaces PASS")
