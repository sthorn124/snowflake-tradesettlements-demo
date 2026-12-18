"""prompts/026 Parts 2-4: SO_caseDetail version 29 from version 28 (.work/p22/SO_caseDetail.sail).
Usage: p26_screen_patch.py <in> <out>"""
import sys
src = open(sys.argv[1]).read()
CASE = "'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case"
SHORT = CASE + ".fields.{3f49a389-9a44-4240-8abd-c42447c59c3c}shortQuantity'"
STATUS = CASE + ".fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status'"
RESOLVED = CASE + ".fields.{a0a31026-e28d-4526-9c51-19b314a2fb33}resolvedOn'"

def rep(old, new, n=1):
    global src
    c = src.count(old)
    assert c == n, (c, old[:120])
    src = src.replace(old, new)

# 1. the case row re-reads itself while a plan waits for Stock Loan Desk
rep('''  local!caseRow: a!refreshVariable(
    refreshAfter: "RECORD_ACTION",
''', f'''  local!caseRow: a!refreshVariable(
    refreshAfter: "RECORD_ACTION",
    /* prompts/026: the page keeps up by itself. Every 30 seconds while an
       approved plan waits for Stock Loan Desk (the case In Remediation with a
       short quantity), and for two minutes after such a case is resolved, so
       a read that lands in the middle of the close is put right. Otherwise
       no timer. refreshInterval is worked out again at every evaluation
       (Appian docs, Local Variables, "Conditionally enabling an interval"),
       and fv!value is this variable's own current value. */
    refreshInterval: if(
      and(
        a!defaultValue(index(index(fv!value, 1, null), {SHORT}, null), 0) > 0,
        or(
          index(index(fv!value, 1, null), {STATUS}, "") = "In Remediation",
          and(
            index(index(fv!value, 1, null), {STATUS}, "") = "Resolved - Analyst",
            a!defaultValue(index(index(fv!value, 1, null), {RESOLVED}, null), now() - intervalds(1, 0, 0)) > now() - intervalds(0, 2, 0)
          )
        )
      ),
      0.5,
      null
    ),
''')

# 2. the same test for events, notes and messages, from the case row
rep('''  local!status: index(local!c, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status', ""),
''', f'''  local!status: index(local!c, 'recordType!{{09405a10-06c7-4368-9d5e-41a148dffd15}}SO Settlement Case.fields.{{b45a436e-95b4-4c9e-9808-65e017cb446b}}status', ""),
  /* prompts/026: what the events, notes and messages need to decide whether
     to re-read with the case row (its own test, above). */
  local!krShort: a!defaultValue(index(local!c, {SHORT}, null), 0),
  local!krResolvedOn: index(local!c, {RESOLVED}, null),
''')
KR = '''    /* prompts/026: re-read with the case row while a plan waits for Stock
       Loan Desk, and at once when the case's status changes. */
    refreshInterval: if(
      and(
        local!krShort > 0,
        or(
          local!status = "In Remediation",
          and(
            local!status = "Resolved - Analyst",
            a!defaultValue(local!krResolvedOn, now() - intervalds(1, 0, 0)) > now() - intervalds(0, 2, 0)
          )
        )
      ),
      0.5,
      null
    ),
    refreshOnVarChange: local!status,
'''
for name in ("events", "notes", "messages"):
    rep(f'''  local!{name}: a!refreshVariable(
    refreshAfter: "RECORD_ACTION",
''', f'''  local!{name}: a!refreshVariable(
    refreshAfter: "RECORD_ACTION",
''' + KR)

# 3. the rule's straight-through code is read on open cases too (the strip says
#    whether Record Disposition opens filled in); its answer does not change
#    while the page is open, so a page-load read stays right after the close
rep('''  local!remForCase: if(
    and(local!hasId, local!status = "Resolved - Analyst"),''',
'''  local!remForCase: if(
    and(local!hasId, or(local!status = "Resolved - Analyst", local!status = "Pending Analyst", local!status = "In Remediation")),''')

# 4. the strip's answer
anchor = '''  local!slAt: if(local!slConfirmed, index(local!slReply, 'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn', null), null),
'''
rep(anchor, anchor + '''  /* ---- the next-step strip (prompts/026) ----
     SO_caseNextStep words the strip from the values this page has read: the
     page re-reads them while a plan waits for Stock Loan Desk, and a rule that
     queried for itself would keep its page-load answer (appian-supplemental,
     sail/rule-query-stale-in-page). Given facts, the rule runs no query. */
  local!next: if(
    not(local!found),
    null,
    rule!SO_caseNextStep(
      caseId: ri!caseId,
      facts: a!map(
        status: local!status,
        failProbability: local!prob,
        scored: local!hasScore,
        disposition: local!disposition,
        resolvedOn: local!resolvedOn,
        hasPlan: local!hasPlan,
        deliverable: index(local!plan, "deliverable", null),
        shortQuantity: local!shortQty,
        approvedAt: local!approvedAt,
        approverName: local!approverName,
        replyAt: local!slAt,
        dispositionAt: local!dispAt,
        dispositionBy: local!resolverName,
        penaltyText: local!expPenText,
        prefilled: and(not(a!isNullOrEmpty(local!stCode)), not(a!isNullOrEmpty(local!storedRemediation)))
      )
    )
  ),
  /* prompts/026 Part 4: once a person has acted on the hold (approved the
     plan, or closed the case), the lane reads as history. */
  local!heldDone: or(local!approved, local!status = "Resolved - Analyst"),
''')

# 5. Part 4: the header's Auto-release cell
rep('''                  color: if(and(local!isResolved, local!lane = "HELD"), "#6E7885", local!laneColor),''',
'''                  color: if(or(and(local!isResolved, local!lane = "HELD"), local!heldDone), "#6E7885", local!laneColor),''')
rep('''                   of amber (ruled by Scott 2026-12-07). A release is the''',
'''                   of amber (ruled by Scott 2026-12-07); from prompts/026
                   also once a plan is approved, and on every case a person
                   resolved. A release is the''')

# 6. Part 4: the agent card's lane tag
rep('''                tags: a!tagItem(text: index(local!ar, "pill", ""), backgroundColor: local!laneColor)''',
'''                tags: a!tagItem(text: index(local!ar, "pill", ""), backgroundColor: if(local!heldDone, "#6E7885", local!laneColor))''')

# 7. the Approve Plan button leaves the plan block; the approval lines stay
rep('''                /* THE APPROVE PLAN ACTION as a button, while the action is
                   visible; once approved, who approved it and when, from the
                   Plan Approved event. The record action field refreshes its
                   own visibility after the dialog closes. */
                a!sideBySideLayout(
                  showWhen: local!hasPlan,''',
'''                /* Once approved: who approved it and when, from the Plan
                   Approved event, then Stock Loan Desk's answer. The Approve
                   Plan button is on the next-step strip from prompts/026, so
                   the page has one place to approve. */
                a!sideBySideLayout(
                  showWhen: and(local!hasPlan, local!approved),''')
rep('''                    a!sideBySideItem(width: "4X", showWhen: not(local!approved), item: a!recordActionField(
                      actions: {
                        a!recordActionItem(
                          action: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.actions.{eaa1f446-5db9-4d24-9199-a0bb713629f2}approvePlanCase',
                          identifier: ri!caseId
                        )
                      },
                      style: "TOOLBAR_PRIMARY",
                      display: "LABEL",
                      openActionsIn: "DIALOG",
                      align: "START"
                    )),
''', '')

# 8. the strip, between the header row and the Resolution card
rep('''      /* ============ 2 · RESOLUTION — a resolved case only (prompts/007) ============''',
'''      /* ============ 1b · NEXT STEP (prompts/026) ============
         Where the case is and what to do now, on every case: the steps as
         chevrons, then one line, the tag, one bold sentence, and the action
         when there is one. All of it from SO_caseNextStep; nothing here is
         worked out on the page. The Approve Plan button is here and nowhere
         else on the page; the header's shortcuts are unchanged. */
      a!cardLayout(
        showWhen: and(local!found, not(a!isNullOrEmpty(local!next))),
        padding: "LESS", shape: "SEMI_ROUNDED", showBorder: true, marginBelow: "STANDARD",
        contents: {
          a!milestoneField(
            label: "Where this case is",
            labelPosition: "COLLAPSED",
            steps: index(local!next, "steps", {}),
            active: index(local!next, "active", null),
            stepStyle: "CHEVRON",
            orientation: "HORIZONTAL",
            color: "#2322F0",
            marginBelow: "STANDARD"
          ),
          a!sideBySideLayout(
            alignVertical: "MIDDLE",
            items: {
              a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                labelPosition: "COLLAPSED", marginBelow: "NONE",
                tags: a!tagItem(
                  text: index(local!next, "tag", ""),
                  backgroundColor: index(local!next, "tagBg", "#EEF1F5"),
                  textColor: index(local!next, "tagColor", "#454F5C")
                )
              )),
              a!sideBySideItem(item: a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: {
                  a!richTextItem(text: index(local!next, "headline", ""), color: "#1B2330", style: "STRONG", size: "STANDARD"),
                  a!richTextItem(
                    showWhen: a!defaultValue(index(local!next, "detail", ""), "") <> "",
                    text: " " & index(local!next, "detail", ""),
                    color: "#454F5C", size: "STANDARD"
                  )
                }
              )),
              a!sideBySideItem(
                width: "MINIMIZE",
                showWhen: index(local!next, "action", "") = "APPROVE_PLAN",
                item: a!recordActionField(
                  actions: {
                    a!recordActionItem(
                      action: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.actions.{eaa1f446-5db9-4d24-9199-a0bb713629f2}approvePlanCase',
                      identifier: ri!caseId
                    )
                  },
                  style: "TOOLBAR_PRIMARY",
                  display: "LABEL",
                  openActionsIn: "DIALOG",
                  align: "END"
                )
              ),
              a!sideBySideItem(
                width: "MINIMIZE",
                showWhen: index(local!next, "action", "") = "RECORD_DISPOSITION",
                item: a!recordActionField(
                  actions: {
                    a!recordActionItem(
                      action: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.actions.{9201002c-3c53-4792-bda6-cba2fbf77975}recordDispositionCase',
                      identifier: ri!caseId
                    )
                  },
                  style: "TOOLBAR_PRIMARY",
                  display: "LABEL",
                  openActionsIn: "DIALOG",
                  align: "END"
                )
              )
            }
          )
        }
      ),

      /* ============ 2 · RESOLUTION — a resolved case only (prompts/007) ============''')
open(sys.argv[2], "w").write(src)
print("ok", len(src))
