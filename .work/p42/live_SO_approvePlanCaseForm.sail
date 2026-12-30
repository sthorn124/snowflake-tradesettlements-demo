/*
 * SO_approvePlanCaseForm — start form of SO_approvePlanCase, the Approve Plan
 * related action on SO Settlement Case (prompts/017; laid out by prompts/027
 * from mockups/approve_plan_form.html frame B; the borrow request made
 * editable by prompts/035).
 *
 * EACH CARD IS ONE THING THE ANALYST APPROVES AND THE ONE MESSAGE IT SENDS.
 * The left card is the plan's first line and the reply to the seller, read-only.
 * The right card is the plan's second line and the request to Stock Loan Desk,
 * which the analyst can change before approving: how much to borrow (from 1 to
 * the agent's quantity) and the note's Why and Term lines. The Borrow and
 * Needed by lines are not typed: they follow the quantity and the case.
 *
 * prompts/040: the line under the title reads "Approving sends the two
 * messages below."; there is no line at the foot, so the button stays on the
 * screen; Why and Term open as plain text, and the link "Edit the wording"
 * under the note's lines turns both into paragraph fields (MEDIUM tall) and
 * is then hidden. "Reset to the agent's draft" puts them back as text. What
 * is submitted did not change.
 *
 * ONE DEFINITION OF THE WORDS. The plan's second line and the subject come from
 * SO_planForCase, called with what is typed; the note's lines from
 * SO_stockLoanNoteText. SO_approvePlanCase builds the same plan from the same
 * four values, so what shows here is what is sent.
 *
 * WHAT IS SENT TO THE PROCESS. ri!borrowQuantity, ri!noteWhy, ri!noteTerm and
 * ri!changeReason, saved by the button. A value the analyst did not change is
 * sent empty, so an approval with nothing changed is the agent's draft as
 * written. Once anything differs, "Why you changed it" shows and is required.
 *
 * The fields are written in place: a component held in a local variable never
 * runs its save.
 *
 * A case with no plan (none stored, or the plan was approved in another tab)
 * shows one line and a disabled button; SO_approvePlanCase checks again before
 * it writes.
 */
a!localVariables(
  /* The agent's draft: the plan with nothing changed. Read once. light
     (prompts/041): the dialog shows no money, so the plan is built without
     the read of the counterparty's fail history and the penalty figures. */
  local!draft: rule!SO_planForCase(caseId: ri!caseId, light: true),
  local!hasPlan: not(a!isNullOrEmpty(local!draft)),
  /* The line under the title, read as the case screen reads it. */
  local!dataMode: rule!SO_dataMode(),
  local!k_name: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.name"),
  local!k_dir: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.direction"),
  local!k_qty: rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.quantity"),
  local!k_ac: rule!SO_dataRef(dataMode: local!dataMode, key: "case.instrument.assetClass"),
  local!k_cpty: rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.name"),
  local!c: index(
    a!queryRecordType(
      recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
      fields: {
        'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID',
        local!k_name, local!k_dir, local!k_qty, local!k_ac, local!k_cpty
      },
      filters: a!queryFilter(field: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID', operator: "=", value: ri!caseId),
      pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)
    ).data,
    1,
    null
  ),
  local!qty: rule!SO_quantityDisplay(quantity: index(local!c, local!k_qty, null), assetClass: index(local!c, local!k_ac, "")),
  local!subLine: joinarray(
    reject(
      a!isNullOrEmpty(_),
      {
        a!defaultValue(index(local!c, local!k_name, ""), ""),
        trim(
          a!defaultValue(index(local!c, local!k_dir, ""), "")
            & if(index(local!qty, "hasQuantity", false), " " & index(local!qty, "display", ""), "")
        ),
        a!defaultValue(index(local!c, local!k_cpty, ""), ""),
        "SO-" & ri!caseId
      }
    ),
    " · "
  ),
  local!draftNote: index(local!draft, "note", null),
  local!conf: index(local!draft, "confirmation", null),
  local!assetClass: tostring(a!defaultValue(index(local!c, local!k_ac, ""), "")),
  local!agentQty: index(local!draft, "agentQuantity", null),
  local!agentQtyNum: tostring(a!defaultValue(index(local!draft, "agentQuantityNum", ""), "")),
  local!draftLines: a!defaultValue(index(local!draft, "noteLines", null), {}),
  local!agentWhy: joinarray(
    a!forEach(items: local!draftLines, expression: if(tostring(index(fv!item, "key", "")) = "WHY", tostring(index(fv!item, "value", "")), "")),
    ""
  ),
  local!agentTerm: joinarray(
    a!forEach(items: local!draftLines, expression: if(tostring(index(fv!item, "key", "")) = "TERM", tostring(index(fv!item, "value", "")), "")),
    ""
  ),
  /* What the analyst has typed. Each opens on the agent's draft. */
  local!bq: a!refreshVariable(value: local!agentQty, refreshOnReferencedVarChange: false),
  local!whyText: a!refreshVariable(value: local!agentWhy, refreshOnReferencedVarChange: false),
  local!termText: a!refreshVariable(value: local!agentTerm, refreshOnReferencedVarChange: false),
  local!reasonText: a!refreshVariable(value: "", refreshOnReferencedVarChange: false),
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
  local!bqValid: and(
    not(a!isNullOrEmpty(local!bq)),
    a!defaultValue(local!bq, 0) >= 1,
    a!defaultValue(local!bq, 0) <= a!defaultValue(local!agentQty, 0)
  ),
  local!qtyLabel: if(local!assetClass = "bond", "Face to borrow", "Shares to borrow"),
  local!qtyMessage: "Enter a whole number from 1 to " & local!agentQtyNum & ".",
  local!approver: trim(
    a!defaultValue(user(loggedInUser(), "firstName"), "") & " " & a!defaultValue(user(loggedInUser(), "lastName"), "")
  ),
  /* Does anything differ from the draft? The note rule says whether the wording
     does; a reason alone is not a change. */
  local!ntCore: rule!SO_stockLoanNoteText(
    agentNote: tostring(a!defaultValue(index(local!draftNote, "body", ""), "")),
    agentQuantity: local!agentQty,
    assetClass: local!assetClass,
    borrowQuantity: if(local!bqValid, local!bq, local!agentQty),
    noteWhy: local!whyText,
    noteTerm: local!termText
  ),
  local!differs: or(
    not(local!bqValid),
    a!defaultValue(local!bq, 0) <> a!defaultValue(local!agentQty, 0),
    a!defaultValue(index(local!ntCore, "wordingChanged", false), false)
  ),
  local!reasonSent: if(local!differs, trim(a!defaultValue(local!reasonText, "")), ""),
  local!anyChange: or(local!differs, trim(a!defaultValue(local!reasonText, "")) <> ""),
  /* The note as it will be sent, the reason's line included. */
  local!nt: rule!SO_stockLoanNoteText(
    agentNote: tostring(a!defaultValue(index(local!draftNote, "body", ""), "")),
    agentQuantity: local!agentQty,
    assetClass: local!assetClass,
    borrowQuantity: if(local!bqValid, local!bq, local!agentQty),
    noteWhy: local!whyText,
    noteTerm: local!termText,
    changeReason: local!reasonSent,
    approverName: local!approver
  ),
  /* The plan as it will be approved: its second line and the subject follow the
     quantity as typed. Nothing changed: the draft, with no second read. */
  local!live: if(
    local!differs,
    rule!SO_planForCase(
      caseId: ri!caseId,
      borrowQuantity: if(local!bqValid, local!bq, null),
      noteWhy: local!whyText,
      noteTerm: local!termText,
      changeReason: local!reasonSent,
      approverName: local!approver,
      light: true
    ),
    local!draft
  ),
  local!liveNote: index(local!live, "note", null),
  a!formLayout(
    titleBar: "Approve the plan",
    contentsWidth: "FULL",
    contents: {
      a!richTextDisplayField(
        labelPosition: "COLLAPSED",
        marginBelow: "STANDARD",
        value: a!richTextItem(text: local!subLine, color: "#6E7885", size: "STANDARD")
      ),
      a!richTextDisplayField(
        showWhen: not(local!hasPlan),
        labelPosition: "COLLAPSED",
        value: a!richTextItem(text: "There is no plan to approve on this case.", color: "#6E7885", size: "STANDARD")
      ),
      a!richTextDisplayField(
        showWhen: local!hasPlan,
        labelPosition: "COLLAPSED",
        marginBelow: "STANDARD",
        value: a!richTextItem(text: "Approving sends the two messages below.", color: "#1B2330", size: "MEDIUM")
      ),
      a!columnsLayout(
        showWhen: local!hasPlan,
        alignVertical: "TOP",
        columns: {
          /* ---- the reply to the seller, read-only ---- */
          a!columnLayout(
            width: "AUTO",
            contents: a!cardLayout(
              style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
              decorativeBarPosition: "TOP", decorativeBarColor: "#2322F0",
              contents: {
                a!richTextDisplayField(
                  labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  value: a!richTextItem(text: index(local!draft, "planLine1", ""), color: "#1B2330", size: "MEDIUM", style: "STRONG")
                ),
                a!richTextDisplayField(
                  labelPosition: "COLLAPSED", marginBelow: "NONE",
                  value: a!richTextItem(text: "SENDS THIS REPLY TO THE SELLER", color: "#6E7885", size: "SMALL", style: "STRONG")
                ),
                a!tagField(
                  labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  tags: {
                    a!tagItem(text: "External", backgroundColor: "#F2EEE6", textColor: "#5F5647"),
                    a!tagItem(text: "Standard reply", backgroundColor: "#ECEFF3", textColor: "#4A5462")
                  }
                ),
                a!sideBySideLayout(
                  alignVertical: "TOP", marginBelow: "NONE",
                  items: {
                    a!sideBySideItem(width: "1X", item: a!richTextDisplayField(labelPosition: "COLLAPSED", value: a!richTextItem(text: "To", color: "#6E7885", size: "STANDARD"))),
                    a!sideBySideItem(width: "5X", item: a!richTextDisplayField(labelPosition: "COLLAPSED", value: a!richTextItem(text: index(local!conf, "toName", ""), color: "#1B2330", size: "STANDARD", style: "STRONG")))
                  }
                ),
                a!sideBySideLayout(
                  alignVertical: "TOP", marginBelow: "STANDARD",
                  items: {
                    a!sideBySideItem(width: "1X", item: a!richTextDisplayField(labelPosition: "COLLAPSED", value: a!richTextItem(text: "Subject", color: "#6E7885", size: "STANDARD"))),
                    a!sideBySideItem(width: "5X", item: a!richTextDisplayField(labelPosition: "COLLAPSED", value: a!richTextItem(text: index(local!conf, "subject", ""), color: "#1B2330", size: "STANDARD", style: "STRONG")))
                  }
                ),
                a!cardLayout(
                  style: "#FFFFFF", showBorder: true, borderColor: "#D9DEE5", padding: "STANDARD", shape: "SEMI_ROUNDED",
                  contents: a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    value: a!richTextItem(text: index(local!conf, "body", ""), color: "#1B2330", size: "STANDARD")
                  )
                )
              }
            )
          ),
          /* ---- the request to Stock Loan Desk, which the analyst can change ---- */
          a!columnLayout(
            width: "AUTO",
            contents: a!cardLayout(
              style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
              decorativeBarPosition: "TOP", decorativeBarColor: "#2322F0",
              contents: {
                /* (1) the plan's second line, following the quantity as typed */
                a!richTextDisplayField(
                  labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  value: a!richTextItem(text: index(local!live, "planLine2", ""), color: "#1B2330", size: "MEDIUM", style: "STRONG")
                ),
                /* (2) how much to borrow */
                a!integerField(
                  label: local!qtyLabel,
                  labelPosition: "ABOVE",
                  value: local!bq,
                  saveInto: local!bq,
                  required: true,
                  requiredMessage: local!qtyMessage,
                  validations: if(and(not(a!isNullOrEmpty(local!bq)), not(local!bqValid)), local!qtyMessage, null),
                  marginBelow: "EVEN_LESS"
                ),
                a!richTextDisplayField(
                  labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  value: {
                    a!richTextItem(text: "The agent proposed " & local!agentQtyNum & ".", color: "#6E7885", size: "SMALL"),
                    a!richTextItem(showWhen: local!anyChange, text: "   ", size: "SMALL"),
                    a!richTextItem(
                      showWhen: local!anyChange,
                      text: "Reset to the agent's draft",
                      size: "SMALL",
                      link: a!dynamicLink(
                        saveInto: {
                          a!save(local!bq, local!agentQty),
                          a!save(local!whyText, local!agentWhy),
                          a!save(local!termText, local!agentTerm),
                          a!save(local!reasonText, ""),
                          a!save(local!editWording, false)
                        }
                      )
                    )
                  }
                ),
                /* (3) what it sends */
                a!richTextDisplayField(
                  labelPosition: "COLLAPSED", marginBelow: "NONE",
                  value: a!richTextItem(text: "SENDS THIS REQUEST TO STOCK LOAN", color: "#6E7885", size: "SMALL", style: "STRONG")
                ),
                a!sideBySideLayout(
                  alignVertical: "MIDDLE", marginBelow: "STANDARD",
                  items: {
                    a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
                      labelPosition: "COLLAPSED", marginBelow: "NONE",
                      tags: {
                        a!tagItem(text: "Internal", backgroundColor: "#ECEFF3", textColor: "#4A5462"),
                        a!tagItem(text: "AI", backgroundColor: "#E7F0F6", textColor: "#3E7396")
                      }
                    )),
                    a!sideBySideItem(item: a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: "Drafted by " & cons!SO_AGENT_DISPLAY_NAME & " · you can edit it", color: "#6E7885", size: "SMALL")
                    ))
                  }
                ),
                /* (4) To and Subject; the subject follows the quantity */
                a!sideBySideLayout(
                  alignVertical: "TOP", marginBelow: "NONE",
                  items: {
                    a!sideBySideItem(width: "1X", item: a!richTextDisplayField(labelPosition: "COLLAPSED", value: a!richTextItem(text: "To", color: "#6E7885", size: "STANDARD"))),
                    a!sideBySideItem(width: "5X", item: a!richTextDisplayField(labelPosition: "COLLAPSED", value: a!richTextItem(text: index(local!draftNote, "toName", ""), color: "#1B2330", size: "STANDARD", style: "STRONG")))
                  }
                ),
                a!sideBySideLayout(
                  alignVertical: "TOP", marginBelow: "STANDARD",
                  items: {
                    a!sideBySideItem(width: "1X", item: a!richTextDisplayField(labelPosition: "COLLAPSED", value: a!richTextItem(text: "Subject", color: "#6E7885", size: "STANDARD"))),
                    a!sideBySideItem(width: "5X", item: a!richTextDisplayField(labelPosition: "COLLAPSED", value: a!richTextItem(text: index(local!liveNote, "subject", ""), color: "#1B2330", size: "STANDARD", style: "STRONG")))
                  }
                ),
                /* (5) the note's lines, from SO_stockLoanNoteText. prompts/040:
                   Why and Term are plain text, drawn as Borrow and Needed by
                   are, until "Edit the wording" under the card is pressed;
                   then both are paragraph fields, tall enough that their
                   words do not scroll inside the box. */
                a!cardLayout(
                  style: "#FFFFFF", showBorder: true, borderColor: "#D9DEE5", padding: "STANDARD", shape: "SEMI_ROUNDED",
                  marginBelow: if(and(local!canEditWording, not(local!editWording)), "LESS", "STANDARD"),
                  contents: a!forEach(
                    items: a!defaultValue(index(local!nt, "lines", null), {}),
                    expression: a!localVariables(
                      local!key: tostring(index(fv!item, "key", "")),
                      local!lbl: tostring(index(fv!item, "label", "")),
                      if(
                        and(local!editWording, a!defaultValue(index(fv!item, "editable", false), false), contains({"WHY", "TERM"}, local!key)),
                        a!sideBySideLayout(
                          alignVertical: "TOP", marginBelow: "LESS",
                          items: {
                            a!sideBySideItem(width: "1X", item: a!richTextDisplayField(
                              labelPosition: "COLLAPSED",
                              value: a!richTextItem(text: local!lbl, color: "#6E7885", size: "STANDARD")
                            )),
                            a!sideBySideItem(width: "4X", item: a!paragraphField(
                              label: local!lbl,
                              labelPosition: "COLLAPSED",
                              value: if(local!key = "WHY", local!whyText, local!termText),
                              saveInto: {
                                a!save(local!whyText, if(local!key = "WHY", save!value, local!whyText)),
                                a!save(local!termText, if(local!key = "TERM", save!value, local!termText))
                              },
                              required: true,
                              height: "MEDIUM",
                              characterLimit: 1000,
                              showCharacterCount: false,
                              marginBelow: "NONE"
                            ))
                          }
                        ),
                        if(
                          local!lbl = "",
                          a!richTextDisplayField(
                            labelPosition: "COLLAPSED", marginBelow: "LESS",
                            value: a!richTextItem(text: tostring(index(fv!item, "value", "")), color: "#1B2330", size: "STANDARD")
                          ),
                          a!sideBySideLayout(
                            alignVertical: "TOP", marginBelow: "LESS",
                            items: {
                              a!sideBySideItem(width: "1X", item: a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                value: a!richTextItem(text: local!lbl, color: "#6E7885", size: "STANDARD")
                              )),
                              a!sideBySideItem(width: "4X", item: a!richTextDisplayField(
                                labelPosition: "COLLAPSED",
                                value: a!richTextItem(text: tostring(index(fv!item, "value", "")), color: "#1B2330", size: "STANDARD")
                              ))
                            }
                          )
                        )
                      )
                    )
                  )
                ),
                a!richTextDisplayField(
                  showWhen: and(local!canEditWording, not(local!editWording)),
                  labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  value: a!richTextItem(
                    text: "Edit the wording",
                    size: "SMALL",
                    link: a!dynamicLink(saveInto: a!save(local!editWording, true))
                  )
                ),
                /* (6) the reason, once anything differs from the draft */
                a!textField(
                  showWhen: local!differs,
                  label: "Why you changed it",
                  labelPosition: "ABOVE",
                  instructions: "Goes to Stock Loan Desk and into the audit trail.",
                  value: local!reasonText,
                  saveInto: local!reasonText,
                  required: true,
                  characterLimit: 500,
                  showCharacterCount: false,
                  marginBelow: "NONE"
                )
              }
            )
          )
        }
      )
    },
    buttons: a!buttonLayout(
      primaryButtons: a!buttonWidget(
        label: "Approve and send both",
        submit: true,
        style: "SOLID",
        disabled: not(local!hasPlan),
        /* A value the analyst did not change is sent empty. */
        saveInto: {
          a!save(ri!borrowQuantity, if(and(local!bqValid, a!defaultValue(local!bq, 0) <> a!defaultValue(local!agentQty, 0)), local!bq, null)),
          a!save(ri!noteWhy, if(a!defaultValue(local!whyText, "") = local!agentWhy, null, local!whyText)),
          a!save(ri!noteTerm, if(a!defaultValue(local!termText, "") = local!agentTerm, null, local!termText)),
          a!save(ri!changeReason, if(local!reasonSent = "", null, local!reasonSent))
        }
      )
    )
  )
)
