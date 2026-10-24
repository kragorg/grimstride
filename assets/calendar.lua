-- calendar.lua - Pandoc Lua filter: cal/calendar.md → the calendar.html page.
--
-- Reads the same input as ics.lua (see its header for the format) and
-- rebuilds it as a page: download/subscribe links, then one h2.event per
-- event, followed by a div.when holding the date, time, location and a link
-- to that event's own .ics, then the description.
--
-- Validation stays in ics.lua: both outputs come from the same source in the
-- same build, so malformed input already fails it. Here, a value that doesn't
-- parse is shown as written.

local stringify = pandoc.utils.stringify

local APPLE_URL = 'webcal://grimstride.org/calendar'
-- Google's cid= rejects https:// feeds ("Unable to add calendar"); webcal:// works.
local GOOGLE_URL = 'https://calendar.google.com/calendar/r?cid=webcal%3A%2F%2Fgrimstride.org%2Fcalendar'
-- Same events as /calendar, under a name that downloads as a file.
local DOWNLOAD_URL = 'dungeons-and-gardens.ics'

local WEEKDAYS = { 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday' }
local MONTHS = {
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
}

-- Days since 1970-01-01 (proleptic Gregorian); pure arithmetic, so the
-- weekday never depends on the build machine's time zone.
local function days_from_civil(y, m, d)
  y = m <= 2 and y - 1 or y
  local era = y // 400
  local yoe = y - era * 400
  local doy = (153 * (m + (m > 2 and -3 or 9)) + 2) // 5 + d - 1
  local doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
  return era * 146097 + doe - 719468
end

-- YYYY-MM-DD → "Monday, October 26, 2026"; anything else unchanged.
local function format_date(s)
  local y, m, d = s:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)$')
  y, m, d = tonumber(y), tonumber(m), tonumber(d)
  if not y or m < 1 or m > 12 or d < 1 or d > 31 then
    return s
  end
  local weekday = WEEKDAYS[(days_from_civil(y, m, d) + 4) % 7 + 1]
  return ('%s, %s %d, %d'):format(weekday, MONTHS[m], d, y)
end

-- YYYY-MM-DD → "Oct 26"; anything else unchanged.
local function short_date(s)
  local m, d = s:match('^%d%d%d%d%-(%d%d)%-(%d%d)$')
  local month = m and MONTHS[tonumber(m)]
  return month and ('%s %d'):format(month:sub(1, 3), tonumber(d)) or s
end

local function clock(hh, mm)
  local h = tonumber(hh)
  return ('%d:%s %s'):format((h % 12 == 0) and 12 or h % 12, mm, h < 12 and 'AM' or 'PM')
end

-- "1800-2200" or "18:00-22:00" → "6:00 PM – 10:00 PM"; anything else unchanged.
local function format_time(s)
  local h1, m1, h2, m2 = s:gsub('–', '-'):match('^(%d%d):?(%d%d)%s*%-%s*(%d%d):?(%d%d)$')
  if not h1 or tonumber(h1) > 23 or tonumber(h2) > 23 then
    return s
  end
  return clock(h1, m1) .. ' – ' .. clock(h2, m2)
end

-- " · every 2 weeks until …" / " (N times)" from the heading attributes.
local function recurrence(attributes)
  local every = attributes.every
  if not every then
    return ''
  end
  local text = ' · every ' .. every
  if attributes['until'] then
    text = text .. ' until ' .. format_date(attributes['until'])
  end
  if attributes.count then
    text = text .. (' (%s times)'):format(attributes.count)
  end
  return text
end

local function is_prefix_directive(block)
  return block.t == 'Para'
    and #block.content == 1
    and block.content[1].t == 'Span'
    and block.content[1].classes:includes('prefix')
end

-- The text of the first span with the given class inside a line block.
local function span_text(block, class)
  local found
  block:walk {
    Span = function(span)
      if not found and span.classes:includes(class) then
        found = stringify(span.content)
      end
    end,
  }
  return found
end

-- "dungeons-and-gardens-20261107.ics", or "…-20261107-2.ics" for the second
-- event that day: the same names events.lua gives Nix for the per-event
-- builds.
local function event_file(date, seen)
  seen[date] = (seen[date] or 0) + 1
  local name = 'dungeons-and-gardens-' .. date:gsub('-', '')
  if seen[date] > 1 then
    name = ('%s-%d'):format(name, seen[date])
  end
  return name .. '.ics'
end

-- div.when holding the date line and the event's .ics link; add_fields
-- inserts time and location between them.
local function when(date, attributes, file)
  local lines = {
    { pandoc.Str(format_date(date) .. recurrence(attributes)) },
    { pandoc.Link('Add this session to my calendar', file, '', pandoc.Attr('', { 'add-event' })) },
  }
  return pandoc.Div({ pandoc.LineBlock(lines) }, pandoc.Attr('', { 'when' }))
end

-- Insert the event's line block fields into the div built by when().
local function add_fields(div, block)
  local lines = div.content[1].content
  local link = table.remove(lines)
  local time = span_text(block, 'time')
  if time then
    table.insert(lines, { pandoc.Str(format_time(time)) })
  end
  local location = span_text(block, 'location')
  if location then
    table.insert(lines, { pandoc.Str(location) })
  end
  table.insert(lines, link)
  div.content[1].content = lines
end

local unwrap_url = {
  Span = function(span)
    if span.classes:includes('url') then
      return span.content
    end
  end,
}

-- "# 2026-10-26: `DDEX1-07` Drums in the Marsh" → h2.event holding a
-- span.kicker ("Oct 26 · DDEX1-07") and a span.title ("Drums in the Marsh").
-- The module code is the heading's first inline code span, if any.
local function event_heading(block)
  local inlines = block.content
  local date = stringify(inlines):match('^(%d%d%d%d%-%d%d%-%d%d): ')
  if not date then
    return pandoc.Header(2, inlines, pandoc.Attr(block.identifier, { 'event' }))
  end
  local kicker, rest = short_date(date), nil
  for i, inline in ipairs(inlines) do
    if inline.t == 'Code' then
      kicker = kicker .. ' · ' .. inline.text
      rest = inlines:clone()
      for _ = 1, i do
        rest:remove(1)
      end
      break
    end
  end
  local title = rest and stringify(rest):gsub('^%s+', '') or stringify(inlines):sub(#date + 3)
  return pandoc.Header(2, {
    pandoc.Span(kicker, pandoc.Attr('', { 'kicker' })),
    pandoc.Span(title, pandoc.Attr('', { 'title' })),
  }, pandoc.Attr(block.identifier, { 'event' }))
end

function Pandoc(doc)
  local out = {
    pandoc.Header(1, 'Game Calendar', pandoc.Attr('main', { 'plain' })),
    pandoc.Div({
      pandoc.Para {
        pandoc.Str('📅'), pandoc.Space(),
        pandoc.Link('Add all events to my calendar', DOWNLOAD_URL),
      },
      pandoc.Para {
        pandoc.Emph { pandoc.Str('or') }, pandoc.Space(), pandoc.Str('Subscribe:'), pandoc.Space(),
        pandoc.Link('Apple', APPLE_URL), pandoc.Str(' • '),
        pandoc.Link('Google', GOOGLE_URL),
      },
    }, pandoc.Attr('', { 'subscribe' })),
  }
  -- The div.when of the event whose heading is the previous block; the
  -- event's optional line block follows that heading.
  local event_div
  local seen = {}
  for _, block in ipairs(doc.blocks) do
    local heading_div
    if event_div and block.t == 'LineBlock' then
      add_fields(event_div, block)
    elseif is_prefix_directive(block) then
      -- The page already carries the site name; the prefix is for ics only.
    elseif block.t == 'Header' and block.level == 1 then
      table.insert(out, event_heading(block))
      local date = stringify(block.content):match('^(%d%d%d%d%-%d%d%-%d%d): ')
      if date then
        heading_div = when(date, block.attributes, event_file(date, seen))
        table.insert(out, heading_div)
      end
    else
      table.insert(out, block:walk(unwrap_url))
    end
    event_div = heading_div
  end
  return pandoc.Pandoc(out, doc.meta)
end
