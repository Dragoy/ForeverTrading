-- ForeverTrading: the holiday of the day - the style "By season" follows it by itself (UI/Theme.lua). It goes by the
-- days the holidays have in the game's calendar, written down here; and by the calendar itself (the one the button at
-- the minimap opens) for the weeks it was read for, should the game move a holiday.
local ADDON, FT = ...

local S = {}
FT.Season = S

-- The calendar's holidays that have a style (UI/Festive.lua). every: the same days each year (month and day, the last
-- one included: the calendar shows a holiday on the day it ends too); days, long: the days it begins on and how many
-- more it lasts (from the game's files, 1.60.1: ForeverTrading-tests/tools/gamedata.py). ids, pictures: how the
-- calendar tells it (the pictures of its first day, its last one, the days between). The others have no style: the
-- fishing contest, the battlegrounds' weekends, the evening of fireworks (US realms, within Midsummer).
local HOLIDAYS = {
    -- Feast of Winter Veil
    { key = "newyear", every = { 1215, 102 }, ids = { 141 }, pictures = { 235482, 235484, 235485 } },
    { key = "lunar", days = { 20260216, 20270202 }, long = 14, ids = { 327 }, pictures = { 235469, 235470, 235471 } },
    { key = "love", every = { 211, 216 }, ids = { 335 }, pictures = { 235466, 235467, 235468 } },
    { key = "noblegarden", days = { 20260406, 20270329, 20280417, 20290402, 20300422 }, long = 0, ids = { 181 },
        pictures = { 235475, 235476, 235477 } },
    -- Children's Week: no days in the game's calendar after 2025 yet
    { key = "children", ids = { 201 }, pictures = { 235443, 235444, 235445 } },
    { key = "midsummer", every = { 621, 705 }, ids = { 341 }, pictures = { 235472, 235473, 235474 } },
    { key = "harvest", days = { 20260921, 20270911 }, long = 7, ids = { 321 }, pictures = { 235463, 235464, 235465 } },
    { key = "hallows", every = { 1018, 1102 }, ids = { 324 }, pictures = { 235460, 235461, 235462 } },
    -- the Darkmoon Faire, in Elwynn Forest and in Mulgore by turns: every month, so any other holiday goes before it
    { key = "darkmoon", monthly = true, long = 7, ids = { 263, 264 },
        days = { 20261207, 20270104, 20270208, 20270308, 20270405, 20270503, 20270607, 20270705, 20270809, 20270906,
            20271004, 20271108, 20271206, 20280207 },
        pictures = { 235446, 235447, 235448, 235449, 235450, 235451 } },
}
local BY_ID, BY_PICTURE = {}, {}
for _, h in ipairs(HOLIDAYS) do
    for _, id in ipairs(h.ids) do BY_ID[id] = h end
    for _, id in ipairs(h.pictures) do BY_PICTURE[id] = h end
end

local RETRY = { 2, 8, 30 }       -- seconds after the log-in: the calendar asked again while it is empty

---------------------------------------------------------------------------
-- Days, as numbers: 20261222
---------------------------------------------------------------------------
local function Day(y, m, d) return y * 10000 + m * 100 + d end
local function Split(day) return math.floor(day / 10000), math.floor(day / 100) % 100, day % 100 end
local MONTHS = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
local function DaysIn(y, m)
    if m == 2 and y % 4 == 0 and (y % 100 ~= 0 or y % 400 == 0) then return 29 end
    return MONTHS[m]
end
local function After(day)
    local y, m, d = Split(day)
    if d < DaysIn(y, m) then return day + 1 end
    if m < 12 then return Day(y, m + 1, 1) end
    return Day(y + 1, 1, 1)
end

-- today, the realm's (the calendar's own); before the game knows it, this computer's
local function Today()
    local now = C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime
    local ok, t = pcall(now or error)
    if ok and type(t) == "table" and (t.year or 0) > 2020 then return Day(t.year, t.month, t.monthDay) end
    return tonumber(date("%Y%m%d"))
end
S.Today = Today

-- "02.01" of a day
function S.Date(day)
    local _, m, d = Split(day)
    return string.format("%02d.%02d", d, m)
end

---------------------------------------------------------------------------
-- The holiday of a day
---------------------------------------------------------------------------
-- of two on one day: a yearly one before the Faire; of two yearly ones the one that began later (Love is in the Air,
-- five days, comes in the middle of the two weeks of the Lunar Festival)
local function Before(a, b)
    if not b then return true end
    if (a.h.monthly or false) ~= (b.h.monthly or false) then return not a.h.monthly end
    return a.began > b.began
end

local ends = {} -- the last day of a holiday that begins on a day
for _, h in ipairs(HOLIDAYS) do
    ends[h] = {}
    for _, first in ipairs(h.days or {}) do
        local last = first
        for _ = 1, h.long do last = After(last) end
        ends[h][first] = last
    end
end

-- the day a holiday that is on that day began (nil: it isn't), by the days written down
local function Began(h, day)
    if h.every then
        local from, to = h.every[1], h.every[2]
        local year, md = math.floor(day / 10000), day % 10000
        if from > to and md <= to then return (year - 1) * 10000 + from end -- begun before the New Year
        return md >= from and (from > to or md <= to) and year * 10000 + from or nil
    end
    for first, last in pairs(ends[h]) do
        if day >= first and day <= last then return first end
    end
end

-- the holiday of a day (today when not said): its style's key, nil on a day without one
function S.On(day)
    day = day or Today()
    -- a day the calendar was read for: its word
    local c = FT.db and FT.db.season
    if c and c.first and day >= c.first and day <= c.last then
        for _, r in ipairs(c) do
            if day >= r.from and day <= r.to then return r.key end
        end
        return nil
    end
    local best
    for _, h in ipairs(HOLIDAYS) do
        local began = Began(h, day)
        local x = began and { h = h, began = began }
        if x and Before(x, best) then best = x end
    end
    return best and best.h.key
end

-- the holiday now: its key and its last day (nil: none)
function S.Now()
    local day = Today()
    local key = S.On(day)
    if not key then return nil end
    for _ = 1, 60 do
        if S.On(After(day)) ~= key then break end
        day = After(day)
    end
    return key, day
end

-- the one after it: its key and its first day
function S.Next()
    local day = Today()
    local key = S.On(day)
    for _ = 1, 400 do
        day = After(day)
        local now = S.On(day)
        if now and now ~= key then return now, day end
        key = now
    end
end

---------------------------------------------------------------------------
-- The calendar: read once a session, from today to the end of the next month (as far as its window shows)
---------------------------------------------------------------------------
-- the holiday with a style an event of the calendar is (nil: none)
local function Which(e)
    if e.calendarType ~= "HOLIDAY" then return nil end
    return BY_ID[tonumber(e.eventID) or 0] or BY_PICTURE[tonumber(e.iconTexture) or 0]
end

-- { first, last (the days read), { key, from, to }... }; nil and why while there is nothing to go by
local function ReadCalendar()
    local cal = C_Calendar
    if not (cal and cal.GetNumDayEvents and cal.GetDayEvent and cal.GetMonthInfo) then return nil, "no calendar" end
    local today = Today()
    local year, month = Split(today)
    -- it counts months from the one its window shows: today's, as the window does when it opens (open now: as it is)
    if not (CalendarFrame and CalendarFrame:IsShown()) then cal.SetAbsMonth(month, year) end
    local shown = cal.GetMonthInfo(0)
    if not (shown and (shown.month or 0) > 0) then return nil, "no month" end
    local out, events, day, run = { first = today }, 0, today, nil
    while true do
        local y, m, d = Split(day)
        local ahead = (y - year) * 12 + m - month
        if ahead > 1 then break end
        local offset = (y - shown.year) * 12 + m - shown.month
        local best
        for i = 1, cal.GetNumDayEvents(offset, d) or 0 do
            local e = cal.GetDayEvent(offset, d, i)
            if e then
                -- kept from addons for the moment (a fight): another time
                if issecretvalue and issecretvalue(e.calendarType) then return nil, "secret" end
                events = events + 1
                local h = Which(e)
                local t = h and e.startTime
                local x = h and { h = h, began = t and t.year and Day(t.year, t.month, t.monthDay) or 0 }
                if x and Before(x, best) then best = x end
            end
        end
        if best and run and run.key == best.h.key then
            run.to = day
        else
            run = best and { key = best.h.key, from = day, to = day } or nil
            out[#out + 1] = run
        end
        out.last = day
        day = After(day)
    end
    -- not one of our holidays in all these weeks: not there yet, or hidden by the player's filters
    if #out == 0 then return nil, "no holidays among " .. events .. " events" end
    return out, events .. " events"
end

local done = false
function S.Read(when)
    if done or not FT.db then return end
    local ok, c, why = pcall(ReadCalendar)
    if not ok then c, why = nil, "error: " .. tostring(c) end
    -- how it went, the last times: for a report (/ft debug)
    local log = FT.db.seasonLog or {}
    FT.db.seasonLog = log
    log[#log + 1] = date("%m-%d %H:%M:%S ") .. tostring(when) .. ": " .. tostring(why)
    while #log > 12 do table.remove(log, 1) end
    FT.Debug("calendar:", log[#log])
    if not c then return end
    done = true
    local before = S.On()
    FT.db.season = c
    if S.On() ~= before then FT.Fire("FT_SEASON") end
end

FT.On("FT_READY", function()
    S.Read("log-in")
    if done or not C_Calendar then return end
    -- the server is asked for it, as the calendar's window does; its answer is an event
    if C_Calendar.OpenCalendar then pcall(C_Calendar.OpenCalendar) end
    for _, s in ipairs(RETRY) do C_Timer.After(s, function() S.Read("after " .. s .. " s") end) end
end)
FT.On("CALENDAR_UPDATE_EVENT_LIST", function()
    if not done then FT.Debounce("season", 0.1, function() S.Read("answer") end) end
end)
