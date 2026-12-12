{
 "load": {
  "nodes": [
   {
    "id": 1,
    "type": "core.0",
    "name": "Start",
    "coordinates": [
     100,
     200
    ],
    "connections": [
     {
      "targetNodeId": 3,
      "activityChained": false
     }
    ]
   },
   {
    "id": 3,
    "type": "core.4",
    "name": "Built-in test data?",
    "coordinates": [
     230,
     200
    ],
    "connections": [
     {
      "targetNodeId": 4,
      "activityChained": false,
      "label": "P4-VERIFY - refuse"
     },
     {
      "targetNodeId": 5,
      "activityChained": false,
      "label": "demo run - check the name"
     }
    ],
    "decision": {
     "conditions": [
      {
       "expression": "=a!defaultValue(pv!runName, \"\") = \"P4-VERIFY\"",
       "targetNodeId": 4,
       "label": "P4-VERIFY - refuse"
      }
     ],
     "defaultPath": 5
    }
   },
   {
    "id": 4,
    "type": "internal.16",
    "name": "Refuse built-in test data",
    "coordinates": [
     230,
     360
    ],
    "connections": [
     {
      "targetNodeId": 2,
      "activityChained": false
     }
    ],
    "data": {
     "inputs": [],
     "customInputs": [],
     "outputs": [],
     "customOutputs": [
      {
       "expression": "=\"REFUSED: P4-VERIFY is the built-in test data, not a demo run. Nothing was sent to Databricks.\"",
       "saveInto": "pv!message"
      }
     ]
    },
    "assignment": {
     "attended": false,
     "runAs": "INITIATOR"
    }
   },
   {
    "id": 5,
    "type": "internal.16",
    "name": "Check the run name",
    "coordinates": [
     370,
     200
    ],
    "connections": [
     {
      "targetNodeId": 6,
      "activityChained": false
     }
    ],
    "data": {
     "inputs": [],
     "customInputs": [],
     "outputs": [],
     "customOutputs": [
      {
       "expression": "=rule!SO_demoRunIds(pv!runName).refusal",
       "saveInto": "pv!refusal"
      },
      {
       "expression": "=rule!SO_demoRunIds(pv!runName).code",
       "saveInto": "pv!runCode"
      },
      {
       "expression": "=rule!SO_demoRunIds(pv!runName).ids",
       "saveInto": "pv!ids"
      },
      {
       "expression": "=now()",
       "saveInto": "pv!loadedAt"
      }
     ]
    },
    "assignment": {
     "attended": false,
     "runAs": "INITIATOR"
    }
   },
   {
    "id": 6,
    "type": "core.4",
    "name": "Run name refused?",
    "coordinates": [
     510,
     200
    ],
    "connections": [
     {
      "targetNodeId": 7,
      "activityChained": false,
      "label": "refused - stop"
     },
     {
      "targetNodeId": 8,
      "activityChained": false,
      "label": "good name - write"
     }
    ],
    "decision": {
     "conditions": [
      {
       "expression": "=a!isNotNullOrEmpty(pv!refusal)",
       "targetNodeId": 7,
       "label": "refused - stop"
      }
     ],
     "defaultPath": 8
    }
   },
   {
    "id": 7,
    "type": "internal.16",
    "name": "Refuse the run name",
    "coordinates": [
     510,
     360
    ],
    "connections": [
     {
      "targetNodeId": 2,
      "activityChained": false
     }
    ],
    "data": {
     "inputs": [],
     "customInputs": [],
     "outputs": [],
     "customOutputs": [
      {
       "expression": "=pv!refusal",
       "saveInto": "pv!message"
      }
     ]
    },
    "assignment": {
     "attended": false,
     "runAs": "INITIATOR"
    }
   },
   {
    "id": 8,
    "type": "internal3.write_records_to_source_23r3",
    "name": "Write the 15 trades (SO Databricks Trade)",
    "coordinates": [
     650,
     200
    ],
    "connections": [
     {
      "targetNodeId": 9,
      "activityChained": false
     }
    ],
    "data": {
     "inputs": [
      {
       "name": "Records",
       "expression": "=rule!SO_demoFeedDatabricksRecords(runCode: pv!runCode, loadedAt: pv!loadedAt).trades"
      },
      {
       "name": "PauseOnError",
       "value": 0
      },
      {
       "name": "CaptureEvents",
       "value": 0
      }
     ],
     "outputs": [
      {
       "name": "ErrorOccurred",
       "saveInto": "pv!errorOccurred"
      },
      {
       "name": "Error",
       "saveInto": "pv!error"
      }
     ]
    },
    "assignment": {
     "attended": false,
     "runAs": "INITIATOR"
    }
   },
   {
    "id": 9,
    "type": "core.4",
    "name": "Trades written?",
    "coordinates": [
     790,
     200
    ],
    "connections": [
     {
      "targetNodeId": 10,
      "activityChained": false,
      "label": "failed - stop"
     },
     {
      "targetNodeId": 11,
      "activityChained": false,
      "label": "written - predictions"
     }
    ],
    "decision": {
     "conditions": [
      {
       "expression": "=a!defaultValue(pv!errorOccurred, false())",
       "targetNodeId": 10,
       "label": "failed - stop"
      }
     ],
     "defaultPath": 11
    }
   },
   {
    "id": 10,
    "type": "internal.16",
    "name": "Report the failed write",
    "coordinates": [
     930,
     360
    ],
    "connections": [
     {
      "targetNodeId": 2,
      "activityChained": false
     }
    ],
    "data": {
     "inputs": [],
     "customInputs": [],
     "outputs": [],
     "customOutputs": [
      {
       "expression": "=\"Databricks write failed: \" & tostring(pv!error)",
       "saveInto": "pv!message"
      }
     ]
    },
    "assignment": {
     "attended": false,
     "runAs": "INITIATOR"
    }
   },
   {
    "id": 11,
    "type": "internal3.write_records_to_source_23r3",
    "name": "Write the 15 predictions (SO Databricks Trade Prediction)",
    "coordinates": [
     930,
     200
    ],
    "connections": [
     {
      "targetNodeId": 12,
      "activityChained": false
     }
    ],
    "data": {
     "inputs": [
      {
       "name": "Records",
       "expression": "=rule!SO_demoFeedDatabricksRecords(runCode: pv!runCode, loadedAt: pv!loadedAt).predictions"
      },
      {
       "name": "PauseOnError",
       "value": 0
      },
      {
       "name": "CaptureEvents",
       "value": 0
      }
     ],
     "outputs": [
      {
       "name": "ErrorOccurred",
       "saveInto": "pv!errorOccurred"
      },
      {
       "name": "Error",
       "saveInto": "pv!error"
      }
     ]
    },
    "assignment": {
     "attended": false,
     "runAs": "INITIATOR"
    }
   },
   {
    "id": 12,
    "type": "core.4",
    "name": "Predictions written?",
    "coordinates": [
     1070,
     200
    ],
    "connections": [
     {
      "targetNodeId": 10,
      "activityChained": false,
      "label": "failed - stop"
     },
     {
      "targetNodeId": 13,
      "activityChained": false,
      "label": "written - report"
     }
    ],
    "decision": {
     "conditions": [
      {
       "expression": "=a!defaultValue(pv!errorOccurred, false())",
       "targetNodeId": 10,
       "label": "failed - stop"
      }
     ],
     "defaultPath": 13
    }
   },
   {
    "id": 13,
    "type": "internal.16",
    "name": "Count what was written",
    "coordinates": [
     1210,
     200
    ],
    "connections": [
     {
      "targetNodeId": 2,
      "activityChained": false
     }
    ],
    "data": {
     "inputs": [],
     "customInputs": [],
     "outputs": [],
     "customOutputs": [
      {
       "expression": "=a!localVariables(local!trades: a!queryRecordType(recordType: @{D}, fields: @{D.tradeId}, filters: {a!queryFilter(field: @{D.tradeId}, operator: \"in\", value: pv!ids)}, pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: true).totalCount, local!predictions: a!queryRecordType(recordType: @{Q}, fields: @{Q.tradeId}, filters: {a!queryFilter(field: @{Q.tradeId}, operator: \"in\", value: pv!ids)}, pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: true).totalCount, local!highOrCritical: a!queryRecordType(recordType: @{Q}, fields: @{Q.tradeId}, filters: {a!queryFilter(field: @{Q.tradeId}, operator: \"in\", value: pv!ids), a!queryFilter(field: @{Q.riskTier}, operator: \"in\", value: {\"High\", \"Critical\"})}, pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: true).totalCount, \"OK run=\" & pv!runCode & \" trades=\" & local!trades & \" predictions=\" & local!predictions & \" high_or_critical=\" & local!highOrCritical)",
       "saveInto": "pv!message"
      }
     ]
    },
    "assignment": {
     "attended": false,
     "runAs": "INITIATOR"
    }
   },
   {
    "id": 2,
    "type": "core.1",
    "name": "End",
    "coordinates": [
     1500,
     200
    ],
    "connections": [],
    "eventProducers": [
     {
      "type": "TERMINATE"
     }
    ]
   }
  ],
  "processVariables": [
   {
    "name": "runName",
    "type": "Text",
    "isParameter": true,
    "isRequired": true
   },
   {
    "name": "message",
    "type": "Text"
   },
   {
    "name": "refusal",
    "type": "Text"
   },
   {
    "name": "runCode",
    "type": "Text"
   },
   {
    "name": "ids",
    "type": "Text",
    "multiple": true
   },
   {
    "name": "loadedAt",
    "type": "Date and Time"
   },
   {
    "name": "errorOccurred",
    "type": "Boolean"
   },
   {
    "name": "error",
    "type": "Text"
   }
  ]
 },
 "reset": {
  "nodes": [
   {
    "id": 1,
    "type": "core.0",
    "name": "Start",
    "coordinates": [
     100,
     200
    ],
    "connections": [
     {
      "targetNodeId": 3,
      "activityChained": false
     }
    ]
   },
   {
    "id": 3,
    "type": "core.4",
    "name": "Built-in test data?",
    "coordinates": [
     230,
     200
    ],
    "connections": [
     {
      "targetNodeId": 4,
      "activityChained": false,
      "label": "P4-VERIFY - refuse"
     },
     {
      "targetNodeId": 5,
      "activityChained": false,
      "label": "demo run - check the name"
     }
    ],
    "decision": {
     "conditions": [
      {
       "expression": "=a!defaultValue(pv!runName, \"\") = \"P4-VERIFY\"",
       "targetNodeId": 4,
       "label": "P4-VERIFY - refuse"
      }
     ],
     "defaultPath": 5
    }
   },
   {
    "id": 4,
    "type": "internal.16",
    "name": "Refuse built-in test data",
    "coordinates": [
     230,
     360
    ],
    "connections": [
     {
      "targetNodeId": 2,
      "activityChained": false
     }
    ],
    "data": {
     "inputs": [],
     "customInputs": [],
     "outputs": [],
     "customOutputs": [
      {
       "expression": "=\"REFUSED: P4-VERIFY is the built-in test data, not a demo run. Nothing was deleted.\"",
       "saveInto": "pv!message"
      }
     ]
    },
    "assignment": {
     "attended": false,
     "runAs": "INITIATOR"
    }
   },
   {
    "id": 5,
    "type": "internal.16",
    "name": "Check the run name",
    "coordinates": [
     370,
     200
    ],
    "connections": [
     {
      "targetNodeId": 6,
      "activityChained": false
     }
    ],
    "data": {
     "inputs": [],
     "customInputs": [],
     "outputs": [],
     "customOutputs": [
      {
       "expression": "=rule!SO_demoRunIds(pv!runName).refusal",
       "saveInto": "pv!refusal"
      },
      {
       "expression": "=rule!SO_demoRunIds(pv!runName).code",
       "saveInto": "pv!runCode"
      },
      {
       "expression": "=rule!SO_demoRunIds(pv!runName).ids",
       "saveInto": "pv!ids"
      }
     ]
    },
    "assignment": {
     "attended": false,
     "runAs": "INITIATOR"
    }
   },
   {
    "id": 6,
    "type": "core.4",
    "name": "Run name refused?",
    "coordinates": [
     510,
     200
    ],
    "connections": [
     {
      "targetNodeId": 7,
      "activityChained": false,
      "label": "refused - stop"
     },
     {
      "targetNodeId": 8,
      "activityChained": false,
      "label": "good name - delete"
     }
    ],
    "decision": {
     "conditions": [
      {
       "expression": "=a!isNotNullOrEmpty(pv!refusal)",
       "targetNodeId": 7,
       "label": "refused - stop"
      }
     ],
     "defaultPath": 8
    }
   },
   {
    "id": 7,
    "type": "internal.16",
    "name": "Refuse the run name",
    "coordinates": [
     510,
     360
    ],
    "connections": [
     {
      "targetNodeId": 2,
      "activityChained": false
     }
    ],
    "data": {
     "inputs": [],
     "customInputs": [],
     "outputs": [],
     "customOutputs": [
      {
       "expression": "=pv!refusal",
       "saveInto": "pv!message"
      }
     ]
    },
    "assignment": {
     "attended": false,
     "runAs": "INITIATOR"
    }
   },
   {
    "id": 8,
    "type": "internal3.delete_records_from_source_23r4",
    "name": "Delete the run's 15 predictions (SO Databricks Trade Prediction)",
    "coordinates": [
     650,
     200
    ],
    "connections": [
     {
      "targetNodeId": 9,
      "activityChained": false
     }
    ],
    "data": {
     "inputs": [
      {
       "name": "Records",
       "expression": "=a!forEach(items: pv!ids, expression: @{Q}(@{Q.tradeId}: fv!item))"
      },
      {
       "name": "PauseOnError",
       "value": 0
      },
      {
       "name": "Version",
       "value": 6
      }
     ],
     "outputs": [
      {
       "name": "CountOfRecordsDeleted",
       "saveInto": "pv!predictionsDeleted"
      },
      {
       "name": "ErrorOccurred",
       "saveInto": "pv!errorOccurred"
      },
      {
       "name": "Error",
       "saveInto": "pv!error"
      }
     ]
    },
    "assignment": {
     "attended": false,
     "runAs": "INITIATOR"
    }
   },
   {
    "id": 9,
    "type": "core.4",
    "name": "Predictions deleted?",
    "coordinates": [
     790,
     200
    ],
    "connections": [
     {
      "targetNodeId": 10,
      "activityChained": false,
      "label": "failed - stop"
     },
     {
      "targetNodeId": 11,
      "activityChained": false,
      "label": "deleted - trades"
     }
    ],
    "decision": {
     "conditions": [
      {
       "expression": "=a!defaultValue(pv!errorOccurred, false())",
       "targetNodeId": 10,
       "label": "failed - stop"
      }
     ],
     "defaultPath": 11
    }
   },
   {
    "id": 10,
    "type": "internal.16",
    "name": "Report the failed delete",
    "coordinates": [
     930,
     360
    ],
    "connections": [
     {
      "targetNodeId": 2,
      "activityChained": false
     }
    ],
    "data": {
     "inputs": [],
     "customInputs": [],
     "outputs": [],
     "customOutputs": [
      {
       "expression": "=\"Databricks write failed: \" & tostring(pv!error)",
       "saveInto": "pv!message"
      }
     ]
    },
    "assignment": {
     "attended": false,
     "runAs": "INITIATOR"
    }
   },
   {
    "id": 11,
    "type": "internal3.delete_records_from_source_23r4",
    "name": "Delete the run's 15 trades (SO Databricks Trade)",
    "coordinates": [
     930,
     200
    ],
    "connections": [
     {
      "targetNodeId": 12,
      "activityChained": false
     }
    ],
    "data": {
     "inputs": [
      {
       "name": "Records",
       "expression": "=a!forEach(items: pv!ids, expression: @{D}(@{D.tradeId}: fv!item))"
      },
      {
       "name": "PauseOnError",
       "value": 0
      },
      {
       "name": "Version",
       "value": 6
      }
     ],
     "outputs": [
      {
       "name": "CountOfRecordsDeleted",
       "saveInto": "pv!tradesDeleted"
      },
      {
       "name": "ErrorOccurred",
       "saveInto": "pv!errorOccurred"
      },
      {
       "name": "Error",
       "saveInto": "pv!error"
      }
     ]
    },
    "assignment": {
     "attended": false,
     "runAs": "INITIATOR"
    }
   },
   {
    "id": 12,
    "type": "core.4",
    "name": "Trades deleted?",
    "coordinates": [
     1070,
     200
    ],
    "connections": [
     {
      "targetNodeId": 10,
      "activityChained": false,
      "label": "failed - stop"
     },
     {
      "targetNodeId": 13,
      "activityChained": false,
      "label": "deleted - report"
     }
    ],
    "decision": {
     "conditions": [
      {
       "expression": "=a!defaultValue(pv!errorOccurred, false())",
       "targetNodeId": 10,
       "label": "failed - stop"
      }
     ],
     "defaultPath": 13
    }
   },
   {
    "id": 13,
    "type": "internal.16",
    "name": "Report what was deleted",
    "coordinates": [
     1210,
     200
    ],
    "connections": [
     {
      "targetNodeId": 2,
      "activityChained": false
     }
    ],
    "data": {
     "inputs": [],
     "customInputs": [],
     "outputs": [],
     "customOutputs": [
      {
       "expression": "=\"OK run=\" & pv!runCode & \" trades_deleted=\" & pv!tradesDeleted & \" predictions_deleted=\" & pv!predictionsDeleted",
       "saveInto": "pv!message"
      }
     ]
    },
    "assignment": {
     "attended": false,
     "runAs": "INITIATOR"
    }
   },
   {
    "id": 2,
    "type": "core.1",
    "name": "End",
    "coordinates": [
     1500,
     200
    ],
    "connections": [],
    "eventProducers": [
     {
      "type": "TERMINATE"
     }
    ]
   }
  ],
  "processVariables": [
   {
    "name": "runName",
    "type": "Text",
    "isParameter": true,
    "isRequired": true
   },
   {
    "name": "message",
    "type": "Text"
   },
   {
    "name": "refusal",
    "type": "Text"
   },
   {
    "name": "runCode",
    "type": "Text"
   },
   {
    "name": "ids",
    "type": "Text",
    "multiple": true
   },
   {
    "name": "predictionsDeleted",
    "type": "Number (Integer)"
   },
   {
    "name": "tradesDeleted",
    "type": "Number (Integer)"
   },
   {
    "name": "errorOccurred",
    "type": "Boolean"
   },
   {
    "name": "error",
    "type": "Text"
   }
  ]
 }
}