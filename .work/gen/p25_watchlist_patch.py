#!/usr/bin/env python3
"""prompts/025 Part 3: the watchlist's band says what happened to the batch, and
the cleared trades' list opens under it.

  p25_watchlist_patch.py <before> <out_dir>

Reads SO_analystWatchlist as deployed before the change (version 30,
.work/p21/SO_analystWatchlist.sail) and writes to <out_dir>:

  SO_analystWatchlist.sail   the new watchlist
  zz_p25wlOpen.sail          a throwaway probe copy whose list starts open, so a
                             render evaluates the list (deleted in the session)

What changes (prompts/025 Part 3):
  - the band's chips: "N cleared by <platform>" -> "N scored low by <platform>",
    "N agent-resolved" -> "N released by the agent"; the other chips stay;
  - a link at the end of the band, "Show the N cleared trades" / "Hide the N
    cleared trades", toggles a plain local (closed on load);
  - the list opens directly under the band, above the two queues: one line
    ("N scored low risk by <platform>, no case opened · N released by the agent
    · [N resolved by an analyst ·] N of N without analyst touch") and the grid;
  - the grid keeps its columns; "Disposition" becomes "How it cleared":
    "Scored low risk, no case", or the disposition and "· agent" / "· analyst";
    rows: agent-released first, then an analyst's, then the rest, each by fail
    risk, highest first;
  - the old hidden card at the foot of the queue column is removed.

Every edit is an exact replacement that must match exactly once.
"""
import sys, pathlib

src_path, out_dir = sys.argv[1], pathlib.Path(sys.argv[2])
s = pathlib.Path(src_path).read_text()


def rep(old, new, count=1):
    global s
    n = s.count(old)
    if n != count:
        sys.exit(f"expected {count} match(es), found {n}: {old[:90]!r}")
    s = s.replace(old, new)


# 1. header comment ------------------------------------------------------------
rep(""" * TWO QUEUES SHOW. The third, CLEARED THIS BATCH, is still in this source and
 * hidden (showWhen "false", saved by hand 2026-10-23; ruled 2026-11-12 that it
 * stays hidden). The band's "cleared by Snowflake" count carries that fact.
""", """ * TWO QUEUES SHOW. The third, CLEARED THIS BATCH, was hidden by hand on
 * 2026-10-23 and ruled hidden on 2026-11-12. FROM 2026-12-17 (prompts/025) ITS
 * LIST OPENS UNDER THE BAND instead (Scott: "we want the card back but maybe it
 * should be expandable or collapsible underneath the cleared trades banner").
 * The band ends with "Show the N cleared trades"; the list opens directly under
 * the band and above the two queues, closed when the page loads. Its line says
 * how many the model scored low (no case opened), how many the agent released,
 * how many an analyst closed and how many went through with no analyst. The
 * band's words keep the two apart: "N scored low by <platform>" and "N released
 * by the agent". The old card at the foot of the queues is gone.
""")

rep(""" * THE TWO VERBS IN THE CLEARED QUEUE STAY DISTINCT, AND THAT IS THE POINT OF
 * THE QUEUE. "Cleared by Snowflake scoring · no case needed" means the model
 * scored the trade below the case threshold and NOTHING ELSE HAPPENED — no
 * case, no agent, no analyst. "Agent resolved · score N" means a case existed
 * and the agent closed it straight through. Rendering scored-clear trades as
 * agent activity would inflate the agent's apparent work by the whole
 * background packet, which is the opposite of the governance argument.
""", """ * THE TWO VERBS IN THE CLEARED LIST STAY DISTINCT, AND THAT IS THE POINT OF
 * THE LIST. "Scored low risk, no case" means the model scored the trade below
 * the case threshold and NOTHING ELSE HAPPENED — no case, no agent, no analyst.
 * "<disposition> · agent" means a case existed and the agent released it
 * straight through; "<disposition> · analyst" means a person closed it.
 * Rendering scored-low trades as agent activity would inflate the agent's
 * apparent work by the whole background packet, which is the opposite of the
 * governance argument (prompts/025 keeps the band's words apart the same way).
""")

# 2. the batch row's "How it cleared" fields ------------------------------------
old_disp_start = """        /* THE TWO VERBS. Never interchangeable: one is the model declining to
           open a case, the other is the agent closing one it was given. */
        dispLine: a!match("""
old_disp_end = """        dispColor: a!match(value: local!klass, equals: "AGENT", then: "#17715B", equals: "ANALYST", then: "#454F5C", default: "#3E7396"),
        isSnowCleared: local!klass = "SCORED_CLEAR",
"""
i = s.find(old_disp_start)
j = s.find(old_disp_end)
if i < 0 or j < 0 or s.count(old_disp_start) != 1 or s.count(old_disp_end) != 1 or j < i:
    sys.exit("disposition block not found exactly once")
new_disp = """        /* THE TWO VERBS. Never interchangeable: one is the model declining to
           open a case, the other is the agent closing one it was given
           (prompts/025: "How it cleared"). The disposition is a stored CODE from
           the canon and is rendered exactly as stored; who closed it follows. */
        howCleared: a!match(
          value: local!klass,
          equals: "AGENT", then: if(
            a!isNullOrEmpty(local!resMatch),
            "",
            a!defaultValue(local!resMatch['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{c01cfb58-c4ed-4c25-82b2-d819b8bc8952}disposition'], "")
          ),
          equals: "ANALYST", then: if(
            a!isNullOrEmpty(local!resMatch),
            "",
            a!defaultValue(local!resMatch['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{c01cfb58-c4ed-4c25-82b2-d819b8bc8952}disposition'], "")
          ),
          default: "Scored low risk, no case"
        ),
        howClearedBy: a!match(value: local!klass, equals: "AGENT", then: " · agent", equals: "ANALYST", then: " · analyst", default: ""),
        /* the list's order: the agent's releases, then an analyst's, then the rest */
        clearedOrder: a!match(value: local!klass, equals: "AGENT", then: 1, equals: "ANALYST", then: 2, default: 3),
        dispColor: a!match(value: local!klass, equals: "AGENT", then: "#17715B", equals: "ANALYST", then: "#454F5C", default: "#3E7396"),
"""
s = s[:i] + new_disp + s[j + len(old_disp_end):]

# the score was read only for the old "Agent resolved · score N" line
rep("""      local!resScore: if(
        a!isNullOrEmpty(local!resMatch),
        null,
        local!resMatch['recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore']
      ),
""", "")

# 3. the list's order -------------------------------------------------------------
rep("""    /* Agent and analyst outcomes first — they are the ones a reader opens this
       section to find — then the scored-clear run in trade-id order. */
    a!pagingInfo(startIndex: 1, batchSize: 500, sort: { a!sortInfo(field: "isSnowCleared", ascending: true), a!sortInfo(field: "tradeId", ascending: true) })""",
"""    /* The agent's releases first, then an analyst's, then the trades scored low,
       each by fail risk, highest first (prompts/025). */
    a!pagingInfo(startIndex: 1, batchSize: 500, sort: { a!sortInfo(field: "clearedOrder", ascending: true), a!sortInfo(field: "probPct", ascending: false) })""")

# 4. the open/closed state: a plain local, closed on load ---------------------------
rep("""  local!selectedCaseId,
  local!showAllNeeds: false,
""", """  local!selectedCaseId,
  local!showAllNeeds: false,
  /* the cleared trades' list under the band: closed when the page loads */
  local!showCleared: false,
""")

# 5. the band's words and its link ----------------------------------------------
rep("""                  a!richTextItem(text: local!snowClearedCount & " cleared by " & local!platPred, size: "SMALL", color: "#17715B", style: "STRONG"),
                  a!richTextItem(text: "   " & local!agentResolvedCount & " agent-resolved", size: "SMALL", color: "#17715B", style: "STRONG"),""",
"""                  a!richTextItem(text: local!snowClearedCount & " scored low by " & local!platPred, size: "SMALL", color: "#17715B", style: "STRONG"),
                  a!richTextItem(text: "   " & local!agentResolvedCount & " released by the agent", size: "SMALL", color: "#17715B", style: "STRONG"),""")

rep("""                  a!richTextItem(text: "   " & local!uncasedCount & " awaiting intake", showWhen: local!uncasedCount > 0, size: "SMALL", color: "#B3261E", style: "STRONG")
                },
                align: "RIGHT"
              )""", """                  a!richTextItem(text: "   " & local!uncasedCount & " awaiting intake", showWhen: local!uncasedCount > 0, size: "SMALL", color: "#B3261E", style: "STRONG"),
                  /* THE LIST'S DOOR (prompts/025): at the end of the band, where the
                     count is stated. It opens the list directly under the band. */
                  a!richTextItem(text: "     ", showWhen: count(local!cleared) > 0, size: "SMALL"),
                  a!richTextItem(
                    text: if(local!showCleared, "Hide the ", "Show the ") & count(local!cleared) & " cleared trade" & if(count(local!cleared) = 1, "", "s"),
                    showWhen: count(local!cleared) > 0,
                    link: a!dynamicLink(
                      value: not(local!showCleared),
                      saveInto: local!showCleared
                    ),
                    size: "SMALL",
                    style: "STRONG"
                  )
                },
                align: "RIGHT"
              )""")

# 6. cut the old card at the foot of the queue column ------------------------------
q3_start = """              ),

              /* ---------- QUEUE 3: CLEARED THIS BATCH ----------"""
q3_end = """                showWhen: "false",
                style: "NONE",
                showBorder: true,
                padding: "NONE",
                shape: "SEMI_ROUNDED"
              )
            },
            width: "AUTO"
          ),"""
a = s.find(q3_start)
b = s.find(q3_end)
if a < 0 or b < 0 or s.count(q3_start) != 1 or s.count(q3_end) != 1 or b < a:
    sys.exit("old cleared card not found exactly once")
old_card = s[a + len("              ),\n\n"):b + len(q3_end)]
# the grid columns are carried over from the old card, with "Disposition" renamed
g0 = old_card.find("                      columns: {")
g1 = old_card.find("                      },\n                      pageSize: 25,")
if g0 < 0 or g1 < 0:
    sys.exit("old grid columns not found")
columns = old_card[g0:g1] + "                      },\n"
s = s[:a] + """              )
            },
            width: "AUTO"
          ),""" + s[b + len(q3_end):]

old_col = """                        a!gridColumn(
                          label: "Disposition",
                          value: a!richTextDisplayField(
                            labelPosition: "COLLAPSED",
                            value: {
                              /* No logo on the rows from 2026-12-17 (prompts/021);
                                 the disposition line keeps its words. */
                              a!richTextItem(text: index(fv!row, "dispLine", ""), size: "SMALL", color: index(fv!row, "dispColor", "#454F5C"), style: "STRONG"),
                              char(10),
                              a!richTextItem(text: index(fv!row, "dispSub", ""), size: "SMALL", color: "#6E7885")
                            }
                          ),
                          sortField: "dispLine",
                          width: "MEDIUM"
                        ),"""
if columns.count(old_col) != 1:
    sys.exit("Disposition column not found exactly once")
columns = columns.replace(old_col, """                        a!gridColumn(
                          label: "How it cleared",
                          value: a!richTextDisplayField(
                            labelPosition: "COLLAPSED",
                            value: {
                              /* No logo on the rows (prompts/021, prompts/025). */
                              a!richTextItem(text: index(fv!row, "howCleared", ""), size: "SMALL", color: index(fv!row, "dispColor", "#454F5C"), style: "STRONG"),
                              a!richTextItem(text: index(fv!row, "howClearedBy", ""), size: "SMALL", color: "#6E7885")
                            }
                          ),
                          sortField: "clearedOrder",
                          width: "MEDIUM"
                        ),""")
# the grid sat inside a section ten spaces deeper than it will now; re-indent
columns = "\n".join(l[10:] if l.startswith("          ") else l for l in columns.split("\n"))

# 7. the list, directly under the band and above the two queues -------------------
band_end = """        showWhen: local!hasBatch,
        marginBelow: "STANDARD",
        style: "#EFF5F9",
        showBorder: true,
        padding: "LESS",
        shape: "SEMI_ROUNDED"
      ),

      /* ===================== WORKBENCH ===================== */"""
new_list = """        showWhen: local!hasBatch,
        marginBelow: "STANDARD",
        style: "#EFF5F9",
        showBorder: true,
        padding: "LESS",
        shape: "SEMI_ROUNDED"
      ),

      /* ---------- THE CLEARED TRADES, UNDER THE BAND (prompts/025) ----------
         Opened and closed by the band's last link; closed when the page loads.
         COUNTING TRADES, NOT CASES: the line states what the model scored low
         (no case opened), what the agent released, what an analyst closed, and
         how much of the batch went through with no analyst at all. Those are
         separate claims and the line makes each one checkable.
         THE ROWS ARE NOT SELECTABLE, deliberately: most of them have no case at
         all, so there is nothing for the preview rail to preview. A row that
         DOES have a case carries a record link on the trade id instead: a
         resolved case opens, a never-opened case does not pretend to. */
      a!cardLayout(
        contents: {
          a!cardLayout(
            contents: a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: {
                a!richTextItem(text: local!snowClearedCount, size: "SMALL", color: "#1B2330", style: "STRONG"),
                a!richTextItem(text: " scored low risk by " & local!platPred & ", no case opened", size: "SMALL", color: "#4A5462"),
                a!richTextItem(text: "   ·   ", size: "SMALL", color: "#9AA6B3"),
                a!richTextItem(text: local!agentResolvedCount, size: "SMALL", color: "#1B2330", style: "STRONG"),
                a!richTextItem(text: " released by the agent", size: "SMALL", color: "#4A5462"),
                a!richTextItem(text: "   ·   ", showWhen: local!analystResolvedCount > 0, size: "SMALL", color: "#9AA6B3"),
                a!richTextItem(text: local!analystResolvedCount, showWhen: local!analystResolvedCount > 0, size: "SMALL", color: "#1B2330", style: "STRONG"),
                a!richTextItem(text: " resolved by an analyst", showWhen: local!analystResolvedCount > 0, size: "SMALL", color: "#4A5462"),
                a!richTextItem(text: "   ·   ", size: "SMALL", color: "#9AA6B3"),
                a!richTextItem(text: local!noTouchCount & " of " & local!batchCount & " without analyst touch", size: "SMALL", color: "#17715B", style: "STRONG")
              }
            ),
            style: "#FAFBFC",
            showBorder: false,
            padding: "LESS"
          ),
          a!gridField(
            labelPosition: "COLLAPSED",
            emptyGridMessage: "Nothing cleared in this batch.",
            data: local!cleared,
""" + columns + """            pageSize: 25,
            selectable: false,
            spacing: "DENSE",
            borderStyle: "LIGHT"
          )
        },
        showWhen: and(local!hasBatch, local!showCleared),
        marginBelow: "STANDARD",
        style: "NONE",
        showBorder: true,
        padding: "NONE",
        shape: "SEMI_ROUNDED"
      ),

      /* ===================== WORKBENCH ===================== */"""
rep(band_end, new_list)

out_dir.mkdir(parents=True, exist_ok=True)
(out_dir / "SO_analystWatchlist.sail").write_text(s)

probe = s
old_local = """  local!showCleared: false,
"""
if probe.count(old_local) != 1:
    sys.exit("probe local not found")
probe = probe.replace(old_local, """  local!showCleared: true, /* PROBE COPY: the list starts open */
""")
(out_dir / "zz_p25wlOpen.sail").write_text(probe)
print("wrote", out_dir / "SO_analystWatchlist.sail", "and the probe copy")
