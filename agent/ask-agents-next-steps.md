# The chat agents: steering the buttons under an answer

**DRAFT, 2026-12-28. Not applied, and not tested on NY.** Given to Scott by the planning chat that evening, for a trial on `SO_AskAgentBoth` first.

Under a chat answer, the agent chat component can show buttons. A click sends the button's words as the next question. Appian's docs (Agent Chat Component, 26.12, "Suggested actions") say the agent decides whether there is a clear next step, and that the behaviour is automatic. They give no parameter and no instruction that controls it. So the section below is a steer, and it may not take.

The questions are the ones the chat's welcome text already lists (`SO_caseChat`).

## For `SO_AskAgentBoth`

Paste at the very end of the instructions.

```text
### Suggested next steps
After each answer, the only next steps you may suggest are questions from the list below. Suggest up to three, in the order listed, and leave out any question the person has already asked in this conversation. Write each one exactly as listed, with the counterparty name and the asset class from the context filled in. For a name that ends in s, write the possessive with an apostrophe alone, as in Horizon Securities'. Leave out the question about being short of shares unless the fail reason in the context is insufficient securities. If the context is empty, suggest nothing. Never write these questions in your reply itself.
- Does <counterparty name>'s record back up this prediction?
- How late has <counterparty name> delivered when it was short of shares?
- How unusual is this trade?
- How does <counterparty name>'s settlement fail rate compare with the rest of the book?
- What are the most common fail reasons for <asset class> trades?
```

## For `SO_AskAgentSnowflake` and `SO_AskAgentDatabricks`

The same section without its first question. Only the both-mode agent has the rule that splits that question across the two platforms.

```text
### Suggested next steps
After each answer, the only next steps you may suggest are questions from the list below. Suggest up to three, in the order listed, and leave out any question the person has already asked in this conversation. Write each one exactly as listed, with the counterparty name and the asset class from the context filled in. For a name that ends in s, write the possessive with an apostrophe alone, as in Horizon Securities'. Leave out the question about being short of shares unless the fail reason in the context is insufficient securities. If the context is empty, suggest nothing. Never write these questions in your reply itself.
- How late has <counterparty name> delivered when it was short of shares?
- How unusual is this trade?
- How does <counterparty name>'s settlement fail rate compare with the rest of the book?
- What are the most common fail reasons for <asset class> trades?
```

## The trial

On the main case in both mode, ask the first question from the welcome text. Pass: the buttons under the answer are the next three questions on the list, a click is answered, and the reply and the platform boxes read as before. Fail: the buttons are still the agent's own, there are none, or the reply now ends with a list of questions. On a fail, delete the section.
