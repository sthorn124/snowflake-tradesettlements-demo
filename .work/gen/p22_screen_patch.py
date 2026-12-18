#!/usr/bin/env python3
"""Write SO_caseDetail version 28 (prompts/022 Part 4) from version 27.

Reads  .work/p20/SO_caseDetail.sail  (version 27, as deployed)
Writes .work/p22/SO_caseDetail.sail  (version 28)

Adds the "Appian · Past cases" pane to "Evidence at triage", built as the
seller's reply pane is, and the list it opens in place:
  - locals: SO_pastCases asked once, on a case triage has run on; the finding
    split into its headline (first sentence, full stop kept, "9 of 14" large)
    and its detail; local!showPast; local!twoRows.
  - BOTH with a seller's reply and past cases: a first row with the two Appian
    panes, then the existing row with the two platform panes only.
  - BOTH with one Appian pane: one row, the Appian pane first.
  - SNOWFLAKE or DATABRICKS: seller 1X, past 1X, the platform pane 2X.
  - the list, under the panes, full width: closed, instrument, value,
    resolution, days late, closed by, note.
Every replacement is checked to occur exactly once in the source.
"""
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = ROOT / ".work/p20/SO_caseDetail.sail"
DST = ROOT / ".work/p22/SO_caseDetail.sail"

FAIL_REASON = ("'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case"
               ".fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason'")
PC = "'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields."
F = {
    "ticker": PC + "{719f44ba-e6b2-48e1-b717-df63a1389299}ticker'",
    "iname": PC + "{bd2c266f-d619-4a6d-9d4b-e16b05fc0d02}instrumentName'",
    "notional": PC + "{3fedea13-3373-45f5-9712-5884c30aa28e}notional'",
    "ccy": PC + "{7599dc4f-e5df-4c7c-9437-5451bc8bcc0f}currency'",
    "closed": PC + "{03898c56-92ec-4971-8304-7677b21780ee}closedOn'",
    "res": PC + "{f521a81a-4226-49f4-889e-aec196c6fb74}resolution'",
    "days": PC + "{b604cfea-01d3-49ff-a309-fcc0bf4dceec}daysLate'",
    "by": PC + "{dc7ec7bd-ab0e-4027-8a0d-ac7d5644d8af}closedBy'",
    "note": PC + "{26b30bb4-1c29-4f4d-b3c5-e5f3ad37adf3}note'",
}


def once(src: str, old: str, new: str, what: str) -> str:
    n = src.count(old)
    if n != 1:
        sys.exit(f"{what}: anchor found {n} times, expected 1")
    return src.replace(old, new)


HEADER_ANCHOR = " * There is no Appian logo:"
HEADER_NEW = """ * PAST CASES (prompts/022, version 28). On a case triage has run on (it stores
 * a triage data mode) and for which SO_pastCases has a finding (three or more
 * of this desk's closed cases with the same counterparty, fail reason and
 * side, from SO Past Case), part 3 gains a pane "Appian · Past cases", built
 * as the seller's reply pane is: the finding's first sentence as the headline,
 * its "9 of 14" at MEDIUM_PLUS, the rest under it, and a lineage box with
 * "See the N cases", which opens the cases, newest first, in a card under the
 * panes. Where it sits: after the seller's reply pane, or first when there is
 * none. A row holds at most three panes: in BOTH with a seller's reply, the
 * two Appian panes take a first row and the two platform panes the second.
 * The finding is evidence and nothing else: it moves no score, lane or text.
"""

LOCALS_ANCHOR = "  /* ---- the agent card, part 4: the follow-up chat (prompts/015) ----"
LOCALS_NEW = f"""  /* ---- the past cases (prompts/022) ----
     This desk's closed cases with this counterparty, for this fail reason, on
     this side, read live from SO Past Case by SO_pastCases, which holds the
     finding's words. Asked only on a case triage has run on: a standing case
     stores no triage mode and shows no pane. The headline is the finding's
     first sentence WITH its full stop, so it reads as the finding does; its
     "9 of 14" is the large figure. */
  local!past: if(
    local!hasEvidence,
    rule!SO_pastCases(
      counterpartyId: local!cptyId,
      failReason: index(local!c, {FAIL_REASON}, null),
      direction: index(local!c, local!dr_case_trade_direction, null)
    ),
    null
  ),
  local!p_raw: trim(a!defaultValue(index(local!past, "finding", ""), "")),
  local!hasPast: and(local!hasEvidence, local!p_raw <> ""),
  local!pastCount: a!defaultValue(index(local!past, "count", 0), 0),
  local!pastRows: if(local!hasPast, index(local!past, "rows", {{}}), {{}}),
  local!p_cut: find(". ", local!p_raw),
  local!p_head: if(local!p_cut > 0, left(local!p_raw, local!p_cut), local!p_raw),
  local!p_detail: if(local!p_cut > 0, trim(mid(local!p_raw, local!p_cut + 2, len(local!p_raw))), ""),
  local!p_words: split(local!p_head, " "),
  local!p_fig: if(
    index(local!p_words, 2, "") = "of",
    index(local!p_words, 1, "") & " of " & index(local!p_words, 3, ""),
    ""
  ),
  local!p_rest: if(
    local!p_fig = "",
    local!p_head,
    right(local!p_head, len(local!p_head) - len(local!p_fig))
  ),
  local!p_cpty: a!defaultValue(index(local!c, local!dr_case_counterparty_name, ""), ""),
  local!p_reason: index(local!fr, "label", ""),
  local!p_side: if(index(local!c, local!dr_case_trade_direction, "") = "SELL", "sale", "purchase"),
  local!showPast: false,
  /* Four panes do not share a row: in BOTH with a seller's reply, the two
     Appian panes take a first row of their own. */
  local!twoRows: and(local!triMode = "BOTH", local!hasSeller, local!hasPast),

"""


def pane(show_when: str, width: str | None, indent: str) -> str:
    """The past-cases pane, as a column, at the given indent."""
    w = f'\n  width: "{width}",' if width else ""
    body = f"""a!columnLayout(
  showWhen: {show_when},{w}
  contents: a!cardLayout(
    style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
    decorativeBarPosition: "TOP", decorativeBarColor: "#2322F0",
    contents: {{
      a!richTextDisplayField(
        labelPosition: "COLLAPSED",
        marginBelow: "STANDARD",
        value: {{
          a!richTextItem(text: "Appian", color: "#1B2330", size: "STANDARD", style: "STRONG"),
          a!richTextItem(text: " · Past cases", color: "#6E7885", size: "STANDARD")
        }}
      ),
      a!columnsLayout(
        alignVertical: "TOP",
        marginBelow: "NONE",
        columns: {{
          a!columnLayout(width: "3X", contents: a!richTextDisplayField(
            labelPosition: "COLLAPSED",
            value: {{
              a!richTextItem(text: "Past cases", color: "#6E7885", size: "SMALL", style: "STRONG"),
              char(10),
              a!richTextItem(showWhen: local!p_fig <> "", text: local!p_fig, color: "#1B2330", size: "MEDIUM_PLUS", style: "STRONG"),
              a!richTextItem(text: local!p_rest, color: "#1B2330", size: "STANDARD", style: "STRONG"),
              a!richTextItem(showWhen: local!p_detail <> "", text: char(10) & local!p_detail, color: "#454F5C", size: "STANDARD")
            }}
          )),
          /* LINEAGE: where the cases were read, which of them, and the
             link that opens them under the panes. */
          a!columnLayout(width: "2X", contents: a!cardLayout(
            style: "#FFFFFF", showBorder: false, padding: "LESS", shape: "SEMI_ROUNDED",
            contents: a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: {{
                a!richTextItem(text: "LINEAGE", color: "#6E7885", size: "SMALL", style: "STRONG"),
                a!richTextItem(text: " · read live from this desk's closed cases", color: "#6E7885", size: "SMALL"),
                char(10),
                a!richTextItem(text: "SO Past Case", color: "#1B2330", size: "SMALL", style: "STRONG"),
                a!richTextItem(text: " · " & local!p_cpty & " · " & local!p_reason, color: "#6E7885", size: "SMALL"),
                char(10),
                a!richTextItem(text: "→ ", color: "#6E7885", size: "SMALL"),
                a!richTextItem(
                  text: if(local!showPast, "Hide the ", "See the ") & local!pastCount & " cases",
                  link: a!dynamicLink(saveInto: a!save(local!showPast, not(local!showPast))),
                  linkStyle: "STANDALONE",
                  size: "SMALL", style: "STRONG"
                )
              }}
            )
          ))
        }}
      )
    }}
  )
)"""
    lines = body.split("\n")
    return "\n".join([lines[0]] + [indent + ln if ln else ln for ln in lines[1:]])


SELLER_COMMENT = """              /* THE SELLER'S REPLY (prompts/017): what the Appian agent read
                 in the seller's message, first in the row, in the card's own
                 bar colour and with no logo. */
"""

# The seller pane of the BOTH row, cut out of the source to reuse in row A.
BOTH_SELLER_START = SELLER_COMMENT + """              a!columnLayout(
                showWhen: local!hasSeller,
                contents: a!cardLayout("""

ROW_A_ANCHOR = "          /* BOTH: two panes side by side, Snowflake then Databricks. */\n"

SF_PANE_ANCHOR = """              a!columnLayout(contents: a!cardLayout(
                style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
                contents: {
                  a!richTextDisplayField(
                        labelPosition: "COLLAPSED",
                        marginBelow: "STANDARD",
                        value: {
                          rule!SO_snowflakeMark(showWhen: local!hPlat = "SNOWFLAKE"),"""

ONE_PLAT_ANCHOR = """              a!columnLayout(width: if(local!hasSeller, "2X", "AUTO"), contents: a!cardLayout("""

LIST_ANCHOR = "          /* ---- 4 · the follow-up chat and the sources of its latest answer ----"


def list_card() -> str:
    return f"""          /* THE PAST CASES, opened in place by "See the N cases" (prompts/022),
             full width under the panes, newest first. COLUMN WIDTHS: all
             relative, never AUTO beside weighted widths (the recent-fails
             grid's rule, below), budgeted from the longest unbroken token
             each column must seat, header included: Closed "12 Nov 2025" on
             one line (2X) · Instrument header (10, 3X) · Value "12.5M EUR"
             on one line (2X) · Resolution "Executed" / header (3X) · Days
             late "On time" (2X) · Closed by a first and last name (2X) ·
             Note, which wraps (6X). One line per short column at the
             presenter's width is a browser check. */
          a!cardLayout(
            showWhen: and(local!scored, local!hasPast, local!showPast),
            style: "#F5F7FA", showBorder: false, padding: "STANDARD", shape: "SEMI_ROUNDED",
            marginAbove: "STANDARD",
            contents: {{
              a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                marginBelow: "LESS",
                value: {{
                  a!richTextItem(text: "Past cases", color: "#1B2330", size: "STANDARD", style: "STRONG"),
                  a!richTextItem(
                    text: " · this desk's " & local!pastCount & " closed cases with " & local!p_cpty
                      & " for " & lower(local!p_reason) & " on a " & local!p_side & ", newest first",
                    color: "#6E7885", size: "STANDARD"
                  )
                }}
              ),
              a!gridField(
                labelPosition: "COLLAPSED",
                data: local!pastRows,
                pageSize: 50,
                spacing: "DENSE",
                borderStyle: "LIGHT",
                shadeAlternateRows: false,
                columns: {{
                  a!gridColumn(label: "Closed", width: "2X", value: a!richTextDisplayField(
                    labelPosition: "COLLAPSED", preventWrapping: true,
                    value: a!richTextItem(
                      text: if(a!isNullOrEmpty(index(fv!row, {F["closed"]}, null)), "—", text(index(fv!row, {F["closed"]}, null), "d mmm yyyy")),
                      size: "STANDARD", color: "#1B2330"))),
                  a!gridColumn(label: "Instrument", width: "3X", value: a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    value: {{
                      a!richTextItem(text: a!defaultValue(index(fv!row, {F["ticker"]}, ""), "—"), size: "STANDARD", color: "#1B2330", style: "STRONG"),
                      a!richTextItem(
                        showWhen: a!defaultValue(index(fv!row, {F["iname"]}, ""), "") <> "",
                        text: char(10) & index(fv!row, {F["iname"]}, ""),
                        size: "SMALL", color: "#6E7885")
                    }})),
                  a!gridColumn(label: "Value", width: "2X", align: "END", value: a!richTextDisplayField(
                    labelPosition: "COLLAPSED", align: "RIGHT", preventWrapping: true,
                    value: if(
                      a!isNullOrEmpty(index(fv!row, {F["notional"]}, null)),
                      a!richTextItem(text: "—", size: "STANDARD", color: "#6E7885"),
                      a!richTextItem(
                        text: rule!SO_fmtMoney(amount: index(fv!row, {F["notional"]}, 0), currency: index(fv!row, {F["ccy"]}, ""), compact: true),
                        size: "STANDARD", color: "#1B2330")
                    ))),
                  a!gridColumn(label: "Resolution", width: "3X", value: a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    value: a!richTextItem(text: a!defaultValue(index(fv!row, {F["res"]}, ""), "—"), size: "STANDARD", color: "#1B2330"))),
                  a!gridColumn(label: "Days late", width: "2X", value: a!richTextDisplayField(
                    labelPosition: "COLLAPSED", preventWrapping: true,
                    value: a!localVariables(
                      local!dl: a!defaultValue(index(fv!row, {F["days"]}, null), 0),
                      if(
                        local!dl = 0,
                        a!richTextItem(text: "On time", size: "STANDARD", color: "#6E7885"),
                        a!richTextItem(text: local!dl & if(local!dl = 1, " day", " days"), size: "STANDARD", color: "#1B2330", style: "STRONG")
                      )
                    ))),
                  a!gridColumn(label: "Closed by", width: "2X", value: a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    value: a!richTextItem(text: a!defaultValue(index(fv!row, {F["by"]}, ""), "—"), size: "STANDARD", color: "#1B2330"))),
                  a!gridColumn(label: "Note", width: "6X", value: a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    value: a!richTextItem(text: a!defaultValue(index(fv!row, {F["note"]}, ""), ""), size: "STANDARD", color: "#454F5C")))
                }}
              )
            }}
          ),
"""


def main() -> None:
    src = SRC.read_text()

    src = once(src, HEADER_ANCHOR, HEADER_NEW + HEADER_ANCHOR, "header")
    src = once(src, LOCALS_ANCHOR, LOCALS_NEW + LOCALS_ANCHOR, "locals")

    # The BOTH row's seller column: hidden when it moves to row A.
    i = src.index(BOTH_SELLER_START)
    j = src.index(SF_PANE_ANCHOR, i)
    seller_col = src[i + len(SELLER_COMMENT):j].rstrip()
    if not seller_col.endswith("),"):
        sys.exit("seller column: unexpected end")
    seller_col = seller_col[:-1]  # drop the trailing comma
    src = once(
        src,
        BOTH_SELLER_START,
        BOTH_SELLER_START.replace("showWhen: local!hasSeller,", "showWhen: and(local!hasSeller, not(local!twoRows)),"),
        "BOTH seller showWhen",
    )

    # Past pane in the BOTH row, after the seller's, before Snowflake's.
    both_past = ("              /* PAST CASES (prompts/022): after the seller's reply, or first. */\n"
                 "              " + pane("and(local!hasPast, not(local!twoRows))", None, "              ") + ",\n")
    src = once(src, SF_PANE_ANCHOR, both_past + SF_PANE_ANCHOR, "BOTH past pane")

    # Row A: the two Appian panes, in BOTH with a seller's reply and past cases.
    seller_a = seller_col.replace("showWhen: local!hasSeller,", "showWhen: true,", 1)
    row_a = (
        "          /* BOTH WITH FOUR PANES (prompts/022): a row holds at most three, so\n"
        "             the two Appian panes take this row and the two platform panes\n"
        "             the next. */\n"
        "          a!columnsLayout(\n"
        "            showWhen: and(local!scored, local!twoRows),\n"
        "            alignVertical: \"TOP\", marginBelow: \"STANDARD\",\n"
        "            columns: {\n"
        + SELLER_COMMENT
        + seller_a + ",\n"
        + "              " + pane("true", None, "              ") + "\n"
        "            }\n"
        "          ),\n"
    )
    src = once(src, ROW_A_ANCHOR, row_a + ROW_A_ANCHOR, "row A")

    # One-platform row: past 1X after the seller's 1X; the platform pane 2X
    # beside either.
    one_past = ("              /* PAST CASES (prompts/022): after the seller's reply, or first. */\n"
                "              " + pane("local!hasPast", "1X", "              ") + ",\n")
    src = once(
        src,
        ONE_PLAT_ANCHOR,
        one_past + ONE_PLAT_ANCHOR.replace(
            'if(local!hasSeller, "2X", "AUTO")',
            'if(or(local!hasSeller, local!hasPast), "2X", "AUTO")',
        ),
        "one-platform row",
    )

    src = once(src, LIST_ANCHOR, list_card() + LIST_ANCHOR, "list card")

    DST.parent.mkdir(parents=True, exist_ok=True)
    DST.write_text(src)
    print(f"wrote {DST.relative_to(ROOT)}: {len(src.splitlines())} lines")


if __name__ == "__main__":
    main()
