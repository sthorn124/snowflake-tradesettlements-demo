#!/usr/bin/env python3
"""SO_demoAdminConsole for prompts/011 (2026-12-12): the data mode and the three Prepare buttons.
  p12_console_patch.py <console v18 source> <out.sail>
1. Marks the start of the presenter branch's locals, then runs p12_moderefs.py, which moves every
   Snowflake reference onto SO_dataRef and declares local!dataMode: rule!SO_dataMode() there.
   SO_dataMode reads SO Demo Run, which only a presenter can read, so the mode is read inside the
   branch the preflight opens, never above it.
2. Exact replacements, each of which must match once: the platform names, the baseline failure
   line, the Details labels, the probe labels, the run-state call, the caption comment, and the one
   button made three, in Scott's order and words.
"""
import os, subprocess, sys, tempfile
src, out = sys.argv[1:3]
here = os.path.dirname(os.path.abspath(__file__))
text = open(src).read()

def once(old, new):
    global text
    n = text.count(old)
    if n != 1:
        sys.exit(f"expected 1 match, found {n}: {old[:90]!r}")
    text = text.replace(old, new)

# 1. marker at the top of the presenter branch's locals
once("    /* ---------- CONFIGURED PRESENTER: THE CONSOLE, UNCHANGED ---------- */\n    a!localVariables(\n",
     "    /* ---------- CONFIGURED PRESENTER: THE CONSOLE ---------- */\n    a!localVariables(\n    /*DATAMODE_MARKER*/\n")
tmp_in = tempfile.mktemp(suffix=".sail"); tmp_out = tempfile.mktemp(suffix=".sail")
open(tmp_in, "w").write(text)
r = subprocess.run([sys.executable, "-I", os.path.join(here, "p12_moderefs.py"), tmp_in, tmp_out, "DATAMODE_MARKER"],
                   capture_output=True, text=True)
print(r.stdout.strip()); print(r.stderr.strip())
if r.returncode:
    sys.exit("p12_moderefs.py failed")
text = open(tmp_out).read()
if "LEFT:" in r.stdout:
    sys.exit("a Snowflake reference has no key")

# the marker line becomes the explanation, and the platform names follow the declarations
once("    /*DATAMODE_MARKER*/\n",
     "    /* ================= DATA MODE (prompts/011, 2026-12-12) =================\n"
     "       Read once, here and not above: SO_dataMode queries SO Demo Run, which an\n"
     "       account without SO Supervisors cannot read. Every check below reads the\n"
     "       record types of the mode's platforms through SO_dataRef: trades,\n"
     "       counterparties, instruments and history from Snowflake unless the mode is\n"
     "       DATABRICKS, predictions from Databricks unless it is SNOWFLAKE. So the\n"
     "       baseline is counted, and each connection probed, on each platform the\n"
     "       mode reads, and a failure names the platform. */\n")
once('key: "rt.trade"),\n',
     'key: "rt.trade"),\n'
     '    local!platTrade: if(local!dataMode = "DATABRICKS", "Databricks", "Snowflake"),\n'
     '    local!platPred: if(local!dataMode = "SNOWFLAKE", "Snowflake", "Databricks"),\n')

# 2. the run state follows the mode the page read
once("value: rule!SO_demoRunState(runName: cons!SO_DEMO_RUN_NAME, asOf: null),",
     "value: rule!SO_demoRunState(runName: cons!SO_DEMO_RUN_NAME, asOf: null, dataMode: local!dataMode),")

# 3. probe labels name the record type and the platform it was read on
for old, new in [
    ('a!map(label: "SO Trade (Snowflake)",',
     'a!map(label: if(local!platTrade = "Databricks", "SO Databricks Trade", "SO Trade") & " (" & local!platTrade & ")",'),
    ('a!map(label: "SO Trade Predictions (Snowflake)",',
     'a!map(label: if(local!platPred = "Databricks", "SO Databricks Trade Prediction", "SO Trade Predictions") & " (" & local!platPred & ")",'),
    ('a!map(label: "SO Counterparty (Snowflake)",',
     'a!map(label: if(local!platTrade = "Databricks", "SO Databricks Counterparty", "SO Counterparty") & " (" & local!platTrade & ")",'),
    ('a!map(label: "SO Instrument (Snowflake)",',
     'a!map(label: if(local!platTrade = "Databricks", "SO Databricks Instrument", "SO Instrument") & " (" & local!platTrade & ")",'),
    ('a!map(label: "SO Settlement History (Snowflake)",',
     'a!map(label: if(local!platTrade = "Databricks", "SO Databricks Settlement History", "SO Settlement History") & " (" & local!platTrade & ")",'),
]:
    once(old, new)

# 4. a baseline failure names the platform of each count
once('text: "✕  Baseline data " & text(local!tradeBaseline, "#,##0") & " trades / " & text(local!predBaseline, "#,##0") & " predictions — expected 50,000 each",',
     'text: "✕  Baseline data " & text(local!tradeBaseline, "#,##0") & " trades on " & local!platTrade & " / " & text(local!predBaseline, "#,##0") & " predictions on " & local!platPred & " — expected 50,000 each",')
once('rule!SO_adminCheck(label: "Baseline trades", ',
     'rule!SO_adminCheck(label: "Baseline trades (" & local!platTrade & ")", ')
once('rule!SO_adminCheck(label: "Baseline predictions", ',
     'rule!SO_adminCheck(label: "Baseline predictions (" & local!platPred & ")", ')
once('rule!SO_adminCheck(label: "Demo trades", ',
     'rule!SO_adminCheck(label: "Demo trades (" & local!platTrade & ")", ')

# 5. one button becomes three, in Scott's order and words
once("""        /* ================= PREPARE THE DEMO (Phase 11, 2026-11-12) =================
           ONE BUTTON AND ONE STATUS LINE.""",
     """        /* ================= PREPARE THE DEMO (Phase 11, 2026-11-12; three buttons from 2026-12-12) =================
           THREE BUTTONS AND ONE STATUS LINE (prompts/011). Each button passes its data
           mode to SO_prepareRun, which writes it on the run row; every reader of trade
           data then follows it. All three clear the last run from Appian and from both
           platforms whatever the mode. Labels and order are Scott's.
           Until 2026-12-12: ONE BUTTON AND ONE STATUS LINE.""")
old_button = text[text.index("            a!buttonArrayLayout(\n              align: \"START\", marginBelow: \"LESS\",\n              buttons: a!buttonWidget("):]
old_button = old_button[:old_button.index("            ),\n            /* A FAILURE OR REFUSAL") + len("            ),\n")]
new_button = """            a!buttonArrayLayout(
              align: "START", marginBelow: "LESS",
              buttons: a!forEach(
                items: {
                  a!map(label: "Prepare the demo using Databricks", mode: "DATABRICKS"),
                  a!map(label: "Prepare the demo using Snowflake", mode: "SNOWFLAKE"),
                  a!map(label: "Prepare the demo using both", mode: "BOTH")
                },
                expression: a!buttonWidget(
                  label: fv!item.label,
                  style: "SOLID",
                  /* ALL THREE ARE DISABLED WHILE A RUN IS IN PROGRESS: from this page's own
                     press for as long as the page is open, and on a page loaded during a
                     run. A refreshed page that reads a state other than Running enables
                     them. A run that died unlocks itself: after 5 minutes SO_demoRunState
                     stops calling it running, and a refresh then shows them enabled. */
                  disabled: a!defaultValue(index(local!shownState, "isRunning", false), false),
                  saveInto: {
                    a!save(local!prepResult, null),
                    a!startProcess(
                      processModel: cons!SO_PM_PREPARE_RUN,
                      processParameters: a!map(runName: cons!SO_DEMO_RUN_NAME, dataMode: fv!item.mode),
                      isSynchronous: true,
                      onSuccess: a!save(local!prepResult, a!map(ok: fv!processInfo.pv.ok, message: fv!processInfo.pv.message, at: now())),
                      onError: a!save(local!prepResult, a!map(ok: false, message: "Prepare could not start, so nothing was changed. Your account may not be allowed to start it; ask the demo owner.", at: now())),
                      onIncomplete: a!save(local!prepResult, a!map(ok: false, message: "No answer within 30 seconds, or your account cannot read the result. Prepare may still finish: refresh this page and read the status line before pressing again.", at: now()))
                    )
                  }
                )
              )
            ),
"""
once(old_button, new_button)
open(out, "w").write(text)
for s in ["8539c3b7", "b1967741", "caca5336", "553867ce", "c80aeca9", "1507a3f2"]:
    if s in text:
        sys.exit(f"Snowflake reference {s} still in the output")
print("written", out, len(text.splitlines()), "lines")
