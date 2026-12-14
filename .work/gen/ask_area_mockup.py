#!/usr/bin/env python3
"""Generates the Ask-area mockup: Design-canvas artboards and one plain HTML page for the repo."""
import json, os, sys

INK = "#1B2330"; SEC = "#454F5C"; META = "#5F6B7A"; LINE = "#D9DFE7"; PAGE = "#F3F5F8"
LINK = "#2E5A88"; NAVY = "#16233A"; SOFT = "#F5F7FA"
AP = "#2322F0"; AP_T = "#ECECFE"
SF = "#29B5E8"; SF_T = "#E6F6FC"; SF_D = "#0E6F96"
DB = "#FF3621"; DB_T = "#FFECE8"; DB_D = "#B8260F"
GREEN = "#17715B"; GREEN_BG = "#E9F5F1"; AMBER = "#96590A"; AMBER_BG = "#FCF3E3"
SLATE = "#4A5462"; SLATE_BG = "#EEF1F5"; RED = "#B3261E"
FONT = "'Open Sans', 'Segoe UI', -apple-system, Arial, sans-serif"
SHADOW = "0 1px 2px rgba(16,24,40,.05)"

PLAT = {
    "sf": dict(name="Snowflake", agent="Cortex Analyst", bar=SF, tint=SF_T, dark=SF_D, letter="S",
               t_trades="TRADES", t_pred="TRADE_PREDICTIONS", t_hist="SETTLEMENT_HISTORY"),
    "db": dict(name="Databricks", agent="Genie", bar=DB, tint=DB_T, dark=DB_D, letter="D",
               t_trades="trades", t_pred="trade_predictions", t_hist="settlement_history"),
}

# ---------- icons (decorative) ----------
def svg(paths, size=16, color="currentColor", sw=1.8, extra=""):
    return (f'<svg aria-hidden="true" width="{size}" height="{size}" viewBox="0 0 24 24" fill="none" '
            f'stroke="{color}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round" {extra}>{paths}</svg>')

I_SPARK = '<path d="M11 3l1.9 5.1L18 10l-5.1 1.9L11 17l-1.9-5.1L4 10l5.1-1.9z"></path><path d="M18.5 15l.8 2.2 2.2.8-2.2.8-.8 2.2-.8-2.2-2.2-.8 2.2-.8z"></path>'
I_SEND = '<path d="M22 2L11 13"></path><path d="M22 2l-7 20-4-9-9-4z"></path>'
I_TICK = '<path d="M5 12.5l4.5 4.5L19 7.5"></path>'
I_SPIN = '<path d="M21 12a9 9 0 1 1-6.2-8.6"></path>'
I_OUT = '<path d="M7 17L17 7"></path><path d="M9 7h8v8"></path>'
I_BACK = '<path d="M15 6l-6 6 6 6"></path>'
I_DOWN = '<path d="M6 9l6 6 6-6"></path>'
I_ARROW = '<path d="M4 12h15"></path><path d="M13 6l6 6-6 6"></path>'

# ---------- small parts ----------
def logo(letter, tint, dark, label, size=30):
    return (f'<div data-picture-slot="contain" aria-label="{label} logo" role="img" style="width: {size}px; height: {size}px; flex: none; '
            f'border-radius: 6px; background: {tint}; color: {dark}; display: flex; align-items: center; '
            f'justify-content: center; font-size: 13px; font-weight: 700">{letter}</div>')

def tag(text, fg, bg):
    return (f'<span style="display: inline-flex; align-items: center; gap: 6px; font-size: 11.5px; font-weight: 700; border-radius: 4px; '
            f'padding: 3px 9px; background: {bg}; color: {fg}; white-space: nowrap">'
            f'<span aria-hidden="true" style="width: 6px; height: 6px; border-radius: 50%; background: {fg}"></span>{text}</span>')

def ai_chip():
    return ('<span style="display: inline-block; font-size: 10.5px; font-weight: 700; border-radius: 3px; '
            'padding: 2px 6px; background: #E7F0F6; color: #2F6485">AI</span>')

def mini(letter, tint, dark):
    return (f'<span aria-hidden="true" style="display: inline-flex; align-items: center; justify-content: center; flex: none; width: 16px; height: 16px; '
            f'border-radius: 4px; background: {tint}; color: {dark}; font-size: 9.5px; font-weight: 700">{letter}</span>')

def lineage(p, table, link_text):
    P = PLAT[p]
    node = "display: inline-flex; align-items: center; gap: 6px; white-space: nowrap; min-width: 0"
    return (f'<div style="background: {SOFT}; border-radius: 4px; padding: 8px 11px 9px; display: flex; flex-direction: column; gap: 5px; font-size: 12.5px; line-height: 1.4">'
            f'<div style="font-size: 10.5px; letter-spacing: .4px; color: {META}"><span style="font-weight: 700; text-transform: uppercase">Lineage</span> · read live</div>'
            f'<div style="display: flex; align-items: center; flex-wrap: wrap; gap: 4px 10px">'
            f'<span style="{node}">{mini(P["letter"], P["tint"], P["dark"])}<span style="font-weight: 700; color: {INK}">{table}</span><span style="color: {META}">table</span></span>'
            f'<span style="display: inline-flex; color: {META}">{svg(I_ARROW, 14)}</span>'
            f'<span style="{node}">{mini("A", AP_T, AP)}<a href="#" style="font-weight: 700; display: inline-flex; align-items: center; gap: 3px">{link_text}{svg(I_OUT, 12)}</a></span>'
            f'</div></div>')

def finding(p, label, stat, cap, detail, table, link_text, note="", phrase=False):
    n = (f'<div style="font-size: 12px; color: {AMBER}; font-weight: 600">{note}</div>' if note else "")
    size = "20px" if phrase else "26px"
    return (f'<div style="display: flex; flex-direction: column; gap: 12px">{n}'
            f'<div style="display: flex; flex-direction: column; gap: 4px">'
            f'<div style="font-size: 11px; font-weight: 700; letter-spacing: .4px; text-transform: uppercase; color: {META}">{label}</div>'
            f'<div style="display: flex; align-items: baseline; flex-wrap: wrap; gap: 0 8px">'
            f'<span style="font-size: {size}; font-weight: 700; color: {INK}; line-height: 1.2; letter-spacing: -.2px">{stat}</span>'
            f'<span style="font-size: 14px; font-weight: 600; color: {INK}; line-height: 1.4">{cap}</span></div>'
            f'<div style="font-size: 13px; color: {SEC}; line-height: 1.45">{detail}</div>'
            f'</div>{lineage(p, table, link_text)}</div>')

def F(kind, p, note=""):
    P = PLAT[p]
    if kind == "size":
        return finding(p, "Trade size", "113×", "the median EUR equity trade",
                       "Median 164,729 EUR. Only 4 of 6,277 are larger.", P["t_trades"], "Trade TRD9DEMO01", note)
    if kind == "tier":
        return finding(p, "Risk tier", "1,824", "of 50,000 trades are Critical",
                       "The top tier holds 3.6% of scored trades. This one scored 83%.", P["t_pred"], "Prediction TRD9DEMO01", note)
    if kind == "hist":
        return finding(p, "Counterparty history", "228", "settlement fails",
                       "87 for insufficient securities, Diamond Trust's most common reason.", P["t_hist"], "Diamond Trust", note)
    if kind == "drivers":
        return finding(p, "Risk drivers", "Counterparty risk", "is the top driver",
                       "Trade size is second. Scored Critical at 83%.", P["t_pred"], "Prediction TRD9DEMO01", note, phrase=True)
    raise ValueError(kind)

def source_card(p, state_tag, findings):
    P = PLAT[p]
    body = f'<div aria-hidden="true" style="height: 1px; background: {LINE}"></div>'.join(findings)
    if len(findings) > 1:
        body = ('<div style="display: flex; flex-direction: column; gap: 14px">' + body + '</div>')
    return (f'<div style="background: #FFFFFF; border: 1px solid {LINE}; border-top: 4px solid {P["bar"]}; border-radius: 6px; '
            f'box-shadow: {SHADOW}; padding: 14px 16px 16px; display: flex; flex-direction: column; gap: 14px">'
            f'<div style="display: flex; align-items: center; gap: 10px">{logo(P["letter"], P["tint"], P["dark"], P["name"])}'
            f'<div style="min-width: 0; flex: 1 1 auto"><div style="font-size: 14px; font-weight: 700; color: {INK}; line-height: 1.25">{P["name"]}</div>'
            f'<div style="font-size: 12px; color: {META}; line-height: 1.3">{P["agent"]}</div></div>{state_tag}</div>'
            f'{body}</div>')

T_WAIT = tag("Standing by", SLATE, SLATE_BG)
T_LIVE = tag("Live · 13:41", GREEN, GREEN_BG)
T_FAIL = tag("No answer · 13:41", AMBER, AMBER_BG)

# ---------- the Appian chat card ----------
QUESTION = "How unusual is this trade?"
ANSWER = ("Very. At 18.7M EUR it is more than 113 times the median EUR equity trade of 164,729 EUR, and only 4 of 6,277 are larger. "
          "It is also scored Critical, a tier that holds 1,824 of the 50,000 scored trades.")
ANSWER_FAIL = ("At 18.7M EUR this trade is more than 113 times the median EUR equity trade of 164,729 EUR, and only 4 of 6,277 are larger. "
               "Databricks did not return an answer on its risk tier.")

def bubble(text):
    return (f'<div style="align-self: flex-end; max-width: 80%; background: #E7EBF8; color: {INK}; border-radius: 8px; '
            f'padding: 10px 14px; font-size: 14px; line-height: 1.45">{text}</div>')

def step(done):
    if done:
        ic = f'<span style="display: inline-flex; color: {GREEN}">{svg(I_TICK, 14, sw=2.4)}</span>'
    else:
        ic = f'<span class="spin" style="display: inline-flex; color: {AP}">{svg(I_SPIN, 14, sw=2.4)}</span>'
    return (f'<div style="display: flex; align-items: center; gap: 8px; font-size: 12.5px; color: {META}">{ic}Calling external system</div>')

def pills(labels):
    b = "".join(f'<button type="button" style="font: inherit; font-size: 13px; color: {INK}; background: #FFFFFF; border: 1px solid #C5CCD6; '
                f'border-radius: 22px; min-height: 44px; padding: 0 16px; cursor: pointer">{t}</button>' for t in labels)
    return f'<div style="display: flex; flex-wrap: wrap; gap: 8px">{b}</div>'

def conversation(state):
    if state == "stored":
        lines = ["How unusual is this trade?",
                 "How does Diamond Trust's settlement fail rate compare with the rest of the book?",
                 "What are the most common fail reasons for Equity trades?"]
        ls = "".join(f'<div>{t}</div>' for t in lines)
        return (f'<div style="font-size: 14px; line-height: 1.6; color: {INK}"><div style="color: {SEC}">Ask your own question, or try one of these:</div>{ls}</div>')
    if state == "asking":
        return bubble(QUESTION) + step(False)
    if state == "answered":
        return (bubble(QUESTION) + step(True)
                + f'<div style="font-size: 14px; line-height: 1.55; color: {INK}">{ANSWER}</div>'
                + pills(["Diamond Trust fail rate vs history", "Most common fail reasons for Equity"]))
    if state == "fail":
        return (bubble(QUESTION) + step(True)
                + f'<div style="font-size: 14px; line-height: 1.55; color: {INK}">{ANSWER_FAIL}</div>')
    raise ValueError(state)

def score_bar(score=65, gate=80):
    return (f'<div role="img" aria-label="Score {score} of 100, releases at {gate}" style="position: relative; height: 6px; border-radius: 3px; background: #E9EDF2; margin-top: 7px">'
            f'<div style="position: absolute; left: 0; top: 0; bottom: 0; width: {score}%; border-radius: 3px; background: {AMBER}"></div>'
            f'<div style="position: absolute; left: {gate}%; top: -3px; width: 2px; height: 12px; background: {INK}"></div></div>')

def agent_finding():
    lab = f"font-size: 11px; font-weight: 700; letter-spacing: .4px; text-transform: uppercase; color: {META}"
    why_l = f"flex: none; width: 84px; color: {META}; font-size: 12.5px; line-height: 1.5"
    why_v = f"font-size: 13px; color: {INK}; line-height: 1.5; min-width: 0"
    return (
        f'<div style="padding: 4px 18px 16px; display: flex; flex-wrap: wrap; gap: 14px 36px">'
        f'<div style="flex: 0 1 auto; max-width: 100%; min-width: 0"><div style="{lab}">Proposed remediation</div>'
        f'<div style="font-size: 18px; font-weight: 700; color: {INK}; line-height: 1.3; margin-top: 4px">Accept partial delivery / chase counterparty</div></div>'
        f'<div style="flex: 0 0 220px; min-width: 0"><div style="{lab}">Auto-release score</div>'
        f'<div style="display: flex; align-items: baseline; gap: 8px"><span style="font-size: 26px; font-weight: 700; color: {AMBER}; line-height: 1.2">65</span>'
        f'<span style="font-size: 13px; color: {SEC}">releases at 80</span></div>{score_bar()}</div>'
        f'<div style="flex: 1 1 380px; min-width: 0; display: flex; flex-direction: column; gap: 3px">'
        f'<div style="display: flex; gap: 10px"><div style="{why_l}">Why this fix</div><div style="{why_v}">The seller is short and nothing onward depends on this trade.</div></div>'
        f'<div style="display: flex; gap: 10px"><div style="{why_l}">Why held</div><div style="{why_v}">A high-risk counterparty and an unusually large trade.</div></div>'
        f'<div style="margin-top: 3px"><a href="#" style="font-size: 12.5px; font-weight: 600; display: inline-flex; align-items: center; gap: 4px">Read the full assessment{svg(I_DOWN, 13)}</a></div>'
        f'</div></div>')

def chat_box(state, uid):
    """Appian's chat component, approximated: everything in this box is drawn by a!agentChatField."""
    hidden = "position: absolute; width: 1px; height: 1px; overflow: hidden; clip: rect(0 0 0 0); white-space: nowrap"
    return (
        f'<div style="flex: 3 1 520px; min-width: 0; background: #FFFFFF; border: 1px solid {LINE}; border-radius: 6px; display: flex; flex-direction: column">'
        f'<div style="display: flex; align-items: center; gap: 8px; padding: 12px 16px; border-bottom: 1px solid #E8ECF1">'
        f'<span style="display: inline-flex; color: #4B4DE8">{svg(I_SPARK, 18, sw=1.6)}</span>'
        f'<div style="font-size: 16px; color: {INK}">Ask a follow-up</div></div>'
        f'<div style="flex: 1 1 auto; min-height: 170px; padding: 16px; display: flex; flex-direction: column; gap: 12px">{conversation(state)}</div>'
        f'<div style="padding: 0 16px 16px"><label for="q-{uid}" style="{hidden}">Your question</label>'
        f'<div style="position: relative"><textarea id="q-{uid}" rows="2" placeholder="Ask about this trade, its counterparty or the book" '
        f'style="display: block; width: 100%; box-sizing: border-box; min-height: 64px; border: 1px solid #C5CCD6; border-radius: 4px; '
        f'padding: 10px 56px 10px 12px; font: inherit; font-size: 13.5px; color: {INK}; resize: none"></textarea>'
        f'<button type="button" aria-label="Send" style="position: absolute; right: 6px; bottom: 10px; width: 44px; height: 44px; border: 0; '
        f'background: transparent; color: #8A94A3; cursor: pointer; display: flex; align-items: center; justify-content: center">{svg(I_SEND, 18)}</button>'
        f'</div></div></div>')

def appian_head():
    return (
        f'<div style="display: flex; align-items: center; gap: 10px; padding: 14px 18px 12px">{logo("A", AP_T, AP, "Appian")}'
        f'<div style="min-width: 0; flex: 1 1 auto"><div style="display: flex; align-items: center; gap: 8px">'
        f'<div style="font-size: 14px; font-weight: 700; color: {INK}; line-height: 1.25">Appian agent</div>{ai_chip()}</div>'
        f'<div style="font-size: 12px; color: {META}; line-height: 1.3">SO Triage Agent · 14 Dec 13:27</div></div>'
        f'{tag("Held for review", AMBER, AMBER_BG)}</div>')

TRIAGE = {
    "hist": dict(label="Counterparty history", stat="228", cap="settlement fails",
                 detail="87 for insufficient securities, Diamond Trust's most common reason.", table="t_hist", link="Diamond Trust", phrase=False),
    "drivers": dict(label="Risk drivers", stat="Counterparty risk", cap="is the top driver",
                    detail="Trade size is second. Scored Critical at 83%.", table="t_pred", link="Prediction TRD9DEMO01", phrase=True),
}

def shelf_finding(p, kind):
    """One triage finding, laid flat: the finding on the left, its lineage on the right."""
    P = PLAT[p]; t = TRIAGE[kind]
    size = "17px" if t["phrase"] else "22px"
    node = "display: flex; align-items: center; gap: 6px; white-space: nowrap; font-size: 12.5px; line-height: 1.5"
    lin = (f'<div style="flex: 0 1 auto; min-width: 0; background: #FFFFFF; border-radius: 4px; padding: 7px 11px 8px">'
           f'<div style="font-size: 10.5px; letter-spacing: .4px; color: {META}; margin-bottom: 2px"><span style="font-weight: 700; text-transform: uppercase">Lineage</span> · read live</div>'
           f'<div style="{node}">{mini(P["letter"], P["tint"], P["dark"])}<span style="font-weight: 700; color: {INK}">{P[t["table"]]}</span><span style="color: {META}">table</span></div>'
           f'<div style="{node}"><span style="display: inline-flex; color: {META}">{svg(I_ARROW, 14)}</span>{mini("A", AP_T, AP)}'
           f'<a href="#" style="font-weight: 700; display: inline-flex; align-items: center; gap: 3px">{t["link"]}{svg(I_OUT, 12)}</a></div></div>')
    return (f'<div style="flex: 1 1 420px; min-width: 0; display: flex; flex-wrap: wrap; align-items: center; gap: 10px 18px">'
            f'<div style="flex: 1 1 240px; min-width: 0; display: flex; flex-direction: column; gap: 2px">'
            f'<div style="font-size: 11px; font-weight: 700; letter-spacing: .4px; text-transform: uppercase; color: {META}">{t["label"]}</div>'
            f'<div style="display: flex; align-items: baseline; flex-wrap: wrap; gap: 0 7px">'
            f'<span style="font-size: {size}; font-weight: 700; color: {INK}; line-height: 1.25">{t["stat"]}</span>'
            f'<span style="font-size: 13.5px; font-weight: 600; color: {INK}; line-height: 1.4">{t["cap"]}</span></div>'
            f'<div style="font-size: 12.5px; color: {SEC}; line-height: 1.45">{t["detail"]}</div></div>{lin}</div>')

def shelf_tile(p, kinds):
    P = PLAT[p]
    rule_ = f'<div aria-hidden="true" style="flex: none; align-self: stretch; width: 1px; background: {LINE}"></div>'
    body = rule_.join(shelf_finding(p, k) for k in kinds)
    return (f'<div style="flex: 1 1 460px; min-width: 0; background: {SOFT}; border-radius: 6px; padding: 12px 14px 14px; display: flex; flex-direction: column; gap: 10px">'
            f'<div style="display: flex; align-items: center; gap: 8px">{logo(P["letter"], P["tint"], P["dark"], P["name"], 22)}'
            f'<div style="font-size: 13px; color: {INK}"><span style="font-weight: 700">{P["name"]}</span> <span style="color: {META}">· {P["agent"]}</span></div></div>'
            f'<div style="display: flex; flex-wrap: wrap; gap: 12px 18px">{body}</div></div>')

def shelf(mode):
    """What the triage agent drew on. Stored with the decision; a later question never changes it."""
    tiles = (shelf_tile("sf", ["hist"]) + shelf_tile("db", ["drivers"])) if mode == "both" else shelf_tile(mode, ["hist", "drivers"])
    return (f'<div style="padding: 0 18px 16px; display: flex; flex-direction: column; gap: 8px">'
            f'<div style="font-size: 11px; font-weight: 700; letter-spacing: .4px; text-transform: uppercase; color: {META}">Evidence at triage</div>'
            f'<div style="display: flex; flex-wrap: wrap; gap: 12px">{tiles}</div></div>')

STANDBY = {"both": {"sf": "Answers on trades and settlement history.", "db": "Answers on fail predictions."},
           "sf": {"sf": "Answers on trades, settlement history and fail predictions."},
           "db": {"db": "Answers on trades, settlement history and fail predictions."}}

def line(text, color=SEC):
    return f'<div style="font-size: 13px; color: {color}; line-height: 1.45">{text}</div>'

def sources(mode, state):
    """Where the latest answer came from. One card per platform: standing by, live, or no answer."""
    plats = ["sf", "db"] if mode == "both" else [mode]
    if state in ("stored", "asking"):
        cards = [source_card(p, T_WAIT, [line(STANDBY[mode][p])]) for p in plats]
    elif state == "answered":
        cards = ([source_card("sf", T_LIVE, [F("size", "sf")]), source_card("db", T_LIVE, [F("tier", "db")])] if mode == "both"
                 else [source_card(mode, T_LIVE, [F("size", mode), F("tier", mode)])])
    else:
        cards = [source_card("sf", T_LIVE, [F("size", "sf")]),
                 source_card("db", T_FAIL, [line("Databricks did not return an answer to this question.")])]
    return ('<div style="flex: 2 1 360px; min-width: 0; display: flex; flex-direction: column; gap: 14px">'
            f'<div style="font-size: 11px; font-weight: 700; letter-spacing: .4px; text-transform: uppercase; color: {META}; padding: 2px 2px 0">Sources for the latest answer</div>'
            + "".join(cards) + '</div>')

def band(mode, state, uid):
    """One Appian card: the triage agent's decision on top, then the follow-up chat beside the platforms' findings."""
    return (f'<div style="background: #FFFFFF; border: 1px solid {LINE}; border-top: 4px solid {AP}; border-radius: 6px; box-shadow: {SHADOW}">'
            + appian_head() + agent_finding() + shelf(mode)
            + f'<div style="border-top: 1px solid {LINE}; background: {SOFT}; border-radius: 0 0 6px 6px; padding: 14px; display: flex; flex-wrap: wrap; gap: 14px; align-items: stretch">'
            + chat_box(state, uid) + sources(mode, state) + '</div></div>')

# ---------- the rest of the case screen (context, Main only) ----------
def skeleton(title, widths):
    bars = "".join(f'<div style="height: 10px; border-radius: 3px; background: #E9EDF2; width: {w}%"></div>' for w in widths)
    return (f'<div style="background: #FFFFFF; border: 1px solid {LINE}; border-radius: 6px; padding: 14px 16px">'
            f'<div style="font-size: 11px; font-weight: 700; letter-spacing: .4px; text-transform: uppercase; color: {META}">{title}</div>'
            f'<div aria-hidden="true" style="margin-top: 12px; display: flex; flex-direction: column; gap: 9px">{bars}</div></div>')

def cell(k, v, s, color=INK):
    return (f'<div style="flex: 1 1 150px; min-width: 0"><div style="font-size: 11.5px; font-weight: 600; color: {SEC}">{k}</div>'
            f'<div style="font-size: 16px; font-weight: 700; color: {color}; line-height: 1.35">{v}</div>'
            f'<div style="font-size: 12px; color: {META}">{s}</div></div>')

def act(label, primary=False):
    if primary:
        st = f"background: {LINK}; color: #FFFFFF; border: 1px solid {LINK}"
    else:
        st = f"background: #FFFFFF; color: {SEC}; border: 1px solid #C5CCD6"
    return (f'<button type="button" style="font: inherit; font-size: 13px; font-weight: 600; border-radius: 4px; min-height: 44px; '
            f'padding: 0 14px; cursor: pointer; {st}">{label}</button>')

def full_screen(mode, state, uid):
    appbar = (f'<div style="background: {NAVY}; color: #E8EDF4; display: flex; align-items: center; gap: 24px; min-height: 46px; padding: 0 20px; flex-wrap: wrap">'
              f'<div style="font-size: 14px; font-weight: 600">Settlement Operations</div>'
              f'<a href="#" style="color: #FFFFFF; font-size: 13px; padding: 13px 2px 11px; border-bottom: 2px solid #7FA3C4">Watchlist</a>'
              f'<div style="flex: 1 1 auto"></div><div style="font-size: 12.5px; color: #C3CEDC">Alex Analyst · EQ_FLOW</div></div>')
    crumb = (f'<a href="#" style="display: inline-flex; align-items: center; gap: 2px; font-size: 12.5px; font-weight: 600">{svg(I_BACK, 14)}Watchlist</a>')
    title = (f'<div style="display: flex; align-items: center; gap: 12px; flex-wrap: wrap">'
             f'<span style="font-size: 11px; font-weight: 700; border-radius: 3px; padding: 2px 7px; background: {GREEN_BG}; color: {GREEN}">BUY</span>'
             f'<h1 style="margin: 0; font-size: 20px; font-weight: 700; color: {INK}">SAP GY</h1>'
             f'<div style="font-size: 14px; color: {SEC}">SAP SE · 210,000 shares · TRD9DEMO01</div>'
             f'<span style="font-size: 11.5px; font-weight: 700; border-radius: 4px; padding: 3px 10px; background: {AMBER_BG}; color: {AMBER}">Awaiting review</span>'
             f'<div style="flex: 1 1 auto"></div>'
             f'<div style="display: flex; gap: 8px; flex-wrap: wrap">{act("Record Disposition", True)}{act("Assign")}{act("Escalate")}{act("Add Comment")}</div></div>')
    header = (f'<div style="background: #FFFFFF; border: 1px solid {LINE}; border-top: 4px solid {AMBER}; border-radius: 6px; padding: 14px 18px; '
              f'display: flex; flex-wrap: wrap; gap: 16px 28px">'
              + cell("Fail probability", "83%", "Critical", RED)
              + cell("Predicted reason", "Insufficient securities", "Diamond Trust")
              + cell("Cutoff", "2h 49m", "cutoff 16:30", AMBER)
              + cell("Notional", "18.7M EUR", "210,000 shares")
              + cell("Auto-release", "Held for review", "score 65 · releases at 80", AMBER) + '</div>')
    rest = (f'<div style="display: flex; flex-wrap: wrap; gap: 14px; align-items: flex-start">'
            f'<div style="flex: 999 1 560px; min-width: 0; display: flex; flex-direction: column; gap: 14px">'
            + skeleton("Trade &amp; counterparty", [92, 78, 85]) + skeleton("Exposure if fail", [64, 48])
            + skeleton("Recent settlement fails", [96, 96, 96, 70]) + '</div>'
            f'<div style="flex: 1 1 360px; min-width: 0; display: flex; flex-direction: column; gap: 14px">'
            + skeleton("Timing", [86, 54]) + skeleton("Activity", [90, 62, 84, 48, 88, 70, 80, 56]) + '</div></div>')
    return (appbar + f'<div style="max-width: 1280px; margin: 0 auto; padding: 14px 20px 32px; box-sizing: border-box; display: flex; flex-direction: column; gap: 14px">'
            + f'<div>{crumb}</div>' + title + header + band(mode, state, uid) + rest + '</div>')

def band_only(mode, state, uid):
    return (f'<div style="max-width: 1280px; margin: 0 auto; padding: 20px; box-sizing: border-box">' + band(mode, state, uid) + '</div>')

# ---------- boards ----------
BOARDS = [
    # file, title, kind, mode, state, w, h
    ("Main.dc.html", "Case screen · both platforms · answered", "full", "both", "answered", 1280, 1160),
    ("Both-Stored.dc.html", "Both · before anyone asks", "band", "both", "stored", 1280, 540),
    ("Both-Asking.dc.html", "Both · asking", "band", "both", "asking", 1280, 540),
    ("Both-Fallback.dc.html", "Both · Databricks did not answer", "band", "both", "fail", 1280, 560),
    ("Snowflake-Answered.dc.html", "Snowflake only · answered", "band", "sf", "answered", 1280, 560),
    ("Databricks-Answered.dc.html", "Databricks only · answered", "band", "db", "answered", 1280, 560),
]

HELMET = f"""<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Open+Sans:wght@400;600;700&display=swap" rel="stylesheet">
<style>
body{{margin:0;background:{PAGE}}}
a{{color:{LINK};text-decoration:none}}a:hover{{color:#1F4468;text-decoration:underline}}
textarea::placeholder{{color:#7A8494}}
.spin svg{{animation:spin 1s linear infinite}}
@keyframes spin{{to{{transform:rotate(360deg)}}}}
</style>"""

def root(inner):
    return f'<div style="font-family: {FONT}; font-size: 13.5px; color: {INK}; background: {PAGE}">{inner}</div>'

def dc(title, inner, w, h):
    props = json.dumps({"$preview": {"width": w, "height": h}})
    return f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>{title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
{HELMET}
</helmet>
{root(inner)}
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{props}'>
class Component extends DCLogic {{
renderVals() {{
return {{}};
}}
}}
</script>
</body>
</html>
"""

def render(kind, mode, state, uid):
    return full_screen(mode, state, uid) if kind == "full" else band_only(mode, state, uid)

def main(out, heights=None):
    proj = os.path.join(out, "project"); os.makedirs(proj, exist_ok=True)
    plain = os.path.join(out, "plain"); os.makedirs(plain, exist_ok=True)
    boards = {}; order = []
    x = 0; y = 0
    layout = {"Main.dc.html": (0, 0), "Both-Stored.dc.html": (0, 1), "Both-Asking.dc.html": (1, 1), "Both-Fallback.dc.html": (2, 1),
              "Snowflake-Answered.dc.html": (0, 2), "Databricks-Answered.dc.html": (1, 2)}
    hs = {b[0]: (heights or {}).get(b[0], b[6]) for b in BOARDS}
    row_y = {0: 0}
    row_y[1] = hs["Main.dc.html"] + 120
    row_y[2] = row_y[1] + max(hs["Both-Stored.dc.html"], hs["Both-Asking.dc.html"], hs["Both-Fallback.dc.html"]) + 120
    for i, (fn, title, kind, mode, state, w, h) in enumerate(BOARDS):
        h = hs[fn]
        uid = fn.split(".")[0].lower()
        inner = render(kind, mode, state, uid)
        open(os.path.join(proj, fn), "w", encoding="utf-8").write(dc(title, inner, w, h))
        col, row = layout[fn]
        boards[fn] = {"x": col * (w + 80), "y": row_y[row], "w": w, "h": h, "title": title, "expand": "fill"}
        order.append(fn)
        # one plain file per board, for measuring
        open(os.path.join(plain, fn.replace(".dc.html", ".html")), "w", encoding="utf-8").write(
            f'<!doctype html><html lang="en"><head><meta charset="utf-8"><title>{title}</title>{HELMET}</head><body>{root(inner)}</body></html>')
    canvas = {"v": 3, "createdOnFiles": {"v": 1, "at": "2026-12-14T22:20:00Z"}, "title": "Case screen: new Ask area",
              "launch": {"view": "canvas"}, "pages": [], "boards": boards, "order": order, "notes": {}, "designSystems": []}
    json.dump(canvas, open(os.path.join(proj, "canvas.json"), "w", encoding="utf-8"), indent=1)
    return canvas

if __name__ == "__main__":
    out = sys.argv[1]
    heights = json.load(open(sys.argv[2])) if len(sys.argv) > 2 else None
    c = main(out, heights)
    for k, v in c["boards"].items():
        print(k, v["x"], v["y"], v["w"], v["h"], os.path.getsize(os.path.join(out, "project", k)))
