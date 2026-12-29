/*
 * SO_chatNoteTexts: the words of the two things an analyst can do with a chat
 * answer on the case screen (prompts/036; mockups/case_screen_v2.html frame C):
 * the note added to the case, and the draft note to another team. It runs no
 * query, so its words are tested without a conversation.
 *
 * A finding, subject or body that is empty, "none" or "unavailable" (any case,
 * with or without a full stop) counts as not there, as SO_caseChat's platform
 * boxes read them.
 *
 * Returns:
 *   answered   true when at least one platform answered
 *   caseNote   'Asked the <agentName>: "<question>"', then one line per platform
 *              that answered, Snowflake first: "<Platform>: <its finding, lines
 *              joined by a space>". With no question it starts "From the
 *              <agentName>:". Null when no platform answered. At most 4,000
 *              characters; a longer one is cut and ends " …".
 *   team, teamWhy, subject, body
 *              all null when noteTopic is NONE or not in the table, or noteBody
 *              is not there. subject is noteSubject, or "<team>: a question from
 *              Settlement Operations". body is three paragraphs with a blank line
 *              between: noteBody; caseLine, then planLead when there is one; the
 *              team's request.
 *   request    the team's request sentence (null with no team)
 *   teams      the five team names for this desk: what SO_sendNoteCase accepts
 *              as a recipient
 */
a!localVariables(
  local!nl: char(10),
  local!gone: { "", "none", "unavailable" },
  local!agent: a!localVariables(
    local!a: trim(a!defaultValue(ri!agentName, "")),
    if(local!a = "", "agent", local!a)
  ),
  /* One line each: a line break inside a value is a space. */
  local!qRaw: trim(substitute(substitute(a!defaultValue(ri!question, ""), char(13), " "), char(10), " ")),
  local!qBare: if(
    and(len(local!qRaw) >= 2, left(local!qRaw, 1) = char(34), right(local!qRaw, 1) = char(34)),
    trim(mid(local!qRaw, 2, len(local!qRaw) - 2)),
    local!qRaw
  ),
  local!q: if(contains(local!gone, lower(trim(stripwith(local!qBare, ".")))), "", local!qBare),
  local!sfRaw: trim(substitute(substitute(a!defaultValue(ri!snowflakeFinding, ""), char(13), " "), char(10), " ")),
  local!dbRaw: trim(substitute(substitute(a!defaultValue(ri!databricksFinding, ""), char(13), " "), char(10), " ")),
  local!sf: if(contains(local!gone, lower(trim(stripwith(local!sfRaw, ".")))), "", local!sfRaw),
  local!db: if(contains(local!gone, lower(trim(stripwith(local!dbRaw, ".")))), "", local!dbRaw),
  local!answered: or(local!sf <> "", local!db <> ""),
  local!noteFull: if(
    local!answered,
    if(local!q = "", "From the " & local!agent & ":", "Asked the " & local!agent & ": " & char(34) & local!q & char(34))
      & if(local!sf = "", "", local!nl & "Snowflake: " & local!sf)
      & if(local!db = "", "", local!nl & "Databricks: " & local!db),
    ""
  ),
  local!caseNote: if(
    local!noteFull = "",
    null,
    if(len(local!noteFull) > 4000, left(local!noteFull, 3998) & " …", local!noteFull)
  ),
  /* ---- the team, from the topic ---- */
  local!desk: trim(a!defaultValue(ri!desk, "")),
  local!table: {
    a!map(
      topic: "COUNTERPARTY_RECORD", team: "Relationship Management",
      why: "Owns the relationship and raises it at the service review.",
      request: "Please raise it at the next service review."
    ),
    a!map(
      topic: "CLIENT_DELIVERY", team: "Client Service",
      why: "Warns the client before the delivery fails.",
      request: "Please let the client know before the delivery date."
    ),
    a!map(
      topic: "OUR_FUNDING", team: "Treasury Funding Desk",
      why: "Moves the cash.",
      request: "Please confirm the cash will be in place before cutoff."
    ),
    a!map(
      topic: "COUNTERPARTY_CREDIT", team: "Credit Risk",
      why: "A credit decision, never the desk's.",
      request: "Please advise whether we keep settling with this counterparty."
    ),
    a!map(
      topic: "BOOKING_ERROR", team: "Trade Support" & if(local!desk = "", "", " (" & local!desk & ")"),
      why: "Corrects the booking.",
      request: "Please check the booking and correct it."
    )
  },
  local!topic: upper(trim(a!defaultValue(ri!noteTopic, ""))),
  local!pos: where(a!forEach(items: local!table, expression: fv!item.topic = local!topic)),
  local!bodyRaw: trim(substitute(substitute(a!defaultValue(ri!noteBody, ""), char(13), " "), char(10), " ")),
  local!noteBody: if(contains(local!gone, lower(trim(stripwith(local!bodyRaw, ".")))), "", local!bodyRaw),
  local!row: if(
    or(a!isNullOrEmpty(local!pos), local!noteBody = ""),
    null,
    index(local!table, index(local!pos, 1, null), null)
  ),
  local!hasTeam: not(a!isNullOrEmpty(local!row)),
  local!team: index(local!row, "team", null),
  local!why: index(local!row, "why", null),
  local!request: index(local!row, "request", null),
  local!subjRaw: trim(substitute(substitute(a!defaultValue(ri!noteSubject, ""), char(13), " "), char(10), " ")),
  local!noteSubject: if(contains(local!gone, lower(trim(stripwith(local!subjRaw, ".")))), "", local!subjRaw),
  local!caseLine: trim(substitute(substitute(a!defaultValue(ri!caseLine, ""), char(13), " "), char(10), " ")),
  local!planLead: trim(substitute(substitute(a!defaultValue(ri!planLead, ""), char(13), " "), char(10), " ")),
  local!second: trim(local!caseLine & " " & local!planLead),
  a!map(
    answered: local!answered,
    caseNote: local!caseNote,
    team: if(local!hasTeam, local!team, null),
    teamWhy: if(local!hasTeam, local!why, null),
    request: if(local!hasTeam, local!request, null),
    subject: if(
      local!hasTeam,
      if(local!noteSubject = "", local!team & ": a question from Settlement Operations", local!noteSubject),
      null
    ),
    body: if(
      local!hasTeam,
      local!noteBody
        & if(local!second = "", "", local!nl & local!nl & local!second)
        & local!nl & local!nl & local!request,
      null
    ),
    teams: a!forEach(items: local!table, expression: fv!item.team)
  )
)
