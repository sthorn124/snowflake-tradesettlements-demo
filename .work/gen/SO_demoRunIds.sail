/* SO_demoRunIds: the run-name rule of the Snowflake procedures SIMULATE_FEED and RESET_SESSION
   (snowflake/simulate-reset-procedures.sql), for the Databricks models (Phase 12, prompts/010).
   A run name is 1 to 13 letters, digits or dashes; the run code is the name upper-cased without
   its dashes; the run's ids are TRD9 + code + 01..15, exactly fifteen.
   Returns refusal (the procedures' REFUSED sentence, or "" when the name is good), code and ids. */
a!localVariables(
  local!name: a!defaultValue(ri!runName, ""),
  local!allowed: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-",
  local!nameOk: and(
    len(local!name) >= 1,
    len(local!name) <= 13,
    len(stripwith(local!name, local!allowed)) = 0
  ),
  local!code: if(local!nameOk, upper(substitute(local!name, "-", "")), ""),
  a!map(
    refusal: if(
      not(local!nameOk),
      "REFUSED: a run name is 1 to 13 letters, digits or dashes, e.g. 1012-ACME.",
      if(
        len(local!code) = 0,
        "REFUSED: a run name needs at least one letter or digit.",
        ""
      )
    ),
    code: local!code,
    ids: if(
      len(local!code) = 0,
      touniformstring({}),
      a!forEach(
        items: enumerate(15) + 1,
        expression: "TRD9" & local!code & text(fv!item, "00")
      )
    )
  )
)
