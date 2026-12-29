/*
 * SO_approvePlanCaseForm — start form of SO_approvePlanCase, the Approve Plan
 * related action on SO Settlement Case (prompts/017, 2026-12-16; laid out again
 * by prompts/027, 2026-12-18, from mockups/approve_plan_form.html frame B).
 *
 * EACH CARD IS ONE THING THE ANALYST APPROVES AND THE ONE MESSAGE IT SENDS.
 * Card 1 is the plan's first line and the reply to the seller; card 2 the
 * second line and the request to Stock Loan Desk. Every word of both messages
 * is SO_planForCase's, exactly what SO_approvePlanCase sends: this form only
 * lays them out. The note's lines ("Borrow: …", "Why: …") show as label and
 * value, split at the first ": "; a line with no such label shows whole.
 * Everything here is read-only; nothing typed here is sent.
 *
 * A case with no plan (none stored, or the plan was approved in another tab)
 * shows one line and a disabled button; SO_approvePlanCase checks again before
 * it writes.
 */
a!localVariables(
  local!plan: rule!SO_planForCase(caseId: ri!caseId),
  local!hasPlan: not(a!isNullOrEmpty(local!plan)),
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
  local!note: index(local!plan, "note", null),
  local!conf: index(local!plan, "confirmation", null),
  local!noteLines: reject(
    a!isNullOrEmpty(_),
    a!forEach_26r10(items: split(a!defaultValue(index(local!note, "body", ""), ""), char(10)), expression: trim(fv!item))
  ),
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
        value: a!richTextItem(text: "Approving does two things. Each one sends one message.", color: "#1B2330", size: "MEDIUM")
      ),
      a!columnsLayout(
        showWhen: local!hasPlan,
        alignVertical: "TOP",
        columns: {
          /* ---- 1 · the reply to the seller ---- */
          a!columnLayout(
            width: "AUTO",
            contents: a!cardLayout(
              style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
              decorativeBarPosition: "TOP", decorativeBarColor: "#2322F0",
              contents: {
                a!sideBySideLayout(
                  alignVertical: "TOP", marginBelow: "STANDARD",
                  items: {
                    a!sideBySideItem(width: "MINIMIZE", item: a!stampField(
                      labelPosition: "COLLAPSED", text: "1", size: "TINY",
                      backgroundColor: "#2322F0", contentColor: "#FFFFFF"
                    )),
                    a!sideBySideItem(item: a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: index(local!plan, "planLine1", ""), color: "#1B2330", size: "MEDIUM", style: "STRONG")
                    ))
                  }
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
          /* ---- 2 · the request to Stock Loan Desk ---- */
          a!columnLayout(
            width: "AUTO",
            contents: a!cardLayout(
              style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
              decorativeBarPosition: "TOP", decorativeBarColor: "#2322F0",
              contents: {
                a!sideBySideLayout(
                  alignVertical: "TOP", marginBelow: "STANDARD",
                  items: {
                    a!sideBySideItem(width: "MINIMIZE", item: a!stampField(
                      labelPosition: "COLLAPSED", text: "2", size: "TINY",
                      backgroundColor: "#2322F0", contentColor: "#FFFFFF"
                    )),
                    a!sideBySideItem(item: a!richTextDisplayField(
                      labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: index(local!plan, "planLine2", ""), color: "#1B2330", size: "MEDIUM", style: "STRONG")
                    ))
                  }
                ),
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
                      value: a!richTextItem(text: "Drafted by " & cons!SO_AGENT_DISPLAY_NAME, color: "#6E7885", size: "SMALL")
                    ))
                  }
                ),
                a!sideBySideLayout(
                  alignVertical: "TOP", marginBelow: "NONE",
                  items: {
                    a!sideBySideItem(width: "1X", item: a!richTextDisplayField(labelPosition: "COLLAPSED", value: a!richTextItem(text: "To", color: "#6E7885", size: "STANDARD"))),
                    a!sideBySideItem(width: "5X", item: a!richTextDisplayField(labelPosition: "COLLAPSED", value: a!richTextItem(text: index(local!note, "toName", ""), color: "#1B2330", size: "STANDARD", style: "STRONG")))
                  }
                ),
                a!sideBySideLayout(
                  alignVertical: "TOP", marginBelow: "STANDARD",
                  items: {
                    a!sideBySideItem(width: "1X", item: a!richTextDisplayField(labelPosition: "COLLAPSED", value: a!richTextItem(text: "Subject", color: "#6E7885", size: "STANDARD"))),
                    a!sideBySideItem(width: "5X", item: a!richTextDisplayField(labelPosition: "COLLAPSED", value: a!richTextItem(text: index(local!note, "subject", ""), color: "#1B2330", size: "STANDARD", style: "STRONG")))
                  }
                ),
                a!cardLayout(
                  style: "#FFFFFF", showBorder: true, borderColor: "#D9DEE5", padding: "STANDARD", shape: "SEMI_ROUNDED",
                  contents: a!forEach_26r10(
                    items: local!noteLines,
                    expression: a!localVariables(
                      local!cut: find(": ", fv!item),
                      if(
                        local!cut > 1,
                        a!sideBySideLayout(
                          alignVertical: "TOP", marginBelow: "LESS",
                          items: {
                            a!sideBySideItem(width: "1X", item: a!richTextDisplayField(
                              labelPosition: "COLLAPSED",
                              value: a!richTextItem(text: left(fv!item, local!cut - 1), color: "#6E7885", size: "STANDARD")
                            )),
                            a!sideBySideItem(width: "4X", item: a!richTextDisplayField(
                              labelPosition: "COLLAPSED",
                              value: a!richTextItem(text: mid(fv!item, local!cut + 2, len(fv!item)), color: "#1B2330", size: "STANDARD")
                            ))
                          }
                        ),
                        a!richTextDisplayField(
                          labelPosition: "COLLAPSED", marginBelow: "LESS",
                          value: a!richTextItem(text: fv!item, color: "#1B2330", size: "STANDARD")
                        )
                      )
                    )
                  )
                )
              }
            )
          )
        }
      ),
      a!richTextDisplayField(
        showWhen: local!hasPlan,
        labelPosition: "COLLAPSED",
        marginAbove: "STANDARD",
        value: a!richTextItem(
          text: "Both are sent when you approve and logged under your name. The case closes itself when Stock Loan Desk confirms the borrow.",
          color: "#6E7885", size: "STANDARD"
        )
      )
    },
    buttons: a!buttonLayout(
      primaryButtons: a!buttonWidget(label: "Approve and send both", submit: true, style: "SOLID", disabled: not(local!hasPlan))
    )
  )
)
