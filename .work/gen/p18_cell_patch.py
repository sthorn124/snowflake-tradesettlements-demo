"""prompts/018 Part 1: put SO_instrumentCell in the watchlist's three Instrument columns.

Reads SO_analystWatchlist version 28 (as deployed) and writes the patched source.
Each grid keeps its own colours; sorting stays on the ticker; widths unchanged (AUTO).
The cleared-trades rows gain an assetClass field, which they did not carry.

    python3 .work/gen/p18_cell_patch.py <v28 source> <output>
"""
import sys

src_path, out_path = sys.argv[1], sys.argv[2]
s = open(src_path, encoding="utf-8").read()


def swap(old, new):
    global s
    n = s.count(old)
    if n != 1:
        raise SystemExit(f"expected 1 occurrence, found {n}: {old[:80]!r}")
    s = s.replace(old, new)


# 1. The cleared-trades rows carry the asset class.
swap(
    "        ticker: fv!item[local!dr_trade_instrument_ticker],\n"
    "        quantityDisplay: index(local!qty, \"display\", \"\"),\n",
    "        ticker: fv!item[local!dr_trade_instrument_ticker],\n"
    "        assetClass: local!ac,\n"
    "        quantityDisplay: index(local!qty, \"display\", \"\"),\n",
)

# 2. NEEDS YOUR ACTION: side in the row's side colour, bold; ticker ink; line two #454F5C.
swap(
    """                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextItem(text: index(fv!row, "sideLabel", ""), size: "SMALL", color: index(fv!row, "sideColor", "#4A5462"), style: "STRONG"),
                            a!richTextItem(text: "  " & index(fv!row, "ticker", ""), style: "STRONG"),
                            a!richTextItem(text: "  " & index(fv!row, "instrumentName", ""), size: "SMALL", color: "#454F5C")
                          }
                        ),""",
    """                        value: rule!SO_instrumentCell(
                          direction: index(fv!row, "direction", ""),
                          ticker: index(fv!row, "ticker", ""),
                          assetClass: index(fv!row, "assetClass", ""),
                          detail: index(fv!row, "instrumentName", ""),
                          sideColor: index(fv!row, "sideColor", "#4A5462"),
                          sideStrong: true,
                          tickerColor: "STANDARD",
                          detailColor: "#454F5C"
                        ),""",
)

# 3. ESCALATED: muted throughout.
swap(
    """                        value: a!richTextDisplayField(
                          labelPosition: "COLLAPSED",
                          value: {
                            a!richTextItem(text: index(fv!row, "sideLabel", ""), size: "SMALL", color: "#6E7885"),
                            a!richTextItem(text: "  " & index(fv!row, "ticker", ""), color: "#454F5C"),
                            a!richTextItem(text: "  " & index(fv!row, "instrumentName", ""), size: "SMALL", color: "#6E7885")
                          }
                        ),""",
    """                        value: rule!SO_instrumentCell(
                          direction: index(fv!row, "direction", ""),
                          ticker: index(fv!row, "ticker", ""),
                          assetClass: index(fv!row, "assetClass", ""),
                          detail: index(fv!row, "instrumentName", ""),
                          sideColor: "#6E7885",
                          sideStrong: false,
                          tickerColor: "#454F5C",
                          detailColor: "#6E7885"
                        ),""",
)

# 4. CLEARED THIS BATCH (hidden since 2026-11-12): the quantity where the others show the name.
swap(
    """                          value: a!richTextDisplayField(
                            labelPosition: "COLLAPSED",
                            value: {
                              a!richTextItem(text: index(fv!row, "sideLabel", ""), size: "SMALL", color: index(fv!row, "sideColor", "#4A5462"), style: "STRONG"),
                              a!richTextItem(text: "  " & index(fv!row, "ticker", ""), color: "#454F5C"),
                              a!richTextItem(text: "  " & index(fv!row, "quantityDisplay", ""), size: "SMALL", color: "#6E7885")
                            }
                          ),""",
    """                          value: rule!SO_instrumentCell(
                            direction: index(fv!row, "direction", ""),
                            ticker: index(fv!row, "ticker", ""),
                            assetClass: index(fv!row, "assetClass", ""),
                            detail: index(fv!row, "quantityDisplay", ""),
                            sideColor: index(fv!row, "sideColor", "#4A5462"),
                            sideStrong: true,
                            tickerColor: "#454F5C",
                            detailColor: "#6E7885"
                          ),""",
)

open(out_path, "w", encoding="utf-8").write(s)
print("patched:", out_path)
