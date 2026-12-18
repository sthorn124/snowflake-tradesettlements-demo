# Phase 12, session 25: the watchlist grid fits its width, and the case screen says what happened

Two changes, to `SO_analystWatchlist` and `SO_caseDetail`. No script, no agent change, no data change. Every figure and word not named below stays as it is.

Scott ruled on 2026-12-18 that this goes straight to a prompt with no mockup ("just put it all in a prompt right now please"). He will test the screens himself.

## Part 1: the watchlist grid stops scrolling sideways

Since `prompts/030`, the Needs your action grid scrolls horizontally. The Fail risk and Agent cells put their bar after `char(10)` in a rich text field that also has `preventWrapping: true`. That setting pulls the second line back onto the first, so "75% Critical ▇▇▇▇▇▇▇▇" and "Held · 40 ▇▇▇▇┃▇▇" each render as one long line that cannot shrink. `project.md` already warns against this pairing (Working style, "a fixed-glyph bar must own its line").

- **In both queues (Needs your action and Escalated):** remove `preventWrapping` from the Fail risk cell and from the Agent cell, so each bar sits on its own line under its number, as the approved mockup draws it.
- **Then read the docs on when a read-only grid scrolls horizontally, and check this grid's column widths against them.** If the widths alone can still add up past the grid's width with the side panel open, move the grid's columns to relative widths as the project's grid rule says (Working style, "Grids"): budget each from the longest unbroken word it must hold, header included.
- Nothing else in the grid changes: columns, order, words, colours, tints, Next step and the strip stay as they are.

## Part 2: the agent card on the case screen

Scott, 2026-12-18: the evidence area is "too much information being presented at once", the email exchange "is kinda confusing as to what it is exactly", and "it needs to be clear what happened when we open the case (with us reaching out to diamond trust and them responding)".

### A. "What happened" at the top of the agent card

Directly under the card's first line ("Appian agent · AI · SO Triage Agent · <time>" and the lane tag), above Proposed remediation. A heading "WHAT HAPPENED" in SMALL bold `#6E7885`, then one line per step, oldest first. Each line is the time ("HH:mm", the viewer's zone) in SMALL `#6E7885`, two spaces, then the sentence in STANDARD ink.

1. **Case opened.** Time: the case's Case Created event. Read the event types to find it; do not assume its id. "Case opened. <platform> scored the trade <N>% likely to fail (<tier>)." The platform is the one the header's fail probability is read from. N and the tier are as the header shows them.
2. **Our request,** when the case has a DELIVERY_REQUEST message. Time: its `sentOn`. "We asked <its toName> to confirm delivery. Sent automatically when the case opened."
3. **Their reply,** when the case has a SELLER_REPLY message. Time: its `sentOn`. "<its fromName> replied: <the first two sentences of the stored `sellerFinding`>" then a link "→ Read the exchange".
   - The link opens both messages in place under the line, oldest first. Each shows "<fromName> → <toName> · <HH:mm>" in SMALL `#6E7885`, then its subject in bold, then its body.
   - While open, the link reads "Hide the exchange". It is closed when the page loads.
4. **The agent,** on a scored case. Time: the agent's run time, as on the card's first line. "The Appian agent read the reply and proposed the plan below." on a case with a reply, otherwise "The Appian agent assessed the case and proposed the fix below."

A line whose fact is missing is left out. The block is left out when no line has anything to show.

### B. The decision part

Proposed remediation, the score, Why this fix, Why held, The plan, What it protects and Read the full assessment stay exactly as they are.

### C. "What the agent checked" collapses to one line

Replace the evidence heading and the row of panes under it with one line:

> **What the agent checked** · <N> sources · <time> · <sources> · Show ⌄

- `<N>` and `<time>` are as the heading shows them today.
- `<sources>` names each pane shown today, in today's order, separated by " · ":
  - "Seller's reply";
  - "<count> past cases";
  - "[Snowflake logo] Cortex Agent";
  - "[Databricks logo] Genie".
  Each logo comes from `SO_snowflakeMark` or `SO_databricksMark`, as the panes' logos do today.
- "Show ⌄" reads "Hide ⌃" while the area is open. It is closed when the page loads.

**When open, each source is one full-width card, stacked in the same order,** with today's top bar colour.
- Each card's header is today's pane header: "Appian · Seller's reply", "Appian · Past cases", "[logo] Snowflake · Cortex Agent", "[logo] Databricks · Genie".
- A source with two findings shows them side by side, each half the card's width.
- Each finding keeps today's question label, headline and detail.
- **Today's lineage box becomes one muted line under the finding** (SMALL `#6E7885`): "Where from: <asked of Genie | asked of the Cortex agent | read live> · <table> · → <record link>", with the same words, table and link as today.
- **The seller's reply card** has the question "What did the seller say?", the stored finding's headline and detail as today, and "Where from: <fromName>'s reply at <HH:mm>". It carries no SYS or EXT boxes and no read links: those moved to What happened.
- **The past cases card** keeps "→ See the N cases" and its list.

**Gone from the screen:**
- the seller pane's two boxes ("We asked" and "<sender> replied");
- the line "The Appian agent read the reply and built the plan from it." (line 4 of What happened says it now);
- the three-column row of panes.

## Rules

- This session changes `SO_analystWatchlist` and `SO_caseDetail` only.
- Read the docs before the layout edits: a rich text field's `preventWrapping` with line breaks, grid column widths and horizontal scrolling, and showing and hiding content with a link.
- Every other part of both screens stays as it is, in all three data modes. In SNOWFLAKE or DATABRICKS mode the other platform's name and logo still appear nowhere on the case screen.
- **Scott tests this himself.** Run no before-and-after comparisons, persona reads or logo counts. Read each object back after saving it.
- Scott's yes, given here: delete any `zz` object this session creates. Nothing else.
- Record both changes in `project.md`. In `Closeout.md`, list what Scott should look at in a browser.
- End with NY prepared on both. Close out as core §10 says.
