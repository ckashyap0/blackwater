"""Push one script from git to Studio, guarded: Studio's Source must equal the HEAD version first.
python push_src.py <repo path> <instance path, dots from game>  > out.lua ; then studio_bridge.py luau out.lua"""
import subprocess, sys
path, inst = sys.argv[1], sys.argv[2]
old = subprocess.run(['git', 'show', 'HEAD:' + path], capture_output=True, check=True).stdout.decode('utf-8').replace('\r\n', '\n')
new = open(path, encoding='utf-8').read().replace('\r\n', '\n')
eq = '=' * 7
for t in (old, new):
    assert (']' + eq + ']') not in t
ls = lambda t: '[' + eq + '[\n' + t + ']' + eq + ']'
parts = inst.split('.')
print('local s = game')
for p in parts[1:] if parts[0] == 'game' else parts:
    print('s = s:FindFirstChild(%r)' % p)
    print('assert(s, %r)' % ('missing ' + p))
print('local old = ' + ls(old))
print('local new = ' + ls(new))
print('if s.Source == new then return "already current" end')
print('if s.Source ~= old then return "MISMATCH: Studio differs from git HEAD, not pushed (len " .. #s.Source .. " vs " .. #old .. ")" end')
print('local ok = pcall(function() s.Source = new end)')
print('if not ok or s.Source ~= new then game:GetService("ScriptEditorService"):UpdateSourceAsync(s, function() return new end) end')
print('return s.Source == new and "pushed" or "FAILED"')
