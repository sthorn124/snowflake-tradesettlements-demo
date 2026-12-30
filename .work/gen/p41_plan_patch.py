#!/usr/bin/env python3
"""prompts/041: a light plan for the Approve Plan dialog and the process.

SO_planForCase version 10 from version 9 (.work/p41/live_SO_planForCase.sail,
equal to .work/p35/SO_planForCase.sail), and SO_approvePlanCaseForm version 6
from version 5 (.work/p41/live_SO_approvePlanCaseForm.sail, equal to
.work/p40/SO_approvePlanCaseForm.sail).

One optional input, light (Boolean; empty means false). With light true the
rule does not call SO_usualDaysLate or SO_penaltyAccrual and returns null for
every output built from them; every other output is the full rule's. The
dialog passes light: true in both of its calls.

With --case-row (Part 3, built only if the rule's own read of the case costs
300 ms or more) the rule also takes caseRow, the case row a caller already
holds, and then runs no read of the case itself.

Each replacement must match exactly once, or the script stops.
Writes .work/p41/SO_planForCase.sail and .work/p41/SO_approvePlanCaseForm.sail.
"""
import os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CASE_ROW = '--case-row' in sys.argv


def patch(src, reps):
    for old, new in reps:
        n = src.count(old)
        if n != 1:
            sys.exit('expected 1, found %d: %r' % (n, old[:80]))
        src = src.replace(old, new)
    return src


# ------------------------------------------------------------ SO_planForCase
plan = open(os.path.join(ROOT, 'p41', 'live_SO_planForCase.sail')).read()

header_new = ''' * With no new input on a case with no approval, every earlier output is as it
 * was. The agent's proposal stays in shortQuantity and stockLoanNote.
 *
 * FROM prompts/041 (2026-12-29) A LIGHT PLAN, for the callers that show no
 * money: the Approve Plan dialog (both of its calls) and SO_approvePlanCase
 * node 3. One optional input, light (Boolean; empty means false). With light
 * true the rule does not call SO_usualDaysLate (a live read of the
 * counterparty's fail history) or SO_penaltyAccrual, and these seven outputs,
 * the ones built from them, are null: usual, borrowCost, borrowCostLine,
 * borrowCostText, figRisk, figCost and protectLine2. Every other output is the
 * full rule's, word for word: both plan lines, the note with its lines,
 * subject and body, the confirmation, the event text, Stock Loan Desk's
 * reply, the close note, the quantities, figProtect and onwardValueText. With
 * light empty or false every output is what it was. The case screen and
 * SO_caseNextStep keep the full rule.
'''
if CASE_ROW:
    header_new += ''' *
 * ALSO FROM prompts/041: caseRow (optional), the case row a caller already
 * read, with the fields this rule reads (SO_caseScreenFacts passes the page's
 * row). Given, the rule runs no read of the case itself; empty, it reads the
 * case by its id as before.
'''
header_new += ' */'

reps = [
    (''' * With no new input on a case with no approval, every earlier output is as it
 * was. The agent's proposal stays in shortQuantity and stockLoanNote.
 */''', header_new),
    ('''  local!dataMode: if(a!isNullOrEmpty(ri!dataMode), rule!SO_dataMode(), ri!dataMode),
''', '''  local!dataMode: if(a!isNullOrEmpty(ri!dataMode), rule!SO_dataMode(), ri!dataMode),
  /* prompts/041: true leaves out the fail history and the penalty. */
  local!light: a!defaultValue(ri!light, false()),
'''),
    ('''      local!usual: if(
        a!isNullOrEmpty(ri!usual),
        rule!SO_usualDaysLate(
          counterpartyId: local!c[local!fCpId],
          failReason: local!c[local!fFail],
          dataMode: local!dataMode
        ),
        ri!usual
      ),
''', '''      local!usual: if(
        local!light,
        null,
        if(
          a!isNullOrEmpty(ri!usual),
          rule!SO_usualDaysLate(
            counterpartyId: local!c[local!fCpId],
            failReason: local!c[local!fFail],
            dataMode: local!dataMode
          ),
          ri!usual
        )
      ),
'''),
    ('''        or(a!isNullOrEmpty(local!onward), not(local!hasUsual)),
        null,
        rule!SO_penaltyAccrual(''', '''        or(local!light, a!isNullOrEmpty(local!onward), not(local!hasUsual)),
        null,
        rule!SO_penaltyAccrual('''),
    ('''        borrowCostText: local!costText,
''', '''        borrowCostText: if(local!light, null, local!costText),
'''),
]
if CASE_ROW:
    reps.append(('''  local!c: if(
    a!isNullOrEmpty(ri!caseId),
    null,
    a!queryRecordByIdentifier(''', '''  local!c: if(
    a!isNullOrEmpty(ri!caseId),
    null,
    if(
    not(a!isNullOrEmpty(ri!caseRow)),
    ri!caseRow,
    a!queryRecordByIdentifier('''))
    reps.append(('''        local!fApprovedQty, local!fApprovalReason
      }
    )
  ),
''', '''        local!fApprovedQty, local!fApprovalReason
      }
    ))
  ),
'''))
plan = patch(plan, reps)
open(os.path.join(ROOT, 'p41', 'SO_planForCase.sail'), 'w').write(plan)

# ----------------------------------------------------- SO_approvePlanCaseForm
form = open(os.path.join(ROOT, 'p41', 'live_SO_approvePlanCaseForm.sail')).read()
form = patch(form, [
    ('''  /* The agent's draft: the plan with nothing changed. Read once. */
  local!draft: rule!SO_planForCase(caseId: ri!caseId),
''', '''  /* The agent's draft: the plan with nothing changed. Read once. light
     (prompts/041): the dialog shows no money, so the plan is built without
     the read of the counterparty's fail history and the penalty figures. */
  local!draft: rule!SO_planForCase(caseId: ri!caseId, light: true),
'''),
    ('''    rule!SO_planForCase(
      caseId: ri!caseId,
      borrowQuantity: if(local!bqValid, local!bq, null),
      noteWhy: local!whyText,
      noteTerm: local!termText,
      changeReason: local!reasonSent,
      approverName: local!approver
    ),
''', '''    rule!SO_planForCase(
      caseId: ri!caseId,
      borrowQuantity: if(local!bqValid, local!bq, null),
      noteWhy: local!whyText,
      noteTerm: local!termText,
      changeReason: local!reasonSent,
      approverName: local!approver,
      light: true
    ),
'''),
])
open(os.path.join(ROOT, 'p41', 'SO_approvePlanCaseForm.sail'), 'w').write(form)
print('SO_planForCase.sail: %d lines%s' % (plan.count('\n') + 1, ' (with caseRow)' if CASE_ROW else ''))
print('SO_approvePlanCaseForm.sail: %d lines' % (form.count('\n') + 1))
