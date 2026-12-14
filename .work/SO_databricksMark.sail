/*
 * SO_databricksMark — the Databricks provenance marker, SO_snowflakeMark's twin
 * (2026-12-14, prompts/012). Every screen that shows a value read from
 * Databricks calls this and nothing renders the mark any other way. It sits in
 * the same place as each SO_snowflakeMark call, and the caller's condition makes
 * exactly one of the two show: a value read from Snowflake carries the
 * Snowflake mark, a value read from Databricks this one.
 *
 * ===================== THIS RULE PREVIEWS BROKEN. BY DESIGN. =====================
 * Like SO_snowflakeMark it is a FRAGMENT RULE: it returns a bare
 * a!richTextImage / a!richTextIcon, legal only inside the a!richTextDisplayField
 * its callers put it in. Designer's preview has no call site, so it shows
 *     "Rich text icon must be contained (directly or indirectly) within a rich
 *      text display component"
 * and that is correct. Verify it through a screen that uses it, never through
 * this object's own preview, and never wrap the return in a display field.
 *
 * ============================ THE SWITCH ============================
 * The mark is the "SO Databricks logo" document in SO Artifacts, through
 * cons!SO_DATABRICKS_LOGO. SO Users hold Viewer on it, inherited from the
 * folder (read back 2026-12-14), so both personas can read it. It obeys the
 * same cons!SO_MARK_USE_LOGO switch as the Snowflake mark: set false, every
 * screen shows the platform icon "cubes" in Databricks red (#FF3621) instead
 * of the logo, with no interface edit. A document the user cannot read throws
 * an expression error that takes the whole page down, which is why the switch
 * exists (SO_snowflakeMark's header has the measured history).
 *
 * One input, showWhen. A bare rule!SO_databricksMark() shows the mark (an empty
 * showWhen is true), so always pass the caller's condition.
 */
a!localVariables(
  local!useLogo: a!defaultValue(cons!SO_MARK_USE_LOGO, false),
  local!show: a!defaultValue(ri!showWhen, true),

  if(
    local!useLogo,
    a!richTextImage(
      image: a!documentImage(
        document: cons!SO_DATABRICKS_LOGO,
        altText: "Live from Databricks",
        caption: "Live from Databricks"
      ),
      showWhen: local!show
    ),
    a!richTextIcon(
      icon: "cubes",
      color: "#FF3621",
      altText: "Live from Databricks",
      caption: "Live from Databricks",
      showWhen: local!show
    )
  )
)
