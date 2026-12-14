#!/usr/bin/env python3
"""prompts/012 Part 3: the Ask panels in DATABRICKS mode.

Usage: p12_ask_patch.py <in_dir> <out_dir>

Reads SO_askPanel.sail, SO_caseDetail.sail and SO_supervisorCommand.sail from
<in_dir> (the sources as deployed before this part) and writes the patched
three to <out_dir>. Every replacement asserts how many times its old text
occurs, so a source that has drifted fails here rather than on NY.

SO_askPanel gains a dataMode input. In DATABRICKS the card's bar is #FF3621
and it holds: the Databricks mark and the title, the caller's blurb, an
a!agentChatField bound to SO_AskAgentDatabricks, and a Databricks provenance
line. Every Snowflake component (chips, wait line, answer area, text field,
Ask button) is hidden in that mode, and every Databricks component is hidden
in the others, so SNOWFLAKE, BOTH and empty render as before.

The two callers pass dataMode and build the blurb from it.
"""
import pathlib
import sys

ASK_AGENT = "'agent!{be5142b0-da31-4e46-a242-d707d320d0e3}SO_AskAgentDatabricks'"

SNOW_BLURB = '"Answers computed in Snowflake over all 50,000 trades — nothing copied, nothing synced."'
DB_BLURB = '"Answers computed in Databricks over all 50,000 trades — nothing copied, nothing synced."'


def rep(src, old, new, count=1, label=""):
    n = src.count(old)
    assert n == count, f"{label}: expected {count} of {old[:70]!r}, found {n}"
    return src.replace(old, new)


def patch_panel(s):
    s = rep(s,
        " * ================= THE THREE STATES =================\n",
        " * ================= DATABRICKS MODE (2026-12-14, prompts/012 Part 3) =================\n"
        " * dataMode is the caller's read of SO_dataMode. In DATABRICKS the panel is the\n"
        " * same card with a #FF3621 bar, holding in this order: the Databricks mark and\n"
        " * the title; the blurb the caller built for the mode; an a!agentChatField bound\n"
        " * to the chat agent SO_AskAgentDatabricks, whose tool is Genie through the\n"
        " * connected system SO Databricks MCP; and a Databricks provenance line under\n"
        " * the chat. No chips and no wait line: the chat streams its own answer. The\n"
        " * caller's three full questions go in the chat's welcome message, one per\n"
        " * line, and its contextLine is the agent's one input, context.\n"
        " * In SNOWFLAKE, BOTH or empty the panel is what it was. Every Databricks\n"
        " * component has showWhen false there, so it is absent from the render; every\n"
        " * Snowflake component has showWhen false in DATABRICKS. (Ruled 2026-12-14: in\n"
        " * BOTH the Ask panels stay on Snowflake.)\n"
        " * THE AGENT REFERENCE IS UUID-QUALIFIED. A name-only agent! reference did not\n"
        " * resolve through the Dev MCP validator, and the chat field refuses a process\n"
        " * agent (\"The value must be an AI chat agent\").\n"
        " *\n"
        " * ================= THE THREE STATES =================\n",
        label="panel header")
    s = rep(s,
        "a!localVariables(\n  local!draft: \"\",\n",
        "a!localVariables(\n"
        "  /* DATABRICKS mode asks Genie through the chat agent; anything else is the\n"
        "     Snowflake panel as it was. */\n"
        "  local!isDb: a!defaultValue(ri!dataMode, \"SNOWFLAKE\") = \"DATABRICKS\",\n"
        "  local!draft: \"\",\n",
        label="isDb local")
    s = rep(s,
        'decorativeBarPosition: "TOP", decorativeBarColor: "#3E7396",',
        'decorativeBarPosition: "TOP", decorativeBarColor: if(local!isDb, "#FF3621", "#3E7396"),',
        label="bar colour")
    s = rep(s,
        '          rule!SO_snowflakeMark(showWhen: true),\n'
        '          a!richTextItem(text: "  " & ri!title,',
        '          rule!SO_snowflakeMark(showWhen: not(local!isDb)),\n'
        '          rule!SO_databricksMark(showWhen: local!isDb),\n'
        '          a!richTextItem(text: "  " & ri!title,',
        label="header marks")
    s = rep(s,
        '        value: a!richTextItem(text: ri!blurb, color: "#6E7885", size: "SMALL")\n'
        '      ),\n',
        '        value: a!richTextItem(text: ri!blurb, color: "#6E7885", size: "SMALL")\n'
        '      ),\n'
        '\n'
        '      /* ---------- DATABRICKS: THE CHAT (prompts/012 Part 3) ----------\n'
        '         height MEDIUM is the first value tried; the chat\'s own default is\n'
        '         FILL, which suits a full-page chat and not a card in a column. */\n'
        '      a!agentChatField(\n'
        '        showWhen: local!isDb,\n'
        '        agent: ' + ASK_AGENT + ',\n'
        '        inputs: {context: ri!contextLine},\n'
        '        title: "Ask Genie",\n'
        '        placeholder: ri!placeholder,\n'
        '        welcomeMessage: "Ask your own question, or try one of these:"\n'
        '          & if(a!isNullOrEmpty(ri!questions), "", char(10) & joinarray(ri!questions, char(10))),\n'
        '        showSessionPicker: false,\n'
        '        height: "MEDIUM"\n'
        '      ),\n'
        '      a!richTextDisplayField(\n'
        '        showWhen: local!isDb,\n'
        '        labelPosition: "COLLAPSED", marginAbove: "STANDARD",\n'
        '        value: {\n'
        '          rule!SO_databricksMark(showWhen: true),\n'
        '          a!richTextItem(\n'
        '            text: "  Answered by Genie in Databricks over the live book — nothing copied, nothing synced.",\n'
        '            color: "#6E7885", size: "SMALL"\n'
        '          )\n'
        '        }\n'
        '      ),\n',
        label="chat")
    s = rep(s,
        '          a!buttonArrayLayout(\n'
        '          align: "START",\n'
        '          marginBelow: "LESS",\n',
        '          a!buttonArrayLayout(\n'
        '          showWhen: not(local!isDb),\n'
        '          align: "START",\n'
        '          marginBelow: "LESS",\n',
        label="chips")
    s = rep(s,
        '        labelPosition: "COLLAPSED", marginAbove: "LESS", marginBelow: "NONE",\n',
        '        showWhen: not(local!isDb),\n'
        '        labelPosition: "COLLAPSED", marginAbove: "LESS", marginBelow: "NONE",\n',
        label="wait line")
    s = rep(s,
        '        padding: "STANDARD", shape: "SEMI_ROUNDED", style: "#FAFBFC", showBorder: false,\n',
        '        showWhen: not(local!isDb),\n'
        '        padding: "STANDARD", shape: "SEMI_ROUNDED", style: "#FAFBFC", showBorder: false,\n',
        label="answer area")
    s = rep(s,
        '      a!textField(\n'
        '        labelPosition: "COLLAPSED",\n',
        '      a!textField(\n'
        '        showWhen: not(local!isDb),\n'
        '        labelPosition: "COLLAPSED",\n',
        label="text field")
    s = rep(s,
        '      a!buttonArrayLayout(\n'
        '        align: "START", marginBelow: "NONE",\n',
        '      a!buttonArrayLayout(\n'
        '        showWhen: not(local!isDb),\n'
        '        align: "START", marginBelow: "NONE",\n',
        label="ask button")
    return s


def patch_caller(s, title, label):
    return rep(s,
        '            rule!SO_askPanel(\n'
        '              title: "' + title + '",\n'
        '              blurb: ' + SNOW_BLURB + ',\n',
        '            rule!SO_askPanel(\n'
        '              title: "' + title + '",\n'
        '              /* THE MODE PICKS WHERE THE PANEL ASKS (prompts/012 Part 3): Genie\n'
        '                 through SO_AskAgentDatabricks in DATABRICKS, Cortex in SNOWFLAKE\n'
        '                 and BOTH. The blurb names the same platform. */\n'
        '              dataMode: local!dataMode,\n'
        '              blurb: if(local!dataMode = "DATABRICKS",\n'
        '                ' + DB_BLURB + ',\n'
        '                ' + SNOW_BLURB + '),\n',
        label=label)


def main():
    src, out = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    p = (src / "SO_askPanel.sail").read_text()
    (out / "SO_askPanel.sail").write_text(patch_panel(p))
    c = (src / "SO_caseDetail.sail").read_text()
    (out / "SO_caseDetail.sail").write_text(patch_caller(c, "ASK ABOUT THIS CASE", "caseDetail"))
    v = (src / "SO_supervisorCommand.sail").read_text()
    (out / "SO_supervisorCommand.sail").write_text(patch_caller(v, "ASK ACROSS THE BOOK", "supervisor"))
    print("ok")


if __name__ == "__main__":
    main()
