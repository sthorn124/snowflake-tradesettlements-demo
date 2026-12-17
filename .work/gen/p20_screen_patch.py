#!/usr/bin/env python3
"""prompts/020 Part 2 and Part 3 (screen half): write SO_caseDetail from version 25.

Reads .work/p17/SO_caseDetail.sail (version 25, as deployed) and writes the
patched source to the path given (default .work/p20/SO_caseDetail.sail).
Every replacement must match exactly once, or the script stops.
"""
import sys, pathlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = ROOT / ".work/p17/SO_caseDetail.sail"
OUT = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / ".work/p20/SO_caseDetail.sail"
s = SRC.read_text()

FAIL = "'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason'"
MSG = "'recordType!{b6398ba8-04e3-46c6-8cd1-45f5733920f0}SO Case Message.fields.{32b22b05-6a06-405d-afff-fc1f708d568f}sentOn'"

def rep(old, new):
    global s
    n = s.count(old)
    if n != 1:
        sys.exit(f"expected 1 match, found {n}: {old[:90]!r}")
    s = s.replace(old, new)

# 1. The penalty follows the asset class; the usual days late and the expected penalty.
rep("""  local!pen: rule!SO_penaltyAccrual(value: local!notional, currency: local!ccy),
""", """  local!pen: rule!SO_penaltyAccrual(value: local!notional, currency: local!ccy, assetClass: local!ac),
  /* ---- what a fail costs (prompts/020) ----
     The days this counterparty's fails for this fail reason have usually run
     late, read live from settlement history (SO_usualDaysLate; the book's
     average for the reason when the counterparty has fewer than five), and the
     daily accrual over those days. The same figure is the Resolution card's
     "Penalties avoided (est.)". */
  local!usual: if(
    not(local!found),
    null,
    rule!SO_usualDaysLate(
      counterpartyId: index(local!c, local!dr_case_trade_counterpartyId, null),
      failReason: index(local!c, """ + FAIL + """, null),
      dataMode: local!dataMode
    )
  ),
  local!usualDays: index(local!usual, "days", null),
  local!expPen: if(
    a!isNullOrEmpty(local!usualDays),
    null,
    rule!SO_penaltyAccrual(value: local!notional, currency: local!ccy, assetClass: local!ac, days: local!usualDays)
  ),
  local!expPenText: index(local!expPen, "totalDisplay", null),
  local!expPenHasRate: a!defaultValue(index(local!expPen, "hasRate", false), false),
""")

# 2. Rider: lag minutes rounded, not floored (1.15h reads 1h 09m, 1.2h reads 1h 12m).
rep("""  local!lagText: if(
    a!isNullOrEmpty(index(local!c, local!dr_case_trade_brokerConfirmationLagHrs, null)),
    "—",
    floor(local!lag) & "h " & text(floor((local!lag - floor(local!lag)) * 60), "00") & "m"
  ),""", """  /* Minutes are ROUNDED from the whole lag, then split (TODO rider, prompts/020):
     floor((1.15 - 1) * 60) read 1h 08m, because 1.15 is not exact in binary. */
  local!lagMins: tointeger(round(local!lag * 60, 0)),
  local!lagText: if(
    a!isNullOrEmpty(index(local!c, local!dr_case_trade_brokerConfirmationLagHrs, null)),
    "—",
    floor(local!lagMins / 60) & "h " & text(mod(local!lagMins, 60), "00") & "m"
  ),""")

# 3. Rider: on a resolved case the header's lag is plain ink whatever the clock.
rep("""rule!SO_railFact(key: "Broker confirmation lag", val: local!lagText, warn: not(a!defaultValue(local!lagFits, true)), sub: "", showWhen: true)""",
    """rule!SO_railFact(key: "Broker confirmation lag", val: local!lagText, warn: and(not(local!isResolved), not(a!defaultValue(local!lagFits, true))), sub: "", showWhen: true)""")

# 4. The plan reads the usual days the screen already has; Stock Loan Desk's reply.
rep("""    rule!SO_planForCase(caseId: ri!caseId, dataMode: local!dataMode),""",
    """    rule!SO_planForCase(caseId: ri!caseId, dataMode: local!dataMode, usual: local!usual),""")
rep("""    items: { "STOCK_LOAN_NOTE", "SELLER_REPLY" },""", """    items: { "STOCK_LOAN_NOTE", "SELLER_REPLY", "STOCK_LOAN_REPLY" },""")
rep("""  local!reply: index(local!msgOfKind, 2, null),
""", """  local!reply: index(local!msgOfKind, 2, null),
  /* Stock Loan Desk's reply (prompts/020): SO_approvePlanCase writes it about a
     minute after the approval. Until it is there the plan reads "Awaiting
     Stock Loan Desk."; it is also an Activity entry, received, as the
     seller's is. */
  local!slReply: index(local!msgOfKind, 3, null),
  local!slConfirmed: not(a!isNullOrEmpty(local!slReply)),
  local!slAt: if(local!slConfirmed, index(local!slReply, """ + MSG + """, null), null),
""")

# 5. Exposure if fail: "Expected penalty" in place of the five-day figure, and the seller's total at the foot.
rep("""                  a!columnLayout(contents: rule!SO_railFact(
                    key: "Five-day fail cost", val: index(local!pen, "fiveDayDisplay", "—"), sub: "excl. funding", warn: false, showWhen: true)),""",
"""                  /* EXPECTED PENALTY (prompts/020): the daily accrual times the
                     days this counterparty's fails for this reason have usually
                     run late, in the daily figure's colour; the basis under it. */
                  a!columnLayout(contents: a!richTextDisplayField(
                    labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                    tooltip: "Daily accrual times the days this counterparty's fails for this reason have run late, read live from "
                      & local!platTrade & "'s settlement history. An estimate; funding cost is not included.",
                    value: {
                      a!richTextItem(text: "Expected penalty", color: "#6E7885", size: "SMALL"),
                      char(10),
                      a!richTextItem(
                        text: a!defaultValue(local!expPenText, "—"),
                        color: if(local!penOurs, "#96590A", "#1B2330"),
                        style: "STRONG", size: "STANDARD"
                      ),
                      a!richTextItem(
                        showWhen: and(local!expPenHasRate, not(a!isNullOrEmpty(index(local!usual, "line", null)))),
                        text: char(10) & index(local!usual, "line", ""),
                        color: "#6E7885", size: "SMALL"
                      )
                    }
                  )),""")
rep("""                        color: if(local!onward = 0, "#17715B", "#B3261E"),
                        style: "STRONG", size: "STANDARD"
                      )
                    }
                  ))
                })
              }
            ),""", """                        color: if(local!onward = 0, "#17715B", "#B3261E"),
                        style: "STRONG", size: "STANDARD"
                      )
                    }
                  ))
                }),
                /* What this counterparty's past fails for this reason cost
                   (prompts/020), only when the figure is its own. */
                a!richTextDisplayField(
                  showWhen: and(
                    index(local!usual, "basis", "") = "COUNTERPARTY",
                    not(a!isNullOrEmpty(index(local!usual, "totalUsd", null)))
                  ),
                  labelPosition: "COLLAPSED", marginBelow: "NONE",
                  value: a!localVariables(
                    /* a name ending in s takes the apostrophe alone: "Delta Securities'" */
                    local!who: a!defaultValue(index(local!c, local!dr_case_counterparty_name, null), "This counterparty"),
                    a!richTextItem(
                      text: local!who & if(right(local!who, 1) = "s", "' ", "'s ")
                        & text(index(local!usual, "count", 0), "#,##0") & " past fails for this reason accrued about "
                        & rule!SO_fmtMoney(amount: index(local!usual, "totalUsd", null), currency: "USD eq.", compact: true)
                        & " in penalties.",
                      color: "#454F5C", size: "SMALL"
                    )
                  )
                )
              }
            ),""")

# 6. Resolution card: penalties avoided, after "Against cutoff".
rep("""                    a!richTextItem(
                      text: local!resTimingText,
                      color: if(local!resSecs >= 0, "#17715B", "#B3261E"),
                      style: "STRONG", size: "STANDARD"
                    )
                  }
                )
              )
            }
          ),""", """                    a!richTextItem(
                      text: local!resTimingText,
                      color: if(local!resSecs >= 0, "#17715B", "#B3261E"),
                      style: "STRONG", size: "STANDARD"
                    )
                  }
                )
              ),
              /* PENALTIES AVOIDED (prompts/020): the case's expected penalty,
                 as the Exposure card computes it. Left out when there is none. */
              a!columnLayout(
                showWhen: and(local!expPenHasRate, not(a!isNullOrEmpty(local!expPenText))),
                contents: a!richTextDisplayField(
                  labelPosition: "COLLAPSED", marginBelow: "STANDARD",
                  value: {
                    a!richTextItem(text: "Penalties avoided (est.)", color: "#6E7885", size: "SMALL"),
                    char(10),
                    a!richTextItem(text: local!expPenText, color: "#1B2330", style: "STRONG", size: "STANDARD"),
                    a!richTextItem(
                      showWhen: not(a!isNullOrEmpty(index(local!usual, "line", null))),
                      text: char(10) & index(local!usual, "line", ""),
                      color: "#6E7885", size: "SMALL"
                    )
                  }
                )
              )
            }
          ),""")

# 7. What it protects, under the plan's two lines.
rep("""                /* THE APPROVE PLAN ACTION as a button, while the action is""", """                /* WHAT IT PROTECTS (prompts/020): our first onward delivery and
                   the penalty that would be ours, in SO_planForCase's words. */
                a!sideBySideLayout(
                  showWhen: and(local!hasPlan, not(a!isNullOrEmpty(index(local!plan, "protectLine1", null)))),
                  alignVertical: "TOP", marginBelow: "LESS",
                  items: {
                    a!sideBySideItem(width: "1X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: a!richTextItem(text: "What it protects", color: "#6E7885", size: "STANDARD"))),
                    a!sideBySideItem(width: "4X", item: a!richTextDisplayField(labelPosition: "COLLAPSED",
                      value: {
                        a!richTextItem(text: index(local!plan, "protectLine1", ""), color: "#1B2330", size: "STANDARD"),
                        a!richTextItem(
                          showWhen: not(a!isNullOrEmpty(index(local!plan, "protectLine2", null))),
                          text: char(10) & index(local!plan, "protectLine2", ""),
                          color: "#1B2330", size: "STANDARD"
                        )
                      }))
                  }
                ),
                /* THE APPROVE PLAN ACTION as a button, while the action is""")

# 8. Under "Approved by": Stock Loan Desk's confirmation and the cost of the borrow.
rep("""                        a!richTextItem(
                          showWhen: not(a!isNullOrEmpty(local!approvedAt)),
                          text: " · " & text(local!approvedAt, "d mmm hh:mm"),
                          color: "#6E7885", size: "STANDARD"
                        )
                      }))""", """                        a!richTextItem(
                          showWhen: not(a!isNullOrEmpty(local!approvedAt)),
                          text: " · " & text(local!approvedAt, "d mmm hh:mm"),
                          color: "#6E7885", size: "STANDARD"
                        ),
                        a!richTextItem(
                          showWhen: not(local!slConfirmed),
                          text: char(10) & "Awaiting Stock Loan Desk.",
                          color: "#6E7885", size: "STANDARD"
                        ),
                        a!richTextItem(showWhen: local!slConfirmed, text: char(10)),
                        a!richTextIcon(showWhen: local!slConfirmed, icon: "check-circle", color: "#17715B"),
                        a!richTextItem(
                          showWhen: local!slConfirmed,
                          text: " Stock Loan Desk confirmed the borrow",
                          color: "#17715B", size: "STANDARD", style: "STRONG"
                        ),
                        a!richTextItem(
                          showWhen: and(local!slConfirmed, not(a!isNullOrEmpty(local!slAt))),
                          text: " · " & text(local!slAt, "d mmm hh:mm"),
                          color: "#6E7885", size: "STANDARD"
                        ),
                        a!richTextItem(
                          showWhen: and(local!slConfirmed, not(a!isNullOrEmpty(index(local!plan, "borrowCostLine", null)))),
                          text: char(10) & index(local!plan, "borrowCostLine", ""),
                          color: "#1B2330", size: "STANDARD"
                        )
                      }))""")

# 9. The Appian logo before "Appian agent", through cons!SO_APPIAN_LOGO; words kept.
LOGO = """a!richTextImage(
                showWhen: a!defaultValue(cons!SO_MARK_USE_LOGO, false),
                image: a!documentImage(document: cons!SO_APPIAN_LOGO, altText: "Appian", caption: "Appian")
              ),
              a!richTextItem(showWhen: a!defaultValue(cons!SO_MARK_USE_LOGO, false), text: " "),
              """
rep("""            value: {
              a!richTextItem(text: "Appian agent", color: "#1B2330", size: "STANDARD", style: "STRONG"),
              a!richTextItem(text: "   Not yet scored",""", """            value: {
              """ + LOGO + """a!richTextItem(text: "Appian agent", color: "#1B2330", size: "STANDARD", style: "STRONG"),
              a!richTextItem(text: "   Not yet scored",""")
rep("""                value: a!richTextItem(text: "Appian agent", color: "#1B2330", size: "STANDARD", style: "STRONG")
              )),""", """                value: {
                  """ + LOGO.replace("\n              ", "\n                  ") + """a!richTextItem(text: "Appian agent", color: "#1B2330", size: "STANDARD", style: "STRONG")
                }
              )),""")

# 0. Header note.
rep(""" * variables (refreshAfter RECORD_ACTION), so the page shows an approval
 * without a manual refresh. The "Predicted reason" tooltip names no platform:
 * the value is the case's own fail reason.
 */""", """ * variables (refreshAfter RECORD_ACTION), so the page shows an approval
 * without a manual refresh. The "Predicted reason" tooltip names no platform:
 * the value is the case's own fail reason.
 *
 * WHAT A FAIL COSTS (prompts/020, 2026-12-17). The daily accrual follows the
 * asset class (SO_penaltyRateBp through SO_penaltyAccrual). "Expected penalty"
 * on the Exposure card is that accrual times the days this counterparty's fails
 * for this fail reason have usually run late (SO_usualDaysLate, live from
 * settlement history; the book's average for the reason under five fails), with
 * the counterparty's own past total at the card's foot. A resolved case shows
 * the same figure as "Penalties avoided (est.)". On a plan, "What it protects"
 * (SO_planForCase) and, once approved, "Awaiting Stock Loan Desk." until the
 * desk's reply (STOCK_LOAN_REPLY) arrives, then the confirmation and the cost
 * of the borrow. The Appian logo (cons!SO_APPIAN_LOGO) sits before "Appian
 * agent". Lag minutes are rounded, and a resolved case's lag is plain ink.
 */""")

OUT.parent.mkdir(parents=True, exist_ok=True)
OUT.write_text(s)
print(f"wrote {OUT} ({len(s):,} bytes)")
