"""Register a local module in the project build-profile.json5 and (optionally)
add it as a dependency of another module's oh-package.json5.

usage: edit_build_config.py <project_root> <entry_file> <module_name> <src_path>
                            [<depender_oh_package> <dep_package_name>]
"""
import os, re, sys

root, entry_file, mod_name, src_path = sys.argv[1:5]
depender, dep_name = (sys.argv[5], sys.argv[6]) if len(sys.argv) > 6 else (None, None)

# ---- project build-profile.json5: ensure module entry exists -------------
bp = os.path.join(root, 'build-profile.json5')
s = open(bp, encoding='utf-8').read()
block = ('    {\n'
         f'      "name": "{mod_name}",\n'
         f'      "srcPath": "{src_path}",\n'
         '      "targets": [\n'
         '        {\n'
         '          "name": "default",\n'
         '          "applyToProducts": [\n'
         '            "default"\n'
         '          ]\n'
         '        }\n'
         '      ]\n'
         '    }')
if f'"name": "{mod_name}"' not in s:
    # insert right after the "modules": [ opening bracket
    m = re.search(r'"modules"\s*:\s*\[', s)
    idx = m.end()
    s = s[:idx] + '\n' + block + ',' + s[idx:]
    open(bp, 'w', encoding='utf-8', newline='\n').write(s)

# ---- depender oh-package.json5: add dependency ---------------------------
if depender and dep_name:
    dp = os.path.join(root, depender)
    d = open(dp, encoding='utf-8').read()
    if dep_name not in d:
        if re.search(r'"dependencies"\s*:\s*\{\s*\}', d):
            d = re.sub(r'"dependencies"\s*:\s*\{\s*\}',
                       '"dependencies": {\n    "%s": "file:%s"\n  }' % (dep_name, src_path),
                       d)
        else:
            d = re.sub(r'("dependencies"\s*:\s*\{\s*)',
                       r'\1\n    "%s": "file:%s",' % (dep_name, src_path), d, count=1)
        open(dp, 'w', encoding='utf-8', newline='\n').write(d)
print(f'registered module {mod_name} at {src_path}')
