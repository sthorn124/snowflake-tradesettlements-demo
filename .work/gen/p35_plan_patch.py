#!/usr/bin/env python3
"""prompts/035: SO_planForCase version 8 from version 7 (.work/p35/live_SO_planForCase.sail).

The analyst may change the quantity to borrow and the request's Why and Term
lines before approving. Each replacement below must match exactly once, or the
script stops.  Writes .work/p35/SO_planForCase.sail.
"""
import os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = open(os.path.join(ROOT, 'p35', 'live_SO_planForCase.sail')).read()
RT = "'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields."

def rep(old, new, count=1):
    global src
    n = src.count(old)
    if n != count:
        sys.exit('expected %d, found %d: %r' % (count, n, old[:70]))
    src = src.replace(old, new)

# ---- header
rep(''' * other output keeps "d mmm yyyy" and its words.
 */''', ''' * other output keeps "d mmm yyyy" and its words.
 *
 * FROM prompts/035 (2026-12-28) THE ANALYST MAY CHANGE THE AGENT'S DRAFT BEFORE
 * APPROVING: how much to borrow, and the Why and Term lines of the request.
 * Five optional inputs: borrowQuantity, noteWhy, noteTerm, changeReason,
 * approverName.
 *  - The borrow quantity is borrowQuantity when given; otherwise the case's
 *    stored approvedBorrowQuantity when it has one; otherwise the stored short
 *    quantity. The reason is changeReason when given, otherwise the stored
 *    approvalReason.
 *  - These follow the borrow quantity: plan line 2, the note's subject and
 *    body (SO_stockLoanNoteText), the borrow's cost and every output built
 *    from it, the borrow-cost tile's line, Stock Loan Desk's reply, the close
 *    note and the event text.
 *  - These keep the seller's shortfall: the lead sentence and the confirmation
 *    to the seller.
 *  - step2Title is "Borrow the other 100,000", or "Borrow 80,000 of the
 *    100,000 short" when the borrow is under the shortfall.
 *  - The event text says "Plan approved with a change: ... (the agent proposed
 *    ...)" when the quantity changed and "Plan approved with the borrow request
 *    edited: ..." when only the wording or a reason did, each with
 *    "Reason: <reason>" when there is one.
 *  - New outputs: borrowQuantity and agentQuantity (numbers), quantityChanged,
 *    changeReason, noteLines (SO_stockLoanNoteText's lines, for the dialog),
 *    borrowQuantityText ("80,000 shares"), borrowQuantityNum and
 *    agentQuantityNum ("80,000", "100,000").
 * With no new input on a case with no approval, every earlier output is as it
 * was. The agent's proposal stays in shortQuantity and stockLoanNote.
 */''')

# ---- the two new stored fields
rep("  local!fFail: " + RT + "{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason',",
    "  local!fFail: " + RT + "{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason',\n"
    "  local!fApprovedQty: " + RT + "{f4d0987a-cb6b-42b8-84b2-27b3f397997a}approvedBorrowQuantity',\n"
    "  local!fApprovalReason: " + RT + "{86916ba2-a6d5-4543-8ea0-777b7260e621}approvalReason',")
rep("        local!fCpId, local!fVal, local!fCcy, local!fFail\n",
    "        local!fCpId, local!fVal, local!fCcy, local!fFail,\n        local!fApprovedQty, local!fApprovalReason\n")

# ---- the borrow quantity and the reason, after the short quantity's number
rep('''      local!usual: if(
        a!isNullOrEmpty(ri!usual),''', '''      /* prompts/035: what is borrowed. The seller's shortfall (local!short)
         stays the agent's proposal; the borrow is the analyst's quantity when
         one is given or stored. */
      local!storedBorrow: local!c[local!fApprovedQty],
      local!borrow: if(
        not(a!isNullOrEmpty(ri!borrowQuantity)),
        ri!borrowQuantity,
        if(a!isNullOrEmpty(local!storedBorrow), local!short, local!storedBorrow)
      ),
      local!quantityChanged: local!borrow <> local!short,
      local!borrowQd: rule!SO_quantityDisplay(quantity: local!borrow, assetClass: local!asset),
      local!borrowQ: local!borrowQd.display,
      local!borrowNum: if(
        a!defaultValue(local!borrowQd.unit, "") = "",
        local!borrowQ,
        left(local!borrowQ, len(local!borrowQ) - len(local!borrowQd.unit) - 1)
      ),
      local!reason: if(
        a!isNullOrEmpty(trim(a!defaultValue(ri!changeReason, ""))),
        trim(a!defaultValue(local!c[local!fApprovalReason], "")),
        trim(ri!changeReason)
      ),
      local!noteText: rule!SO_stockLoanNoteText(
        agentNote: local!note,
        agentQuantity: local!short,
        assetClass: local!asset,
        borrowQuantity: local!borrow,
        noteWhy: ri!noteWhy,
        noteTerm: ri!noteTerm,
        changeReason: local!reason,
        approverName: ri!approverName
      ),
      /* "Reason: ..." for the event text: one sentence, closed with a full
         stop when the analyst left it open, and kept inside the event's
         4000-character detail. */
      local!reasonCut: left(local!reason, 1000),
      local!reasonPart: if(
        local!reasonCut = "",
        "",
        " Reason: " & local!reasonCut
          & if(find(right(local!reasonCut, 1), ".!?") > 0, "", ".")
      ),
      local!usual: if(
        a!isNullOrEmpty(ri!usual),''')

# ---- cost, subject
rep("        local!short * local!price * local!fee / 10000 * local!usualDays / 360,",
    "        local!borrow * local!price * local!fee / 10000 * local!usualDays / 360,")
rep('local!noteSubject: "Borrow request: " & local!ticker & ", " & local!shortQ & ", needed by "',
    'local!noteSubject: "Borrow request: " & local!ticker & ", " & local!borrowQ & ", needed by "')

# ---- the outputs
rep('planLine2: "Borrow " & local!shortQ & " to cover', 'planLine2: "Borrow " & local!borrowQ & " to cover')
rep("          body: local!note\n", "          body: local!noteText.body\n")
rep('''        eventText: "Plan approved: accept partial delivery of " & local!deliv & " and borrow " & local!shortQ
          & " for the onward delivery on " & local!onwardText & ". Sent to Stock Loan Desk and " & local!ops & ".",''',
'''        eventText: if(
          local!quantityChanged,
          "Plan approved with a change: accept partial delivery of " & local!deliv & " and borrow " & local!borrowQ
            & " (the agent proposed " & local!shortQ & ") for the onward delivery on " & local!onwardText & "."
            & local!reasonPart & " Sent to Stock Loan Desk and " & local!ops & ".",
          if(
            or(local!noteText.wordingChanged, local!reason <> ""),
            "Plan approved with the borrow request edited: accept partial delivery of " & local!deliv & " and borrow " & local!borrowQ
              & " for the onward delivery on " & local!onwardText & "."
              & local!reasonPart & " Sent to Stock Loan Desk and " & local!ops & ".",
            "Plan approved: accept partial delivery of " & local!deliv & " and borrow " & local!shortQ
              & " for the onward delivery on " & local!onwardText & ". Sent to Stock Loan Desk and " & local!ops & "."
          )
        ),''')
rep('body: "Covered. " & local!shortNum & " " & local!ticker', 'body: "Covered. " & local!borrowNum & " " & local!ticker')
rep('''"Closed automatically when Stock Loan Desk confirmed the borrow of " & local!shortQ''',
    '''"Closed automatically when Stock Loan Desk confirmed the borrow of " & local!borrowQ''')
rep('step2Title: "Borrow the other " & local!shortNum,',
    '''step2Title: if(
          local!borrow < local!short,
          "Borrow " & local!borrowNum & " of the " & local!shortNum & " short",
          "Borrow the other " & local!borrowNum
        ),''')
rep('''            line: local!shortQ & " at " & local!fee & " bps a year," & char(10)''',
    '''            line: local!borrowQ & " at " & local!fee & " bps a year," & char(10)''')
rep('''            lineResolved: local!shortQ & " at " & local!fee & " bps a year," & char(10)''',
    '''            lineResolved: local!borrowQ & " at " & local!fee & " bps a year," & char(10)''')
rep('''        opsContact: local!ops,
        tradeId: local!tradeId
''', '''        opsContact: local!ops,
        tradeId: local!tradeId,
        /* prompts/035: what is borrowed beside what the agent proposed. */
        borrowQuantity: local!borrow,
        agentQuantity: local!short,
        quantityChanged: local!quantityChanged,
        changeReason: local!reason,
        noteLines: local!noteText.lines,
        borrowQuantityText: local!borrowQ,
        borrowQuantityNum: local!borrowNum,
        agentQuantityNum: local!shortNum
''')
open(os.path.join(ROOT, 'p35', 'SO_planForCase.sail'), 'w').write(src)
print('wrote SO_planForCase.sail,', len(src), 'chars')
