/*
 * SO_kpiCard — one KPI tile, used by every KPI band in the application.
 *
 * The mockups render a KPI as a white card with a 3px coloured bar down its LEFT
 * edge. That is not an approximation in SAIL: a!cardLayout's
 * decorativeBarPosition "START" with decorativeBarColor is exactly that bar.
 *
 * Shape follows the mockup: label (with the provenance glyph when the figure is
 * Snowflake intelligence), then the value with an optional small unit beside it,
 * then a secondary line. Every caller passes an already-formatted value string —
 * this rule does no arithmetic and no number formatting, so there is exactly one
 * place money is formatted (SO_fmtMoney) and one place a KPI is laid out.
 *
 * snowMarked drives the glyph AND the card's accessible tooltip together, so a
 * marked figure can never render the mark without the explanation. dbMarked
 * (prompts/012, 2026-12-14) does the same for the Databricks mark; a caller
 * passes at most one of the two as true.
 *
 * THE SUB-LINE MUST FIT ONE LINE, and `tooltip` is what makes that affordable.
 * Six tiles in a row are only equal height while every sub is one line; one
 * caller writing a 65-character sub silently makes its own card taller and the
 * band ragged. Qualifications that do not fit — a sampling note, an FX basis —
 * go in `tooltip` rather than being deleted or crammed in. The rule composes the
 * Snowflake note and the caller's note into one tooltip so a marked card never
 * loses its provenance explanation to a caller's text.
 *
 * THE HEADLINE TILE (prompts/028, 2026-12-18). `headline` true draws the
 * Supervisor page's tile from mockups/supervisor_command_v2.html: the number
 * first and larger (LARGE_PLUS), with its unit and an optional `tag` beside it,
 * then the label and the sub-line; `fillColor` fills the card (no border then),
 * `inkColor` colours the label and the unit, `subColor` the sub-line. Every
 * one of these is optional and the branch below is taken only when `headline`
 * is true, so a caller that passes none of them (the watchlist) gets the tile
 * exactly as before: the second branch is the old body, unchanged. The tooltip
 * moves to the card in the headline tile, because the number and its tag sit in
 * a side-by-side of their own; its words are composed the same way.
 */
a!localVariables(
  local!snowNote: if(
    a!defaultValue(ri!snowMarked, false),
    "Live from Snowflake — computed in Snowflake over the trade and prediction data, not copied here.",
    ""
  ),
  local!dbNote: if(
    a!defaultValue(ri!dbMarked, false),
    "Live from Databricks — computed in Databricks over the trade and prediction data, not copied here.",
    ""
  ),
  local!extra: a!defaultValue(ri!tooltip, ""),
  local!tip: local!snowNote & local!dbNote
    & if(and(len(local!snowNote & local!dbNote) > 0, len(local!extra) > 0), "  ", "")
    & local!extra,
  if(
    a!defaultValue(ri!headline, false),
    a!localVariables(
      local!ink: a!defaultValue(ri!inkColor, "#1B2330"),
      a!cardLayout(
        padding: "LESS",
        style: a!defaultValue(ri!fillColor, "NONE"),
        showBorder: a!isNullOrEmpty(ri!fillColor),
        shape: "SEMI_ROUNDED",
        decorativeBarPosition: "START",
        decorativeBarColor: a!defaultValue(ri!accentColor, "#9AA6B3"),
        tooltip: local!tip,
        contents: {
          a!sideBySideLayout(
            alignVertical: "MIDDLE",
            spacing: "DENSE",
            marginBelow: "NONE",
            items: {
              a!sideBySideItem(
                width: "MINIMIZE",
                item: a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  value: {
                    a!richTextItem(
                      text: a!defaultValue(ri!value, "—"),
                      color: a!defaultValue(ri!valueColor, "#1B2330"),
                      size: "LARGE_PLUS",
                      style: "STRONG"
                    ),
                    a!richTextItem(
                      text: if(a!isNullOrEmpty(ri!unit), "", " " & ri!unit),
                      color: local!ink,
                      size: "STANDARD",
                      style: "STRONG"
                    )
                  }
                )
              ),
              a!sideBySideItem(
                item: a!tagField(
                  labelPosition: "COLLAPSED",
                  showWhen: a!isNotNullOrEmpty(ri!tag),
                  size: "SMALL",
                  marginBelow: "NONE",
                  tags: a!tagItem(text: ri!tag, backgroundColor: "#FFFFFF", textColor: "#A8322A")
                )
              )
            }
          ),
          a!richTextDisplayField(
            labelPosition: "COLLAPSED",
            value: {
              a!richTextItem(
                text: a!defaultValue(ri!label, ""),
                color: local!ink,
                size: "STANDARD",
                style: "STRONG"
              ),
              a!richTextItem(text: if(or(a!defaultValue(ri!snowMarked, false), a!defaultValue(ri!dbMarked, false)), "  ", "")),
              rule!SO_snowflakeMark(showWhen: a!defaultValue(ri!snowMarked, false)),
              rule!SO_databricksMark(showWhen: a!defaultValue(ri!dbMarked, false)),
              char(10),
              a!richTextItem(
                text: a!defaultValue(ri!sub, ""),
                color: a!defaultValue(ri!subColor, "#454F5C"),
                size: "SMALL"
              )
            }
          )
        }
      )
    ),
  a!cardLayout(
  padding: "LESS",
  style: "NONE",
  showBorder: true,
  shape: "SEMI_ROUNDED",
  decorativeBarPosition: "START",
  decorativeBarColor: a!defaultValue(ri!accentColor, "#9AA6B3"),
  contents: {
    a!richTextDisplayField(
      labelPosition: "COLLAPSED",
      tooltip: local!tip,
      value: {
        a!richTextItem(
          text: a!defaultValue(ri!label, ""),
          color: "#454F5C",
          size: "SMALL",
          style: "STRONG"
        ),
        /* The provenance mark comes from SO_snowflakeMark and from nowhere
           else, so the asset and its accessibility fallback live in one object.
           The mark carries no tooltip of its own, so the explanation rides on
           this field's tooltip above. showWhen keeps it off unmarked cards. */
        a!richTextItem(text: if(or(a!defaultValue(ri!snowMarked, false), a!defaultValue(ri!dbMarked, false)), "  ", "")),
        rule!SO_snowflakeMark(showWhen: a!defaultValue(ri!snowMarked, false)),
        rule!SO_databricksMark(showWhen: a!defaultValue(ri!dbMarked, false)),
        char(10),
        a!richTextItem(
          text: a!defaultValue(ri!value, "—"),
          color: a!defaultValue(ri!valueColor, "#1B2330"),
          size: "LARGE",
          style: "STRONG"
        ),
        a!richTextItem(
          text: if(a!isNullOrEmpty(ri!unit), "", " " & ri!unit),
          color: "#454F5C",
          size: "SMALL",
          style: "STRONG"
        ),
        char(10),
        a!richTextItem(
          text: a!defaultValue(ri!sub, ""),
          color: "#454F5C",
          size: "SMALL"
        )
      }
    )
  }
)
)
)
