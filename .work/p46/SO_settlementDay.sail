/*
 * SO_settlementDay — the settlement day next to a date (prompts/046, 2026-12-30):
 * the first one after it (step 1) or the last one before it (step -1). It never
 * returns the date itself. Null when date is empty. It reads nothing.
 *
 * A settlement day is a weekday that is not one of the closing days below: the
 * closing days of T2, the euro payment system, that fall on a weekday, from the
 * ECB's calendar, December 2026 to December 2028 (New Year's Day, Good Friday,
 * Easter Monday, 1 May, 25 and 26 December). After 2028 only weekends are
 * skipped until the list is extended.
 *
 * SNOWFLAKE HOLDS THE SAME LIST, in IS_SETTLEMENT_DAY, which SETTLEMENT_DAY
 * reads (snowflake/simulate-reset-procedures.sql). A change to one is a change
 * to the other: SIMULATE_FEED dates the Snowflake demo rows with that function
 * and SO_demoFeedDatabricksRecords the Databricks ones with this rule.
 *
 * The longest closure is four days (Easter), so seven days either way is far
 * enough to look. step: below 0 looks back; 1, or empty, looks forward.
 */
if(
  a!isNullOrEmpty(ri!date),
  null,
  a!localVariables(
    local!closingDays: {
      date(2026, 12, 25),
      date(2027, 1, 1),
      date(2027, 3, 26),
      date(2027, 3, 29),
      date(2028, 4, 14),
      date(2028, 4, 17),
      date(2028, 5, 1),
      date(2028, 12, 25),
      date(2028, 12, 26)
    },
    local!sign: if(a!defaultValue(ri!step, 1) < 0, -1, 1),
    local!candidates: a!forEach(
      items: enumerate(7) + 1,
      expression: todate(ri!date + (local!sign * fv!item))
    ),
    /* weekday(): 1 is Sunday and 7 is Saturday */
    local!open: a!forEach(
      items: local!candidates,
      expression: and(
        weekday(fv!item) <> 1,
        weekday(fv!item) <> 7,
        not(contains(local!closingDays, fv!item))
      )
    ),
    index(local!candidates, index(where(local!open), 1, null), null)
  )
)
