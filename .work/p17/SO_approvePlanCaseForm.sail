/*
 * SO_approvePlanCaseForm — start form of SO_approvePlanCase, the Approve Plan
 * related action on SO Settlement Case (prompts/017, 2026-12-16).
 *
 * In the pattern of the four action forms (Record Disposition, Assign, Escalate,
 * Add Comment): title bar, the case as they show it, one submit button. Everything
 * on it is read-only: the analyst approves the plan as SO_planForCase words it,
 * and the process sends exactly these two messages. Nothing typed here is sent.
 *
 * A case with no plan (none stored, or the plan was approved in another tab)
 * shows one line and no button that can submit; SO_approvePlanCase checks again
 * before it writes.
 */
a!localVariables(
  local!plan: rule!SO_planForCase(caseId: ri!caseId),
  local!hasPlan: not(a!isNullOrEmpty(local!plan)),
  a!formLayout(
    titleBar: "Approve Plan",
    contents: {
      a!textField(label: "Case", value: "SO-" & ri!caseId, readOnly: true),
      a!richTextDisplayField(
        showWhen: not(local!hasPlan),
        labelPosition: "COLLAPSED",
        value: a!richTextItem(text: "There is no plan to approve on this case.", color: "#6E7885", size: "STANDARD")
      ),
      a!richTextDisplayField(
        showWhen: local!hasPlan,
        label: "On approval",
        value: {
          a!richTextItem(text: index(local!plan, "planLine1", ""), color: "#1B2330", size: "STANDARD"),
          char(10),
          a!richTextItem(text: index(local!plan, "planLine2", ""), color: "#1B2330", size: "STANDARD")
        }
      ),
      a!richTextDisplayField(
        showWhen: local!hasPlan,
        labelPosition: "COLLAPSED",
        marginAbove: "STANDARD",
        marginBelow: "NONE",
        value: a!richTextItem(text: "To " & index(index(local!plan, "note", null), "toName", ""), color: "#1B2330", size: "STANDARD", style: "STRONG")
      ),
      a!sideBySideLayout(
        showWhen: local!hasPlan,
        alignVertical: "MIDDLE",
        marginBelow: "LESS",
        items: {
          a!sideBySideItem(width: "MINIMIZE", item: a!tagField(
            labelPosition: "COLLAPSED", marginBelow: "NONE",
            tags: a!tagItem(text: "AI", backgroundColor: "#E7F0F6", textColor: "#3E7396")
          )),
          a!sideBySideItem(item: a!richTextDisplayField(
            labelPosition: "COLLAPSED",
            value: a!richTextItem(text: "Drafted by SO Triage Agent", color: "#6E7885", size: "SMALL")
          ))
        }
      ),
      a!cardLayout(
        showWhen: local!hasPlan,
        style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED", marginBelow: "STANDARD",
        contents: a!richTextDisplayField(
          labelPosition: "COLLAPSED",
          value: {
            a!richTextItem(text: "Subject: " & index(index(local!plan, "note", null), "subject", ""), color: "#1B2330", size: "STANDARD", style: "STRONG"),
            char(10), char(10),
            a!richTextItem(text: index(index(local!plan, "note", null), "body", ""), color: "#1B2330", size: "STANDARD")
          }
        )
      ),
      a!richTextDisplayField(
        showWhen: local!hasPlan,
        labelPosition: "COLLAPSED",
        marginBelow: "LESS",
        value: a!richTextItem(text: "To " & index(index(local!plan, "confirmation", null), "toName", ""), color: "#1B2330", size: "STANDARD", style: "STRONG")
      ),
      a!cardLayout(
        showWhen: local!hasPlan,
        style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
        contents: a!richTextDisplayField(
          labelPosition: "COLLAPSED",
          value: {
            a!richTextItem(text: "Subject: " & index(index(local!plan, "confirmation", null), "subject", ""), color: "#1B2330", size: "STANDARD", style: "STRONG"),
            char(10), char(10),
            a!richTextItem(text: index(index(local!plan, "confirmation", null), "body", ""), color: "#1B2330", size: "STANDARD")
          }
        )
      )
    },
    buttons: a!buttonLayout(
      primaryButtons: a!buttonWidget(label: "Approve and send", submit: true, style: "SOLID", disabled: not(local!hasPlan))
    )
  )
)
