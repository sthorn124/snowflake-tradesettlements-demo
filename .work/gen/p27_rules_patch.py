#!/usr/bin/env python3
"""prompts/027: writes the three rules this session changes, from their
deployed prompts/026 / prompts/022 sources, into .work/p27/.

  SO_caseNextStep              .work/p26 -> .work/p27   (Part 0.2)
  SO_recordDispositionCaseForm .work/p26 -> .work/p27   (Part 0.3)
  SO_caseContext               .work/p22 -> .work/p27   (Part 4)

Every replacement asserts its count, so a source that moved fails loudly.
"""
import pathlib, sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
W = ROOT / ".work"


def sub(text, old, new, count=1, label=""):
    n = text.count(old)
    if n != count:
        sys.exit(f"{label}: expected {count} of {old[:70]!r}, found {n}")
    return text.replace(old, new)


# ---------------------------------------------------------------- next step
s = (W / "p26/SO_caseNextStep.sail").read_text()
L = "SO_caseNextStep"
s = sub(s, """ * prefilled (Boolean: Record Disposition opens with the agent's proposal).
 *
 * THE CASE CLOSED BY STOCK LOAN DESK'S CONFIRMATION is told from one a person
 * closed by the record, not by a flag: Resolved - Analyst, a Plan Approved
 * event, Stock Loan Desk's reply, and the newest Disposition Recorded event
 * written from the reply's time to two minutes after it (SO_approvePlanCase
 * closes it seconds after the reply).
""", """ * prefilled (Boolean: Record Disposition opens with the agent's proposal),
 * asOf (prompts/027: the page's clock, a refreshing now(); empty reads now()).
 *
 * THE CASE CLOSED BY STOCK LOAN DESK'S CONFIRMATION is told from one a person
 * closed by the record, not by a flag: Resolved - Analyst, a Plan Approved
 * event, Stock Loan Desk's reply, and the case's resolvedOn from one second
 * before the reply to two minutes after it (prompts/027; SO_approvePlanCase
 * closes it seconds after the reply). resolvedOn, not the Disposition
 * Recorded event: the close writes the case first and the event last, so a
 * read that lands between the two says the same.
 *
 * THE CLOSE IN PROGRESS (prompts/027): still In Remediation with Stock Loan
 * Desk's reply under two minutes old (against asOf) reads "Stock Loan Desk
 * confirmed the borrow. Closing the case.", the closed row's steps with
 * "Closed" current, and waiting true. Only once the reply is two minutes old
 * does an open case say "Record the disposition." (CONFIRMED_OPEN).
""", label=L)
s = sub(s, """  local!dispAt: index(local!f, "dispositionAt", null),
""", """  local!asOf: a!defaultValue(index(local!f, "asOf", null), now()),
  local!replyFresh: and(local!replied, local!asOf < local!replyAt + intervalds(0, 2, 0)),
""", label=L)
s = sub(s, """    not(a!isNullOrEmpty(local!dispAt)),
    local!dispAt >= local!replyAt - intervalds(0, 0, 1),
    local!dispAt <= local!replyAt + intervalds(0, 2, 0)
  ),""", """    not(a!isNullOrEmpty(local!resolvedOn)),
    local!resolvedOn >= local!replyAt - intervalds(0, 0, 1),
    local!resolvedOn <= local!replyAt + intervalds(0, 2, 0)
  ),
  local!confirmedStep: "Confirmed" & if(index(local!hm, 2, "") = "", "", " · " & index(local!hm, 2, "")),""", label=L)
s = sub(s, """            steps: a!flatten({ local!planSteps, local!approvedStep, "Confirmed" & if(index(local!hm, 2, "") = "", "", " · " & index(local!hm, 2, "")), local!closedStep }),""",
        """            steps: a!flatten({ local!planSteps, local!approvedStep, local!confirmedStep, local!closedStep }),""", label=L)
s = sub(s, """                if(
                  and(local!hasPlan, local!approved),
                  /* Confirmed and still open: the close did not happen (not in
                     the prompt's table). A person records the disposition. */
                  a!map(state: "CONFIRMED_OPEN",
                    steps: a!flatten({ local!planSteps, local!approvedStep, "Confirmed" & if(index(local!hm, 2, "") = "", "", " · " & index(local!hm, 2, "")), "Closed" }),
                    active: 7, tag: "Needs you", tone: "you",
                    headline: "Record the disposition.",
                    detail: "Stock Loan Desk has confirmed the borrow.", action: "RECORD_DISPOSITION", waiting: false),
""", """                if(
                  and(local!hasPlan, local!approved, local!status = "In Remediation", local!replyFresh),
                  /* prompts/027: the reply is in and SO_approvePlanCase is
                     closing the case (seconds). Nothing to do but wait. */
                  a!map(state: "CLOSING",
                    steps: a!flatten({ local!planSteps, local!approvedStep, local!confirmedStep, "Closed" }),
                    active: 7, tag: "Nothing needed from you", tone: "wait",
                    headline: "Stock Loan Desk confirmed the borrow. Closing the case.",
                    detail: "", action: "", waiting: true),
                if(
                  and(local!hasPlan, local!approved),
                  /* Confirmed and still open two minutes after the reply: the
                     close did not happen. A person records the disposition. */
                  a!map(state: "CONFIRMED_OPEN",
                    steps: a!flatten({ local!planSteps, local!approvedStep, local!confirmedStep, "Closed" }),
                    active: 7, tag: "Needs you", tone: "you",
                    headline: "Record the disposition.",
                    detail: "Stock Loan Desk has confirmed the borrow.", action: "RECORD_DISPOSITION", waiting: false),
""", label=L)
# one more closing paren for the new if()
s = sub(s, """                        action: "RECORD_DISPOSITION", waiting: false)
                    )
                  )
                )
              )
            )
          )
        )
      )
    )
  ),""", """                        action: "RECORD_DISPOSITION", waiting: false)
                    )
                  )
                )
                )
              )
            )
          )
        )
      )
    )
  ),""", label=L)
(W / "p27/SO_caseNextStep.sail").write_text(s)

# -------------------------------------------------------- disposition form
s = (W / "p26/SO_recordDispositionCaseForm.sail").read_text()
L = "SO_recordDispositionCaseForm"
s = sub(s, """   opens empty as before. The analyst can change both; what is submitted is
   what the two fields hold, so a note cleared before submitting is no note. */""",
"""   opens empty as before. The analyst can change both; what is submitted is
   what the two fields hold, so a note cleared before submitting is no note.
   prompts/027: an Escalated case opens empty too. The agent's path was not
   taken there, so "Carried out as the agent proposed" is the wrong start. */""", label=L)
s = sub(s, """        fields: {
          'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e88be2f5-7e27-4912-b941-278f50414fc7}proposedRemediation'
        },""", """        fields: {
          'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e88be2f5-7e27-4912-b941-278f50414fc7}proposedRemediation',
          'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status'
        },""", label=L)
s = sub(s, """  local!prefilled: and(
    not(a!isNullOrEmpty(local!stCode)),""", """  local!prefilled: and(
    index(local!case, 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status', "") <> "Escalated",
    not(a!isNullOrEmpty(local!stCode)),""", label=L)
(W / "p27/SO_recordDispositionCaseForm.sail").write_text(s)

# ------------------------------------------------------------ case context
s = (W / "p22/SO_caseContext.sail").read_text()
L = "SO_caseContext"
# the settlement date appears twice (TRADE line and SELLER REPLY line); change
# only the one on the SELLER REPLY line, which is the second.
old = 'text(a!defaultValue(local!c[local!fEsd], today()), "yyyy-mm-dd")'
if s.count(old) != 2:
    sys.exit(f"{L}: expected 2 settlement-date formats, found {s.count(old)}")
i = s.rfind(old)
s = s[:i] + 'text(a!defaultValue(local!c[local!fEsd], today()), "d mmm yyyy")' + s[i + len(old):]
s = sub(s, '& " of these shares onward on " & text(index(local!firstOnward, "settlementDate", null), "yyyy-mm-dd")',
        '& " of these shares onward on " & text(index(local!firstOnward, "settlementDate", null), "d mmm yyyy")', label=L)
s = sub(s, """ * changes no score, lane or remediation. With fewer than three matching cases the rule returns
 * no finding and the case's text is what it was before, character for character.
""", """ * changes no score, lane or remediation. With fewer than three matching cases the rule returns
 * no finding and the case's text is what it was before, character for character.
 *
 * DATES ON THE SELLER REPLY LINE (prompts/027, 2026-12-18): the settlement date and the onward
 * date read "19 Dec 2026", because the agents copy the line's dates into the stock-loan note and
 * the note's subject already says "needed by 19 Dec 2026". The other lines keep yyyy-mm-dd.
""", label=L)
(W / "p27/SO_caseContext.sail").write_text(s)
print("wrote .work/p27/SO_caseNextStep.sail, SO_recordDispositionCaseForm.sail, SO_caseContext.sail")
