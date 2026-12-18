#!/usr/bin/env python3
"""prompts/025 Parts 1 and 2: two more cases for the agent to release.

  p25_stories_patch.py <out_dir>

Reads the deployed sources and writes to <out_dir>:
  SO_demoFeedRows.sail    rows 11 and 15: 0.58 High and 0.64 High (were 0.19 Low
                          and 0.26 Medium), as SIMULATE_FEED's rows
  SO_intakePlan.sail      two stories: 11 "straight-through 2" (funding_gap, 480
                          minutes) and 15 "straight-through 3" (operational_error,
                          600 minutes), neither with a scripted status
  SO_demoRunState.sail    a story with no scripted status is never out of place;
                          the run still waits for its triage to finish

Rows 11 and 15 were chosen in the session: they are the two of rows 04, 08, 11
and 15 whose counterparties have the lowest historical fail rates (CP0028 Ivory
Tower 0.0231, CP0046 Alpine Partners 0.0245; book average 0.09198; both low
tier). Both are BUYs, so the lower-rate one (row 11) takes funding_gap and the
other operational_error (prompts/025 Part 1).

Every edit is an exact replacement that must match exactly once.
"""
import sys, pathlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
out = pathlib.Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)


def patch(src, dst, pairs):
    s = (ROOT / src).read_text()
    for old, new in pairs:
        n = s.count(old)
        if n != 1:
            sys.exit(f"{src}: expected 1 match, found {n}: {old[:80]!r}")
        s = s.replace(old, new)
    (out / dst).write_text(s)


# SO_demoFeedRows -------------------------------------------------------------
patch(".work/gen/SO_demoFeedRows.sail", "SO_demoFeedRows.sail", [
    ("   seq 01 hero, 02 escalation, 03 straight-through; 04-15 background, all below the High floor.\n",
     "   seq 01 hero, 02 escalation, 03 straight-through; 04-15 background, all below the High floor\n"
     "   except 11 and 15. From 2026-12-17 (prompts/025) rows 11 and 15 open cases the agent is\n"
     "   expected to release: 11 at 0.58 High (was 0.19 Low), 15 at 0.64 High (was 0.26 Medium).\n"
     "   Everything else on them is as before.\n"),
    ('failProbability: 0.19, riskTier: "Low", factor1: "Low Base Risk", contribution1: 0.02, factor2: "Normal Operations", contribution2: 0.01),\n'
     '  a!map(seq: "12"',
     'failProbability: 0.58, riskTier: "High", factor1: "Low Base Risk", contribution1: 0.02, factor2: "Normal Operations", contribution2: 0.01),\n'
     '  a!map(seq: "12"'),
    ('failProbability: 0.26, riskTier: "Medium", factor1: "Low Base Risk", contribution1: 0.02, factor2: "Normal Operations", contribution2: 0.01)\n',
     'failProbability: 0.64, riskTier: "High", factor1: "Low Base Risk", contribution1: 0.02, factor2: "Normal Operations", contribution2: 0.01)\n'),
])

# SO_intakePlan ---------------------------------------------------------------
patch(".work/p18/SO_intakePlan.sail", "SO_intakePlan.sail", [
    (" * that the three seeded stories qualify is a consequence of their tiers.\n",
     " * that the five seeded stories qualify is a consequence of their tiers.\n"),
    (" * and nowhere else. Intake does not read either new key.\n",
     " * and nowhere else. Intake does not read either new key.\n"
     " *\n"
     " * TWO MORE STORIES THE AGENT IS EXPECTED TO RELEASE (prompts/025, 2026-12-17):\n"
     " * 11 \"straight-through 2\" (MSFT US, a BUY from Ivory Tower, funding_gap, cutoff\n"
     " * 480 minutes after the load) and 15 \"straight-through 3\" (6758 JT, a BUY from\n"
     " * Alpine Partners, operational_error, 600 minutes). Neither has a scripted\n"
     " * status: the Ready check waits for their triage and does not report them out of\n"
     " * place, whatever lane the agent puts them in (SO_demoRunState).\n"),
    ('    a!map(seq: "03", label: "straight-through", failReason: "operational_error", cutoffMinutes: 540, scriptedStatus: "Resolved - Straight Through", sellerReply: null)\n',
     '    a!map(seq: "03", label: "straight-through", failReason: "operational_error", cutoffMinutes: 540, scriptedStatus: "Resolved - Straight Through", sellerReply: null),\n'
     '    a!map(seq: "11", label: "straight-through 2", failReason: "funding_gap", cutoffMinutes: 480, scriptedStatus: null, sellerReply: null),\n'
     '    a!map(seq: "15", label: "straight-through 3", failReason: "operational_error", cutoffMinutes: 600, scriptedStatus: null, sellerReply: null)\n'),
])

# SO_demoRunState -------------------------------------------------------------
patch(".work/p12new/SO_demoRunState.sail", "SO_demoRunState.sail", [
    (" * presenter still has to act on, so the one whose cutoff ends Ready. The other\n"
     " * two stories are finished when the run is. A story out of place is reported\n",
     " * presenter still has to act on, so the one whose cutoff ends Ready. The other\n"
     " * stories are finished when the run is. A story out of place is reported\n"),
    (" * A STORY HAS ITS DECISION when its case's status is neither \"New\" nor\n",
     " * A STORY WITH NO SCRIPTED STATUS IS NEVER OUT OF PLACE (prompts/025,\n"
     " * 2026-12-17): stories 11 and 15 are expected to be released, but the run\n"
     " * still waits for their triage to finish and does not judge the lane.\n"
     " *\n"
     " * A STORY HAS ITS DECISION when its case's status is neither \"New\" nor\n"),
    ("        inPlace: local!status = local!story.scriptedStatus\n",
     "        inPlace: if(a!isNullOrEmpty(local!story.scriptedStatus), true, local!status = local!story.scriptedStatus)\n"),
])
print("wrote", ", ".join(p.name for p in sorted(out.glob("SO_*.sail"))))
