#!/usr/bin/env python3
"""prompts/040 Part 4: the Supervisor page's escalations grid leads with the
trade id. Writes .work/p40/SO_supervisorCommand.sail from
.work/p38/SO_supervisorCommand.sail (equal to NY's on 2026-12-29). The first
column is "Trade": the row's trade id, bold, linked to the case as the case
number was, width NARROW_PLUS. The case number is not shown. The rows already
carry tradeId."""
import os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
t = open(os.path.join(ROOT, 'p38/SO_supervisorCommand.sail')).read()
old = '''                    /* ONE DOOR: the case id is the only link out of this row. */
                    a!gridColumn(label: "Case", width: "NARROW", value: a!richTextDisplayField(
                      labelPosition: "COLLAPSED", preventWrapping: true,
                      value: a!richTextItem(
                        text: "SO-" & index(fv!row, "caseId", ""),'''
new = '''                    /* ONE DOOR: the trade id is the only link out of this row.
                       prompts/040: the column is "Trade" and shows the trade
                       id, which the watchlist and the case page's title lead
                       with; it opens the case, as the case number did. The
                       case number is not shown. NARROW_PLUS seats "TRD9DEMO02"
                       in bold on one line, as the watchlist's Trade cell. */
                    a!gridColumn(label: "Trade", width: "NARROW_PLUS", value: a!richTextDisplayField(
                      labelPosition: "COLLAPSED", preventWrapping: true,
                      value: a!richTextItem(
                        text: index(fv!row, "tradeId", ""),'''
assert t.count(old) == 1
t = t.replace(old, new)
open(os.path.join(ROOT, 'p40/SO_supervisorCommand.sail'), 'w').write(t)
print('ok')
