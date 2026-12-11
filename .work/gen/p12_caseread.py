"""Writes the two throwaway reader rules of prompts/009 Part 2 and Part 4: the
17 standing cases (session P4-VERIFY), nine fields each, read once through the
case's `trade` relationship (Snowflake) and once through `databricksTrade`
(Databricks). Both return the same list of maps, so they compare directly."""
import sys
C = "'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case"
CASEID = C + ".fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID'"
TRADEID = C + ".fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID'"
SESSION = C + ".fields.{1f2150e5-7908-447c-a9a7-0483983c6693}sessionID'"
PATHS = {
 "SF": dict(t="1507a3f2-0feb-4df3-80f8-7b1a28e192c7}trade", inst="2cbb6339-86b2-4618-8f47-59aa1081075e}instrument",
            cp="eab4eb75-cb43-43fc-a4a5-bea724b02294}counterparty", pr="7f009e9f-4b6e-4372-beb0-4b155aa300d5}tradePredictions",
            desk="343aa2d4-b980-4120-80d2-7222e8d2a0cd", direction="bfa7d560-8c0e-49a4-8750-f72d72b461fa", notional="80c0a476-8c55-482c-b799-e6fbec4124ab",
            ticker="8efffa50-ca97-41a1-94e7-301837f8f02f", iname="e2643956-8272-47e9-b49b-5ff05b40ef4d",
            cpname="fe62f734-a3ee-4804-82e1-f8ca342ef25e", cptier="9ae9a3a0-34ab-4406-9e42-26d373c6049a",
            pfail="ae03e55e-3c7b-4d4c-9000-5ec053f552a6", ptier="62c6c878-1193-4cdc-848a-b073854bb077"),
 "DB": dict(t="22080c0c-bbed-4f50-9d92-d7d3e27e7709}databricksTrade", inst="eea3c531-4ab0-49c4-a577-fb778d942674}instrument",
            cp="ff841e87-8be1-4152-80d2-ba5630df63a9}counterparty", pr="24e7272c-d047-49c5-9439-50c2dc4acfd9}tradePredictions",
            desk="67e6203f-0c5e-4549-b857-8bd1a60f33c1", direction="33db16ca-30cf-4d61-9ab9-e1f001072d78", notional="0d703f35-cda1-4120-aec8-f5c768c2b4e5",
            ticker="98aa2731-af25-4783-9a69-8678fa548445", iname="1c822ec1-8418-46b4-b740-fd31e7361941",
            cpname="058e3744-6cb0-40db-89e4-1a097afd2d42", cptier="cb0c263c-5a1d-4576-bbad-9802c0dceea1",
            pfail="56778571-1863-4777-b1e8-9b0950fb2581", ptier="3c588950-7f36-4322-8407-4719fb9fa2e5"),
}
def body(side):
    p = PATHS[side]
    t = f"{C}.relationships.{{{p['t']}"
    f = {
      "desk": f"{t}.fields.{{{p['desk']}}}desk'",
      "direction": f"{t}.fields.{{{p['direction']}}}direction'",
      "notional": f"{t}.fields.{{{p['notional']}}}notional'",
      "ticker": f"{t}.relationships.{{{p['inst']}.fields.{{{p['ticker']}}}ticker'",
      "instrumentName": f"{t}.relationships.{{{p['inst']}.fields.{{{p['iname']}}}name'",
      "counterpartyName": f"{t}.relationships.{{{p['cp']}.fields.{{{p['cpname']}}}name'",
      "counterpartyRiskTier": f"{t}.relationships.{{{p['cp']}.fields.{{{p['cptier']}}}riskTier'",
      "failProbability": f"{t}.relationships.{{{p['pr']}.fields.{{{p['pfail']}}}failProbability'",
      "riskTier": f"{t}.relationships.{{{p['pr']}.fields.{{{p['ptier']}}}riskTier'",
    }
    fields = ",\n    ".join([CASEID, TRADEID] + list(f.values()))
    m = ",\n    ".join([f"caseId: fv!item[{CASEID}]", f"tradeId: fv!item[{TRADEID}]"] + [f"{k}: fv!item[{v}]" for k, v in f.items()])
    return f"""/* zz throwaway, Phase 12 session 2 (prompts/009 Part 2 and Part 4): the 17 standing
   cases, nine fields read through {'trade (Snowflake)' if side == 'SF' else 'databricksTrade (Databricks)'}. Delete in the same session. */
a!forEach(
  items: a!queryRecordType(
    recordType: 'recordType!{{09405a10-06c7-4368-9d5e-41a148dffd15}}SO Settlement Case',
    fields: {{
    {fields}
    }},
    filters: a!queryFilter(field: {SESSION}, operator: "=", value: "P4-VERIFY"),
    pagingInfo: a!pagingInfo(1, 50, a!sortInfo(field: {CASEID}, ascending: true))
  ).data,
  expression: a!map(
    {m}
  )
)
"""
for side in ("SF", "DB"):
    open(f"zz_p12CaseRead{side}.sail", "w").write(body(side))
