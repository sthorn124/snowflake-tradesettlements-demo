#!/usr/bin/env python3
"""prompts/038 Part 2: the Value at risk tile's tooltip in both mode.

In BOTH mode the tile's first sentence said the figure was computed "over the
trade and prediction data" in Snowflake; the predictions are Databricks' there.
In BOTH mode only it becomes the ruled sentence below. SNOWFLAKE and DATABRICKS
keep their sentences word for word, and the conversion-basis note follows as
before. No logo is added or moved.

Reads   .work/p38/live_SO_analystWatchlist.sail   (version 35, read from NY 2026-12-29)
        .work/p38/live_SO_supervisorCommand.sail  (version 26, read from NY 2026-12-29)
Writes  .work/p38/SO_analystWatchlist.sail, .work/p38/SO_supervisorCommand.sail

The live sources equal .work/p32/SO_analystWatchlist.sail and
.work/p31/SO_supervisorCommand.sail apart from the site's versioned function
names (a!forEach_26r10, round_26r11), which the site wrote at its 26.12 upgrade
and which a new save needs.
"""
import os, sys
P = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'p38')
OLD = '''            tooltip: if(
              local!snowTrade,
              "Live from Snowflake — computed in Snowflake over the trade and prediction data, not copied here.",
              "Live from Databricks — computed in Databricks over the trade and prediction data, not copied here."
            ) & if('''
NEW = '''            /* prompts/038 (2026-12-29): in BOTH mode the predictions are
               Databricks' and the trades Snowflake's, so the first sentence
               says so. The one-platform sentences are unchanged. */
            tooltip: if(
              local!dataMode = "BOTH",
              "Live from Snowflake: the value of the trades Databricks flagged, read from Snowflake's trade data, not copied here.",
              if(
                local!snowTrade,
                "Live from Snowflake — computed in Snowflake over the trade and prediction data, not copied here.",
                "Live from Databricks — computed in Databricks over the trade and prediction data, not copied here."
              )
            ) & if('''
for name in ('SO_analystWatchlist', 'SO_supervisorCommand'):
    src = open(os.path.join(P, 'live_%s.sail' % name)).read()
    if src.count(OLD) != 1:
        sys.exit('%s: the tooltip block was found %d times' % (name, src.count(OLD)))
    open(os.path.join(P, name + '.sail'), 'w').write(src.replace(OLD, NEW))
    print(name, 'written')
