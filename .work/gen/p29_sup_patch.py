#!/usr/bin/env python3
"""prompts/029: the Supervisor page's "Predicted fails prevented" card and the "$"
on the Penalties avoided card.

Reads .work/p28/SO_supervisorCommand.sail (version 23 as deployed; equal byte for
byte to NY's version 23 at the start of session 22) and writes
.work/p29/SO_supervisorCommand.sail (version 24).

  Part 2  a white card under the green card, in the outcomes row's left column:
          label, the green card's tooltip count (local!avoidedCount), a bar of 32
          glyphs green to round(32 x count / local!st30Total) and red after, one
          line; the rest in its tooltip. Hidden with no case closed in the window.
  Part 3  the green card: "$214.3K" with no " USD eq." beside it; the label ends
          " · USD EQ."; the line "53% of the ~$403.8K this book loses to fails in
          a month" without its "· N cases closed on time" clause. Tooltip and the
          withheld-yearly-figure line unchanged.

Check 3 of the prompt found a resolved case below High (SO-50, Medium), so the
tooltip's last sentence ("A case opens when ...") is left out.

Every replacement must match exactly once, or the script stops.
"""
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = ROOT / ".work/p28/SO_supervisorCommand.sail"
OUT = ROOT / ".work/p29/SO_supervisorCommand.sail"

s = SRC.read_text()


def rep(old, new):
    global s
    n = s.count(old)
    if n != 1:
        sys.exit(f"expected one match, found {n}: {old[:80]!r}")
    s = s.replace(old, new)


# ---- header note -------------------------------------------------------------
rep(
    """ * DATA MODE (prompts/011, 2026-12-12):""",
    """ * PROMPTS/029 (2026-12-18): a "Predicted fails prevented" card under the
 * penalties card, in the outcomes row's left column (one number, a bar, one
 * line; the rest in its tooltip), and "$" on the penalties card's two money
 * figures. No other figure on the page takes a "$".
 *
 * DATA MODE (prompts/011, 2026-12-12):""",
)

# ---- locals: the late rows, for the new card's tooltip, and its bar ----------
rep(
    """  local!st30Pct: if(local!st30Total = 0, 0, tointeger(round(100 * local!st30Count /_26r9 local!st30Total, 0))),""",
    """  local!st30Pct: if(local!st30Total = 0, 0, tointeger(round(100 * local!st30Count /_26r9 local!st30Total, 0))),
  /* PREDICTED FAILS PREVENTED (prompts/029). The number is the count the
     penalties card's tooltip states (local!avoidedCount), out of every case
     closed in the window (local!st30Total, the straight-through card's B). The
     30-day rows that settled late, from the same rule, feed only the card's
     tooltip. */
  local!preventedFill: if(local!st30Total = 0, 0,
    tointeger(round(32 * local!avoidedCount /_26r9 local!st30Total, 0))),
  local!lateCount: a!defaultValue(index(local!recentAvoided, "lateCount", 0), 0),
  local!lateDaysAvg: index(local!recentAvoided, "lateDaysAvg", null),
  local!lateAccruedUsd: a!defaultValue(index(local!recentAvoided, "lateAccruedUsd", 0), 0),""",
)

# ---- Part 3: the green card --------------------------------------------------
rep(
    """                  a!richTextItem(text: "PENALTIES AVOIDED · LAST " & local!windowDays & " DAYS", color: "#BFE5DA", size: "SMALL", style: "STRONG"),
                  char(10),
                  a!richTextItem(text: rule!SO_fmtMoney(amount: local!avoidedTotalUsd, currency: "", compact: true), color: "#FFFFFF", size: "EXTRA_LARGE", style: "STRONG"),
                  a!richTextItem(text: " USD eq.", color: "#FFFFFF", size: "MEDIUM", style: "STRONG")
                }""",
    """                  /* "$" ON THE NUMBER, the unit in the label (prompts/029). */
                  a!richTextItem(text: "PENALTIES AVOIDED · LAST " & local!windowDays & " DAYS · USD EQ.", color: "#BFE5DA", size: "SMALL", style: "STRONG"),
                  char(10),
                  a!richTextItem(text: "$" & rule!SO_fmtMoney(amount: local!avoidedTotalUsd, currency: "", compact: true), color: "#FFFFFF", size: "EXTRA_LARGE", style: "STRONG")
                }""",
)
rep(
    """                      text: " of the ~" & rule!SO_fmtMoney(amount: local!monthUsd, currency: "", compact: true)
                        & " this book loses to fails in a month · " & local!avoidedCount
                        & if(local!avoidedCount = 1, " case", " cases") & " closed on time",""",
    """                      /* The count of cases closed on time left this line in
                         prompts/029: it is the number of the card below. */
                      text: " of the ~$" & rule!SO_fmtMoney(amount: local!monthUsd, currency: "", compact: true)
                        & " this book loses to fails in a month",""",
)

# ---- Part 2: the new card, under the green card in the same column -----------
GREEN_END = """                    a!richTextItem(text: local!avoidedPct & "%", color: "#FFFFFF", size: "STANDARD", style: "STRONG"),
                    a!richTextItem(
                      /* The count of cases closed on time left this line in
                         prompts/029: it is the number of the card below. */
                      text: " of the ~$" & rule!SO_fmtMoney(amount: local!monthUsd, currency: "", compact: true)
                        & " this book loses to fails in a month",
                      color: "#E4F4EF", size: "STANDARD"
                    )
                  }
                )
              )
            }
          )),"""
rep(
    GREEN_END,
    GREEN_END[: -len("          )),")]
    + """          ),
          /* PREDICTED FAILS PREVENTED (prompts/029): the green card's anatomy,
             the straight-through card's shape and padding. One number, a bar
             and one line; the rest in the tooltip ("too much info for one KPI
             card", Scott, 2026-12-18). No height is set: the two cards in this
             column end where their contents end. */
          a!cardLayout(
            showWhen: local!st30Total > 0,
            marginAbove: "STANDARD",
            padding: "STANDARD", shape: "SEMI_ROUNDED", showBorder: true,
            tooltip: "Cases closed in the last " & local!windowDays & " days. Prevented means the trade settled on its intended date."
              & if(
                or(local!lateCount = 0, a!isNullOrEmpty(local!lateDaysAvg)),
                "",
                " The " & local!lateCount & " that settled late took "
                  & text(round(local!lateDaysAvg, 1), "0.0") & " days on average"
                  & if(a!isNullOrEmpty(local!avgDaysLate), "",
                      ", against the book's usual " & text(round(local!avgDaysLate, 1), "0.0"))
                  & ", and accrued about $" & rule!SO_fmtMoney(amount: local!lateAccruedUsd, currency: "", compact: true)
                  & " in penalties."
              ),
            contents: {
              a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                marginBelow: "NONE",
                value: {
                  a!richTextItem(text: "PREDICTED FAILS PREVENTED · LAST " & local!windowDays & " DAYS", color: "#6E7885", size: "SMALL", style: "STRONG"),
                  char(10),
                  a!richTextItem(text: local!avoidedCount & "", color: "#17715B", size: "EXTRA_LARGE", style: "STRONG")
                }
              ),
              /* 32 glyphs, as the green card's bar: green to the prevented
                 share, red after. No preventWrapping (a browser check). */
              a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                marginBelow: "NONE",
                value: a!forEach(items: enumerate(32) + 1, expression: a!richTextItem(
                  text: "▇",
                  color: if(fv!item <= local!preventedFill, "#17715B", "#A8322A")
                ))
              ),
              a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                value: a!richTextItem(
                  text: "of " & local!st30Total & " flagged trades · "
                    & (local!st30Total - local!avoidedCount) & " settled late",
                  color: "#454F5C", size: "STANDARD"
                )
              )
            }
          )
        }),""",
)
# The green card's column took one card as its contents; it now takes a list.
rep(
    """          a!columnLayout(contents: a!cardLayout(
            padding: "STANDARD", shape: "SEMI_ROUNDED", showBorder: false,
            style: "#0F5E4B",""",
    """          a!columnLayout(contents: {
          a!cardLayout(
            padding: "STANDARD", shape: "SEMI_ROUNDED", showBorder: false,
            style: "#0F5E4B",""",
)

OUT.parent.mkdir(parents=True, exist_ok=True)
OUT.write_text(s)
print(f"wrote {OUT.relative_to(ROOT)} ({len(s.splitlines())} lines)")
