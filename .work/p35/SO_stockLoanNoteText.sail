/*
 * SO_stockLoanNoteText — the text of the borrow request to Stock Loan Desk,
 * from the agent's note and whatever the analyst changed before approving
 * (prompts/035, 2026-12-28).
 *
 * ONE HOME FOR THE NOTE'S TEXT. The Approve Plan dialog calls it to show the
 * note as the analyst types, and SO_planForCase calls it for what is sent, so
 * the two cannot differ. It runs no query.
 *
 * The agent's note is four lines, each starting with its label: "Borrow:",
 * "Why:", "Needed by:", "Term:" (agent/triage-past-cases.md).
 *
 *  - Borrow: the agent's line with its leading quantity replaced by
 *    borrowQuantity. The leading quantity is the agent's quantity as written,
 *    with or without thousands separators. If the line does not start with it,
 *    the line is the new quantity as SO_quantityDisplay words it, a full stop,
 *    then the agent's line.
 *  - Why and Term: noteWhy and noteTerm when given and not empty, otherwise the
 *    agent's. A line break typed into either is sent as a space, so the note
 *    keeps one line per label.
 *  - Needed by: the agent's, never changed here.
 *  - A fifth line, only when changeReason is not empty:
 *    "Note from <approverName>: <changeReason>".
 *
 * With no optional input the body equals the agent's note, character for
 * character. A note that is not those four lines: parsed is false, the agent's
 * text is one read-only line, and a changed quantity adds a line
 * "Borrow changed to: <quantity>".
 *
 * Returns lines (key, label, value and whether the analyst may edit it, in
 * order), body, quantityChanged, wordingChanged, changed (either one), parsed,
 * and borrowQuantity (the quantity the note asks for).
 */
a!localVariables(
  local!note: a!defaultValue(ri!agentNote, ""),
  local!raw: split(substitute(local!note, char(13), ""), char(10)),
  local!rows: reject(a!isNullOrEmpty(_), a!forEach(items: local!raw, expression: trim(fv!item))),
  local!labels: { "Borrow", "Why", "Needed by", "Term" },
  local!parsed: if(
    count(local!rows) <> 4,
    false,
    and(
      a!forEach(
        items: local!labels,
        expression: left(index(local!rows, fv!index, ""), len(fv!item) + 1) = fv!item & ":"
      )
    )
  ),
  /* The four values, without their labels; four empty texts when not parsed. */
  local!vals: a!forEach(
    items: local!labels,
    expression: if(
      local!parsed,
      trim(mid(index(local!rows, fv!index, ""), len(fv!item) + 2, len(index(local!rows, fv!index, "")))),
      ""
    )
  ),
  local!agentQty: a!defaultValue(ri!agentQuantity, 0),
  local!qty: if(a!isNullOrEmpty(ri!borrowQuantity), local!agentQty, ri!borrowQuantity),
  local!quantityChanged: local!qty <> local!agentQty,
  local!fmt: "#,###,###,###,###,##0",
  local!agentGrouped: text(local!agentQty, local!fmt),
  local!agentPlain: tostring(local!agentQty),
  local!newGrouped: text(local!qty, local!fmt),
  local!newWords: rule!SO_quantityDisplay(quantity: local!qty, assetClass: ri!assetClass).display,
  local!borrowAgent: local!vals[1],
  /* Which spelling of the agent's quantity the Borrow line opens with: the
     grouped one first, so that 100 is not found at the front of "100,000". A
     spelling counts only when the quantity ends there (no further digit, and
     no comma followed by a digit). */
  local!lead: a!forEach(
    items: { local!agentGrouped, local!agentPlain },
    expression: a!localVariables(
      local!after: mid(local!borrowAgent, len(fv!item) + 1, 1),
      local!after2: mid(local!borrowAgent, len(fv!item) + 2, 1),
      and(
        left(local!borrowAgent, len(fv!item)) = fv!item,
        not(and(len(local!after) = 1, find(local!after, "0123456789") > 0)),
        not(and(local!after = ",", len(local!after2) = 1, find(local!after2, "0123456789") > 0))
      )
    )
  ),
  local!leadLen: if(
    local!lead[1],
    len(local!agentGrouped),
    if(local!lead[2], len(local!agentPlain), 0)
  ),
  local!borrow: if(
    not(local!quantityChanged),
    local!borrowAgent,
    if(
      local!leadLen > 0,
      local!newGrouped & mid(local!borrowAgent, local!leadLen + 1, len(local!borrowAgent)),
      local!newWords & ". " & local!borrowAgent
    )
  ),
  local!whyIn: trim(substitute(substitute(a!defaultValue(ri!noteWhy, ""), char(13), ""), char(10), " ")),
  local!termIn: trim(substitute(substitute(a!defaultValue(ri!noteTerm, ""), char(13), ""), char(10), " ")),
  local!why: if(or(not(local!parsed), local!whyIn = ""), local!vals[2], local!whyIn),
  local!term: if(or(not(local!parsed), local!termIn = ""), local!vals[4], local!termIn),
  local!wordingChanged: and(
    local!parsed,
    or(not(exact(local!why, local!vals[2])), not(exact(local!term, local!vals[4])))
  ),
  local!reason: trim(substitute(substitute(a!defaultValue(ri!changeReason, ""), char(13), ""), char(10), " ")),
  local!hasReason: local!reason <> "",
  local!who: if(a!isNullOrEmpty(trim(a!defaultValue(ri!approverName, ""))), "the analyst", trim(ri!approverName)),
  local!reasonLine: a!map(key: "NOTE", label: "Note from " & local!who, value: local!reason, editable: false),
  local!lines: if(
    local!parsed,
    a!flatten({
      a!map(key: "BORROW", label: "Borrow", value: local!borrow, editable: false),
      a!map(key: "WHY", label: "Why", value: local!why, editable: true),
      a!map(key: "NEEDED", label: "Needed by", value: local!vals[3], editable: false),
      a!map(key: "TERM", label: "Term", value: local!term, editable: true),
      if(local!hasReason, local!reasonLine, {})
    }),
    a!flatten({
      a!map(key: "AGENT", label: "", value: trim(local!note), editable: false),
      if(
        local!quantityChanged,
        a!map(key: "CHANGED", label: "Borrow changed to", value: local!newWords, editable: false),
        {}
      ),
      if(local!hasReason, local!reasonLine, {})
    })
  ),
  local!untouched: and(not(local!quantityChanged), not(local!wordingChanged), not(local!hasReason)),
  a!map(
    lines: local!lines,
    body: if(
      local!untouched,
      local!note,
      joinarray(
        a!forEach(
          items: local!lines,
          expression: if(fv!item.label = "", fv!item.value, fv!item.label & ": " & fv!item.value)
        ),
        char(10)
      )
    ),
    quantityChanged: local!quantityChanged,
    wordingChanged: local!wordingChanged,
    changed: or(local!quantityChanged, local!wordingChanged),
    parsed: local!parsed,
    borrowQuantity: local!qty
  )
)
