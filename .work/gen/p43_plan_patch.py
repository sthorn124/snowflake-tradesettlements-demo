#!/usr/bin/env python3
"""prompts/043: SO_planForCase takes the first onward delivery from its caller.

Reads .work/p43/live_SO_planForCase.sail (version 11, read from NY) and writes
.work/p43/SO_planForCase.sail. Two optional inputs, firstOnwardGiven and
firstOnward: with firstOnwardGiven true the rule takes firstOnward as what
SO_firstOnwardDelivery returned (null: there is none) and does not call it.
With caseRow and usual also given, the rule then queries no Snowflake or
Databricks record type. Nothing else changes.
"""
import os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
s = open(os.path.join(ROOT, 'p43', 'live_SO_planForCase.sail')).read()


def sub(old, new):
    global s
    if s.count(old) != 1:
        raise SystemExit('target found %d times: %s' % (s.count(old), old[:60]))
    s = s.replace(old, new)


sub(""" * dialog runs no query of its own. Every other output is what it was.
 */
""", """ * dialog runs no query of its own. Every other output is what it was.
 *
 * FROM prompts/043 (2026-12-30) TWO MORE OPTIONAL INPUTS, firstOnwardGiven and
 * firstOnward, so a caller that already read our first onward delivery (the
 * case screen, which reads it once when the page opens: SO_casePlatformFacts)
 * hands it over. With firstOnwardGiven true the rule takes firstOnward as what
 * SO_firstOnwardDelivery returned (null: there is no onward delivery) and does
 * not call that rule. With caseRow and usual given as well, the rule then
 * queries no Snowflake or Databricks record type: what is left is the seller's
 * reply, read from SO Case Message. With firstOnwardGiven empty or false every
 * output is what it was.
 */
""")
sub("""      local!onward: rule!SO_firstOnwardDelivery(
        instrumentId: local!c[local!fInstr],
        settlementDate: local!esd,
        dataMode: local!dataMode
      ),
""", """      /* prompts/043: the caller's read when it made one (firstOnwardGiven). */
      local!onward: if(
        a!defaultValue(ri!firstOnwardGiven, false()),
        ri!firstOnward,
        rule!SO_firstOnwardDelivery(
          instrumentId: local!c[local!fInstr],
          settlementDate: local!esd,
          dataMode: local!dataMode
        )
      ),
""")
open(os.path.join(ROOT, 'p43', 'SO_planForCase.sail'), 'w').write(s)
print('written', len(s))
