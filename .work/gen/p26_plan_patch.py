"""prompts/026 Part 1: SO_planForCase version 4 adds closeNote (and the input withCloseNote).
Reads .work/p20/SO_planForCase.sail (version 3, equal to the live copy), writes .work/p26/SO_planForCase.sail."""
import sys
src = open(sys.argv[1]).read()
EV = "'recordType!{eede988b-5576-4daa-a49c-fa962d90b16b}SO Settlement Case Event History"
hdr_old = " * usual (optional): what SO_usualDaysLate returned for this case, so a caller\n * that already has it (the case screen) does not query twice.\n */"
hdr_new = (" * usual (optional): what SO_usualDaysLate returned for this case, so a caller\n"
 " * that already has it (the case screen) does not query twice.\n"
 " *\n"
 " * FROM prompts/026 (2026-12-18) closeNote: the note SO_approvePlanCase writes\n"
 " * when Stock Loan Desk's confirmation closes the case, \"Closed automatically\n"
 " * when Stock Loan Desk confirmed the borrow of <short quantity>, under the plan\n"
 " * approved at <hh:mm>.\" The time is the case's newest Plan Approved event\n"
 " * (event type 8), read only when withCloseNote is true, so the form and the\n"
 " * screen run no extra query; with no such event closeNote is null.\n"
 " */")
assert src.count(hdr_old) == 1; src = src.replace(hdr_old, hdr_new)
anchor = "      local!securities: if(lower(a!defaultValue(local!asset, \"\")) = \"bond\", \"bonds\", \"shares\"),\n"
assert src.count(anchor) == 1
add = anchor + (
 "      /* The approval this close follows (prompts/026): read only when asked. */\n"
 "      local!approvedAt: if(\n"
 "        not(a!defaultValue(ri!withCloseNote, false())),\n"
 "        null,\n"
 "        index(\n"
 "          index(\n"
 "            a!queryRecordType(\n"
 f"              recordType: {EV}',\n"
 f"              fields: {{ {EV}.fields.{{2997cf09-138c-489d-a6ff-221de2e77243}}timestamp' }},\n"
 "              filters: a!queryLogicalExpression(\n"
 "                operator: \"AND\",\n"
 "                filters: {\n"
 f"                  a!queryFilter(field: {EV}.fields.{{6c3a39d8-6dc6-425d-ab58-1d72fb487426}}recordId', operator: \"=\", value: ri!caseId),\n"
 f"                  a!queryFilter(field: {EV}.fields.{{4b704e07-732c-4152-9906-ee8107cb8c1b}}eventTypeId', operator: \"=\", value: 8)\n"
 "                }\n"
 "              ),\n"
 "              pagingInfo: a!pagingInfo(\n"
 "                startIndex: 1,\n"
 "                batchSize: 1,\n"
 f"                sort: a!sortInfo(field: {EV}.fields.{{2997cf09-138c-489d-a6ff-221de2e77243}}timestamp', ascending: false)\n"
 "              )\n"
 "            ).data,\n"
 "            1,\n"
 "            null\n"
 "          ),\n"
 f"          {EV}.fields.{{2997cf09-138c-489d-a6ff-221de2e77243}}timestamp',\n"
 "          null\n"
 "        )\n"
 "      ),\n")
src = src.replace(anchor, add)
key_old = "        borrowCost: local!borrowCost,\n"
assert src.count(key_old) == 1
src = src.replace(key_old,
 "        closeNote: if(\n"
 "          a!isNullOrEmpty(local!approvedAt),\n"
 "          null,\n"
 "          \"Closed automatically when Stock Loan Desk confirmed the borrow of \" & local!shortQ\n"
 "            & \", under the plan approved at \" & text(local!approvedAt, \"hh:mm\") & \".\"\n"
 "        ),\n" + key_old)
open(sys.argv[2], "w").write(src)
print("ok", len(src))
