# Integrations

Part of the `appian-supplemental` skill, whose `SKILL.md` says what wins and how an entry is read (§1). Read this file before the first write to an integration or a connected system in a chat, and before trusting what one reads back.

## Integrations

- **AN HTTP INTEGRATION'S "AUTOMATICALLY CONVERT … TO JSON" CAN SHOW CHECKED AND STILL SEND THE APPIAN TEXT RENDERING OF A MAP.** Measured on an integration configured over the Dev MCP; the configuration, the contradiction and the fix follow. (m ≤26.6.105 · integration/auto-json-sends-text-form)
  - Content Type JSON, the checkbox shown checked in Designer, body expression an `a!map(…)`.
  - The remote API received `[key:value,…,nested:[k:v]]` — Appian's text form, not JSON — and rejected it with a 400.
  - Appian raised nothing; the only signal was the remote's error quoting the body.
  - This contradicts the Integration Object docs, which say a dictionary passed with JSON selected is converted automatically. **Working form: make the body expression return the finished JSON string** — `a!toJson(<full payload map>, false)` — with automatic conversion OFF and Content Type still JSON.
  - Two sub-facts from the fix: `a!toJson()` rejects a bare Text value (it needs a map, dictionary, CDT, record or list); and a JSON object key that is not a valid SAIL identifier (e.g. `"1"`) is built with `a!update(a!map(), "1", value)`, which `a!toJson` emits as an object key.
  - Prove the body by evaluating the same expression in a throwaway rule, not by reading the integration back (next entry).
- **AN INTEGRATION'S EXPRESSION PROPERTIES READ BACK OVER THE DEV MCP WITH LEGACY VERSIONED FUNCTION NAMES THAT DO NOT MATCH WHAT RUNS.** So a readback of an integration is not a copy of the integration: verify its expression by evaluating the as-sent text in a throwaway rule, verify flags visually in Designer, and treat one live call as the proof. (m ≤26.6.105 · getIntegration/readback-not-a-copy)
  - **The rewrite:** sent `a!toJson(…)` / `a!fromJson(…)`; both `updateIntegration` and a fresh `getIntegration` return `a!toJson_17r1(…)` / `a!fromJson_19r2(…)`.
  - **Not evaluable as written:** an expression rule containing the readback text verbatim fails validation (`Rule 'tojson' has 1 parameters, but instead passed 2 parameters`), yet the stored two-argument call executed at runtime.
  - **Booleans too:** a boolean property set to `false` reads back `null`.
