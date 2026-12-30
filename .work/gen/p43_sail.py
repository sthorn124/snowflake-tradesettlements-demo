#!/usr/bin/env python3
"""prompts/043: runs one sail command as a persona, times it with this machine's clock and
saves what it printed under a header line, as prompts/041's files have it.

usage: p43_sail.py <outfile> <persona> <sail arguments ...>
Prints the wall time and the first lines of the output."""
import os, subprocess, sys, time, datetime, shlex
out, persona, args = sys.argv[1], sys.argv[2], sys.argv[3:]
cmd = ["sail", "--data-dir", os.path.expanduser("~/.sail-" + persona)] + args
t0 = time.time()
p = subprocess.run(cmd, capture_output=True, text=True)
dt = time.time() - t0
stamp = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
head = "$ sail --data-dir ~/.sail-%s %s   (as %s via sail, %s; wall time %.2f s; exit %d)\n" % (
    persona, " ".join(shlex.quote(a) for a in args), persona, stamp, dt, p.returncode)
with open(out, "w") as f:
    f.write(head + p.stdout + (("\n[stderr]\n" + p.stderr) if p.stderr.strip() else ""))
n = int(os.environ.get("HEADLINES", "4"))
print("%.2f s exit %d | %s" % (dt, p.returncode, " / ".join((p.stdout + p.stderr).strip().splitlines()[:n])))
