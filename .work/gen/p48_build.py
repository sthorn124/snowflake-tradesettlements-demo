#!/usr/bin/env python3
"""prompts/048: when the agent does not answer (2026-12-31).
A copy of p47_build.py pointed at .work/p48; the script is p47's and one template
in .work/p48/tpl carries the change: SO_casePlanCard ("No answer from the agent").
Only that piece is saved; the other outputs come out equal to the deployed copies.

--- p47_build.py's own header follows ---

prompts/047: a case that needs a person gets an owner (2026-12-31).
A copy of p46_build.py pointed at .work/p47; the script is p46's and two
templates in .work/p47/tpl carry the changes: SO_caseDetail (who has the case,
on line two of the trade strip) and SO_caseStory (the "Assigned to" step). Only
those two are saved; the other outputs come out equal to the deployed copies.

--- p46_build.py's own header follows ---

prompts/046: the demo's dates follow a settlement calendar (2026-12-30).
A copy of p45_build.py pointed at .work/p46, with one more old definition
changed in the script: SO_caseMore's tradeDate is the last settlement day
before the settlement date (SO_settlementDay), not the day before it. Only
SO_caseMore is saved; the other outputs come out equal to the deployed copies.

--- p45_build.py's own header follows ---

prompts/045: what Scott flagged in his browser on the evening of 2026-12-30.
A copy of p43_build.py pointed at .work/p45; the script is p43's and the
templates in .work/p45/tpl carry the changes:
  SO_caseDetail    the trade strip's line one: the name LARGE, the ticker new
                   beside it, the rest of the line #454F5C;
  SO_casePlanCard  the written assessment's opening sentences are one row,
                   labelled "Case facts" (display only);
  SO_caseChat      "Draft a note to <team>" SOLID;
  SO_caseMore      the exposure card's type, thin lines and the onward
                   deliveries as a figure and a line; its last @@LIVE lines
                   are written out in the template.
SO_caseEvidence, SO_caseStory, SO_caseScreenFacts and SO_casePlatformFacts
come out equal to the deployed copies and are not saved again. SO_planForCase
is .work/p43's, unchanged, copied here because this script reads it.

--- p43_build.py's own header follows ---

prompts/043: a refresh of the case page reads nothing from the platforms.
A copy of p42_build.py pointed at .work/p43; the templates are prompts/042's
but for one paragraph in SO_caseDetail's header. What this script adds is the
block headed "prompts/043" below:
  - the case query is split: what comes from a Snowflake or Databricks record
    type is read once, by the new rule SO_casePlatformFacts (written here, to
    .work/p43/SO_casePlatformFacts.sail), into the page variable
    local!platform, which does not run again; the query that re-reads names
    the case's own 21 fields only; local!c is the once-read row with those
    fields laid over it, so every definition and piece reads what it read;
  - SO_caseScreenFacts takes that read as its input platform (given none, it
    calls SO_casePlatformFacts itself), takes the usual days late and the
    onward count from it, and hands SO_planForCase the first onward delivery;
  - Part 4: the remediation's text and code come from SO_remediationForReason
    with the fail reason, direction and onward count the rule already holds;
  - SO_caseMore's read of the counterparty's recent fails runs once.
SO_planForCase's two new inputs are written by .work/gen/p43_plan_patch.py,
which must run first (this script reads .work/p43/SO_planForCase.sail).
SO_caseDetail, SO_caseScreenFacts and SO_caseMore change; SO_casePlanCard,
SO_caseEvidence, SO_caseStory and SO_caseChat come out equal to .work/p42's.

What follows is prompts/042's description, kept.
prompts/042: what Scott flagged in his browser on 2026-12-30. A copy of
p41_build.py pointed at .work/p42. The script is p41's; the templates in
.work/p42/tpl carry the changes:
  SO_caseDetail    the trade strip: line one the side letter, the name and
                   "· BUY 340,000 shares · 18.7M EUR" in MEDIUM bold; a new
                   line two with the chips and the desk (the 58-character
                   branch is gone); the three cells' labels SMALL bold
                   #454F5C, values MEDIUM bold, sub-lines STANDARD #454F5C;
                   the card's padding STANDARD;
  SO_casePlanCard  the written assessment as one row a point (label left,
                   sentences right, a thin line between rows), in place of
                   the bulleted list; the split is unchanged;
  SO_caseChat      the two buttons in a tinted strip headed "USE THIS
                   ANSWER", STANDARD size, each with an icon;
  SO_caseEvidence  the card-width constant may hold "EXTRA_WIDE".
SO_caseStory, SO_caseMore and SO_caseScreenFacts come out equal to the
deployed copies (.work/p36's, .work/p39's and .work/p41's) and are not saved
again.

--- p41_build.py's own header follows (it names p39 first: each copy kept
the header it was copied with) ---

prompts/039: the case screen links to no blank page. A copy of p38_build.py
pointed at .work/p39. Five record links become plain text, because the record
pages they opened are blank under their titles (prompts/038 check 6):
  SO_caseDetail    the instrument's name in the header row (template);
  SO_caseEvidence  the name beside "From <table>" on the two platform cards,
                   which is dropped so "From <table>" stands alone (template);
  SO_caseMore      the counterparty's name in TRADE & COUNTERPARTY and the
                   Trade column of the recent fails grid. Both are carried
                   from the version-32 source, so they are patched below,
                   after the template is expanded.
The record-type locals nothing reads any more drop out by themselves: the
dr_ ones are added only where read, and hRt, dRt and tradeIdVal are old
definitions that no piece reads now. SO_casePlanCard, SO_caseStory,
SO_caseChat and SO_caseScreenFacts come out equal to the deployed copies
(.work/p36's, and .work/p38's SO_caseChat) and are not saved again.

--- p38_build.py's own header follows ---

prompts/038 Part 3: the chat's apostrophe. A copy of p36_build.py pointed at
.work/p38. One old definition is patched below: in local!chatWelcome the
question "How does <counterparty>'s settlement fail rate compare with the rest
of the book?" gives a name ending in s the apostrophe alone ("Horizon
Securities' settlement fail rate"), as the welcome's first question and
SO_planForCase already do. The templates in .work/p38/tpl are .work/p36/tpl's;
only SO_caseChat.sailt's last comment line changed (it names this script).
SO_caseDetail, SO_casePlanCard, SO_caseEvidence, SO_caseStory, SO_caseMore and
SO_caseScreenFacts come out equal to .work/p36's, so their comments still name
p36_build.py and they are not saved again.

--- p36_build.py's own header follows ---

prompts/036: a chat answer becomes a note. A copy of p35_build.py pointed at
.work/p36. The templates in .work/p36/tpl carry the changes: SO_caseChat (the
agent's four note outputs, the two buttons and the draft, the inputs signal
and testAnswer), SO_caseStory (one row per note to another team) and
SO_caseDetail (it passes its counter to SO_caseChat). Here: a new page
variable, local!noteSignal, defined before the reads, and the notes and the
messages re-read when it changes. The chat's sentence about the case reads the
header's quantity, so local!qty moves into SO_caseScreenFacts.

--- p35_build.py's own header follows ---

prompts/035: the case screen after an approval with a change, and two small
fixes (the evidence heading counts the cards shown; "one approval does both"
shows only until the plan is approved). A copy of p34b_build.py pointed at
.work/p35: the templates in .work/p35/tpl carry the changes, and three old
definitions are patched below (the case query reads approvedBorrowQuantity and
approvalReason; the plan is built with them from the page's own row; the
Resolution card's verdict says when the plan was accepted with a change).

--- p34b_build.py's own header follows ---

prompts/034b: the case screen's layout fixes from Scott's browser review.

prompts/034's generator (p34_build.py), pointed at .work/p34b. The templates in
.work/p34b/tpl carry the changes (the pane's button under its lines, the score
row as columns, the evidence's order and headline); the one change here is the
name the constant held before, added to the names a piece may not show.
What follows is the header of p34_build.py.

prompts/034: the case screen's third layout (mockups/case_screen_v3.html).

The generator of prompts/033 (p33_build.py), pointed at .work/p34 and with the
additions marked "prompts/034" below. The pieces are still generated from the
version-32 source of SO_caseDetail plus one template per piece.

Reads   .work/p34b/live_SO_caseDetail_v32.sail (version 32, read from NY 2026-12-28)
        .work/p34b/tpl/<name>.sailt         (hand-written: each piece's own
                                             locals and its expression)
Writes  .work/p34b/SO_caseScreenFacts.sail  (expression rule: the shared values)
        .work/p34b/SO_casePlanCard.sail, SO_caseEvidence.sail, SO_caseStory.sail,
        SO_caseChat.sail, SO_caseMore.sail, SO_caseDetail.sail

How a local variable of the old screen is placed:
  * the reads (case row, events, notes, messages, clock) and what they depend
    on stay in SO_caseDetail, and are repeated in SO_caseScreenFacts behind
    ri!rowsGiven so a piece can be rendered alone;
  * a variable only one piece (or only SO_caseDetail) reads goes into it;
  * a variable two or more read goes into SO_caseScreenFacts, which returns
    them in one map; each consumer reads the ones it uses from that map;
  * a variable nothing reads any more is dropped.

A template is two parts split by a line "@@BODY": locals (each "  local!x: ...,")
and the expression. In a template:
  @@LIVE a b@@          lines a..b of the live source, as they are
  {{Record Type.field}} the UUID-qualified reference, taken from the live source

Usage: p34b_build.py [--report]

SO_caseScreenFacts, SO_caseStory, SO_caseChat and SO_caseMore come out equal to
prompts/034's (their templates did not change), so their comments still name
p34_build.py and they are not saved again.
"""
import re, sys, os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
P = os.path.join(ROOT, 'p48')
LIVE = open(os.path.join(P, 'live_SO_caseDetail_v32.sail')).read().split('\n')
DEF_FIRST, DEF_END = 141, 1106          # 0-based: first def line, first body line
CONSUMERS = ['SO_caseDetail', 'SO_casePlanCard', 'SO_caseEvidence', 'SO_caseStory', 'SO_caseChat', 'SO_caseMore']
READS = ['caseRow', 'clock', 'events', 'notes', 'messages']
# prompts/043: read once when the page opens, and handed to the facts rule
ONCE = 'platform'
# old page state: each template that needs one declares its own
STATE = {'showAssessment', 'showNote', 'openMsgs', 'showExchange', 'showEvidence', 'showPast', 'chatSf', 'chatDb', 'chatAt'}


def strip_noise(text):
    """text with comments and string contents blanked, for scanning."""
    out, i, n = [], 0, len(text)
    while i < n:
        ch = text[i]
        if text.startswith('/*', i):
            j = text.find('*/', i + 2)
            j = n if j < 0 else j + 2
            out.append(' ' * (j - i)); i = j
        elif ch == '"':
            j = i + 1
            while j < n:
                if text[j] == '"':
                    if j + 1 < n and text[j + 1] == '"':
                        j += 2; continue
                    break
                j += 1
            out.append('"' + ' ' * (j - i - 1) + '"'); i = j + 1
        elif ch == "'":
            j = text.find("'", i + 1)
            out.append("'" + ' ' * (j - i - 1) + "'"); i = j + 1
        else:
            out.append(ch); i += 1
    return ''.join(out)


def balanced(text):
    s = strip_noise(text)
    return s.count('(') == s.count(')') and s.count('{') == s.count('}')


def refs(text):
    return set(re.findall(r'local!(\w+)', strip_noise(text)))


def defined_in(text):
    """every local defined in the text, at any depth (local!name: ...)."""
    return set(re.findall(r'local!(\w+):', strip_noise(text)))


# ---------- record references by short name ----------
REF = {}
for src in (LIVE, open(os.path.join(P, 'SO_planForCase.sail')).read().split('\n')):
    for m in re.finditer(r"'recordType!\{[0-9a-f-]+\}([^'.]+)((?:\.(?:fields|relationships)\.\{[0-9a-f-]+\}\w+)*)'", '\n'.join(src)):
        parts = re.findall(r'\.(?:fields|relationships)\.\{[0-9a-f-]+\}(\w+)', m.group(2))
        REF['.'.join([m.group(1)] + parts)] = m.group(0)
# prompts/034: the field added to SO Settlement Case that day (the agent's own
# sentence on its score); no older source holds a reference to it.
CASE_RT = "recordType!{09405a10-06c7-4368-9d5e-41a148dffd15}SO Settlement Case"
REF['SO Settlement Case.scoreReason'] = "'%s.fields.{7c14134d-7d76-470d-844a-b2f469172166}scoreReason'" % CASE_RT
# prompts/035: the two fields an approval stores (what the person approved).
REF['SO Settlement Case.approvedBorrowQuantity'] = "'%s.fields.{f4d0987a-cb6b-42b8-84b2-27b3f397997a}approvedBorrowQuantity'" % CASE_RT
REF['SO Settlement Case.approvalReason'] = "'%s.fields.{86916ba2-a6d5-4543-8ea0-777b7260e621}approvalReason'" % CASE_RT
# a value SO_caseScreenFacts hands out although one piece reads it
FORCE_FACTS = {'scoreReason'}
# prompts/034 Part 2: the agent's name on screen is one constant. These are the
# places the version-32 lines name it; a template writes the constant itself.
NAME = 'cons!SO_AGENT_DISPLAY_NAME'
NAME_SUBS = [
    ('"Drafted by SO Triage Agent"', '"Drafted by " & ' + NAME),
    ('text: "SO Triage Agent"', 'text: ' + NAME),
]
# prompts/034b: 'Trade Settlement AI Agent' is the name SO_AGENT_DISPLAY_NAME held until
# that day; a piece that shows it in a literal is not reading the constant.
OLD_NAMES = re.compile(r'SO Triage Agent|Trade Settlement AI Agent|Appian agent|Ask the agent|Auto-release score|auto-release score')


def strings_of(text):
    """the string literals of the text, comments left out."""
    out, i, n = [], 0, len(text)
    while i < n:
        if text.startswith('/*', i):
            j = text.find('*/', i + 2)
            i = n if j < 0 else j + 2
        elif text[i] == '"':
            j = i + 1
            while j < n:
                if text[j] == '"':
                    if j + 1 < n and text[j + 1] == '"':
                        j += 2; continue
                    break
                j += 1
            out.append(text[i + 1:j]); i = j + 1
        elif text[i] == "'":
            i = text.find("'", i + 1) + 1
        else:
            i += 1
    return out


def expand(text):
    # prompts/040: "@@DEF name@@ ... @@ENDDEF@@" names a block of template
    # text and takes it out; each "@@USE name@@" line puts it back, so one
    # block can be drawn in two containers (the evidence's full cards: a card
    # group for a row of two, columns for a row of three).
    blocks = {}
    def take(m):
        blocks[m.group(1)] = m.group(2).rstrip('\n')
        return ''
    text = re.sub(r'^@@DEF (\w+)@@\n(.*?)^@@ENDDEF@@\n', take, text, flags=re.S | re.M)
    def use(m):
        if m.group(1) not in blocks:
            sys.exit('no block named %s' % m.group(1))
        return blocks[m.group(1)]
    text = re.sub(r'^@@USE (\w+)@@$', use, text, flags=re.M)

    def live(m):
        a, b = int(m.group(1)), int(m.group(2))
        return '\n'.join(LIVE[a - 1:b])
    text = re.sub(r'@@LIVE (\d+) (\d+)@@', live, text)

    def ref(m):
        if m.group(1) not in REF:
            sys.exit('no record reference for {{%s}}' % m.group(1))
        return REF[m.group(1)]
    return re.sub(r'\{\{([^}]+)\}\}', ref, text)


# ---------- the old screen's definitions ----------
starts = [i for i in range(DEF_FIRST, DEF_END) if re.match(r'^  local!\w+:', LIVE[i])]
chunks = []
for k, i in enumerate(starts):
    j = starts[k + 1] if k + 1 < len(starts) else DEF_END
    chunks.append([LIVE[i:j], []])            # [lines, leading comment lines]
for k in range(len(chunks) - 1, -1, -1):      # move trailing comments to the next def
    lines = chunks[k][0]
    while True:
        e = len(lines)
        while e > 0 and lines[e - 1].strip() == '':
            e -= 1
        if e == 0 or not lines[e - 1].rstrip().endswith('*/'):
            break
        b = e - 1
        while b > 0 and not lines[b].startswith('  /*'):
            b -= 1
        if not lines[b].startswith('  /*') or not balanced('\n'.join(lines[:b])):
            break
        moved = lines[b:]
        del lines[b:]
        if k + 1 < len(chunks):
            chunks[k + 1][1] = moved + chunks[k + 1][1]
ORDER, DEFS, LEAD = [], {}, {}
for lines, lead in chunks:
    while lines and lines[-1].strip() == '':
        lines.pop()
    name = re.match(r'^  local!(\w+):', lines[0]).group(1)
    text = '\n'.join(lines)
    if not (balanced(text) and text.rstrip().endswith(',')):
        sys.exit('definition of local!%s did not parse' % name)
    ORDER.append(name); DEFS[name] = text; LEAD[name] = '\n'.join(lead).rstrip()

# prompts/046: the trade date is the settlement day before the settlement date
old = 'local!settles - 1)'
assert DEFS['tradeDate'].count(old) == 1
DEFS['tradeDate'] = DEFS['tradeDate'].replace(old, 'rule!SO_settlementDay(date: local!settles, step: -1))')
old = '''this screen asserts T+1 on the Settles line, so trade date IS settles
     minus one and the two cannot disagree. Appian-computed, unmarked. */'''
_n = [n for n in LEAD if old in LEAD[n]]
assert len(_n) == 1, _n
LEAD[_n[0]] = LEAD[_n[0]].replace(old, '''this screen asserts T+1 on the Settles line, so trade date IS the last
     settlement day before settles (SO_settlementDay, prompts/046: weekends and
     closing days are skipped; it was settles minus one day until then) and the
     two cannot disagree. Appian-computed, unmarked. */''')

# prompts/033: the strip's sentence is built from three of the plan's outputs
old = '        asOf: local!clock\n'
assert DEFS['next'].count(old) == 1
DEFS['next'] = DEFS['next'].replace(old, '''        borrowCostText: index(local!plan, "borrowCostText", null),
        onwardValueText: index(local!plan, "onwardValueText", null),
        client: index(local!plan, "client", null),
''' + old)

# prompts/034: the case query lists its fields, so the new one is added to it
old = "'%s.fields.{bd6d3dd4-2c0b-4aaf-936a-4a38da1ffa9a}decisionReason', " % CASE_RT
assert DEFS['caseRow'].count(old) == 1
DEFS['caseRow'] = DEFS['caseRow'].replace(old, old + REF['SO Settlement Case.scoreReason'] + ', '
                                          + REF['SO Settlement Case.approvedBorrowQuantity'] + ', '
                                          + REF['SO Settlement Case.approvalReason'] + ', ')

# prompts/035: the plan is built with what the person approved, taken from the
# page's own row (which re-reads), not from a read inside the rule.
old = 'rule!SO_planForCase(caseId: ri!caseId, dataMode: local!dataMode, usual: local!usual)'
assert DEFS['plan'].count(old) == 1
DEFS['plan'] = DEFS['plan'].replace(old, '''rule!SO_planForCase(
      caseId: ri!caseId,
      dataMode: local!dataMode,
      usual: local!usual,
      borrowQuantity: index(local!c, %s, null),
      changeReason: index(local!c, %s, null)
    )''' % (REF['SO Settlement Case.approvedBorrowQuantity'], REF['SO Settlement Case.approvalReason']))

# prompts/041: the page's case query also reads the three fields SO_planForCase
# reads and the page did not (the stock-loan note, the trade's id and the
# counterparty's id through the counterparty), and the plan is handed that row
# (caseRow), so the rule runs no read of the case of its own on the page.
old = REF['SO Settlement Case.approvalReason'] + ', '
assert DEFS['caseRow'].count(old) == 1
DEFS['caseRow'] = DEFS['caseRow'].replace(old, old + REF['SO Settlement Case.stockLoanNote'] + ', '
                                          + 'rule!SO_dataRef(dataMode: local!dataMode, key: "case.trade.tradeId"), '
                                          + 'rule!SO_dataRef(dataMode: local!dataMode, key: "case.counterparty.counterpartyId"), ')
old = '      usual: local!usual,\n'
assert DEFS['plan'].count(old) == 1
DEFS['plan'] = DEFS['plan'].replace(old, old + '      caseRow: local!c,\n')

# prompts/035: the Resolution card's verdict on a plan approved with a change.
old = '          "Accepted as proposed.",\n'
assert DEFS['resVerdict'].count(old) == 1
DEFS['resVerdict'] = DEFS['resVerdict'].replace(old, '''          a!localVariables(
            local!vReason: trim(a!defaultValue(index(local!c, %s, ""), "")),
            local!vApproved: index(local!c, %s, null),
            local!vShort: index(local!c, %s, null),
            if(
              local!vReason = "",
              "Accepted as proposed.",
              "Accepted with a change."
                & if(
                  and(
                    not(a!isNullOrEmpty(local!vApproved)),
                    not(a!isNullOrEmpty(local!vShort)),
                    a!defaultValue(local!vApproved, 0) <> a!defaultValue(local!vShort, 0)
                  ),
                  " Borrowed " & text(local!vApproved, "#,##0") & ", not " & text(local!vShort, "#,##0") & ".",
                  ""
                )
            )
          ),
''' % (REF['SO Settlement Case.approvalReason'], REF['SO Settlement Case.approvedBorrowQuantity'], REF['SO Settlement Case.shortQuantity']))

# prompts/036: the page's counter. SO_caseChat changes it after it adds a note
# or sends one; the notes and the messages re-read when it changes.
i = ORDER.index('events')
ORDER.insert(i, 'noteSignal')
DEFS['noteSignal'] = '  local!noteSignal: 0,'
LEAD['noteSignal'] = '''  /* prompts/036: changed by SO_caseChat after it adds a note to the case or
     sends a note to another team, so the notes and the messages re-read. */'''
old = '    refreshOnVarChange: local!status,\n'
for n in ('notes', 'messages'):
    assert DEFS[n].count(old) == 1
    DEFS[n] = DEFS[n].replace(old, '    refreshOnVarChange: { local!status, local!noteSignal },\n')

# prompts/038: a counterparty whose name ends in s takes the apostrophe alone
# in the welcome's fail-rate question, as in its first question.
old = '"How does " & if(local!chatCpty = "", "this counterparty", local!chatCpty) & "\'s settlement fail rate compare with the rest of the book?"'
assert DEFS['chatWelcome'].count(old) == 1
DEFS['chatWelcome'] = DEFS['chatWelcome'].replace(old, '"How does " & if(local!chatCpty = "", "this counterparty\'s", local!chatCpty & if(right(local!chatCpty, 1) = "s", "\'", "\'s")) & " settlement fail rate compare with the rest of the book?"')

# prompts/033: definitions that are new and read by more than one piece
extra = expand(open(os.path.join(P, 'tpl', '_shared.sailt')).read()).rstrip('\n').split('\n')
est = [i for i, l in enumerate(extra) if re.match(r'^  local!\w+:', l)]
for k, i in enumerate(est):
    j = est[k + 1] if k + 1 < len(est) else len(extra)
    name = re.match(r'^  local!(\w+):', extra[i]).group(1)
    ORDER.append(name); DEFS[name] = '\n'.join(extra[i:j]); LEAD[name] = '\n'.join(extra[:i]) if k == 0 else ''
    if not (balanced(DEFS[name]) and DEFS[name].rstrip().endswith(',')):
        sys.exit('shared definition of local!%s did not parse' % name)

# ---------- prompts/043: a refresh reads nothing from the platforms ----------
# The case query is split in two. What comes from a Snowflake or Databricks
# record type (the case's trade, instrument, counterparty and prediction, the
# usual days late, the onward deliveries and the first of them) is read once,
# by SO_casePlatformFacts, into a page variable that does not run again. The
# query that re-reads names the case's own fields and nothing else. local!c is
# the first row with the second's fields laid over it, so every definition and
# every piece that reads local!c reads what it read before.
t = DEFS['caseRow']
i = t.index('    fields: {\n') + len('    fields: {\n')
j = t.index('\n    },\n    filters:', i)
FULL_FIELDS = t[i:j]
OWN_REFS = []
for m in re.finditer(r"'" + re.escape(CASE_RT) + r"\.fields\.\{[0-9a-f-]+\}\w+'", FULL_FIELDS):
    if m.group(0) not in OWN_REFS:
        OWN_REFS.append(m.group(0))
REL_REFS = re.findall(r'local!dr_case_\w+|rule!SO_dataRef\(dataMode: local!dataMode, key: "case\.[\w.]+"\)', FULL_FIELDS)
left = FULL_FIELDS
for r in OWN_REFS + REL_REFS:
    left = left.replace(r, '')
if left.replace(',', '').strip():
    sys.exit('prompts/043: the case query names something that is neither its own field nor a platform field: %r' % left.strip()[:80])
if len(OWN_REFS) != 21 or len(REL_REFS) != 29:
    sys.exit('prompts/043: expected 21 own and 29 platform fields, found %d and %d' % (len(OWN_REFS), len(REL_REFS)))


def wrap_refs(refs_, indent):
    return (',\n' + indent).join(refs_)


DEFS['caseRow'] = t[:i] + '      ' + wrap_refs(OWN_REFS, '      ') + t[j:]
if 'dr_case' in DEFS['caseRow'] or 'SO_dataRef' in DEFS['caseRow']:
    sys.exit('prompts/043: the refreshing case query still names a platform field')
LEAD['caseRow'] = (LEAD['caseRow'] + '\n' if LEAD['caseRow'] else '') + """  /* prompts/043: THIS QUERY NAMES THE CASE'S OWN FIELDS AND NOTHING ELSE. It
     is the one that runs again (after a record action, and on the timer while
     a plan waits for Stock Loan Desk). The trade, instrument, counterparty and
     prediction are read once, in local!platform, below. */"""
k = ORDER.index('caseRow') + 1
for name, text, lead in [
    ('own', '  local!own: index(local!caseRow, 1, null),', ''),
    ('hasShort', "  local!hasShort: a!defaultValue(index(local!own, %s, null), 0) > 0," % REF['SO Settlement Case.shortQuantity'], ''),
    ('platform', """  local!platform: a!refreshVariable(
    refreshOnReferencedVarChange: false,
    refreshOnVarChange: local!hasShort,
    value: rule!SO_casePlatformFacts(caseId: ri!caseId, dataMode: local!dataMode)
  ),""", """  /* prompts/043: WHAT COMES FROM SNOWFLAKE OR DATABRICKS IS READ ONCE, when
     the page opens: the case with its trade, instrument, counterparty and
     prediction, the days this counterparty's fails have usually run late, the
     onward deliveries and the first of them. None of it changes under an open
     page. The variable does not run again on a refresh
     (refreshOnReferencedVarChange false, no refreshAfter, no interval). The
     one thing that runs it again is the case gaining or losing a stored short
     quantity, which triage writes and no action on this page does: the first
     onward delivery is read only for a case that stores one. */"""),
]:
    ORDER.insert(k, name); DEFS[name] = text; LEAD[name] = lead; k += 1
assert DEFS['c'] == '  local!c: index(local!caseRow, 1, null),'
DEFS['c'] = ("""  local!c: index(
    if(
      or(a!isNullOrEmpty(local!own), a!isNullOrEmpty(index(local!platform, "row", null))),
      {},
      {
        """ + 'a!update(' * len(OWN_REFS) + """
          index(local!platform, "row", null)"""
             + ''.join(',\n          %s,\n          index(local!own, %s, null))' % (r, r) for r in OWN_REFS) + """
      }
    ),
    1,
    null
  ),""")
LEAD['c'] = """  /* prompts/043: the case as every piece reads it: the row read once
     (local!platform), with the case's own fields from the row that re-reads
     laid over it. A record with its related records, as before. With no
     case it is index({}, 1, null), the null the page's query gave before: a
     bare null out of if() makes index(local!c, field, default) return null
     and not the default (measured 2026-12-30). ONE FIELD A CALL, each with
     its own typed value: given the fields and values as two lists, a!update
     stored an empty user, not null, for a case with no assignee (measured
     the same day). */"""

old = """    rule!SO_usualDaysLate(
      counterpartyId: index(local!c, local!dr_case_trade_counterpartyId, null),
      failReason: index(local!c, %s, null),
      dataMode: local!dataMode
    )""" % REF['SO Settlement Case.failReason']
assert DEFS['usual'].count(old) == 1
DEFS['usual'] = DEFS['usual'].replace(old, '    index(local!platform, "usual", null)')
assert DEFS['onward'].startswith('  local!onward: rule!SO_onwardDeliveries(')
DEFS['onward'] = '  local!onward: a!defaultValue(index(local!platform, "onward", null), 0),'
old = '      caseRow: local!c,\n'
assert DEFS['plan'].count(old) == 1
DEFS['plan'] = DEFS['plan'].replace(old, old + '      firstOnwardGiven: a!defaultValue(index(local!platform, "firstOnwardRead", null), false),\n'
                                    '      firstOnward: index(local!platform, "firstOnward", null),\n')

# prompts/043 Part 4: the remediation's text and code from what the page already
# holds. SO_remediationForCase read the case and counted the onward deliveries a
# second time; SO_remediationForReason is the rule it hands them to.
old = '    rule!SO_remediationForCase(caseId: ri!caseId, dataMode: local!dataMode),\n'
assert DEFS['remForCase'].count(old) == 1
DEFS['remForCase'] = DEFS['remForCase'].replace(old, """    rule!SO_remediationForReason(
      failReason: index(local!c, %s, null),
      direction: index(local!c, local!dr_case_trade_direction, null),
      onwardDeliveries: local!onward
    ),
""" % REF['SO Settlement Case.failReason'])

# prompts/043: SO_caseMore's own read of the counterparty's recent fails is a
# platform read too. It runs once: ctx changes on every refresh, and without
# this the variable would follow it.
t = DEFS['recentFails']
assert t.startswith('  local!recentFails: if(a!isNullOrEmpty(local!cptyId), {}, a!queryRecordType(') and t.endswith('  ).data),')
DEFS['recentFails'] = ('  local!recentFails: a!refreshVariable(\n    refreshOnReferencedVarChange: false,\n    value: '
                       + t[len('  local!recentFails: '):-1] + '\n  ),')
LEAD['recentFails'] = (LEAD['recentFails'] + '\n' if LEAD['recentFails'] else '') + """  /* prompts/043: read once, when the page opens. Settlement history does not
     change under an open page, and this is a read from the platform. */"""

# ---------- prompts/043: SO_casePlatformFacts, the one home of that read ----------
PLAT_DR = [n for n in ORDER if n.startswith('dr_case_') and ('local!' + n) in REL_REFS]
platform_rule = """/*
 * SO_casePlatformFacts: what the case screen reads from Snowflake or Databricks,
 * read in one place (prompts/043, 30 December 2026).
 *
 * SO_caseDetail calls it once, when the page opens, into a page variable that
 * does not run again; SO_caseScreenFacts calls it itself only when it is given
 * no such read (a piece rendered from a case id alone). Nothing here changes
 * under an open page, so a refresh of the page reads none of it again.
 *
 * Returns a!map(
 *   dataMode         the mode it read in (ri!dataMode, or SO_dataMode when empty);
 *   row              the case as one SO Settlement Case record: its own fields
 *                    and, through its relationships in that mode (SO_dataRef),
 *                    its trade, instrument, counterparty and prediction; null
 *                    when there is no such case;
 *   usual            SO_usualDaysLate for the trade's counterparty and the
 *                    case's fail reason; null when there is no such case;
 *   onward           SO_onwardDeliveries for the trade's instrument and
 *                    settlement date (0 when there is no case);
 *   firstOnwardRead  true when the case stores a short quantity above 0;
 *   firstOnward      SO_firstOnwardDelivery for the same instrument and date
 *                    when firstOnwardRead, otherwise null. SO_planForCase is
 *                    the only reader, and a plan needs a short quantity.
 * )
 *
 * The page lays the case's own fields, read fresh, over row, so only the
 * platform fields of row are ever shown from this read.
 *
 * GENERATED by .work/gen/p43_build.py: the field list is the one SO_caseDetail's
 * case query named until version 45.
 */
a!localVariables(
  local!dataMode: if(a!isNullOrEmpty(ri!dataMode), rule!SO_dataMode(), ri!dataMode),
""" + '\n'.join(DEFS[n] for n in PLAT_DR) + """
  local!row: if(
    a!isNullOrEmpty(ri!caseId),
    null,
    index(
      a!queryRecordType(
        recordType: '%(rt)s',
        fields: {
%(fields)s
        },
        filters: a!queryFilter(field: %(id)s, operator: "=", value: ri!caseId),
        pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)
      ).data,
      1,
      null
    )
  ),
  local!found: not(a!isNullOrEmpty(local!row)),
  local!instrumentId: index(local!row, local!dr_case_trade_instrumentId, null),
  local!settlementDate: index(local!row, local!dr_case_trade_expectedSettlementDate, null),
  local!usual: if(
    not(local!found),
    null,
    rule!SO_usualDaysLate(
      counterpartyId: index(local!row, local!dr_case_trade_counterpartyId, null),
      failReason: index(local!row, %(fail)s, null),
      dataMode: local!dataMode
    )
  ),
  local!onward: rule!SO_onwardDeliveries(
    instrumentId: local!instrumentId,
    settlementDate: local!settlementDate,
    dataMode: local!dataMode
  ),
  local!firstOnwardRead: and(local!found, a!defaultValue(index(local!row, %(short)s, null), 0) > 0),
  local!firstOnward: if(
    local!firstOnwardRead,
    rule!SO_firstOnwardDelivery(
      instrumentId: local!instrumentId,
      settlementDate: local!settlementDate,
      dataMode: local!dataMode
    ),
    null
  ),
  a!map(
    dataMode: local!dataMode,
    row: local!row,
    usual: local!usual,
    onward: local!onward,
    firstOnwardRead: local!firstOnwardRead,
    firstOnward: local!firstOnward
  )
)
""" % dict(rt=CASE_RT, fields='\n'.join('    ' + l for l in FULL_FIELDS.split('\n')), id=REF['SO Settlement Case.caseID'],
           fail=REF['SO Settlement Case.failReason'], short=REF['SO Settlement Case.shortQuantity'])
if not balanced(platform_rule):
    sys.exit('SO_casePlatformFacts is not balanced')
open(os.path.join(P, 'SO_casePlatformFacts.sail'), 'w').write(platform_rule)

DEP = {n: refs(DEFS[n]) - {n} for n in ORDER}


def closure(names):
    seen, todo = set(), list(names)
    while todo:
        n = todo.pop()
        if n in seen or n not in DEP:
            continue
        seen.add(n); todo.extend(DEP[n])
    return seen


ROOTSET = closure(READS + ['c', 'found'])
DR = {n for n in ORDER if n.startswith('dr_')}

# ---------- templates ----------
TPL = {}
for c in CONSUMERS:
    raw = expand(open(os.path.join(P, 'tpl', c + '.sailt')).read())
    head, body = raw.split('\n@@BODY\n')
    m = re.match(r'/\*.*?\*/\n', head, flags=re.S)
    comment, own = (m.group(0), head[m.end():]) if m else ('', head)
    TPL[c] = dict(comment=comment, locals=own.rstrip('\n'), body=body.rstrip('\n'),
                  defines=set(re.findall(r'^  local!(\w+):', own, flags=re.M)), inner=defined_in(own + '\n' + body))

# prompts/039: SO_caseMore's two record links, carried from the version-32
# source, become text. The name takes the ink and weight SO_railFact gives the
# card's other values; the trade id takes the grid's ink.
def more_sub(old, new):
    b = TPL['SO_caseMore']['body']
    if b.count(old) != 1:
        sys.exit('prompts/039: SO_caseMore patch target found %d times: %s' % (b.count(old), old[:50]))
    TPL['SO_caseMore']['body'] = b.replace(old, new)

more_sub("""                        text: a!defaultValue(index(local!c, local!dr_case_counterparty_name, ""), "—"),
                        link: if(
                          a!isNullOrEmpty(local!cptyId),
                          null,
                          a!recordLink(recordType: local!dr_rt_counterparty, identifier: local!cptyId)
                        ),
                        linkStyle: "STANDALONE",
                        color: "#2E5A88", style: "STRONG", size: "STANDARD"
""", """                        text: a!defaultValue(index(local!c, local!dr_case_counterparty_name, ""), "—"),
                        color: "#1B2330", style: "STRONG", size: "STANDARD"
""")
more_sub("""                     qualifier on the name rather than as its own column. The
                     name is also the record link to SO Counterparty — accent
                     coloured, because unlike the ticker it is not the page's
                     identity and the link is the interesting thing about it. */
""", """                     qualifier on the name rather than as its own column. The
                     name is text in the card's ink (prompts/039): it was a
                     record link to the counterparty, whose record page is
                     blank under its title. */
""")
more_sub("""                    /* EACH TRADE REF IS A RECORD LINK to SO Trade. NOTE THE
                       ACCESS CONSEQUENCE, which is real and not a defect here:
                       SO Trade carries desk row-security, so a fail on this
                       counterparty booked on another desk opens as "no access"
                       for alex.analyst. That is row security working, and the
                       link existing is what was asked for. */
""", """                    /* The trade id is text in the grid's ink (prompts/039).
                       It was a record link to the trade, whose record page is
                       blank under its title. */
""")
more_sub("""                        text: index(fv!row, local!dr_history_tradeId, ""),
                        link: if(
                          a!isNullOrEmpty(index(fv!row, local!dr_history_tradeId, "")),
                          null,
                          a!recordLink(recordType: local!dr_rt_trade, identifier: index(fv!row, local!dr_history_tradeId, ""))
                        ),
                        linkStyle: "STANDALONE",
                        size: "STANDARD", color: "#2E5A88"))),
""", """                        text: index(fv!row, local!dr_history_tradeId, ""),
                        size: "STANDARD", color: "#1B2330"))),
""")
for c in CONSUMERS:
    if 'a!recordLink' in strip_noise(TPL[c]['locals'] + '\n' + TPL[c]['body']):
        sys.exit('prompts/039: %s still holds a record link' % c)

# who reads what, through the old definitions
direct = {c: refs(TPL[c]['locals'] + '\n' + TPL[c]['body']) - TPL[c]['inner'] for c in CONSUMERS}
for c in CONSUMERS:
    unknown = {n for n in direct[c] if n not in DEFS and n != 'ctx'}
    if unknown:
        sys.exit('%s reads locals nothing defines: %s' % (c, sorted(unknown)))
    clash = TPL[c]['defines'] & (set(ORDER) - STATE)
    if clash:
        sys.exit('%s redefines: %s' % (c, sorted(clash)))
    lost = direct[c] & STATE
    if lost:
        sys.exit('%s reads old page state it does not declare: %s' % (c, sorted(lost)))
users = {n: set() for n in ORDER}
for c in CONSUMERS:
    for n in closure(direct[c]):
        users[n].add(c)

place = {}
for n in ORDER:
    if n in STATE or not users[n]:
        place[n] = None
    elif n in FORCE_FACTS:
        place[n] = 'FACTS'
    elif n in DR:
        place[n] = 'DR'
    elif n in ROOTSET:
        place[n] = 'ROOT'
    elif len(users[n]) == 1:
        place[n] = next(iter(users[n]))
    else:
        place[n] = 'FACTS'
# a definition placed in one consumer may read only: that consumer's own, the
# shared ones, the reads, and the field references
FACTS = [n for n in ORDER if place[n] == 'FACTS']


def text_of(c):
    own = [DEFS[n] for n in ORDER if place[n] == c]
    return '\n'.join(own) + '\n' + TPL[c]['locals'] + '\n' + TPL[c]['body']


def with_lead(n):
    return (LEAD[n] + '\n' if LEAD[n] else '') + DEFS[n]


def dr_block(text, also=()):
    need = {n for n in refs(text) if n in DR} | set(also)
    return [DEFS[n] for n in ORDER if n in need]


def value_of_read(n):
    t = DEFS[n]
    i = t.index('\n    value: ') + len('\n    value: ')
    j = t.rstrip().rindex('\n  ),')
    return t[i:j]


EXPORT = set()
for c in CONSUMERS:
    r = refs(text_of(c) + '\n' + '\n'.join(dr_block(text_of(c))))
    for n in r:
        if place.get(n) == 'FACTS' or (place.get(n) == 'ROOT' and c != 'SO_caseDetail' and n not in READS[:1]):
            EXPORT.add(n)
EXPORT |= {'found'}
EXPORT_ORDER = [n for n in ORDER if n in EXPORT]


# ---------- SO_caseScreenFacts ----------
def facts_text(n):
    if n == 'clock':
        return '  local!clock: if(a!isNullOrEmpty(ri!clock), now(), ri!clock),'
    if n == 'dataMode':
        return ('  /* prompts/043: the mode the once-only read was made in, when the caller\n'
                '     passes that read; otherwise SO_dataMode, as before. */\n'
                '  local!dataMode: if(a!isNullOrEmpty(ri!platform), rule!SO_dataMode(), index(ri!platform, "dataMode", null)),')
    if n == ONCE:
        return ('  /* prompts/043: what comes from Snowflake or Databricks. SO_caseDetail reads\n'
                '     it once, when the page opens, and passes it; given none, the rule reads\n'
                '     it itself. Given it, nothing below queries a platform record type. */\n'
                '  local!platform: if(\n    a!isNullOrEmpty(ri!platform),\n'
                '    rule!SO_casePlatformFacts(caseId: ri!caseId, dataMode: local!dataMode),\n    ri!platform\n  ),')
    if n in READS:
        return '  local!%s: if(\n    a!defaultValue(ri!rowsGiven, false),\n    ri!%s,\n    %s\n  ),' % (n, n, value_of_read(n))
    return with_lead(n)


facts_need, todo = set(), list(EXPORT_ORDER)
while todo:
    n = todo.pop()
    if n in facts_need or n not in DEFS:
        continue
    facts_need.add(n)
    todo.extend(refs(facts_text(n)) - {n})
bad = [n for n in facts_need if n not in DR and place[n] not in ('FACTS', 'ROOT')]
if bad:
    sys.exit('SO_caseScreenFacts would need definitions placed elsewhere: %s' % sorted(bad))
facts_defs = [facts_text(n) for n in ORDER if n in facts_need]
facts_body = '\n'.join(facts_defs)
facts = TPL_FACTS_HEAD = '''/*
 * SO_caseScreenFacts: the values the case screen's pieces share (prompts/033;
 * prompts/034 adds scoreReason, the agent's own sentence on its score).
 *
 * SO_caseDetail reads the case, its events, notes and messages and the page's
 * clock (each re-reads while a plan waits for Stock Loan Desk), and passes them
 * here with rowsGiven true. This rule then runs none of those four queries:
 * a rule that queries for itself keeps its page-load answer while the page
 * re-reads (appian-supplemental sail/rule-query-stale-in-page). What it works
 * out from them it returns in one map, and SO_casePlanCard, SO_caseEvidence,
 * SO_caseStory, SO_caseChat and SO_caseMore each read what they show from it.
 *
 * With rowsGiven empty it reads the four itself, so a piece given only a case
 * id (a test, a preview in Designer) renders. Nothing on a page calls it so.
 *
 * GENERATED by .work/gen/p36_build.py from the definitions SO_caseDetail held
 * at version 32. Their words and arithmetic are unchanged; the additions are
 * the three money facts handed to SO_caseNextStep, the stored scoreReason and,
 * from prompts/035, what the person approved: the plan is built with the row's
 * approvedBorrowQuantity and approvalReason, so it follows the page's re-read.
 * prompts/036 adds qty, the header's quantity, which the chat's draft note
 * also states.
 *
 * prompts/041 (.work/gen/p41_build.py): the case query also reads the
 * stock-loan note, the trade's id and the counterparty's id through the
 * counterparty, and SO_planForCase is handed that row (caseRow), so the plan
 * runs no read of the case of its own here.
 *
 * prompts/043 (.work/gen/p43_build.py): A REFRESH READS NOTHING FROM THE
 * PLATFORMS. One more input, platform: what SO_casePlatformFacts returned when
 * the page opened (the case with its trade, instrument, counterparty and
 * prediction, the usual days late, the onward deliveries and the first of
 * them, and the data mode). Given it, this rule and SO_planForCase query no
 * Snowflake or Databricks record type: caseRow then holds the case's own
 * fields only, and local!c is the once-read row with those fields laid over
 * it. Given no platform, the rule calls SO_casePlatformFacts itself, so a case
 * id alone still returns every value. The remediation's text and code come
 * from SO_remediationForReason with the fail reason, direction and onward
 * count already here (SO_remediationForCase read the case and counted the
 * onward deliveries a second time). Every output is what it was.
 */
a!localVariables(
''' + facts_body + '\n  a!map(\n' + ',\n'.join('    %s: local!%s' % (n, n) for n in EXPORT_ORDER) + '\n  )\n)\n'
unused = [n for n in re.findall(r'^  local!(\w+):', facts, flags=re.M) if len(re.findall(r'local!%s\b' % n, strip_noise(facts))) < 2]
if unused:
    sys.exit('SO_caseScreenFacts defines and never reads: %s' % unused)
named = [x for x in strings_of(facts) if OLD_NAMES.search(x)]
if named:
    sys.exit('SO_caseScreenFacts still shows an old name or the old score wording: %s' % named)
open(os.path.join(P, 'SO_caseScreenFacts.sail'), 'w').write(facts)

# ---------- the consumers ----------
report = []
for c in CONSUMERS:
    t = TPL[c]
    own = [with_lead(n) for n in ORDER if place[n] == c]
    rest = '\n'.join(own) + '\n' + t['locals'] + '\n' + t['body']
    r = refs(rest + '\n' + '\n'.join(dr_block(rest)))
    parts = [t['comment'] + 'a!localVariables(']
    if c == 'SO_caseDetail':
        rootdefs = [with_lead(n) for n in ORDER if place[n] == 'ROOT' or (n in ROOTSET and n in DR)]
        parts += rootdefs
        parts.append('''  /* prompts/033: everything the pieces share, worked out once from the rows
     read above. The rule runs none of those reads itself (rowsGiven). */
  local!ctx: rule!SO_caseScreenFacts(
    caseId: ri!caseId,
    rowsGiven: true,
    caseRow: local!caseRow,
    events: local!events,
    notes: local!notes,
    messages: local!messages,
    clock: local!clock,
    platform: local!platform
  ),''')
        have = set(n for n in ORDER if place[n] == 'ROOT' or (n in ROOTSET and n in DR))
    else:
        parts.append('''  /* What the page worked out, from SO_caseDetail. Given only a case id (a
     test, a preview) the piece reads it itself. */
  local!ctx: if(a!isNullOrEmpty(ri!ctx), rule!SO_caseScreenFacts(caseId: ri!caseId), ri!ctx),''')
        have = set()
    shared = [n for n in EXPORT_ORDER if n in r and n not in have]
    parts += ['  local!%s: index(local!ctx, "%s", null),' % (n, n) for n in shared]
    parts += [d for d in dr_block(rest) if re.match(r'^  local!(\w+):', d).group(1) not in have]
    parts += own
    if t['locals'].strip():
        parts.append(t['locals'])
    parts.append(t['body'])
    out = '\n'.join(parts) + '\n)\n'
    for a, b in NAME_SUBS:
        out = out.replace(a, b)
    named = [x for x in strings_of(out) if OLD_NAMES.search(x)]
    if named:
        sys.exit('%s still shows an old name or the old score wording: %s' % (c, named))
    names = re.findall(r'^  local!(\w+):', out, flags=re.M)
    dup = sorted({n for n in names if names.count(n) > 1})
    if dup:
        sys.exit('%s defines twice: %s' % (c, dup))
    scan = strip_noise(out)
    unused = [n for n in names if len(re.findall(r'local!%s\b' % n, scan)) < 2]
    if unused:
        sys.exit('%s defines and never reads: %s' % (c, unused))
    undefined = sorted(refs(out) - defined_in(out))
    if undefined:
        sys.exit('%s reads undefined: %s' % (c, undefined))
    if not balanced(out):
        sys.exit('%s is not balanced' % c)
    for bad in re.findall(r'(?<![\w!])(round|todecimal|fixed|power)\(', scan):
        sys.exit('%s calls %s(), which this site refuses in a new save' % (c, bad))
    open(os.path.join(P, c + '.sail'), 'w').write(out)
    report.append('%-18s %5d lines  own: %s' % (c, out.count('\n'), ' '.join(n for n in ORDER if place[n] == c) or '-'))

if '--report' in sys.argv:
    print('\n'.join(report))
    print('SO_caseScreenFacts %5d lines  returns %d: %s' % (facts.count('\n'), len(EXPORT_ORDER), ' '.join(EXPORT_ORDER)))
    print('dropped:', ' '.join(n for n in ORDER if place[n] is None and n not in STATE))
