#!/usr/bin/env python3
"""prompts/045 Part 4: SO_approvePlanCaseForm from .work/p42/'s source (the
deployed version 8). The link "Edit the wording" reads "Edit": same place,
same save, and Reset still brings it back. Comments that name the link follow.
Each replacement must match exactly once. Writes .work/p45/.
"""
import os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = open(os.path.join(ROOT, 'p42', 'SO_approvePlanCaseForm.sail')).read()
for old, new in [
    ('text: "Edit the wording",', 'text: "Edit",'),
    ("""are fixed, so "Approve and send both" stays in view while the contents
 * scroll.
""", """are fixed, so "Approve and send both" stays in view while the contents
 * scroll.
 *
 * prompts/045: the link reads "Edit" (it was "Edit the wording"); its place
 * and what it does did not change.
"""),
    ('/* prompts/042: "Edit the wording" ends this line. */', '/* prompts/042: the link ends this line; it reads "Edit" from prompts/045. */'),
    ('"Why" and "Term" open as plain text. "Edit the wording"\n', '"Why" and "Term" open as plain text. The link "Edit"\n'),
    ('are, until "Edit the wording" is pressed (prompts/042: the\n', 'are, until the link "Edit" is pressed (prompts/042: the\n'),
]:
    if src.count(old) != 1:
        sys.exit('found %d: %r' % (src.count(old), old[:70]))
    src = src.replace(old, new)
open(os.path.join(ROOT, 'p45', 'SO_approvePlanCaseForm.sail'), 'w').write(src)
