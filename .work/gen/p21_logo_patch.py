#!/usr/bin/env python3
"""prompts/021: one or two platform logos a screen, where the AI output is.

  p21_logo_patch.py <before_dir> <out_dir> [--keep-question]

Reads the deployed sources saved before the change (SO_analystWatchlist 29,
SO_supervisorCommand 16, SO_askPanel 9) from <before_dir> and writes to
<out_dir>:

  SO_analystWatchlist.sail   the new watchlist (logo only on the legend line
                             above the first grid; the preview rail, which keeps
                             its Risk profile logo, is not changed)
  SO_supervisorCommand.sail  the new Supervisor page (logo only on the
                             "Open fails by predicted reason" tag; the "Exposure
                             by desk" tag goes, its tooltip moves to the heading;
                             the Ask panel's second question changes unless
                             --keep-question)
  SO_askPanel.sail           the new Ask panel (logo only on its title)

and the throwaway probe copies the checks render (deleted in the same session):

  zz_p21wlOld.sail   the watchlist as it was, with an input selCaseId that
                     seeds the selection, so the preview rail renders
  zz_p21wlNew.sail   the new watchlist with the same input
  zz_p21supOld.sail  the Supervisor page as it was, calling zz_p21askOld
  zz_p21askOld.sail  the Ask panel as it was, with an input probeAnswered that
                     opens the answered state
  zz_p21askNew.sail  the new Ask panel with the same input

Every edit is an exact replacement that must match exactly once, so a source
that has moved on fails here rather than producing a half-patched screen.
"""
import os
import sys

before, out = sys.argv[1], sys.argv[2]
keep_question = "--keep-question" in sys.argv
os.makedirs(out, exist_ok=True)


def read(name):
    with open(os.path.join(before, name + ".sail"), encoding="utf-8") as f:
        return f.read()


def write(name, text):
    with open(os.path.join(out, name + ".sail"), "w", encoding="utf-8") as f:
        f.write(text)


def rep(text, old, new, label):
    n = text.count(old)
    if n != 1:
        sys.exit("%s: expected 1 match, found %d" % (label, n))
    return text.replace(old, new)


KPI_NOTE = (
    '            /* NO LOGO ON THIS TILE FROM 2026-12-17 (prompts/021): a platform\'s\n'
    '               logo sits only where its AI output is. The tooltip keeps, word for\n'
    '               word, the note SO_kpiCard composed while the tile was marked:\n'
    '               where the number came from, then the conversion basis. */\n'
    '            tooltip: if(\n'
    '              local!snowTrade,\n'
    '              "Live from Snowflake — computed in Snowflake over the trade and prediction data, not copied here.",\n'
    '              "Live from Databricks — computed in Databricks over the trade and prediction data, not copied here."\n'
    '            ) & if(a!isNullOrEmpty(local!fxBasisNote), "", "  " & local!fxBasisNote)'
)

# ---------------------------------------------------------------- watchlist
wl_old = read("SO_analystWatchlist")
wl = wl_old
wl = rep(
    wl,
    '          rule!SO_snowflakeMark(showWhen: local!snowPred),\n'
    '          rule!SO_databricksMark(showWhen: not(local!snowPred)),\n'
    '          a!richTextItem(text: " " & "Predictions live from " & local!platPred, size: "SMALL", color: "#3E7396", style: "STRONG"),\n',
    '          /* ONE OR TWO LOGOS A SCREEN, WHERE THE AI OUTPUT IS (Scott, 2026-12-17,\n'
    '             prompts/021). On this page the platform\'s logo stays on the legend\n'
    '             above the first grid (model output) and on the preview rail\'s Risk\n'
    '             profile heading; the words that name the platform stay everywhere. */\n'
    '          a!richTextItem(text: "Predictions live from " & local!platPred, size: "SMALL", color: "#3E7396", style: "STRONG"),\n',
    "watchlist top line",
)
wl = rep(
    wl,
    '            snowMarked: local!snowTrade,\n'
    '            dbMarked: not(local!snowTrade),\n'
    '            tooltip: local!fxBasisNote\n',
    '            snowMarked: false,\n' + KPI_NOTE + '\n',
    "watchlist value at risk",
)
wl = rep(
    wl,
    '                  rule!SO_snowflakeMark(showWhen: local!snowPred),\n'
    '                  rule!SO_databricksMark(showWhen: not(local!snowPred)),\n'
    '                  a!richTextItem(text: "  " & "Latest scoring batch", size: "STANDARD", color: "#1B2330", style: "STRONG"),\n',
    '                  a!richTextItem(text: "Latest scoring batch", size: "STANDARD", color: "#1B2330", style: "STRONG"),\n',
    "watchlist scoring batch band",
)
wl = rep(
    wl,
    '                              /* The mark rides the scored-clear verb only. It is\n'
    '                                 the one disposition on this screen that IS a\n'
    '                                 Snowflake decision; the agent\'s is not. */\n'
    '                              rule!SO_snowflakeMark(showWhen: and(local!snowPred, index(fv!row, "isSnowCleared", false))),\n'
    '                              rule!SO_databricksMark(showWhen: and(not(local!snowPred), index(fv!row, "isSnowCleared", false))),\n'
    '                              a!richTextItem(text: " ", showWhen: index(fv!row, "isSnowCleared", false), size: "SMALL"),\n',
    '                              /* No logo on the rows from 2026-12-17 (prompts/021);\n'
    '                                 the disposition line keeps its words. */\n',
    "watchlist cleared rows",
)
wl = rep(
    wl,
    ' * counterparty and notional are Snowflake-RESIDENT and carry no mark.\n',
    ' * counterparty and notional are Snowflake-RESIDENT and carry no mark.\n'
    ' * FROM 2026-12-17 (prompts/021) THE LOGO SHOWS IN TWO PLACES ONLY, where the\n'
    ' * platform\'s AI output is: the legend above the first grid and the preview\n'
    ' * rail\'s Risk profile heading. The top line, the value-at-risk tile, the\n'
    ' * scoring batch band and the cleared rows keep their words and their tooltips\n'
    ' * and lose the logo (Scott: "one or two logos for snowflake/databricks where\n'
    ' * appropriate...likely where their AI output is").\n',
    "watchlist header comment",
)
write("SO_analystWatchlist", wl)

SEED_OLD = '  local!selectedCaseId,\n  local!showAllNeeds: false,\n'
SEED_NEW = '  local!selectedCaseId: ri!selCaseId,\n  local!showAllNeeds: false,\n'
write("zz_p21wlOld", rep(wl_old, SEED_OLD, SEED_NEW, "zz old watchlist seed"))
write("zz_p21wlNew", rep(wl, SEED_OLD, SEED_NEW, "zz new watchlist seed"))

# ---------------------------------------------------------------- supervisor
sup_old = read("SO_supervisorCommand")
sup = sup_old
sup = rep(
    sup,
    '          rule!SO_snowflakeMark(showWhen: local!snowPred),\n'
    '          rule!SO_databricksMark(showWhen: not(local!snowPred)),\n'
    '          a!richTextItem(text: " " & "Predictions live from " & local!platPred, color: "#3E7396", size: "SMALL", style: "STRONG"),\n',
    '          /* ONE OR TWO LOGOS A SCREEN, WHERE THE AI OUTPUT IS (Scott, 2026-12-17,\n'
    '             prompts/021). On this page the platform\'s logo stays on the "Open\n'
    '             fails by predicted reason" tag (model output) and on the Ask\n'
    '             panel\'s title; the words that name the platform stay everywhere. */\n'
    '          a!richTextItem(text: "Predictions live from " & local!platPred, color: "#3E7396", size: "SMALL", style: "STRONG"),\n',
    "supervisor top line",
)
sup = rep(
    sup,
    '            snowMarked: local!snowTrade,\n'
    '            dbMarked: not(local!snowTrade),\n'
    '            /* THE CONVERSION BASIS BELONGS WITH THE PROVENANCE NOTE, not in the\n'
    '               sub-line. SO_kpiCard composes the two into one tooltip, so a reader\n'
    '               who hovers the Snowflake mark gets both facts at once: where the\n'
    '               number came from, and what was done to it. */\n'
    '            tooltip: local!fxBasisNote\n',
    '            snowMarked: false,\n'
    '            /* THE CONVERSION BASIS BELONGS WITH THE PROVENANCE NOTE, not in the\n'
    '               sub-line: one tooltip carries where the number came from and what\n'
    '               was done to it. */\n' + KPI_NOTE + '\n',
    "supervisor value at risk",
)
sup = rep(
    sup,
    '                                a!sideBySideItem(item: a!richTextDisplayField(\n'
    '                                  labelPosition: "COLLAPSED",\n'
    '                                  value: a!richTextItem(text: "EXPOSURE BY DESK", color: "#454F5C", size: "SMALL", style: "STRONG")\n'
    '                                )),\n'
    '                                a!sideBySideItem(width: "MINIMIZE", item: a!richTextDisplayField(\n'
    '                                  labelPosition: "COLLAPSED", align: "RIGHT",\n'
    '                                  tooltip: "Value at risk is " & local!platTrade & "-sourced notional, converted at indicative static rates.",\n'
    '                                  value: {\n'
    '                                    rule!SO_snowflakeMark(showWhen: local!snowTrade),\n'
    '                                    rule!SO_databricksMark(showWhen: not(local!snowTrade)),\n'
    '                                    a!richTextItem(text: " value at risk", color: "#3E7396", size: "SMALL", style: "STRONG")\n'
    '                                  }\n'
    '                                ))\n',
    '                                /* NO TAG FROM 2026-12-17 (prompts/021): the column\n'
    '                                   already says "Value at risk". Its tooltip, which\n'
    '                                   names the platform, moved onto the heading. */\n'
    '                                a!sideBySideItem(item: a!richTextDisplayField(\n'
    '                                  labelPosition: "COLLAPSED",\n'
    '                                  tooltip: "Value at risk is " & local!platTrade & "-sourced notional, converted at indicative static rates.",\n'
    '                                  value: a!richTextItem(text: "EXPOSURE BY DESK", color: "#454F5C", size: "SMALL", style: "STRONG")\n'
    '                                ))\n',
    "supervisor exposure tag",
)
if not keep_question:
    sup = rep(
        sup,
        '               THE THREE CHIPS ARE THE SEMANTIC MODEL\'S OWN VERIFIED QUERIES\n'
        '               (CLAUDE.md: "These are the Act 2 question vocabulary; do not invent\n'
        '               others without testing"). They are the questions the model is known\n'
        '               to answer, not the questions that sounded best. */\n',
        '               THE FIRST AND THIRD CHIPS ARE THE SEMANTIC MODEL\'S OWN VERIFIED\n'
        '               QUERIES (project.md: "do not invent others without testing").\n'
        '               THE SECOND WAS CHANGED 2026-12-17 (prompts/021) to a question a\n'
        '               supervisor acts on, after one test through SO_askSnowflake whose\n'
        '               answer named counterparties with their average days late and\n'
        '               matched SO Settlement History (BUILD_LOG, that day). */\n',
        "supervisor chip comment",
    )
    sup = rep(
        sup,
        '                "How do fail rates differ by asset class?",\n',
        '                "Whose fails run the longest?",\n',
        "supervisor label 2",
    )
    sup = rep(
        sup,
        '                "What is the settlement fail rate by asset class?",\n',
        '                "Which counterparties\' settlement fails run the most days late on average?",\n',
        "supervisor question 2",
    )
sup = rep(
    sup,
    ' * figure are Appian-computed and carry no mark.\n',
    ' * figure are Appian-computed and carry no mark.\n'
    ' * FROM 2026-12-17 (prompts/021) THE LOGO SHOWS IN TWO PLACES ONLY, where the\n'
    ' * platform\'s AI output is: the "Open fails by predicted reason" tag and the\n'
    ' * Ask panel\'s title. The top line and the value-at-risk tile keep their words\n'
    ' * and tooltips; the "Exposure by desk" tag is gone, its tooltip on the heading.\n',
    "supervisor header comment",
)
write("SO_supervisorCommand", sup)
write("zz_p21supOld", rep(sup_old, "rule!SO_askPanel(", "rule!zz_p21askOld(", "zz old supervisor ask"))

# ---------------------------------------------------------------- ask panel
ask_old = read("SO_askPanel")
ask = ask_old
ask = rep(
    ask,
    '          rule!SO_databricksMark(showWhen: true),\n'
    '          a!richTextItem(\n'
    '            text: "  Answered by Genie in Databricks over the live book — nothing copied, nothing synced.",\n',
    '          /* No logo on this line from 2026-12-17 (prompts/021): the title\n'
    '             carries the panel\'s one logo. */\n'
    '          a!richTextItem(\n'
    '            text: "Answered by Genie in Databricks over the live book — nothing copied, nothing synced.",\n',
    "ask genie footer",
)
ask = rep(
    ask,
    '              rule!SO_snowflakeMark(showWhen: true),\n'
    '              a!richTextItem(\n'
    '                text: "  Computed in Snowflake by Cortex over the live book — nothing copied, nothing synced.",\n',
    '              /* No logo on this line from 2026-12-17 (prompts/021). */\n'
    '              a!richTextItem(\n'
    '                text: "Computed in Snowflake by Cortex over the live book — nothing copied, nothing synced.",\n',
    "ask snowflake footer",
)
write("SO_askPanel", ask)

PROBE_OLD = (
    '  local!answered: false,\n'
    '  local!ok: false,\n'
    '  local!answer: "",\n'
)
PROBE_NEW = (
    '  local!answered: a!defaultValue(ri!probeAnswered, false),\n'
    '  local!ok: a!defaultValue(ri!probeAnswered, false),\n'
    '  local!answer: if(a!defaultValue(ri!probeAnswered, false), "Probe answer.", ""),\n'
)
write("zz_p21askOld", rep(ask_old, PROBE_OLD, PROBE_NEW, "zz old ask probe"))
write("zz_p21askNew", rep(ask, PROBE_OLD, PROBE_NEW, "zz new ask probe"))
print("wrote", sorted(os.listdir(out)))
