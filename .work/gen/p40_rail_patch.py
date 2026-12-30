#!/usr/bin/env python3
"""prompts/040 Part 2: the watchlist's preview panel.
Writes .work/p40/SO_watchlistPreviewRail.sail from .work/p35/SO_watchlistPreviewRail.sail
and .work/p40/SO_analystWatchlist.sail from .work/p38/SO_analystWatchlist.sail
(both equal to NY's on 2026-12-29).

Panel: the block of assessment text goes; under the AI line two labelled lines,
"Why" and "Appian's rule"; Open case and Assign become the Recommended action
card's last row, under a thin line; the unframed strip under the card goes.
Watchlist: its case query reads sellerFinding and decisionReason and the row
carries them. No new query.
"""
import os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def patch(src, dst, edits):
    t = open(os.path.join(ROOT, src)).read()
    for old, new in edits:
        if t.count(old) != 1:
            raise SystemExit('%s: %d matches for %r' % (src, t.count(old), old[:70]))
        t = t.replace(old, new)
    open(os.path.join(ROOT, dst), 'w').write(t)
    return t

CASE = "'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case"
F_SELLER = CASE + ".fields.{2218b05e-02a9-4826-8b83-5c3ce3aed319}sellerFinding'"
F_RULE = CASE + ".fields.{bd6d3dd4-2c0b-4aaf-936a-4a38da1ffa9a}decisionReason'"
F_NOTE = CASE + ".fields.{635d665d-72ef-4f5b-9e67-35e6b188b7e4}stockLoanNote'"

# ---------------- the watchlist ----------------
patch('p38/SO_analystWatchlist.sail', 'p40/SO_analystWatchlist.sail', [
    ("      " + F_NOTE + ",\n      local!dr_case_trade_notional,",
     "      " + F_NOTE + ",\n"
     "      /* prompts/040: the preview panel's two lines, read with the row. */\n"
     "      " + F_SELLER + ",\n"
     "      " + F_RULE + ",\n"
     "      local!dr_case_trade_notional,"),
    ("        remediation: local!remed,\n        status: local!status,",
     "        remediation: local!remed,\n"
     "        /* prompts/040: what the preview panel's \"Why\" and \"Appian's rule\"\n"
     "           lines show, as triage stored them. */\n"
     "        sellerFinding: fv!item[" + F_SELLER + "],\n"
     "        decisionReason: fv!item[" + F_RULE + "],\n"
     "        status: local!status,"),
])

# ---------------- the panel ----------------
src = open(os.path.join(ROOT, 'p35/SO_watchlistPreviewRail.sail')).read()
a = src.index('  /* ============ THE EXCERPT: WHAT TO SHOW, AND WHAT TO SKIP ============')
b = src.index('  local!lane: a!defaultValue(index(local!r, "lane", "UNSCORED"), "UNSCORED"),')
old_excerpt = src[a:b]
new_lines = '''  /* ============ TWO LABELLED LINES (prompts/040) ============
     The block of assessment text is gone: it was the first two sentences of
     the stored assessment, unformatted. Under the AI line the panel shows two
     labelled lines, each left out when it has no sentence.
     WHY: the first sentence of the seller's finding triage stored on the case
     (sellerFinding). Where the case stores none: SO_fixReason's sentence,
     except on a purchase predicted to fail for insufficient securities, where
     that sentence states a count of onward deliveries the watchlist does not
     read. SO_fixReason runs no query, and returns nothing when the rule no
     longer gives the remediation the case stores.
     APPIAN'S RULE: the stored decisionReason, the case screen's sentence.
     Both come in the row; the watchlist reads them in its case query.
     ONE DOOR still holds: "Open case" is the single way into the record. */
  local!sellerFinding: trim(a!defaultValue(index(local!r, "sellerFinding", ""), "")),
  local!sellerStop: find(". ", local!sellerFinding),
  local!sellerFirst: if(
    local!sellerStop > 0,
    left(local!sellerFinding, local!sellerStop),
    local!sellerFinding
  ),
  local!buyShort: and(
    a!defaultValue(index(local!r, "failReason", ""), "") = "insufficient_securities",
    a!defaultValue(index(local!r, "direction", ""), "") = "BUY"
  ),
  local!whyLine: if(
    local!sellerFirst <> "",
    local!sellerFirst,
    if(
      or(not(local!has), local!buyShort),
      "",
      trim(a!defaultValue(
        rule!SO_fixReason(
          failReason: index(local!r, "failReason", null),
          direction: index(local!r, "direction", null),
          onwardDeliveries: 0,
          proposedRemediation: index(local!r, "remediation", null)
        ),
        ""
      ))
    )
  ),
  local!ruleLine: trim(a!defaultValue(index(local!r, "decisionReason", ""), "")),

'''
src = src[:a] + new_lines + src[b:]

def rep(old, new):
    global src
    if src.count(old) != 1:
        raise SystemExit('rail: %d matches for %r' % (src.count(old), old[:70]))
    src = src.replace(old, new)

# the text block under the AI line -> the two lines; then the button row
rep('''            a!richTextDisplayField(
              showWhen: local!scored,
              labelPosition: "COLLAPSED",
              value: a!richTextItem(
                text: local!whyText,
                color: "#1B2330",
                size: "STANDARD"
              )
            )
          }
        )
      ),
''', '''            a!richTextDisplayField(
              showWhen: and(local!scored, local!whyLine <> ""),
              labelPosition: "COLLAPSED",
              marginBelow: if(local!ruleLine <> "", "STANDARD", "NONE"),
              value: {
                a!richTextItem(text: "Why", color: "#6E7885", size: "SMALL"),
                char(10),
                a!richTextItem(text: local!whyLine, color: "#1B2330", size: "STANDARD")
              }
            ),
            a!richTextDisplayField(
              showWhen: and(local!scored, local!ruleLine <> ""),
              labelPosition: "COLLAPSED",
              marginBelow: "NONE",
              value: {
                a!richTextItem(text: "Appian's rule", color: "#6E7885", size: "SMALL"),
                char(10),
                a!richTextItem(text: local!ruleLine, color: "#1B2330", size: "STANDARD")
              }
            ),

            /* ============ ACTIONS: the card's last row (prompts/040) ============
               Under a thin line, side by side at the left. Open case first, as
               the main button: a tag on the site's accent that carries the
               record link (a button cannot hold a record link; a tag's link
               can). Assign beside it, in the record action's TOOLBAR style.
               STATUS-AWARE, as before: Assign shows only where the row's
               canAssign says so (an escalated or resolved case offers none);
               Open case always shows, because reading the record is always
               legitimate. */
            a!horizontalLine(color: "#E9EDF2", marginAbove: "STANDARD", marginBelow: "LESS"),
            a!sideBySideLayout(
              alignVertical: "MIDDLE",
              marginBelow: "NONE",
              items: {
                a!sideBySideItem(
                  width: "MINIMIZE",
                  item: a!tagField(
                    labelPosition: "COLLAPSED",
                    marginBelow: "NONE",
                    tags: a!tagItem(
                      text: "Open case",
                      backgroundColor: "ACCENT",
                      tooltip: "Open the case",
                      link: a!recordLink(
                        recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
                        identifier: index(local!r, "caseId", null)
                      )
                    )
                  )
                ),
                a!sideBySideItem(
                  width: "MINIMIZE",
                  showWhen: index(local!r, "canAssign", false),
                  item: a!recordActionField(
                    actions: a!recordActionItem(
                      action: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.actions.{53d0adce-7e74-40dc-97e8-7b1b2e63d8dc}assignCase',
                      identifier: index(local!r, "caseId", null)
                    ),
                    style: "TOOLBAR"
                  )
                ),
                /* takes the rest of the row, so the two sit at the left */
                a!sideBySideItem(item: a!richTextDisplayField(labelPosition: "COLLAPSED", value: ""))
              }
            )
          }
        )
      )
''')
# the unframed strip under the card goes
a = src.index('      /* ============ ACTIONS ============\n         STATUS-AWARE. An escalated case is out of the analyst\'s hands')
b = src.rindex('    }\n  )\n)')
strip = src[a:b]
assert strip.count('a!recordActionField(') == 1 and strip.count('"Open case →"') == 1
src = src[:a].rstrip() + '\n' + src[b:]

# the AI line: its margin, now that two lines follow it
rep('''            a!sideBySideLayout(
              showWhen: local!scored,
              alignVertical: "MIDDLE",
              marginBelow: "STANDARD",
              items: {
                a!sideBySideItem(
                  width: "MINIMIZE",
                  item: a!tagField(
                    labelPosition: "COLLAPSED",
                    tags: a!tagItem(text: "AI", backgroundColor: "#E7F0F6", textColor: "#3E7396")''',
'''            a!sideBySideLayout(
              showWhen: local!scored,
              alignVertical: "MIDDLE",
              marginBelow: if(or(local!whyLine <> "", local!ruleLine <> ""), "STANDARD", "NONE"),
              items: {
                a!sideBySideItem(
                  width: "MINIMIZE",
                  item: a!tagField(
                    labelPosition: "COLLAPSED",
                    tags: a!tagItem(text: "AI", backgroundColor: "#E7F0F6", textColor: "#3E7396")''')

# comments that described the excerpt
rep(''' * Takes ONE pre-enriched row map from SO_analystWatchlist plus the case's stored
 * agent assessment prose. It performs no queries and no business arithmetic: the
 * display rules already ran once per row during enrichment, so nothing here can
 * disagree with the grid row it describes.''',
''' * Takes ONE pre-enriched row map from SO_analystWatchlist plus the case's stored
 * agent assessment (read only for whether one exists and when it was written;
 * from prompts/040 its text is not shown here). It performs no queries and no
 * business arithmetic: the display rules already ran once per row during
 * enrichment, so nothing here can disagree with the grid row it describes.
 *
 * prompts/040: under the AI line the Recommended action card shows two
 * labelled lines, "Why" and "Appian's rule", and its last row holds Open case
 * and Assign under a thin line. There is no strip of controls under the card.''')
rep('''               its provenance. The attribution line REPLACES the old "WHY"
               label rather than sitting beside it: one line, naming the agent
               and when it ran, is both the label and the disclosure.''',
'''               its provenance. One line, naming the agent and when it ran, is
               the disclosure; the two labelled lines under it (prompts/040)
               are what the agent's run stored on the case.''')
open(os.path.join(ROOT, 'p40/SO_watchlistPreviewRail.sail'), 'w').write(src)
for n in ('whyText', 'whySentences', 'whyStart', 'whyFirst', 'whySecond', 'whyCount', 'SO_textContainsAny'):
    assert n not in src, n
print('ok')
