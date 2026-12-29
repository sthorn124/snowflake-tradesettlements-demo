#!/usr/bin/env python3
"""Writes mockups/case_screen_v4.html from mockups/case_screen_v3.html.

v4 is v3 rearranged: the action pane moves into the right column, the trade
strip into the left one, the written assessment opens from the score, a row of
two open evidence cards is one height, and the chat's two buttons sit under the
answer. The style block, the plan, the money tiles and the trade details are
taken from v3 so the two files cannot drift in those parts.

Run from the repo root:  python3 .work/gen/p40_mockup.py
"""
import io
import re

SRC = "mockups/case_screen_v3.html"
OUT = "mockups/case_screen_v4.html"

lines = io.open(SRC, encoding="utf-8").read().split("\n")


def find(prefix, start=0):
    for i in range(start, len(lines)):
        if lines[i].strip().startswith(prefix):
            return i
    raise SystemExit("not found: " + prefix)


s0 = find("<style>")
s1 = find("</style>", s0)
style = "\n".join(lines[s0 + 1:s1])

a0 = find('<div class="card agent">')
b0 = find('<div class="based">', a0)
agent_top = "\n".join(lines[a0:b0])

t0 = find('<div class="band">')
t1 = find('<div class="cap">', t0)
band = "\n".join(lines[t0:t1 - 2])

AGENT = "Fail Prevention AI Agent"
swaps = [
    ("Trade Settlement AI Agent", AGENT),
    ("assessed this case 28 Dec 17:32", "assessed this case 29 Dec 17:25"),
    ("settle on 28 Dec 2026.", "settle on 29 Dec."),
    ("Covers our delivery to Vertex Holdings on 29 Dec 2026.", "Covers delivery to Vertex Holdings on 30 Dec."),
    ("onward on 29 Dec.", "onward on 30 Dec."),
    ("Vertex Holdings, 29 Dec", "Vertex Holdings, 30 Dec"),
    ("30 bps a year over those 8.1 days", "100,000 shares at 30 bps a year,<br>over those 8.1 days"),
]
for old, new in swaps:
    assert old in agent_top, old
    agent_top = agent_top.replace(old, new)

# v3's blue note under the score row is not part of the screen.
agent_top, n = re.subn(r'\n\s*<div style="margin-top:6px"><span class="n">.*?</span></div>', "", agent_top)
assert n == 1

WHY = '<div class="why"><b>Why this score:</b> A high-risk counterparty and an unusually large trade.</div>'
assert WHY in agent_top
READ = '<div class="rd"><span class="lk">Read the agent\'s written assessment ›</span></div>'
HIDE = '<div class="rd"><span class="lk">Hide the written assessment ›</span></div>'
ASSESS = """
            <div class="assess">
              <div class="ak">The agent's written assessment <span>29 Dec 17:25</span></div>
              <ul>
                <li>TRD9DEMO01 (BUY, 18,700,000.00 EUR, desk EQ_FLOW) faces an insufficient securities fail at Diamond Trust, scored 83% Critical, with cutoff in 3 hours; broker confirmation lag is 1.15h against 3 hours remaining, so the lag fits inside the window.</li>
                <li>Diamond Trust is a high risk tier counterparty with a 19.89% historical fail rate, and 1 onward delivery of this instrument settles in the next 2 cycles, so a fail may cascade.</li>
                <li><b>Cortex:</b> Diamond Trust has 228 settlement fails in total, 87 for insufficient securities, which is its most common reason.</li>
                <li><b>Seller:</b> Diamond Trust will deliver 240,000 of the 340,000 shares and will not deliver 100,000.</li>
                <li><b>Past cases:</b> 9 of 14 past cases were covered by a borrow. Those settled on time. The other 5 settled 8.6 days late on average.</li>
              </ul>
            </div>"""

agent_closed = agent_top.replace(WHY, WHY + "\n                " + READ)

# Frame B: the card's header and score row only, with the assessment open under the row.
p0 = agent_top.index('<div class="part">')
p1 = agent_top.index('<div class="part">', p0 + 10)
score_part = agent_top[p0:p1].rstrip()
assert score_part.endswith("</div>")
score_open = score_part.replace(WHY, WHY + "\n                " + HIDE)
score_open = score_open[: -len("</div>")] + ASSESS + "\n          </div>"
agent_head = agent_top[:p0]

BASED = """          <div class="based">
            <div class="plabel">What the score and the plan are based on <span>4 answers, gathered at 17:25</span><span class="lk push">%s the detail ›</span></div>
%s
          </div>"""

SRCS = """            <div class="srcs">
              <div class="src"><div class="top"><span class="dot"></span><b>Appian</b> · Seller's reply</div><div class="a"><em>240,000</em> of 340,000 shares will be delivered</div><div class="r">Sets the quantities</div></div>
              <div class="src"><div class="top"><span class="dot"></span><b>Appian</b> · Past cases</div><div class="a"><em>9 of 14</em> past cases were covered by a borrow</div><div class="r">Backs the borrow</div></div>
              <div class="src sf"><div class="top"><span class="dot sf"></span><b>Snowflake</b> · Cortex Agent</div><div class="a"><em>228</em> settlement fails for Diamond Trust</div><div class="r">Sizes the risk</div></div>
              <div class="src db"><div class="top"><span class="dot db"></span><b>Databricks</b> · Genie</div><div class="a"><em>Counterparty risk</em> is the top driver</div><div class="r">Why it was flagged</div></div>
            </div>"""


def evc(cls, dot, src, tag, q, head, detail, foot, link=""):
    return (
        '              <div class="evc %s"><div class="top"><span class="dot %s"></span><b>%s</b><span class="r">%s</span></div>'
        '<div class="q">%s</div><div class="h">%s</div><div class="d">%s</div>'
        '<div class="f"><span>%s</span>%s</div></div>'
        % (cls, dot, src, tag, q, head, detail, foot, ('<span class="lk">%s ›</span>' % link) if link else "")
    )


OPEN = "\n".join([
    '            <div class="evrow">',
    evc("", "", "Appian</b> · Seller's reply<b>", "Sets the quantities", "What did the seller say?",
        "Diamond Trust will deliver 240,000 of the 340,000 shares and will not deliver 100,000.",
        "The balance follows when the seller's own receipt settles, with no date given.",
        "Diamond Trust Settlements' reply, 17:24", "Hide the reply"),
    evc("", "", "Appian</b> · Past cases<b>", "Backs the borrow", "How did cases like this end before?",
        "9 of 14 past cases were covered by a borrow.",
        "Those settled on time. The other 5 settled 8.6 days late on average.",
        "This desk's closed cases", "See the 14 cases"),
    "            </div>",
    '            <div class="evrow">',
    evc("sf", "sf", "Snowflake</b> · Cortex Agent<b>", "Sizes the risk", "How has this counterparty failed before?",
        "228 settlement fails for Diamond Trust.",
        "87 of them for insufficient securities, which is its most common reason.",
        "From SETTLEMENT_HISTORY"),
    evc("db", "db", "Databricks</b> · Genie<b>", "Why it was flagged", "Why did the model flag this trade?",
        "Counterparty risk is the top driver.",
        "It contributes 0.5395 of the score, ahead of large notional.",
        "From trade_predictions"),
    "            </div>",
    '            <div class="exch"><div class="ak">Our request and the reply</div>'
    '<div class="msg"><b>Settlement Operations → Diamond Trust Settlements · 17:24</b><br>Please confirm delivery of 340,000 Bayer AG for settlement on 29 Dec.</div>'
    '<div class="msg"><b>Diamond Trust Settlements → Settlement Operations · 17:24</b><br>We can deliver 240,000 of the 340,000 on 29 Dec. The other 100,000 will follow when our own receipt settles.</div></div>',
])

EXTRA_CSS = """
  /* ---- v4 ---- */
  .hdr.stack { display:block; margin-top:0; }
  .hdr.stack .chips { display:inline-flex; margin:0 0 0 12px; vertical-align:2px; }
  .hdr.stack .cells { display:flex; margin-top:12px; padding-top:11px; border-top:1px solid #ECEFF3; }
  .hdr.stack .cell:first-child { border-left:none; padding-left:0; }
  .main > .card.agent { margin-top:12px; }
  .action.inrail { display:block; margin-top:0; padding:14px 16px 16px; }
  .action.inrail .h { font-size:18px; } .action.inrail .d { font-size:14px; margin-top:2px; }
  .action.inrail .btn { display:inline-block; margin-top:12px; }
  .rd { margin-top:6px; font-size:13.5px; font-weight:700; }
  .assess { background:var(--pane); border-radius:8px; padding:12px 16px 8px; margin-top:10px; font-size:14px; color:var(--slate); }
  .ak { font-size:11.5px; font-weight:700; letter-spacing:.06em; text-transform:uppercase; color:var(--muted); }
  .ak span { font-weight:400; letter-spacing:0; text-transform:none; font-size:13px; margin-left:8px; }
  .assess ul { margin:8px 0 0; padding-left:18px; } .assess li { margin:0 0 7px; line-height:1.45; } .assess li b { color:var(--ink); }
  .evrow { display:flex; gap:10px; align-items:stretch; margin-top:10px; }
  .evc { flex:1; display:flex; flex-direction:column; border:1px solid var(--line); border-top:3px solid var(--appian); border-radius:6px; padding:10px 12px; background:#fff; }
  .evc.sf { border-top-color:var(--sf); } .evc.db { border-top-color:var(--db); }
  .evc .top { display:flex; align-items:center; gap:6px; font-size:12.5px; color:var(--muted); }
  .evc .top b { color:var(--ink); } .evc .top b:empty { display:none; }
  .evc .top .r { margin-left:auto; font-size:12px; color:#2322F0; background:#ECECFF; font-weight:700; padding:1px 8px; border-radius:4px; }
  .evc .q { font-size:11.5px; font-weight:700; color:var(--muted); margin-top:8px; }
  .evc .h { font-size:15px; font-weight:700; line-height:1.3; margin-top:2px; }
  .evc .d { font-size:13.5px; color:var(--slate); margin-top:3px; flex:1; }
  .evc .f { display:flex; justify-content:space-between; gap:10px; margin-top:9px; padding-top:7px; border-top:1px solid #ECEFF3; font-size:12.5px; color:var(--muted); }
  .exch { background:var(--pane); border-radius:8px; padding:11px 14px 4px; margin-top:10px; }
  .msg { background:#fff; border:1px solid var(--line); border-radius:6px; padding:8px 11px; margin:7px 0; font-size:13.5px; color:var(--slate); } .msg b { color:var(--ink); font-size:12.5px; }
  .acts { display:flex; gap:8px; flex-wrap:wrap; padding:2px 14px 12px; }
  .btn.ol { background:#fff; color:var(--btn); border:1px solid var(--btn); font-size:13px; padding:7px 12px; }
  .half .card.agent { padding-bottom:16px; }
  .okline { padding:0 14px 10px; font-size:13px; color:var(--green); font-weight:700; }
"""

HDR = """        <div class="card hdr stack">
          <div class="t"><span class="side">B</span>Bayer AG · BUY 340,000 shares · 18.7M EUR<span class="chips"><span class="chip urgent">Urgent</span><span class="chip await">Awaiting review</span><span class="desk">desk EQ_FLOW</span></span></div>
          <div class="cells">
            <div class="cell"><div class="l">Counterparty</div><div class="v">Diamond Trust</div><div class="s">the seller</div></div>
            <div class="cell"><div class="l">Fail probability</div><div class="v red">83% <small>Critical</small></div><div class="s">predicted: insufficient securities</div></div>
            <div class="cell" style="flex:1.35"><div class="l">Cutoff</div><div class="v amber">3h 01m</div><div class="s">20:26 · confirmation takes 1h 09m, fits</div></div>
          </div>
        </div>"""

STORY = """        <div class="card panel" style="margin-top:12px">
          <h3>What happened</h3>
          <div class="ev-row"><span class="tm">17:24</span><span class="wh sys">SYS</span><span class="tx">Case opened. Databricks scored the trade 83% likely to fail.</span></div>
          <div class="ev-row"><span class="tm">17:24</span><span class="wh sys">SYS</span><span class="tx">We asked Diamond Trust Settlements to confirm delivery. Sent automatically. <span class="lk">Read ›</span></span></div>
          <div class="ev-row"><span class="tm">17:24</span><span class="wh ext">EXT</span><span class="tx">Diamond Trust Settlements replied: Diamond Trust will deliver 240,000 of the 340,000 shares and will not deliver 100,000. <span class="lk">Read ›</span></span></div>
          <div class="ev-row"><span class="tm">17:25</span><span class="wh agt">AI</span><span class="tx">The @AGENT@ read the reply, checked four sources and proposed the plan.</span></div>
          <div class="ev-row nowrow"><span class="tm">Now</span><span class="wh usr">YOU</span><span class="tx"><b>Waiting for your approval.</b></span></div>
          <div class="more"><span class="lk">Full audit trail ›</span></div>
        </div>""".replace("@AGENT@", AGENT)

CHAT_CLOSED = """        <div class="card chat" style="margin-top:12px">
          <div class="cbar"><span class="logo"></span>Ask the @AGENT@</div>
          <div class="welcome" style="min-height:210px">
            <p>Ask your own question, or try one of these:</p>
            <p class="q">Does Diamond Trust's record back up this prediction?</p>
            <p class="q">How late has Diamond Trust delivered when it was short of shares?</p>
            <p class="q">How unusual is this trade?</p>
            <p class="q">How does Diamond Trust's settlement fail rate compare with the rest of the book?</p>
          </div>
          <div class="input">Your question</div>
        </div>""".replace("@AGENT@", AGENT)

CHAT_OPEN = """  <div class="card chat" style="flex:0 0 430px">
    <div class="cbar"><span class="logo"></span>Ask the @AGENT@</div>
    <div class="body">
      <div class="bubble q">Does Diamond Trust's record back up this prediction?</div>
      <div class="bubble r">Yes. Diamond Trust has failed 228 settlements, 87 of them for insufficient securities, and the model's top driver for this trade is counterparty risk at 0.5395.</div>
    </div>
    <div class="input">Your question</div>
    <div class="acts"><span class="btn ol">Add to the case notes</span><span class="btn ol">Draft a note to Relationship Management</span></div>
    <div class="from">
      <div class="k">Where the last answer came from · 17:41</div>
      <div class="live"><div class="top"><span class="dot sf"></span><b>Snowflake</b> · Cortex Agent <span class="on">Live</span></div>Counterparty history: <em>228</em> settlement fails. 87 for insufficient securities, its most common reason.</div>
      <div class="live db"><div class="top"><span class="dot db"></span><b>Databricks</b> · Genie <span class="on">Live</span></div>Risk drivers: <em>Counterparty risk</em> at 0.5395, ahead of large notional.</div>
    </div>
  </div>""".replace("@AGENT@", AGENT)

band = re.sub(r'<span class="lk">(Diamond Trust|TRD\d+)</span>', r"\1", band)
band = re.sub(r'\s*<span class="n">new label</span>', "", band)

html = """<!-- PROPOSED by the planning chat 2026-12-29, from Scott's browser pass of that day.
     Scott's words on the layout: "do we think the 'needs you' section would be better on the
     right side panel with the same width as the 'what happened' section? then the trade
     details could sit directly to its left", then "yes, as above" to the sketch of it. The
     written assessment's place is the planning chat's proposal after his "up by the plan or by
     the confidence score" and "another area where it makes sense to display it in a formatted
     way". prompts/040 builds it. A rearrangement of mockups/case_screen_v3.html: no new figure
     and no new sentence. Platform and Appian logos are drawn as coloured dots here; the build
     keeps the real ones. Written by .work/gen/p40_mockup.py. -->
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Case screen, fourth layout</title>
<style>
%(style)s
%(extra)s</style>
</head>
<body><div class="wrap">

<div class="intro">
  <p><b>Proposed 29 Dec 2026.</b> The case screen after your browser pass. Four things move and nothing is added: the action pane goes to the top of the right column, the trade strip to the top of the left one, the agent's written assessment opens from the score, and the chat's two buttons sit under the answer.</p>
  <p>Logos are drawn as coloured dots here; the build keeps the real ones.</p>
</div>

<div class="ft">A · The main case when the analyst opens it (prepared on both platforms)</div>
<div class="screen">
  <div class="nav"><span class="on">WATCHLIST</span><span>CASES</span><span>SUPERVISOR</span></div>
  <div class="page">
    <div class="card prog">
      <div class="chev">
        <div>Flagged · 83%%</div><div>Seller asked</div><div>Seller replied</div><div>Plan proposed</div>
        <div class="now">Your approval</div><div class="todo">Stock loan confirms</div><div class="todo">Closed</div>
      </div>
    </div>
    <div class="cols">
      <div class="main">
%(hdr)s
%(agent)s
%(based_closed)s
        </div>
      </div>
      <div class="rail">
        <div class="action inrail">
          <div class="k">Needs you</div>
          <div class="h">Approve the plan.</div>
          <div class="d">About 372 EUR of borrow cost protects our 18.8M EUR delivery to Vertex Holdings.</div>
          <span class="btn">Approve Plan</span>
        </div>
%(story)s
%(chat)s
      </div>
    </div>
%(band)s
  </div>
</div>
<div class="cap"><b>What moved.</b> The chevrons stay full width on top. Under them the page is two columns from the start: the trade and the agent on the left, what you do and what happened on the right. On a resolved case the Resolution card sits in the left column, between the trade strip and the agent's card. The pane keeps its three colours and its words; its headline is one size smaller so the longest one fits the narrower pane.</div>

<div class="ft">B · The written assessment, opened from the score</div>
<div class="half">
  <div style="flex:1.5">
%(agent_head)s
          %(score_open)s
        </div>
  </div>
  <div style="flex:1">
    <table class="note">
      <tr><th>Part</th><th>What it does</th></tr>
      <tr><td><b>The link</b></td><td>"Read the agent's written assessment" sits under "Why this score". Closed when the page opens. On an older standing case, which stores no sentence, it sits under the bar.</td></tr>
      <tr><td><b>The list</b></td><td>The stored paragraph, one point a line. A sentence that starts with a label ("Cortex:", "Genie:", "Seller:", "Past cases:") starts a new point with the label in bold, and the sentences after it stay with it. Nothing is cut or reworded.</td></tr>
      <tr><td><b>Where it is gone from</b></td><td>The foot of the evidence, where it was one block of text.</td></tr>
    </table>
  </div>
</div>

<div class="ft">C · The evidence with the detail open: two cards a row, one height, and the reply opens under the cards</div>
<div class="card agent" style="padding:14px 20px 16px">
          <div class="plabel">What the score and the plan are based on <span>4 answers, gathered at 17:25</span><span class="lk push">Hide the detail ›</span></div>
%(open)s
</div>
<div class="cap">A row of two cards is drawn as one group, so both take the taller one's height. "Read the reply" opens our request and the reply across the full width under the cards, as "See the 14 cases" already does, so opening it does not stretch one card.</div>

<div class="ft">D · The chat after an answer: the two buttons under the answer, the platforms under the buttons</div>
<div class="half">
%(chat_open)s
  <div style="flex:1">
    <table class="note">
      <tr><th>Part</th><th>What changes</th></tr>
      <tr><td><b>The buttons</b></td><td>They sit directly under the chat, above "Where the last answer came from". Today they are under the platform boxes.</td></tr>
      <tr><td><b>After a click</b></td><td>The confirmation line, and the draft note when it is open, show under the buttons and above the platform boxes.</td></tr>
      <tr><td><b>Nothing else</b></td><td>The words, the buttons' rules and the platform boxes are as today.</td></tr>
    </table>
  </div>
</div>

</div></body></html>
""" % {
    "style": style,
    "extra": EXTRA_CSS,
    "hdr": HDR,
    "agent": agent_closed,
    "based_closed": BASED % ("Show", SRCS),
    "story": STORY,
    "chat": CHAT_CLOSED,
    "band": band,
    "agent_head": agent_head,
    "score_open": score_open,
    "open": OPEN,
    "chat_open": CHAT_OPEN,
}

io.open(OUT, "w", encoding="utf-8").write(html)
print("wrote", OUT, len(html), "bytes")
