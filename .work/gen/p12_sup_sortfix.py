#!/usr/bin/env python3
"""prompts/012 Part 4: the supervisor's escalation sort key, typed in every row.

Usage: p12_sup_sortfix.py <in_file> <out_file>

Found 2026-12-14: after SO_supervisorCommand version 15, testInterface failed
the page with "The sort field must be a consistent type. Found two different
types: 198 and 2, for sort expression waitHrs." A debug copy showed the row of
the process-written escalated case (empty modifiedOn) carrying waitHrs from
the literal f#0.0 as type 198, while the stamped rows were type 2; at save
time the same literal was type 2, and version 13's source rendered it as type
2. The change wraps the whole value in todecimal_26r9 and drops the f#
literal, so the key is Number (Decimal) on every row whatever the literal
evaluates to.
"""
import sys

OLD = '''      local!waitHrs: if(a!isNullOrEmpty(index(local!e, "modifiedOn", null)), f#0.0,
        todecimal_26r9(index(local!e, "modifiedOn", null) - now()) * -24),'''
NEW = '''      /* TYPED ON EVERY ROW (2026-12-14). This is the sort key of escRows, and
         todatasubset refuses a key whose rows differ in type. The f#0.0 literal
         read back as type 198 under testInterface on the process-written case
         (empty modifiedOn) while the stamped rows were type 2, and the page did
         not render. todecimal_26r9 around the whole value makes it Number
         (Decimal) on every row. */
      local!waitHrs: todecimal_26r9(if(a!isNullOrEmpty(index(local!e, "modifiedOn", null)), 0,
        todecimal_26r9(index(local!e, "modifiedOn", null) - now()) * -24)),'''


def main():
    s = open(sys.argv[1]).read()
    assert s.count(OLD) == 1, f"expected 1 waitHrs definition, found {s.count(OLD)}"
    open(sys.argv[2], "w").write(s.replace(OLD, NEW))
    print("ok")


if __name__ == "__main__":
    main()
