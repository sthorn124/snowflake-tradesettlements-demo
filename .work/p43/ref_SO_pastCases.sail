/* SO_pastCases (prompts/022, 2026-12-17)
 * How this desk's own closed cases with one counterparty, for one fail reason, on one
 * side of the trade, ended: read from SO Past Case (Appian's own database, permanent,
 * never touched by Prepare, Reset or the re-date), counted by resolution.
 *
 * Returns a!map(
 *   count       — the matching cases (N);
 *   rows        — those cases, newest first (closedOn, then id, descending);
 *   resolution  — the most common resolution (ties: the order of the table below);
 *   topCount    — how many cases ended that way (a);
 *   finding     — null when N < 3, otherwise:
 *     "<a> of <N> past cases <how they ended>." then
 *     "Those settled on time." or "Those settled <D> days late on average." then, when
 *     N > a, "The other <N − a> settled on time." or "... <D> days late on average."
 *     D to one decimal place; daysLate is how many days after the intended date we
 *     settled what we owed, 0 for on time.
 * )
 * Rows with closedDaysAgo filled (the Supervisor page's 30-day rows, prompts/024) are
 * never read: this rule sees rows 1 to 35 only.
 * The finding is evidence: SO_caseContext gives it to the triage agent and SO_caseDetail
 * shows it. It changes no score, lane or remediation, and is not stored on the case.
 */
a!localVariables(
  local!rt: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case',
  local!fId: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{d11f09ba-ffea-4818-ac22-13b12b9bb853}id',
  local!fCp: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{43d56bf1-211d-42ca-9122-c44c6bc9e7bf}counterpartyId',
  local!fCpName: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{2d4c78fb-9cc8-49c8-b4c6-38e3421b6814}counterpartyName',
  local!fReason: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{fe0bdba2-8985-4f34-8267-ff0747a7a129}failReason',
  local!fDir: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{8f404dfd-e96f-4e26-978e-9ea0fa5016d4}direction',
  local!fTicker: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{719f44ba-e6b2-48e1-b717-df63a1389299}ticker',
  local!fIName: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{bd2c266f-d619-4a6d-9d4b-e16b05fc0d02}instrumentName',
  local!fNotional: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{3fedea13-3373-45f5-9712-5884c30aa28e}notional',
  local!fCcy: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{7599dc4f-e5df-4c7c-9437-5451bc8bcc0f}currency',
  local!fOpened: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{b3394d65-aea3-420a-ae83-1b4dad162406}openedOn',
  local!fClosed: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{03898c56-92ec-4971-8304-7677b21780ee}closedOn',
  local!fRes: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{f521a81a-4226-49f4-889e-aec196c6fb74}resolution',
  local!fDays: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{b604cfea-01d3-49ff-a309-fcc0bf4dceec}daysLate',
  local!fBy: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{dc7ec7bd-ab0e-4027-8a0d-ac7d5644d8af}closedBy',
  local!fNote: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{26b30bb4-1c29-4f4d-b3c5-e5f3ad37adf3}note',

  local!cp: trim(a!defaultValue(ri!counterpartyId, "")),
  local!reason: trim(a!defaultValue(ri!failReason, "")),
  local!dir: upper(trim(a!defaultValue(ri!direction, ""))),
  local!ready: and(local!cp <> "", local!reason <> "", local!dir <> ""),

  local!rows: if(
    not(local!ready),
    {},
    a!queryRecordType(
      recordType: local!rt,
      fields: {
        local!fId, local!fCp, local!fCpName, local!fReason, local!fDir, local!fTicker, local!fIName,
        local!fNotional, local!fCcy, local!fOpened, local!fClosed, local!fRes, local!fDays, local!fBy, local!fNote
      },
      filters: a!queryLogicalExpression(
        operator: "AND",
        filters: {
          a!queryFilter(field: local!fCp, operator: "=", value: local!cp),
          a!queryFilter(field: local!fReason, operator: "=", value: local!reason),
          a!queryFilter(field: local!fDir, operator: "=", value: local!dir),
          /* prompts/024: the 30-day rows (closedDaysAgo filled) feed the Supervisor
             page's figures only and are never this desk's case history here. */
          a!queryFilter(
            field: 'recordType!{08e35598-1e37-4b9c-a832-c63245f61165}SO Past Case.fields.{67e21305-357d-49ef-884d-ebad54305fd4}closedDaysAgo',
            operator: "is null"
          )
        }
      ),
      pagingInfo: a!pagingInfo(
        startIndex: 1,
        batchSize: 500,
        sort: {
          a!sortInfo(field: local!fClosed, ascending: false),
          a!sortInfo(field: local!fId, ascending: false)
        }
      )
    ).data
  ),
  local!n: count(local!rows),
  local!res: if(local!n = 0, touniformstring({}), touniformstring(local!rows[local!fRes])),
  local!days: if(local!n = 0, tointeger({}), tointeger(a!forEach_26r10(items: local!rows, expression: a!defaultValue(fv!item[local!fDays], 0)))),

  /* The resolution codes in the canon's order, with how each reads after "past cases". */
  local!codes: {
    "Settled - Borrow Executed", "Settled - Partial Release", "Settled - Funding Received",
    "Settled - Corrected", "Settled - No Action", "Escalated - Credit Risk", "Failed - Penalty Accrued"
  },
  local!reads: {
    "were covered by a borrow", "settled in part and waited for the balance", "were funded",
    "were corrected and resubmitted", "needed no action", "went to credit risk", "failed and accrued a penalty"
  },
  /* Codes the canon does not list are counted too, after the canon's, in the order met. */
  local!others: if(local!n = 0, touniformstring({}), difference(union(local!res, local!res), local!codes)),
  local!cands: append(local!codes, touniformstring(local!others)),
  local!counts: tointeger(a!forEach_26r10(items: local!cands, expression: count(wherecontains(fv!item, local!res)))),
  local!topIdx: if(local!n = 0, 0, index(wherecontains(tointeger(max(local!counts)), local!counts), 1, 0)),
  local!top: if(local!topIdx = 0, null, local!cands[local!topIdx]),
  local!a: if(local!topIdx = 0, 0, local!counts[local!topIdx]),
  local!topRead: if(
    local!topIdx = 0, "",
    if(local!topIdx <= count(local!codes), local!reads[local!topIdx], "were resolved as " & local!top)
  ),
  local!inTop: if(local!n = 0, tointeger({}), wherecontains(local!top, local!res)),
  local!outTop: if(local!n = 0, tointeger({}), difference(enumerate(local!n) + 1, local!inTop)),
  local!avgTop: if(count(local!inTop) = 0, 0, round_26r11(average(index(local!days, local!inTop, {})), 1)),
  local!avgOut: if(count(local!outTop) = 0, 0, round_26r11(average(index(local!days, local!outTop, {})), 1)),

  a!map(
    count: local!n,
    rows: local!rows,
    resolution: local!top,
    topCount: local!a,
    finding: if(
      local!n < 3,
      null,
      local!a & " of " & local!n & " past cases " & local!topRead & ". "
        & "Those settled " & if(local!avgTop = 0, "on time", text(local!avgTop, "0.0") & " days late on average") & "."
        & if(
            local!n > local!a,
            " The other " & (local!n - local!a) & " settled "
              & if(local!avgOut = 0, "on time", text(local!avgOut, "0.0") & " days late on average") & ".",
            ""
          )
    )
  )
)
