#!/usr/bin/env python3
"""prompts/046: the demo's dates follow a settlement calendar.
Writes the five changed rules to .work/p46 from the live sources read on NY that
day (.work/p46/live_*.sail, equal to the repo copies but for the site's
versioned function names):
  SO_demoFeedDatabricksRecords  tradeDay and settleDay count settlement days;
  SO_demoFeedRows               the comment on the two fields, no value;
  SO_onwardDeliveries           the window ends on the second settlement day;
  SO_firstOnwardDelivery        the same;
  SO_intakePlan                 story 01's sellerReply, "We've recalled it".
SO_settlementDay is hand-written and SO_caseMore comes from p46_build.py."""
import os, sys
P = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'p46')


def patch(name, subs):
    t = open(os.path.join(P, 'live_%s.sail' % name)).read()
    for old, new in subs:
        if t.count(old) != 1:
            sys.exit('%s: target found %d times: %s' % (name, t.count(old), old[:70]))
        t = t.replace(old, new)
    open(os.path.join(P, name + '.sail'), 'w').write(t)
    print(name, 'patched')


patch('SO_demoFeedDatabricksRecords', [
    ("""     trade date     the run date plus the row's tradeDay, settling on the run date plus its
                    settleDay: fourteen rows trade the day before and settle on the run date,
                    row 13 trades on the run date and settles the day after (from 2026-12-16,
                    prompts/016; SIMULATE_FEED's trade_day and settle_day);
""", """     trade date     the row's tradeDay and settleDay count SETTLEMENT days from the run date
     and settlement (prompts/046, 2026-12-30; SO_settlementDay, SIMULATE_FEED's SETTLEMENT_DAY):
     date           -1 is the last settlement day before it, 0 the run date itself, 1 the first
                    settlement day after it. Fourteen rows trade on the settlement day before and
                    settle on the run date; row 13 trades on the run date and settles on the
                    settlement day after it. Until that day they were plain days added to the run
                    date. A load on a weekend or a closing day still settles that same day;
"""),
    ("""  local!runStart: datetime(""", """  local!prevDay: rule!SO_settlementDay(date: local!runDate, step: -1),
  local!nextDay: rule!SO_settlementDay(date: local!runDate, step: 1),
  local!runStart: datetime("""),
    ("""        local!tradeDate: local!runDate + fv!item.tradeDay,
""", """        local!tradeDate: if(fv!item.tradeDay = 0, local!runDate, if(fv!item.tradeDay < 0, local!prevDay, local!nextDay)),
"""),
    ("""expectedSettlementDate': local!runDate + fv!item.settleDay,
""", """expectedSettlementDate': if(fv!item.settleDay = 0, local!runDate, if(fv!item.settleDay < 0, local!prevDay, local!nextDay)),
"""),
])

patch('SO_demoFeedRows', [
    ("""   tradeDay and settleDay: days from the run date (the UTC date of the load), as SIMULATE_FEED's
   trade_day and settle_day. Fourteen rows trade the day before and settle on the run date (-1, 0).
""", """   tradeDay and settleDay: SETTLEMENT days from the run date (the UTC date of the load), as
   SIMULATE_FEED's trade_day and settle_day (prompts/046, 2026-12-30: SO_settlementDay skips
   weekends and closing days; plain days until then). -1 is the settlement day before the run date,
   0 the run date, 1 the settlement day after it. Fourteen rows trade on the settlement day before
   and settle on the run date (-1, 0).
"""),
    ("the run date and settling the day after (0, 1), matched",
     "the run date and settling on the next settlement day (0, 1), matched"),
])

QUERY = ('value: ri!settlementDate + 2)', 'value: local!windowEnd)')
patch('SO_onwardDeliveries', [
    (""" * "Two cycles" is modelled as the two calendar days following settlementDate —
 * exclusive of the date itself (same-day sells are not onward) and inclusive of
 * the second day. Calendar rather than business days is a deliberate demo
 * simplification: the dataset carries no settlement calendar, and over a two-day
 * window the difference only appears across a weekend.
""", """ * "Two cycles" is the two SETTLEMENT days following settlementDate (prompts/046,
 * 2026-12-30): exclusive of the date itself (same-day sells are not onward) and
 * inclusive of the second one, which is SO_settlementDay applied twice. So a
 * trade settling on a Friday finds the sells of Monday and Tuesday, and weekends
 * and closing days do not use the window up. Until that day it was two calendar
 * days. The generated history carries weekend dates; those inside the window
 * still count. SO_firstOnwardDelivery uses the same window.
"""),
    ("  local!rows: if(", """  /* the second settlement day after settlementDate; null when it is empty */
  local!windowEnd: rule!SO_settlementDay(
    date: rule!SO_settlementDay(date: ri!settlementDate, step: 1),
    step: 1
  ),
  local!rows: if("""),
    QUERY,
])

patch('SO_firstOnwardDelivery', [
    (""" * Same inputs and the same filters as SO_onwardDeliveries, which is not changed
 * and still gives the count: same instrument, direction SELL, settling after
 * settlementDate and within the two calendar days that follow it. Where more than
 * one of those sells settles on the earliest date, their quantities are added.
""", """ * Same inputs and the same filters as SO_onwardDeliveries, which gives the
 * count: same instrument, direction SELL, settling after settlementDate and no
 * later than the second SETTLEMENT day after it (SO_settlementDay applied twice;
 * prompts/046, 2026-12-30: two calendar days until then, which missed a Monday
 * delivery from a Friday). Where more than one of those sells settles on the
 * earliest date, their quantities are added.
"""),
    ("  local!rows: if(", """  /* the second settlement day after settlementDate; null when it is empty */
  local!windowEnd: rule!SO_settlementDay(
    date: rule!SO_settlementDay(date: ri!settlementDate, step: 1),
    step: 1
  ),
  local!rows: if("""),
    QUERY,
])

patch('SO_intakePlan', [
    ("We recalled it yesterday and expect it back", "We've recalled it and expect it back"),
    (""" * change to this text.
""", """ * change to this text. It names no day (prompts/046, 2026-12-30: "We've recalled
 * it", where it said "We recalled it yesterday", a Sunday on a Monday load).
"""),
])
