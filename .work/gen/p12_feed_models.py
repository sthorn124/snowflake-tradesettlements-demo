#!/usr/bin/env python3
"""Phase 12 (prompts/010): the node definitions of SO_simulateFeedDatabricks and
SO_resetSessionDatabricks, written with expand.py's @{...} record tokens.

Usage: python3 p12_feed_models.py   (writes p12_feed_models.json.t, then run
       python3 expand.py p12_feed_models.json.t p12_feed_models.json)

The two models are the Databricks counterparts of the Snowflake procedures SIMULATE_FEED and
RESET_SESSION (snowflake/simulate-reset-procedures.sql), with SO_simulateRun's and
SO_resetRun's P4-VERIFY refusal in front. Writes go through Write Records and Delete Records on
the Databricks record types, which run as the service principal of SO Databricks Data Source.
"""
import json

LOAD_REFUSE_P4 = "REFUSED: P4-VERIFY is the built-in test data, not a demo run. Nothing was sent to Databricks."
RESET_REFUSE_P4 = "REFUSED: P4-VERIFY is the built-in test data, not a demo run. Nothing was deleted."


def q(s):
    """A SAIL text literal."""
    return '"' + s.replace('"', '""') + '"'


def node(nid, typ, name, x, y, to, **kw):
    n = {"id": nid, "type": typ, "name": name, "coordinates": [x, y],
         "connections": [{"targetNodeId": t, "activityChained": False} for t in to]}
    n.update(kw)
    return n


def xor(nid, name, x, y, cond, yes, yes_label, no, no_label):
    n = node(nid, "core.4", name, x, y, [])
    n["connections"] = [{"targetNodeId": yes, "activityChained": False, "label": yes_label},
                        {"targetNodeId": no, "activityChained": False, "label": no_label}]
    n["decision"] = {"conditions": [{"expression": cond, "targetNodeId": yes, "label": yes_label}],
                     "defaultPath": no}
    return n


UNATTENDED = {"attended": False, "runAs": "INITIATOR"}


def script(nid, name, x, y, to, outputs):
    return node(nid, "internal.16", name, x, y, to,
                data={"inputs": [], "customInputs": [], "outputs": [],
                      "customOutputs": [{"expression": e, "saveInto": pv} for pv, e in outputs]},
                assignment=UNATTENDED)


def write(nid, name, x, y, to, records):
    return node(nid, "internal3.write_records_to_source_23r3", name, x, y, to,
                data={"inputs": [{"name": "Records", "expression": records},
                                 {"name": "PauseOnError", "value": 0},
                                 {"name": "CaptureEvents", "value": 0}],
                      "outputs": [{"name": "ErrorOccurred", "saveInto": "pv!errorOccurred"},
                                  {"name": "Error", "saveInto": "pv!error"}]},
                assignment=UNATTENDED)


def delete(nid, name, x, y, to, records, count_pv):
    return node(nid, "internal3.delete_records_from_source_23r4", name, x, y, to,
                data={"inputs": [{"name": "Records", "expression": records},
                                 {"name": "PauseOnError", "value": 0},
                                 {"name": "Version", "value": 6}],
                      "outputs": [{"name": "CountOfRecordsDeleted", "saveInto": count_pv},
                                  {"name": "ErrorOccurred", "saveInto": "pv!errorOccurred"},
                                  {"name": "Error", "saveInto": "pv!error"}]},
                assignment=UNATTENDED)


START = node(1, "core.0", "Start", 100, 200, [3])
END = node(2, "core.1", "End", 1500, 200, [], eventProducers=[{"type": "TERMINATE"}])
P4 = '=a!defaultValue(pv!runName, "") = "P4-VERIFY"'
CHECK_OUTPUTS = [("pv!refusal", "=rule!SO_demoRunIds(pv!runName).refusal"),
                 ("pv!runCode", "=rule!SO_demoRunIds(pv!runName).code"),
                 ("pv!ids", "=rule!SO_demoRunIds(pv!runName).ids")]
REFUSED = "=a!isNotNullOrEmpty(pv!refusal)"
FAILED = "=a!defaultValue(pv!errorOccurred, false())"
FAIL_MSG = '="Databricks write failed: " & tostring(pv!error)'


def count(rt, extra=""):
    return ("a!queryRecordType(recordType: @{%s}, fields: @{%s.tradeId}, "
            "filters: {a!queryFilter(field: @{%s.tradeId}, operator: \"in\", value: pv!ids)%s}, "
            "pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: true).totalCount"
            % (rt, rt, rt, extra))


LOAD_REPORT = ("=a!localVariables("
               "local!trades: " + count("D") + ", "
               "local!predictions: " + count("Q") + ", "
               "local!highOrCritical: " + count("Q", ", a!queryFilter(field: @{Q.riskTier}, operator: \"in\", value: {\"High\", \"Critical\"})") + ", "
               "\"OK run=\" & pv!runCode & \" trades=\" & local!trades & \" predictions=\" & local!predictions"
               " & \" high_or_critical=\" & local!highOrCritical)")

load_nodes = [
    START,
    xor(3, "Built-in test data?", 230, 200, P4, 4, "P4-VERIFY - refuse", 5, "demo run - check the name"),
    script(4, "Refuse built-in test data", 230, 360, [2], [("pv!message", "=" + q(LOAD_REFUSE_P4))]),
    script(5, "Check the run name", 370, 200, [6], CHECK_OUTPUTS + [("pv!loadedAt", "=now()")]),
    xor(6, "Run name refused?", 510, 200, REFUSED, 7, "refused - stop", 8, "good name - write"),
    script(7, "Refuse the run name", 510, 360, [2], [("pv!message", "=pv!refusal")]),
    write(8, "Write the 15 trades (SO Databricks Trade)", 650, 200, [9],
          "=rule!SO_demoFeedDatabricksRecords(runCode: pv!runCode, loadedAt: pv!loadedAt).trades"),
    xor(9, "Trades written?", 790, 200, FAILED, 10, "failed - stop", 11, "written - predictions"),
    script(10, "Report the failed write", 930, 360, [2], [("pv!message", FAIL_MSG)]),
    write(11, "Write the 15 predictions (SO Databricks Trade Prediction)", 930, 200, [12],
          "=rule!SO_demoFeedDatabricksRecords(runCode: pv!runCode, loadedAt: pv!loadedAt).predictions"),
    xor(12, "Predictions written?", 1070, 200, FAILED, 10, "failed - stop", 13, "written - report"),
    script(13, "Count what was written", 1210, 200, [2], [("pv!message", LOAD_REPORT)]),
    END,
]

load_pvs = [
    {"name": "runName", "type": "Text", "isParameter": True, "isRequired": True},
    {"name": "message", "type": "Text"},
    {"name": "refusal", "type": "Text"},
    {"name": "runCode", "type": "Text"},
    {"name": "ids", "type": "Text", "multiple": True},
    {"name": "loadedAt", "type": "Date and Time"},
    {"name": "errorOccurred", "type": "Boolean"},
    {"name": "error", "type": "Text"},
]

RESET_REPORT = ('="OK run=" & pv!runCode & " trades_deleted=" & pv!tradesDeleted'
                ' & " predictions_deleted=" & pv!predictionsDeleted')

reset_nodes = [
    START,
    xor(3, "Built-in test data?", 230, 200, P4, 4, "P4-VERIFY - refuse", 5, "demo run - check the name"),
    script(4, "Refuse built-in test data", 230, 360, [2], [("pv!message", "=" + q(RESET_REFUSE_P4))]),
    script(5, "Check the run name", 370, 200, [6], CHECK_OUTPUTS),
    xor(6, "Run name refused?", 510, 200, REFUSED, 7, "refused - stop", 8, "good name - delete"),
    script(7, "Refuse the run name", 510, 360, [2], [("pv!message", "=pv!refusal")]),
    delete(8, "Delete the run's 15 predictions (SO Databricks Trade Prediction)", 650, 200, [9],
           "=a!forEach(items: pv!ids, expression: @{Q}(@{Q.tradeId}: fv!item))", "pv!predictionsDeleted"),
    xor(9, "Predictions deleted?", 790, 200, FAILED, 10, "failed - stop", 11, "deleted - trades"),
    script(10, "Report the failed delete", 930, 360, [2], [("pv!message", FAIL_MSG)]),
    delete(11, "Delete the run's 15 trades (SO Databricks Trade)", 930, 200, [12],
           "=a!forEach(items: pv!ids, expression: @{D}(@{D.tradeId}: fv!item))", "pv!tradesDeleted"),
    xor(12, "Trades deleted?", 1070, 200, FAILED, 10, "failed - stop", 13, "deleted - report"),
    script(13, "Report what was deleted", 1210, 200, [2], [("pv!message", RESET_REPORT)]),
    END,
]

reset_pvs = [
    {"name": "runName", "type": "Text", "isParameter": True, "isRequired": True},
    {"name": "message", "type": "Text"},
    {"name": "refusal", "type": "Text"},
    {"name": "runCode", "type": "Text"},
    {"name": "ids", "type": "Text", "multiple": True},
    {"name": "predictionsDeleted", "type": "Number (Integer)"},
    {"name": "tradesDeleted", "type": "Number (Integer)"},
    {"name": "errorOccurred", "type": "Boolean"},
    {"name": "error", "type": "Text"},
]

json.dump({"load": {"nodes": load_nodes, "processVariables": load_pvs},
           "reset": {"nodes": reset_nodes, "processVariables": reset_pvs}},
          open("p12_feed_models.json.t", "w"), indent=1)
print("wrote p12_feed_models.json.t")
