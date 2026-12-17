#!/usr/bin/env python3
"""Write SO_caseDetail version 24 (prompts/017) from version 23.

usage: p17_screen_patch.py [src] [dst]
  src defaults to .work/p12new/SO_caseDetail.sail (version 23, as deployed)
  dst defaults to .work/p17/SO_caseDetail.sail

Every edit is an exact replacement that must match once; the script stops on
the first that does not. What it adds:
  1. the plan under "Why held", with the draft note opened in place and the
     Approve Plan action as a button, or "Approved by <name> · <time>";
  2. the seller's reply as the first evidence pane ("Appian · Seller's reply");
  3. the case's messages as Activity entries, each with "Read message";
  4. the seller question first in the chat's suggestions on a seller case;
  5. the "Predicted reason" tooltip without a platform.
The case row, the events, the notes and the messages refresh after a record
action (a!refreshVariable, refreshAfter RECORD_ACTION), so the page shows the
approval without a manual refresh.
"""
import sys

ROOT = "/Users/scott.thorn/snowflake-tradesettlements-demo"
src = sys.argv[1] if len(sys.argv) > 1 else ROOT + "/.work/p12new/SO_caseDetail.sail"
dst = sys.argv[2] if len(sys.argv) > 2 else ROOT + "/.work/p17/SO_caseDetail.sail"
s = open(src).read()

CASE = "'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case"
MSG = "'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message"
def cf(uuid, name):
    return f"{CASE}.fields.{{{uuid}}}{name}'"
def mf(uuid, name):
    return f"{MSG}.fields.{{{uuid}}}{name}'"
M_ID = mf("3a6a6446-83cf-46f1-b0ba-a0171a3c9393", "id")
M_CASE = mf("86a3b683-5d9e-430b-993f-798716dbcbae", "caseId")
M_KIND = mf("228f2c0c-b661-4434-90b6-e336a2799012", "kind")
M_DIR = mf("0e49b6d4-9544-4570-bd0b-d6dafdf1bba9", "direction")
M_FROM = mf("435119be-9af6-4966-908a-9472258fd8ce", "fromName")
M_TO = mf("a54ffed1-ddaf-4902-9acd-b6a48bffddcc", "toName")
M_SUBJ = mf("ca0e8d61-e3ce-4744-abd8-16c61522a6e9", "subject")
M_BODY = mf("de6c4c58-e67d-4f16-93ed-2ba73d5eee34", "body")
M_ON = mf("32b22b05-6a06-405d-afff-fc1f708d568f", "sentOn")
M_BY = mf("8ea08e97-92f7-4e41-9eb4-a6506cee4cc9", "sentBy")
C_SELLER = cf("2218b05e-02a9-4826-8b83-5c3ce3aed319", "sellerFinding")
C_SHORT = cf("3f49a389-9a44-4240-8abd-c42447c59c3c", "shortQuantity")
ACTION = f"{CASE}.actions.{{eaa1f446-5db9-4d24-9199-a0bb713629f2}}approvePlanCase'"


def rep(old, new, count=1):
    global s
    n = s.count(old)
    if n != count:
        sys.exit(f"expected {count} match(es), found {n}:\n{old[:200]}")
    s = s.replace(old, new)


def wrap_refresh(start, end_marker):
    """Wrap the local that starts with `start` (a `: if(` value ending in
    `.data),`) in a!refreshVariable(refreshAfter: RECORD_ACTION). The value
    runs up to `end_marker`."""
    global s
    if s.count(start) != 1:
        sys.exit("wrap_refresh: start not unique: " + start)
    i = s.index(start)
    j = s.index(end_marker, i)
    seg = s[i + len(start):j]
    stripped = seg.rstrip()
    if not stripped.endswith(".data),"):
        sys.exit("wrap_refresh: unexpected end: " + stripped[-80:])
    trailing = seg[len(stripped):]
    head = start.replace(": if(", ': a!refreshVariable(\n    refreshAfter: "RECORD_ACTION",\n    value: if(', 1)
    s = s[:i] + head + stripped[:-1] + "\n  )," + trailing + s[j:]


# ---- 1. the header comment ----------------------------------------------------
rep(""" * the rail in this version; SO_askPanel stays for the Supervisor page.
 */""", """ * the rail in this version; SO_askPanel stays for the Supervisor page.
 * THE SELLER'S REPLY AND THE PLAN (prompts/017, version 24). On a case that
 * stores a short quantity and a stock-loan note, SO_planForCase returns the
 * plan, and the decision part shows it under "Why held": "The plan", its two
 * lines, a link that opens the note to stock loan in place, and the Approve
 * Plan record action as a button. Once a Plan Approved event exists the
 * button's place reads "Approved by <name> · <time>" from that event, and the
 * link names the note that was sent. A case that stores sellerFinding has a
 * first evidence pane, "Appian · Seller's reply", with the card's bar colour and
 * no logo; its lineage opens the reply in place. The case's SO Case Message
 * rows are Activity entries (Message sent / Message received), each with a
 * "Read message" link. The case row, events, notes and messages are refresh
 * variables (refreshAfter RECORD_ACTION), so the page shows an approval
 * without a manual refresh. The "Predicted reason" tooltip names no platform:
 * the value is the case's own fail reason.
 */""")

# ---- 2. the case row: two more fields, refreshed after a record action ---------
rep("""{97d6c853-c020-4d86-9d49-d8c637b34db3}triageDataMode'
    },""", """{97d6c853-c020-4d86-9d49-d8c637b34db3}triageDataMode',
      """ + C_SELLER + ", " + C_SHORT + """
    },""")
wrap_refresh("  local!caseRow: if(", "  local!c: index(local!caseRow")

# ---- 3. events and notes refreshed after a record action ------------------------
wrap_refresh("  local!events: if(", "  /* ---- activity: the notes people wrote")
wrap_refresh("  local!notes: if(", "  /* ---- activity: the Comment Added entry")

# ---- 4. the messages, newest first ------------------------------------------------
rep("""  /* ---- activity: the Comment Added entry""", """  /* ---- activity: the case's messages (prompts/017) ----
     SO Case Message rows: the delivery request and the seller's reply written
     at intake, and the two an approval sends. Newest first; two written in
     the same second keep the order they were written in (the higher id is
     newer). */
  local!messages: a!refreshVariable(
    refreshAfter: "RECORD_ACTION",
    value: if(not(local!hasId), {}, a!queryRecordType(
      recordType: """ + MSG + """',
      fields: { """ + ", ".join([M_ID, M_KIND, M_DIR, M_FROM, M_TO, M_SUBJ, M_BODY, M_ON, M_BY]) + """ },
      filters: a!queryFilter(field: """ + M_CASE + """, operator: "=", value: ri!caseId),
      pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 25, sort: {
        a!sortInfo(field: """ + M_ON + """, ascending: false),
        a!sortInfo(field: """ + M_ID + """, ascending: false)
      })
    ).data)
  ),

  /* ---- activity: the Comment Added entry""")

# ---- 5. activity: messages join the one list ----------------------------------------
rep("""        detail: index(fv!item, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6862ba51-9181-470c-8798-9bfd1cabc8bb}comment', ""),
        tie: 0
      )),""", """        detail: index(fv!item, 'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History.fields.{6862ba51-9181-470c-8798-9bfd1cabc8bb}comment', ""),
        tie: 0, seq: 0, msgId: 0, kind: "", direction: "", body: ""
      )),""")
rep("""        detail: index(fv!item, 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{2bb72559-6a2b-4624-b156-efc8237287ce}commentText', ""),
        tie: 1
      ))
    }),
    a!pagingInfo(startIndex: 1, batchSize: 50, sort: { a!sortInfo(field: "at", ascending: false), a!sortInfo(field: "tie", ascending: true) })""", """        detail: index(fv!item, 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{2bb72559-6a2b-4624-b156-efc8237287ce}commentText', ""),
        tie: 1, seq: 0, msgId: 0, kind: "", direction: "", body: ""
      )),
      /* A message: "Message sent" to its recipient, or "Message received"
         from its sender. tie 2 puts the Plan Approved event above the two
         messages it sent when they share a second; seq keeps two messages of
         one second newest first. */
      a!forEach(items: local!messages, expression: a!localVariables(
        local!dir: tostring(index(fv!item, """ + M_DIR + """, "")),
        a!map(
          title: if(local!dir = "RECEIVED", "Message received", "Message sent"),
          at: index(fv!item, """ + M_ON + """, null),
          user: index(fv!item, """ + M_BY + """, null),
          detail: if(
            local!dir = "RECEIVED",
            "From " & index(fv!item, """ + M_FROM + """, "") & ": ",
            "To " & index(fv!item, """ + M_TO + """, "") & ": "
          ) & index(fv!item, """ + M_SUBJ + """, ""),
          tie: 2,
          seq: tointeger(index(fv!item, """ + M_ID + """, 0)),
          msgId: tointeger(index(fv!item, """ + M_ID + """, 0)),
          kind: tostring(index(fv!item, """ + M_KIND + """, "")),
          direction: local!dir,
          body: tostring(index(fv!item, """ + M_BODY + """, ""))
        )
      ))
    }),
    a!pagingInfo(startIndex: 1, batchSize: 50, sort: { a!sortInfo(field: "at", ascending: false), a!sortInfo(field: "tie", ascending: true), a!sortInfo(field: "seq", ascending: false) })""")

# ---- 6. the agent card's new locals ---------------------------------------------------
rep("""  local!showAssessment: false,
""", """  local!showAssessment: false,
  /* ---- the plan and the seller's reply (prompts/017) ----
     SO_planForCase is the one home of the plan's words; it is asked only on a
     case that stores a short quantity. The approval is read from the case's
     own Plan Approved event, newest first. */
  local!showNote: false,
  local!showReply: false,
  local!openMsgs: tointeger({}),
  local!shortQty: index(local!c, """ + C_SHORT + """, null),
  local!plan: if(
    and(local!found, a!defaultValue(local!shortQty, 0) > 0),
    rule!SO_planForCase(caseId: ri!caseId, dataMode: local!dataMode),
    null
  ),
  local!hasPlan: not(a!isNullOrEmpty(local!plan)),
  local!planIdx: if(
    a!isNullOrEmpty(local!activity),
    {},
    where(a!forEach(
      items: local!activity,
      expression: tostring(index(fv!item, "title", "")) = "Plan Approved"
    ))
  ),
  local!planEntry: if(a!isNullOrEmpty(local!planIdx), null, index(local!activity, index(local!planIdx, 1, null), null)),
  local!approved: not(a!isNullOrEmpty(local!planEntry)),
  local!approverUser: index(local!planEntry, "user", null),
  local!approverName: if(
    a!isNullOrEmpty(local!approverUser),
    "",
    user(local!approverUser, "firstName") & " " & user(local!approverUser, "lastName")
  ),
  local!approvedAt: index(local!planEntry, "at", null),
  /* The note: once approved, the one that was sent; before, the draft. */
  local!msgOfKind: a!forEach(
    items: { "STOCK_LOAN_NOTE", "SELLER_REPLY" },
    expression: a!localVariables(
      /* the kind is held before the inner loop: there fv!item is the message */
      local!wantKind: fv!item,
      local!kindIdx: if(
        a!isNullOrEmpty(local!messages),
        {},
        where(a!forEach(items: local!messages, expression: tostring(index(fv!item, """ + M_KIND + """, "")) = local!wantKind))
      ),
      if(a!isNullOrEmpty(local!kindIdx), null, index(local!messages, index(local!kindIdx, 1, null), null))
    )
  ),
  local!sentNote: index(local!msgOfKind, 1, null),
  local!reply: index(local!msgOfKind, 2, null),
  local!noteTo: if(
    and(local!approved, not(a!isNullOrEmpty(local!sentNote))),
    index(local!sentNote, """ + M_TO + """, ""),
    index(index(local!plan, "note", null), "toName", "")
  ),
  local!noteSubject: if(
    and(local!approved, not(a!isNullOrEmpty(local!sentNote))),
    index(local!sentNote, """ + M_SUBJ + """, ""),
    index(index(local!plan, "note", null), "subject", "")
  ),
  local!noteBody: if(
    and(local!approved, not(a!isNullOrEmpty(local!sentNote))),
    index(local!sentNote, """ + M_BODY + """, ""),
    index(index(local!plan, "note", null), "body", "")
  ),
""")

# the seller finding, parsed as the other findings are
rep("""  local!d_rest: if(
    local!d_fig = "",
    local!d_head,
    right(local!d_head, len(local!d_head) - len(local!d_fig))
  ),
""", """  local!d_rest: if(
    local!d_fig = "",
    local!d_head,
    right(local!d_head, len(local!d_head) - len(local!d_fig))
  ),
  local!s_raw: trim(a!defaultValue(index(local!c, """ + C_SELLER + """, ""), "")),
  local!hasSeller: local!s_raw <> "",
  local!s_cut: find(". ", local!s_raw),
  local!s_head: if(
    local!s_cut > 0,
    left(local!s_raw, local!s_cut - 1),
    if(right(local!s_raw, 1) = ".", left(local!s_raw, len(local!s_raw) - 1), local!s_raw)
  ),
  local!s_detail: if(local!s_cut > 0, trim(mid(local!s_raw, local!s_cut + 2, len(local!s_raw))), ""),
  local!s_first: index(split(local!s_head, " "), 1, ""),
  local!s_isNum: and(
    len(local!s_first) > 0,
    len(stripwith(local!s_first, "0123456789,.%")) = 0
  ),
  local!s_fig: if(local!s_isNum, local!s_first, ""),
  local!s_rest: if(
    local!s_fig = "",
    local!s_head,
    right(local!s_head, len(local!s_head) - len(local!s_fig))
  ),
  local!replyFrom: a!defaultValue(index(local!reply, """ + M_FROM + """, ""), ""),
  local!replyOn: index(local!reply, """ + M_ON + """, null),
""")

# ---- 7. the chat's suggestions on a seller case ---------------------------------------
rep("""  local!chatWelcome: "Ask your own question, or try one of these:"
    & char(10) & "How unusual is this trade?"
    & char(10) & "How does " & if(local!chatCpty = "", "this counterparty", local!chatCpty) & "'s settlement fail rate compare with the rest of the book?"
    & char(10) & "What are the most common fail reasons for " & rule!SO_assetClassDisplay(assetClass: local!ac) & " trades?",""",
"""  local!chatWelcome: "Ask your own question, or try one of these:"
    & if(
      local!hasSeller,
      char(10) & "How late has " & if(local!chatCpty = "", "this counterparty", local!chatCpty) & " delivered when it was short of shares?",
      ""
    )
    & char(10) & "How unusual is this trade?"
    & char(10) & "How does " & if(local!chatCpty = "", "this counterparty", local!chatCpty) & "'s settlement fail rate compare with the rest of the book?"
    & if(
      local!hasSeller,
      "",
      char(10) & "What are the most common fail reasons for " & rule!SO_assetClassDisplay(assetClass: local!ac) & " trades?"
    ),""")

# ---- 8. the tooltip --------------------------------------------------------------------
rep("""tooltip: "Live from " & local!platPred & " — the model's predicted fail reason.",""",
    """tooltip: "The fail reason this case was opened with.",""")

# ---- 9. the plan, under "Why held" -------------------------------------------------------
rep("""                    a!sideBySideItem(width: "4X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: local!decisionReason, color: "#1B2330", size: "STANDARD")))
                  }
                ),
""", """                    a!sideBySideItem(width: "4X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: local!decisionReason, color: "#1B2330", size: "STANDARD")))
                  }
                ),
                /* THE PLAN (prompts/017): its two lines from SO_planForCase,
                   then the note to stock loan, opened in place. */
                a!sideBySideLayout(
                  showWhen: local!hasPlan,
                  alignVertical: "TOP", marginBelow: "LESS",
                  items: {
                    a!sideBySideItem(width: "1X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: "The plan", color: "#6E7885", size: "STANDARD"))),
                    a!sideBySideItem(width: "4X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: {
                        a!richTextItem(text: index(local!plan, "planLine1", ""), color: "#1B2330", size: "STANDARD"),
                        char(10),
                        a!richTextItem(text: index(local!plan, "planLine2", ""), color: "#1B2330", size: "STANDARD"),
                        char(10),
                        a!richTextItem(
                          text: {
                            if(local!showNote, "Hide the ", "Read the ")
                              & if(local!approved, "note sent to stock loan ", "draft note to stock loan "),
                            a!richTextIcon(icon: if(local!showNote, "angle-up", "angle-down"))
                          },
                          link: a!dynamicLink(saveInto: a!save(local!showNote, not(local!showNote))),
                          linkStyle: "STANDALONE",
                          size: "STANDARD", style: "STRONG"
                        )
                      }))
                  }
                ),
                /* THE APPROVE PLAN ACTION as a button, while the action is
                   visible; once approved, who approved it and when, from the
                   Plan Approved event. The record action field refreshes its
                   own visibility after the dialog closes. */
                a!sideBySideLayout(
                  showWhen: local!hasPlan,
                  alignVertical: "MIDDLE", marginBelow: "LESS",
                  items: {
                    a!sideBySideItem(width: "1X", item: a!richTextDisplayField(labelPosition: "COLLAPSED", value: "")),
                    a!sideBySideItem(width: "4X", showWhen: not(local!approved), item: a!recordActionField(
                      actions: {
                        a!recordActionItem(
                          action: """ + ACTION + """,
                          identifier: ri!caseId
                        )
                      },
                      style: "TOOLBAR_PRIMARY",
                      display: "LABEL",
                      openActionsIn: "DIALOG",
                      align: "START"
                    )),
                    a!sideBySideItem(width: "4X", showWhen: local!approved, item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: {
                        a!richTextIcon(icon: "check-circle", color: "#17715B"),
                        a!richTextItem(text: " Approved by " & local!approverName, color: "#17715B", size: "STANDARD", style: "STRONG"),
                        a!richTextItem(
                          showWhen: not(a!isNullOrEmpty(local!approvedAt)),
                          text: " · " & text(local!approvedAt, "d mmm hh:mm"),
                          color: "#6E7885", size: "STANDARD"
                        )
                      }))
                  }
                ),
""")

# ---- 10. the note, opened in place, after the assessment ----------------------------------
rep("""              value: a!richTextItem(text: local!assessmentText, color: "#1B2330", size: "STANDARD")
            )
          ),
""", """              value: a!richTextItem(text: local!assessmentText, color: "#1B2330", size: "STANDARD")
            )
          ),
          /* THE NOTE TO STOCK LOAN, opened in place: the agent drafted it at
             triage, so it carries the AI chip and the run time. */
          a!cardLayout(
            showWhen: and(local!hasPlan, local!showNote),
            style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED", marginBelow: "STANDARD",
            contents: {
              a!sideBySideLayout(
                alignVertical: "MIDDLE", marginBelow: "LESS",
                items: {
                  a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                    labelPosition: "COLLAPSED", marginBelow: "NONE",
                    tags: a!tagItem(text: "AI", backgroundColor: "#E7F0F6", textColor: "#3E7396")
                  )),
                  a!sideBySideItem(item: a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    value: a!richTextItem(
                      text: "Drafted by SO Triage Agent"
                        & if(a!isNullOrEmpty(local!assessmentAt), "", " · " & text(local!assessmentAt, "d mmm hh:mm")),
                      color: "#6E7885", size: "SMALL"
                    )
                  ))
                }
              ),
              a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: {
                  a!richTextItem(text: "To " & local!noteTo, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                  char(10),
                  a!richTextItem(text: "Subject: " & local!noteSubject, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                  char(10),
                  char(10),
                  a!richTextItem(text: local!noteBody, color: "#1B2330", size: "STANDARD")
                }
              )
            }
          ),
""")


# ---- 11. the seller's reply pane ----------------------------------------------------------
def seller_column(width):
    w = f"\n              width: {width}," if width else ""
    return """              /* THE SELLER'S REPLY (prompts/017): what the Appian agent read
                 in the seller's message, first in the row, in the card's own
                 bar colour and with no logo. */
              a!columnLayout(
                showWhen: local!hasSeller,""" + w + """
                contents: a!cardLayout(
                  style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
                  decorativeBarPosition: "TOP", decorativeBarColor: "#2322F0",
                  contents: {
                    a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      marginBelow: "STANDARD",
                      value: {
                        a!richTextItem(text: "Appian", color: "#1B2330", size: "STANDARD", style: "STRONG"),
                        a!richTextItem(text: " · Seller's reply", color: "#6E7885", size: "STANDARD")
                      }
                    ),
                    a!columnsLayout(
                      alignVertical: "TOP",
                      marginBelow: "NONE",
                      columns: {
                        a!columnLayout(width: "3X", contents: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextItem(text: "Seller's reply", color: "#6E7885", size: "SMALL", style: "STRONG"),
                            char(10),
                            a!richTextItem(showWhen: local!s_fig <> "", text: local!s_fig, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
                            a!richTextItem(text: local!s_rest, color: "#1B2330", size: "STANDARD", style: "STRONG"),
                            a!richTextItem(showWhen: local!s_detail <> "", text: char(10) & local!s_detail, color: "#454F5C", size: "STANDARD")
                          }
                        )),
                        /* LINEAGE: who read it, the message it came from, and
                           a link that opens that message here. */
                        a!columnLayout(width: "2X", contents: a!cardLayout(
                          style: "#FFFFFF", showBorder: false, padding: "LESS", shape: "SEMI_ROUNDED",
                          contents: a!richTextDisplayField(
                            labelPosition: "COLLAPSED",
                            value: {
                              a!richTextItem(text: "LINEAGE", color: "#6E7885", size: "SMALL", style: "STRONG"),
                              a!richTextItem(text: " · read by the Appian agent", color: "#6E7885", size: "SMALL"),
                              char(10),
                              a!richTextItem(showWhen: not(a!isNullOrEmpty(local!reply)), text: "Message from ", color: "#6E7885", size: "SMALL"),
                              a!richTextItem(showWhen: not(a!isNullOrEmpty(local!reply)), text: local!replyFrom, color: "#1B2330", size: "SMALL", style: "STRONG"),
                              a!richTextItem(
                                showWhen: not(a!isNullOrEmpty(local!replyOn)),
                                text: " · " & text(local!replyOn, "d mmm hh:mm"),
                                color: "#6E7885", size: "SMALL"
                              ),
                              char(10),
                              a!richTextItem(showWhen: not(a!isNullOrEmpty(local!reply)), text: "→ ", color: "#6E7885", size: "SMALL"),
                              a!richTextItem(
                                showWhen: not(a!isNullOrEmpty(local!reply)),
                                text: if(local!showReply, "Hide the message", "Read the message"),
                                link: a!dynamicLink(saveInto: a!save(local!showReply, not(local!showReply))),
                                linkStyle: "STANDALONE",
                                size: "SMALL", style: "STRONG"
                              )
                            }
                          )
                        ))
                      }
                    ),
                    a!cardLayout(
                      showWhen: and(local!showReply, not(a!isNullOrEmpty(local!reply))),
                      style: "#FFFFFF", showBorder: false, padding: "LESS", shape: "SEMI_ROUNDED",
                      contents: a!richTextDisplayField(
                        labelPosition: "COLLAPSED",
                        value: {
                          a!richTextItem(text: index(local!reply, """ + M_SUBJ + """, ""), color: "#1B2330", size: "SMALL", style: "STRONG"),
                          char(10),
                          a!richTextItem(text: index(local!reply, """ + M_BODY + """, ""), color: "#1B2330", size: "SMALL")
                        }
                      )
                    )
                  }
                )
              ),
"""


# BOTH: the seller pane is the first of three
rep("""            showWhen: and(local!scored, local!triMode = "BOTH"),
            alignVertical: "TOP", marginBelow: "NONE",
            columns: {
""", """            showWhen: and(local!scored, local!triMode = "BOTH"),
            alignVertical: "TOP", marginBelow: "NONE",
            columns: {
""" + seller_column(None))

# SNOWFLAKE or DATABRICKS: the seller pane beside the one platform pane
rep("""          a!cardLayout(
            showWhen: and(local!scored, or(local!triMode = "SNOWFLAKE", local!triMode = "DATABRICKS")),
            style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
            contents: {""", """          a!columnsLayout(
            showWhen: and(local!scored, or(local!triMode = "SNOWFLAKE", local!triMode = "DATABRICKS")),
            alignVertical: "TOP", marginBelow: "NONE",
            columns: {
""" + seller_column('"1X"') + """              a!columnLayout(width: if(local!hasSeller, "2X", "AUTO"), contents: a!cardLayout(
            style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
            contents: {""")
rep("""            }
          ),
          /* ---- 4 · the follow-up chat""", """            }
          ))
            }
          ),
          /* ---- 4 · the follow-up chat""")

# ---- 12. activity: the message entries ----------------------------------------------------
rep("""                    local!noUser: a!isNullOrEmpty(index(fv!item, "user", null)),
                    local!isAgent: and(""", """                    local!noUser: a!isNullOrEmpty(index(fv!item, "user", null)),
                    /* A MESSAGE (prompts/017): sent by a process SYS, sent by a
                       person USR under the name, received EXT, a neutral chip of
                       its own. "Read message" opens its body under the entry. */
                    local!msgId: tointeger(a!defaultValue(index(fv!item, "msgId", 0), 0)),
                    local!isMsg: local!msgId > 0,
                    local!isExt: and(local!isMsg, tostring(index(fv!item, "direction", "")) = "RECEIVED"),
                    local!isOpen: and(local!isMsg, contains(local!openMsgs, local!msgId)),
                    local!isAgent: and(""")
rep("""                            text: if(local!isAgent, "AI", if(local!noUser, "SYS", "USR")),
                            backgroundColor: if(local!isAgent, "#E7F0F6", if(local!noUser, "#ECEFF3", "#E4EDE6")),
                            textColor: if(local!isAgent, "#3E7396", if(local!noUser, "#4A5462", "#17715B"))""",
    """                            text: if(local!isAgent, "AI", if(local!isExt, "EXT", if(local!noUser, "SYS", "USR"))),
                            backgroundColor: if(local!isAgent, "#E7F0F6", if(local!isExt, "#F2EEE6", if(local!noUser, "#ECEFF3", "#E4EDE6"))),
                            textColor: if(local!isAgent, "#3E7396", if(local!isExt, "#5F5647", if(local!noUser, "#4A5462", "#17715B")))""")
rep("""                            a!richTextItem(
                              showWhen: not(a!isNullOrEmpty(index(fv!item, "detail", ""))),
                              text: char(10) & index(fv!item, "detail", ""),
                              color: "#454F5C", size: "SMALL")
                          }""", """                            a!richTextItem(
                              showWhen: not(a!isNullOrEmpty(index(fv!item, "detail", ""))),
                              text: char(10) & index(fv!item, "detail", ""),
                              color: "#454F5C", size: "SMALL"),
                            a!richTextItem(showWhen: local!isMsg, text: char(10)),
                            a!richTextItem(
                              showWhen: local!isMsg,
                              text: {
                                if(local!isOpen, "Hide message ", "Read message "),
                                a!richTextIcon(icon: if(local!isOpen, "angle-up", "angle-down"))
                              },
                              link: a!dynamicLink(saveInto: a!save(
                                local!openMsgs,
                                if(
                                  local!isOpen,
                                  difference(local!openMsgs, tointeger({ local!msgId })),
                                  append(local!openMsgs, local!msgId)
                                )
                              )),
                              linkStyle: "STANDALONE",
                              size: "SMALL", style: "STRONG"),
                            a!richTextItem(
                              showWhen: and(local!isOpen, tostring(index(fv!item, "kind", "")) = "STOCK_LOAN_NOTE"),
                              text: char(10) & "Drafted by SO Triage Agent",
                              color: "#3E7396", size: "SMALL", style: "STRONG"),
                            a!richTextItem(
                              showWhen: local!isOpen,
                              text: char(10) & index(fv!item, "body", ""),
                              color: "#1B2330", size: "SMALL")
                          }""")

open(dst, "w").write(s)
print("wrote", dst, len(s.splitlines()), "lines")
