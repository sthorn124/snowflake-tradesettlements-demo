/*
 * SO_instrumentCell — the Instrument cell of the watchlist's three grids.
 *
 * Built once and shared (prompts/018, 2026-12-17), because Scott read the old
 * one-line cell ("S  GBPUSD 1M FWD  GBP/USD 1-Month Forward") as "kind of a
 * wonky display .. it doesn't look like stocks". The cell now says what the
 * trade is before what it is called:
 *
 *   line one   Buy  ENGI FP              the side as a word, then the ticker in bold
 *   line two   Equity · Engie SA         small and muted: asset class, then the detail
 *
 * The detail is the instrument's name on the two case queues and the trade's
 * quantity on the cleared-trades queue ("Bond · 500,000 face"). An FX forward
 * shows "FX forward" alone: a forward's name repeats its ticker, and it has no
 * unit count (SO_quantityDisplay returns no quantity for one). An empty detail
 * also leaves the asset class alone, so no line ends in a dangling " · ".
 *
 * Each grid keeps its own colours, so they are inputs. An omitted input arrives
 * null and falls back to the Needs your action grid's colours.
 *
 * Two paragraphs in ONE rich text field, split by char(10), with NO
 * preventWrapping: on a field with paragraphs, preventWrapping collapses them to
 * one truncated line (appian-supplemental, sail/prevent-wrapping-attribute-not-count).
 * Whether a line wraps is the column's width, which the grid sets (AUTO).
 *
 * The asset class text comes from SO_assetClassDisplay and nowhere else.
 */
a!localVariables(
  local!dir: upper(trim(a!defaultValue(ri!direction, ""))),
  local!side: a!match(
    value: local!dir,
    equals: "BUY", then: "Buy",
    equals: "SELL", then: "Sell",
    default: ""
  ),
  local!ac: lower(trim(a!defaultValue(ri!assetClass, ""))),
  local!detail: trim(a!defaultValue(ri!detail, "")),
  local!lineTwo: rule!SO_assetClassDisplay(assetClass: local!ac)
    & if(
      or(local!ac = "fx_forward", local!detail = ""),
      "",
      " · " & local!detail
    ),
  a!richTextDisplayField(
    labelPosition: "COLLAPSED",
    value: {
      a!richTextItem(
        text: local!side & "  ",
        showWhen: local!side <> "",
        size: "SMALL",
        color: a!defaultValue(ri!sideColor, "#4A5462"),
        style: if(a!defaultValue(ri!sideStrong, true), "STRONG", "PLAIN")
      ),
      a!richTextItem(
        text: a!defaultValue(ri!ticker, ""),
        color: a!defaultValue(ri!tickerColor, "STANDARD"),
        style: "STRONG"
      ),
      char(10),
      a!richTextItem(
        text: local!lineTwo,
        size: "SMALL",
        color: a!defaultValue(ri!detailColor, "#454F5C")
      )
    }
  )
)
