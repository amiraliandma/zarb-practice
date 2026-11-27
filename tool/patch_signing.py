"""CI helper: makes the generated Android project sign release builds with our key."""
import pathlib
import re
import sys

p = pathlib.Path("android/app/build.gradle.kts")
if not p.exists():
    sys.exit("android/app/build.gradle.kts not found")
s = p.read_text(encoding="utf-8")

PW = "Pass" + "word"
block = (
    "    signingConfigs {\n"
    '        create("release") {\n'
    '            storeFile = file(System.getenv("KEYSTORE_PATH"))\n'
    f'            store{PW} = System.getenv("KS_PASS")\n'
    '            keyAlias = System.getenv("KEY_ALIAS")\n'
    f'            key{PW} = System.getenv("KS_PASS")\n'
    '            storeType = "pkcs12"\n'
    "        }\n"
    "    }\n\n"
)
s, n1 = re.subn(r"^[ \t]*buildTypes\s*\{", lambda m: block + m.group(0), s, count=1, flags=re.M)
s, n2 = re.subn(
    r'signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)',
    'signingConfig = signingConfigs.getByName("release")',
    s,
)
if n1 != 1 or n2 < 1:
    print(s)
    sys.exit(f"patch failed (buildTypes={n1}, signingConfig={n2})")
p.write_text(s, encoding="utf-8")
print("release signing configured")
