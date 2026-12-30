#!/usr/bin/env python3
"""prompts/040 Part 3: the Approve Plan dialog. Writes
.work/p40/SO_approvePlanCaseForm.sail from .work/p35/SO_approvePlanCaseForm.sail
(equal to NY's on 2026-12-29). What is submitted does not change.
  * the line under the title: "Approving sends the two messages below.";
  * the grey line at the foot goes;
  * "Why" and "Term" open as plain text, drawn as "Borrow" and "Needed by"
    are; the link "Edit the wording" under the note's lines turns both into
    paragraph fields (MEDIUM, required, the same saves) and is then hidden;
    "Reset to the agent's draft" puts them back as text.
"""
import os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
t = open(os.path.join(ROOT, 'p35/SO_approvePlanCaseForm.sail')).read()
def rep(old, new):
    global t
    if t.count(old) != 1:
        raise SystemExit('%d matches for %r' % (t.count(old), old[:70]))
    t = t.replace(old, new)

rep('"Approving does two things. Each one sends one message."', '"Approving sends the two messages below."')

rep('''  local!reasonText: a!refreshVariable(value: "", refreshOnReferencedVarChange: false),
''', '''  local!reasonText: a!refreshVariable(value: "", refreshOnReferencedVarChange: false),
  /* prompts/040: "Why" and "Term" open as plain text. "Edit the wording"
     turns both into fields; "Reset to the agent's draft" turns them back. */
  local!editWording: a!refreshVariable(value: false, refreshOnReferencedVarChange: false),
  local!canEditWording: or(a!flatten({
    false,
    a!forEach(
      items: a!defaultValue(local!draftLines, {}),
      expression: and(
        a!defaultValue(index(fv!item, "editable", false), false),
        contains({ "WHY", "TERM" }, tostring(index(fv!item, "key", "")))
      )
    )
  })),
''')

rep('''                          a!save(local!termText, local!agentTerm),
                          a!save(local!reasonText, "")
                        }''', '''                          a!save(local!termText, local!agentTerm),
                          a!save(local!reasonText, ""),
                          a!save(local!editWording, false)
                        }''')

rep('''                /* (5) the note's lines, from SO_stockLoanNoteText. Why and Term are typed. */
                a!cardLayout(
                  style: "#FFFFFF", showBorder: true, borderColor: "#D9DEE5", padding: "STANDARD", shape: "SEMI_ROUNDED",
                  marginBelow: "STANDARD",''', '''                /* (5) the note's lines, from SO_stockLoanNoteText. prompts/040:
                   Why and Term are plain text, drawn as Borrow and Needed by
                   are, until "Edit the wording" under the card is pressed;
                   then both are paragraph fields, tall enough that their
                   words do not scroll inside the box. */
                a!cardLayout(
                  style: "#FFFFFF", showBorder: true, borderColor: "#D9DEE5", padding: "STANDARD", shape: "SEMI_ROUNDED",
                  marginBelow: if(and(local!canEditWording, not(local!editWording)), "LESS", "STANDARD"),''')

rep('''                        and(a!defaultValue(index(fv!item, "editable", false), false), contains({"WHY", "TERM"}, local!key)),''',
    '''                        and(local!editWording, a!defaultValue(index(fv!item, "editable", false), false), contains({"WHY", "TERM"}, local!key)),''')
rep('''                              required: true,
                              height: "SHORT",''', '''                              required: true,
                              height: "MEDIUM",''')

rep('''                /* (6) the reason, once anything differs from the draft */''',
'''                a!richTextDisplayField(
                  showWhen: and(local!canEditWording, not(local!editWording)),
                  labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  value: a!richTextItem(
                    text: "Edit the wording",
                    size: "SMALL",
                    link: a!dynamicLink(saveInto: a!save(local!editWording, true))
                  )
                ),
                /* (6) the reason, once anything differs from the draft */''')

# the foot line goes
a = t.index('''      a!richTextDisplayField(
        showWhen: local!hasPlan,
        labelPosition: "COLLAPSED",
        marginAbove: "STANDARD",
        value: a!richTextItem(
          text: "Both are sent when you approve and logged under your name.''')
b = t.index('    },\n    buttons: a!buttonLayout(')
foot = t[a:b]
assert foot.count('a!richTextDisplayField(') == 1
t = t[:a].rstrip().rstrip(',') + '\n' + t[b:]

rep(''' * the agent's quantity) and the note's Why and Term lines. The Borrow and
 * Needed by lines are not typed: they follow the quantity and the case.''',
''' * the agent's quantity) and the note's Why and Term lines. The Borrow and
 * Needed by lines are not typed: they follow the quantity and the case.
 *
 * prompts/040: the line under the title reads "Approving sends the two
 * messages below."; there is no line at the foot, so the button stays on the
 * screen; Why and Term open as plain text, and the link "Edit the wording"
 * under the note's lines turns both into paragraph fields (MEDIUM tall) and
 * is then hidden. "Reset to the agent's draft" puts them back as text. What
 * is submitted did not change.''')
open(os.path.join(ROOT, 'p40/SO_approvePlanCaseForm.sail'), 'w').write(t)
print('ok', t.count('(') - t.count(')'), t.count('{') - t.count('}'))
