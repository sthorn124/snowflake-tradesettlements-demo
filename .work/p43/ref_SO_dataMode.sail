/*
 * SO_dataMode: the platform every read of trade data follows (prompts/011, Phase 12).
 * Returns SNOWFLAKE, DATABRICKS or BOTH.
 *
 * The mode is stored on SO Demo Run (field dataMode), written by SO_prepareRun on the row each
 * press of Prepare creates. The current mode is the newest row's value. No row, an empty value
 * or anything other than DATABRICKS or BOTH is SNOWFLAKE, which is what the demo read before the
 * mode existed.
 *
 * Each reader calls this rule ONCE and passes the result down: to SO_dataRef for every
 * reference, and to the rules it calls. SO Demo Run has no record-level rule, so every
 * SO Users member reads the same mode.
 */
a!localVariables(
  local!row: index(
    a!queryRecordType(
      recordType: 'recordType!{c48c9eb9-96e3-4642-b9c5-63c67b6e023a}SO Demo Run',
      fields: { 'recordType!{c48c9eb9-96e3-4642-b9c5-63c67b6e023a}SO Demo Run.fields.{ab89aaee-1b2a-44a0-b45e-0376c5fee805}dataMode' },
      pagingInfo: a!pagingInfo(
        startIndex: 1,
        batchSize: 1,
        sort: a!sortInfo(field: 'recordType!{c48c9eb9-96e3-4642-b9c5-63c67b6e023a}SO Demo Run.fields.{477c5b8e-0603-48fc-831f-7a72c52081da}id', ascending: false)
      )
    ).data,
    1,
    null
  ),
  local!stored: upper(trim(tostring(a!defaultValue(
    index(local!row, 'recordType!{c48c9eb9-96e3-4642-b9c5-63c67b6e023a}SO Demo Run.fields.{ab89aaee-1b2a-44a0-b45e-0376c5fee805}dataMode', null),
    ""
  )))),
  if(or(local!stored = "DATABRICKS", local!stored = "BOTH"), local!stored, "SNOWFLAKE")
)
