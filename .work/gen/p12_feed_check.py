#!/usr/bin/env python3
"""Fill p12_feed_check.sailt for one run and expand its record tokens (prompts/010, Part 3).
Usage: p12_feed_check.py <run code> <Snowflake run code> "<loadedAt yyyy-mm-dd hh:mm:ss UTC>" <out>"""
import re, subprocess, sys
code, sfcode, loaded, out = sys.argv[1:5]
y, mo, d, h, mi, s = map(int, re.split(r"[- :.]", loaded)[:6])
src = open("p12_feed_check.sailt").read()
src = src.replace("RUNCODE", code).replace("SFCODE", sfcode).replace("LOADED", f"datetime({y}, {mo}, {d}, {h}, {mi}, {s})")
open(out + ".t", "w").write(src)
subprocess.run([sys.executable, "expand.py", out + ".t", out], check=True)
