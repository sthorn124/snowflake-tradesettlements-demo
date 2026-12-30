#!/usr/bin/env python3
"""prompts/042: the three objects outside the case screen's generator.

SO_planForCase 11 from 10 (.work/p41/SO_planForCase.sail): one more output,
assetClass, the instrument's asset class as the rule already reads it. The
Approve Plan dialog needs it for the quantity field's label and the note's
text once its own query is gone (Part 5). No other output changes.

SO_approvePlanCaseForm 7 from 6 (.work/p41/SO_approvePlanCaseForm.sail),
Part 5: the grey line under the title and the query that fed it are gone, so
the form runs no query of its own (the asset class comes from the plan);
"Drafted by <agent>" loses " · you can edit it" and carries the link "Edit
the wording" at its end; the note's labels are 2X against 5X so "Needed by"
keeps one line; the title bar and the button footer are fixed.

SO_caseNextStep 7 from 6 (.work/p34/SO_caseNextStep.sail), Part 6: an
escalated case read by a member of SO Supervisors returns the action
RECORD_DISPOSITION, so the pane draws the Record Disposition button under
"Decide this escalation."; anyone else gets no action.

Each replacement must match exactly once (or the count given), or the script
stops. Writes the three sources to .work/p42/.
"""
import os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def patch(src, reps):
    for rep in reps:
        old, new = rep[0], rep[1]
        want = rep[2] if len(rep) > 2 else 1
        n = src.count(old)
        if n != want:
            sys.exit('expected %d, found %d: %r' % (want, n, old[:80]))
        src = src.replace(old, new)
    return src


def balanced(src, name):
    for a, b in ('()', '{}', '[]'):
        if src.count(a) != src.count(b):
            sys.exit('%s: unbalanced %s%s' % (name, a, b))


# ------------------------------------------------------------ SO_planForCase
plan = open(os.path.join(ROOT, 'p41', 'SO_planForCase.sail')).read()
plan = patch(plan, [
    (''' * case by its id as before.
 */
''', ''' * case by its id as before.
 *
 * FROM prompts/042 (2026-12-30) ONE MORE OUTPUT, assetClass: the instrument's
 * asset class, as this rule reads it for its quantities. The Approve Plan
 * dialog reads it for the quantity field's label and the note's text, so the
 * dialog runs no query of its own. Every other output is what it was.
 */
'''),
    ('''        agentQuantityNum: local!shortNum
      )
''', '''        agentQuantityNum: local!shortNum,
        /* prompts/042: for the Approve Plan dialog, which reads no case row. */
        assetClass: local!asset
      )
'''),
])
balanced(plan, 'SO_planForCase')
open(os.path.join(ROOT, 'p42', 'SO_planForCase.sail'), 'w').write(plan)

# ---------------------------------------------------- SO_approvePlanCaseForm
form = open(os.path.join(ROOT, 'p41', 'SO_approvePlanCaseForm.sail')).read()
form = patch(form, [
    (''' * ONE DEFINITION OF THE WORDS. The plan's second line''', ''' * prompts/042: no grey line under the title, and the form runs no query of
 * its own: the asset class it needs comes from the plan (SO_planForCase's
 * assetClass). "Drafted by <agent>" carries the link "Edit the wording" at its
 * end (hidden once pressed; Reset brings it back). The note's labels are wide
 * enough that "Needed by" keeps one line. The title bar and the button footer
 * are fixed, so "Approve and send both" stays in view while the contents
 * scroll.
 *
 * ONE DEFINITION OF THE WORDS. The plan's second line'''),
    # the query and the grey line's text
    (form[form.index('  /* The line under the title, read as the case screen reads it. */'):
          form.index('  local!draftNote: index(local!draft, "note", null),')], ''),
    ('''  local!assetClass: tostring(a!defaultValue(index(local!c, local!k_ac, ""), "")),''',
     '''  /* prompts/042: from the plan; the form reads no case row itself. */
  local!assetClass: tostring(a!defaultValue(index(local!draft, "assetClass", ""), "")),'''),
    ('''    titleBar: "Approve the plan",
    contentsWidth: "FULL",
    contents: {
      a!richTextDisplayField(
        labelPosition: "COLLAPSED",
        marginBelow: "STANDARD",
        value: a!richTextItem(text: local!subLine, color: "#6E7885", size: "STANDARD")
      ),
''', '''    titleBar: "Approve the plan",
    /* prompts/042: the title and the button stay in view; the contents
       scroll between them when they are taller than the dialog. */
    isTitleBarFixed: true,
    isButtonFooterFixed: true,
    contentsWidth: "FULL",
    contents: {
'''),
    ('''                      value: a!richTextItem(text: "Drafted by " & cons!SO_AGENT_DISPLAY_NAME & " · you can edit it", color: "#6E7885", size: "SMALL")
''', '''                      value: {
                        a!richTextItem(text: "Drafted by " & cons!SO_AGENT_DISPLAY_NAME, color: "#6E7885", size: "SMALL"),
                        /* prompts/042: "Edit the wording" ends this line. */
                        a!richTextItem(showWhen: and(local!canEditWording, not(local!editWording)), text: "   ", size: "SMALL"),
                        a!richTextItem(
                          showWhen: and(local!canEditWording, not(local!editWording)),
                          text: "Edit the wording",
                          size: "SMALL",
                          link: a!dynamicLink(saveInto: a!save(local!editWording, true))
                        )
                      }
'''),
    ('''                   Why and Term are plain text, drawn as Borrow and Needed by
                   are, until "Edit the wording" under the card is pressed;
                   then both are paragraph fields, tall enough that their
                   words do not scroll inside the box. */''',
     '''                   Why and Term are plain text, drawn as Borrow and Needed by
                   are, until "Edit the wording" is pressed (prompts/042: the
                   link ends the "Drafted by" line above); then both are
                   paragraph fields, tall enough that their words do not
                   scroll inside the box. prompts/042: label 2X, value 5X, so
                   "Needed by" keeps one line. */'''),
    ('''                  marginBelow: if(and(local!canEditWording, not(local!editWording)), "LESS", "STANDARD"),
''', '''                  marginBelow: "STANDARD",
'''),
    ('''a!sideBySideItem(width: "1X", item: a!richTextDisplayField(
                              labelPosition: "COLLAPSED",
                              value: a!richTextItem(text: local!lbl, color: "#6E7885", size: "STANDARD")
                            )),
                            a!sideBySideItem(width: "4X", item: a!paragraphField(''',
     '''a!sideBySideItem(width: "2X", item: a!richTextDisplayField(
                              labelPosition: "COLLAPSED",
                              value: a!richTextItem(text: local!lbl, color: "#6E7885", size: "STANDARD")
                            )),
                            a!sideBySideItem(width: "5X", item: a!paragraphField('''),
    ('''a!sideBySideItem(width: "1X", item: a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                value: a!richTextItem(text: local!lbl, color: "#6E7885", size: "STANDARD")
                              )),
                              a!sideBySideItem(width: "4X", item: a!richTextDisplayField(''',
     '''a!sideBySideItem(width: "2X", item: a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                value: a!richTextItem(text: local!lbl, color: "#6E7885", size: "STANDARD")
                              )),
                              a!sideBySideItem(width: "5X", item: a!richTextDisplayField('''),
    ('''                a!richTextDisplayField(
                  showWhen: and(local!canEditWording, not(local!editWording)),
                  labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  value: a!richTextItem(
                    text: "Edit the wording",
                    size: "SMALL",
                    link: a!dynamicLink(saveInto: a!save(local!editWording, true))
                  )
                ),
''', ''),
])
for gone in ('local!c,', 'local!c)', 'local!k_', 'local!subLine', 'local!qty:', 'local!dataMode', 'a!queryRecordType', 'you can edit it'):
    if gone in form:
        sys.exit('SO_approvePlanCaseForm still holds %r' % gone)
balanced(form, 'SO_approvePlanCaseForm')
open(os.path.join(ROOT, 'p42', 'SO_approvePlanCaseForm.sail'), 'w').write(form)

# ----------------------------------------------------------- SO_caseNextStep
nxt = open(os.path.join(ROOT, 'p34', 'SO_caseNextStep.sail')).read()
nxt = patch(nxt, [
    (''' * outputs of those names); when one is missing it is the sentence of before.
 */
''', ''' * outputs of those names); when one is missing it is the sentence of before.
 *
 * FROM prompts/042 (2026-12-30) AN ESCALATED CASE READ BY A MEMBER OF
 * SO Supervisors returns the action RECORD_DISPOSITION, so the case screen's
 * pane draws the Record Disposition button under "Decide this escalation.".
 * Anyone else gets no action on an escalated case. The record action's own
 * security says the same: on an Escalated case it is the supervisor's.
 */
'''),
    ('''                headline: if(local!isSupervisor, "Decide this escalation.", "With the supervisor."),
                detail: "", action: "", waiting: false),''',
     '''                headline: if(local!isSupervisor, "Decide this escalation.", "With the supervisor."),
                /* prompts/042: the supervisor's button; nobody else's. */
                detail: "", action: if(local!isSupervisor, "RECORD_DISPOSITION", ""), waiting: false),'''),
])
balanced(nxt, 'SO_caseNextStep')
open(os.path.join(ROOT, 'p42', 'SO_caseNextStep.sail'), 'w').write(nxt)
print('wrote SO_planForCase, SO_approvePlanCaseForm, SO_caseNextStep to .work/p42/')
