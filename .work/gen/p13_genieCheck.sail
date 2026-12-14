/* prompts/013 Part 1 check, read through validateExpression's index error (no object created).
   For each case of the DEMO session: status, fail reason, score, the counterparty as SO_dataRef
   reads it in DATABRICKS mode, the "Genie:" sentence of the newest comment with no author
   (the agent's assessment), and that counterparty's FAILED rows in SO Databricks Settlement
   History counted by fail reason. */
index({"ok"}, a!localVariables(
  local!m: "DATABRICKS",
  local!fId: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{4712df58-1d47-4398-b6f8-16d0f00531b3}caseID',
  local!fTrade: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{e030ef7d-9626-47f2-90ca-fe586a435e6f}tradeID',
  local!fSess: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{1f2150e5-7908-447c-a9a7-0483983c6693}sessionID',
  local!fStatus: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{b45a436e-95b4-4c9e-9808-65e017cb446b}status',
  local!fReason: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{61aca3bf-502f-41af-8996-e91de5d1b8ad}failReason',
  local!fScore: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case.fields.{fe73bdaa-5959-4ca5-97e9-82ccf8d7ade1}confidenceScore',
  local!fCpName: rule!SO_dataRef(dataMode: local!m, key: "case.counterparty.name"),
  local!fCpId: rule!SO_dataRef(dataMode: local!m, key: "case.trade.counterpartyId"),
  local!cId: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{fe1abf25-394d-44ad-a3d6-3903b1f3012c}id',
  local!cCase: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{387260a3-561d-4cd3-9df7-d65a5cc775b6}caseId',
  local!cText: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{2bb72559-6a2b-4624-b156-efc8237287ce}commentText',
  local!cAuthor: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment.fields.{ffa2f4eb-64b5-4a09-9f05-85fcd3f24d04}author',
  local!hCp: rule!SO_dataRef(dataMode: local!m, key: "history.counterpartyId"),
  local!hStatus: rule!SO_dataRef(dataMode: local!m, key: "history.status"),
  local!hReason: rule!SO_dataRef(dataMode: local!m, key: "history.failReason"),
  local!hTrade: rule!SO_dataRef(dataMode: local!m, key: "history.tradeId"),
  local!cases: a!queryRecordType(
    recordType: 'recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case',
    fields: { local!fId, local!fTrade, local!fStatus, local!fReason, local!fScore, local!fCpName, local!fCpId },
    filters: a!queryFilter(field: local!fSess, operator: "=", value: "DEMO"),
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 20, sort: a!sortInfo(field: local!fId, ascending: true))
  ).data,
  "AS " & loggedInUser() & " | " & text(gmt(now()), "yyyy-mm-dd hh:mm:ss") & " | DEMO cases " & length(local!cases) & " >> " &
  joinarray(
    a!forEach(
      items: local!cases,
      expression: a!localVariables(
        local!c: fv!item,
        local!cp: local!c[local!fCpId],
        local!rows: a!queryRecordType(
          recordType: 'recordType!{c8cdbb02-1f27-4a90-933b-752f65b0f617}SO Case Comment',
          fields: { local!cId, local!cText },
          filters: {
            a!queryFilter(field: local!cCase, operator: "=", value: local!c[local!fId]),
            a!queryFilter(field: local!cAuthor, operator: "is null")
          },
          pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1, sort: a!sortInfo(field: local!cId, ascending: false))
        ).data,
        local!txt: if(a!isNullOrEmpty(local!rows), "", tostring(local!rows[1][local!cText])),
        local!pos: if(local!txt = "", 0, find("Genie:", local!txt)),
        local!end: if(local!pos = 0, 0, find(". ", local!txt, local!pos)),
        local!genie: if(local!pos = 0, "NO GENIE SENTENCE",
          if(local!end = 0, mid(local!txt, local!pos, 600), mid(local!txt, local!pos, local!end - local!pos + 1))),
        local!hist: a!queryRecordType(
          recordType: rule!SO_dataRef(dataMode: local!m, key: "rt.history"),
          fields: a!aggregationFields(
            groupings: a!grouping(field: local!hReason, alias: "r"),
            measures: a!measure(function: "COUNT", field: local!hTrade, alias: "n")
          ),
          filters: {
            a!queryFilter(field: local!hCp, operator: "=", value: local!cp),
            a!queryFilter(field: local!hStatus, operator: "=", value: "FAILED")
          },
          pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 10)
        ).data,
        "[case " & local!c[local!fId] & " " & local!c[local!fTrade] & " | " & local!c[local!fStatus]
          & " | " & local!c[local!fReason] & " | score " & local!c[local!fScore]
          & " | cp " & local!c[local!fCpName] & " (" & local!cp & ")"
          & " | len " & len(local!txt) & " | " & local!genie
          & " | FAILED history: " & joinarray(a!forEach(local!hist, fv!item.r & "=" & fv!item.n), ", ")
          & " total=" & sum(a!forEach(local!hist, fv!item.n)) & "]"
      )
    ),
    " "
  )
))
