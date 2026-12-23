-- ForeverTrading: the New Year's card - the first time the window opens in the holidays, in place of what's new
-- (UI/News.lua): a winter night with snow falling and a tree whose lights come and go, the wishes, the thanks, the
-- author's lantern (where he is found in the game: a click begins a whisper to him) and a button to what's new. In New
-- Year's colours whatever the style. Again on the same days: the envelope in the window's header, /ft newyear.
-- The pictures (media/card, media/trinkets, media/envelope) are drawn by ForeverTrading-tests/tools/make-festive.py and fit
-- the numbers here.
local ADDON, FT = ...
local UI = FT.UI
local L = FT.L

-- New Year's colours (nil: UI/Festive.lua isn't there, no card)
local P = UI.THEMES and UI.THEMES.newyear
if not P then return end

local C = {}
FT.Card = C

local YEAR = 2027
-- this New Year's only: from December 2026 to January 2027 (the last day: the old New Year), never at the next one
local FIRST, LAST = 20261215, 20270114
local W, PIC_H = 512, 216              -- the picture, a texel a unit; the window: a unit more on each side
local SIDE = 40                        -- the texts from the sides

-- the lights on the tree: { x, y, which of the four groups }
local LIGHTS = {
    { 417.8, 100, 1 }, { 433.2, 98.8, 2 }, { 408.3, 112.4, 3 }, { 422.5, 114.3, 4 }, { 436.7, 113.5, 1 },
    { 407.5, 129.5, 2 }, { 425.5, 132.8, 3 }, { 443.5, 130.9, 4 }, { 396.5, 145.7, 1 }, { 409.5, 146.7, 2 },
    { 422.5, 146.1, 3 }, { 435.5, 145.2, 4 }, { 448.5, 144.2, 1 }, { 395.2, 159, 2 }, { 410.3, 161.1, 3 },
    { 425.5, 163.1, 4 }, { 440.7, 163.7, 1 }, { 455.8, 161.7, 2 }, { 386.5, 175.9, 3 }, { 400.9, 179.2, 4 },
    { 415.3, 180.2, 1 }, { 429.7, 179, 2 }, { 444.1, 176.7, 3 }, { 458.5, 174.5, 4 },
}
local COLORS = { { 1.0, 0.28, 0.26 }, { 1.0, 0.76, 0.28 }, { 0.30, 0.92, 0.50 }, { 0.36, 0.68, 1.0 } } -- of the groups
local STAR = { 424, 60 }
local EDGE = {} -- round the card: old gold, to tell it from a window of the same colours under it
for i = 1, 3 do EDGE[i] = P.bg0[i] + (P.accent[i] - P.bg0[i]) * 0.5 end
local FLAKES = 48
local ARMS, SOFT = { 0, 220 }, { 34, 220 } -- a flake with six arms, a soft one: 32 x 32 texels in the picture
-- the cabin on the picture, the author's: its middle and size; its windows
local CABIN = { 84, 148, 76, 68 }
local PANES = { { 70, 162.3 }, { 94, 162.3 }, { 82, 141.7 } }
-- the author in the game: a name is one of a kind in a whole region (first name and surname, as the chat takes them)
local AUTHOR, AT = "Chen Woolfi", { "EU", "PvE" }

local win

-- a part of the picture's file; of the small things' (two texels a unit)
local function Picture(tex, x, y, w, h)
    tex:SetTexture(FT.MEDIA .. "card.tga")
    tex:SetTexCoord(x / 512, (x + w) / 512, y / 256, (y + h) / 256)
    return tex
end
local function Trinket(tex, x, y, w, h)
    tex:SetTexture(FT.MEDIA .. "trinkets.tga")
    tex:SetTexCoord(x / 256, (x + w) / 256, y / 256, (y + h) / 256)
    return UI.Loose(tex)
end

---------------------------------------------------------------------------
-- What moves on the picture
---------------------------------------------------------------------------
-- the snow: each flake at a speed, a size and a swing of its own - the near ones bigger and quicker; it goes out over
-- the snow on the ground
local function Snow(pic)
    local sky = CreateFrame("Frame", nil, pic)
    sky:SetAllPoints()
    if sky.SetClipsChildren then sky:SetClipsChildren(true) end
    local fall = CreateFrame("Frame", nil, sky)
    fall:SetAllPoints()
    fall:SetFrameLevel(pic:GetFrameLevel() + 3)
    fall.flakes, fall.t = {}, 0
    for i = 1, FLAKES do
        local near = (i - 0.5) / FLAKES
        local arms = i % 6 == 0
        local cell = arms and ARMS or SOFT
        local f = { x = math.random() * W, y = math.random() * PIC_H, v = 9 + 20 * near + 4 * math.random(),
            drift = 3 + 5 * near, sway = 3 + 6 * math.random(), w = 0.5 + 0.9 * math.random(), p = 6.28 * math.random(),
            a = 0.35 + 0.55 * near }
        f.tex = UI.Loose(Picture(fall:CreateTexture(nil, "ARTWORK"), cell[1], cell[2], 32, 32))
        local size = arms and 6 + 6 * near or 2.2 + 3.4 * near
        f.tex:SetSize(size, size)
        fall.flakes[i] = f
    end
    local function Place()
        local t = fall.t
        for _, f in ipairs(fall.flakes) do
            local x = (f.x + f.drift * t + f.sway * math.sin(f.w * t + f.p)) % W
            local y = (f.y + f.v * t) % PIC_H
            f.tex:SetPoint("CENTER", fall, "TOPLEFT", x, -y)
            f.tex:SetAlpha(f.a * math.max(0, math.min(1, y / 14, (204 - y) / 24)))
        end
    end
    fall:SetScript("OnUpdate", function(self, elapsed)
        self.t = self.t + math.min(elapsed, 0.1)
        Place()
    end)
    Place()
    return fall
end

-- the lights on the tree come and go, a colour after another, as those of the garland
local function Lights(pic)
    local groups = {}
    for i, c in ipairs(COLORS) do
        local f = CreateFrame("Frame", nil, pic)
        f:SetAllPoints()
        f:SetFrameLevel(pic:GetFrameLevel() + 1)
        groups[i] = f
        for _, l in ipairs(LIGHTS) do
            if l[3] == i then
                UI.Glow(f, "ARTWORK", 17, c[1], c[2], c[3], 0.85):SetPoint("CENTER", pic, "TOPLEFT", l[1], -l[2])
                UI.Glow(f, "OVERLAY", 6, 1, 1, 1, 0.75):SetPoint("CENTER", pic, "TOPLEFT", l[1], -l[2])
            end
        end
        UI.Pulse(f, i)
    end
    UI.Glow(groups[2], "ARTWORK", 70, 1.0, 0.72, 0.30, 0.50):SetPoint("CENTER", pic, "TOPLEFT", STAR[1], -STAR[2])
    return groups
end

---------------------------------------------------------------------------
-- The greeting: gold letters, the wishes, the thanks on a ribbon
---------------------------------------------------------------------------
-- A line of gold letters, light above and dark below as the number of the year on the picture: the same line again and
-- again, each seen through a window of its own - a strip across the letters. gleam: seconds from one gleam running over
-- them to the next (none: no gleam)
local GOLD = { { 1.0, 0.96, 0.76 }, { 1.0, 0.89, 0.55 }, { 0.98, 0.78, 0.35 }, { 0.93, 0.66, 0.24 }, { 0.82, 0.52, 0.17 } }
local CUTS = { 0.30, 0.43, 0.56, 0.69 } -- where a strip ends and the next begins, of the line's height
local GLEAM = { { 34, 0.30 }, { 20, 0.45 }, { 8, 0.85 } } -- windows as wide, the light in them
local RUN = 1.5 -- seconds it takes a gleam to run over
local function Title(parent, text, size, gleam)
    local o = CreateFrame("Frame", nil, parent)
    o.lines, o.strips, o.gleams = {}, {}, {}
    local function Line(frame, color)
        local t = UI.Text(frame, size, color, "CENTER")
        t:SetPoint("CENTER", o, "CENTER", 0, 0)
        t:SetText(text)
        o.lines[#o.lines + 1] = t
        return t
    end
    o.base = Line(o, GOLD[3])
    o.base:SetShadowColor(0, 0, 0, 0.9)
    o.base:SetShadowOffset(1, -1)
    local function Window(color)
        local f = CreateFrame("Frame", nil, o)
        f:SetClipsChildren(true)
        local inner = CreateFrame("Frame", nil, f)
        inner:SetAllPoints()
        local t = Line(inner, color)
        t:SetShadowColor(0, 0, 0, 0)
        t.copy = true
        return f, inner
    end
    if o.SetClipsChildren then
        for i, color in ipairs(GOLD) do o.strips[i] = Window(color) end
        for i, g in ipairs(gleam and GLEAM or {}) do
            local f, inner = Window({ 1, 1, 0.94 })
            inner:SetAlpha(g[2])
            f:Hide()
            o.gleams[i] = f
        end
    end
    -- as big as fits the width; as tall as a line of it
    function o.fit(width, least)
        local h
        for _, t in ipairs(o.lines) do h = UI.SetTitleFont(t, size, width, least) end
        o:SetSize(math.ceil(o.base:GetStringWidth()), h)
        for i, f in ipairs(o.strips) do
            f:ClearAllPoints()
            f:SetPoint("TOPLEFT", o, "TOPLEFT", -8, i == 1 and 8 or -h * CUTS[i - 1])
            f:SetPoint("BOTTOMRIGHT", o, "TOPRIGHT", 8, i == #o.strips and -h - 8 or -h * CUTS[i])
        end
        for i, f in ipairs(o.gleams) do f:SetSize(GLEAM[i][1], h + 16) end
        return h
    end
    if #o.gleams > 0 then
        o.t = gleam - 1.2 -- the first one soon after the card is there
        o:SetScript("OnUpdate", function(self, elapsed)
            self.t = self.t + math.min(elapsed, 0.1)
            local at = self.t % gleam / RUN
            for _, f in ipairs(self.gleams) do
                f:SetShown(at < 1)
                if at < 1 then f:SetPoint("CENTER", self, "LEFT", -20 + (self:GetWidth() + 40) * at, 0) end
            end
        end)
    end
    return o
end

-- the wishes, each under a picture of its own: its place in the file of small things; where gold may glint on them:
-- which picture, how far from its left and its top (units)
local PICTURES = { { 0, 150 }, { 86, 150 }, { 172, 150 } }
local BIG = 50 / 42 -- as they were drawn: 42 x 44 units
local GLINTS = { { 3, 21, 7 }, { 3, 35, 35 }, { 3, 20.6, 29 }, { 2, 21, 8.6 }, { 3, 6, 37.5 }, { 2, 11.4, 18.5 }, { 3, 27, 13 } }
local function Wishes()
    local o = CreateFrame("Frame", nil, win)
    local wide = W - 28
    o:SetSize(wide, 120)
    o.head = Title(o, L["In the new year may"], 22)
    o.foot = Title(o, L["Health, warmth and luck to you and yours!"], 19)
    o.texts, o.pics = {}, {}
    for i, text in ipairs({ L["rare recipes\nfind you by themselves"], L["your auctions sell\nwithin the hour"],
        L["your gold last\nfor all you have planned"] }) do
        local t = UI.Text(o, 15, P.text, "CENTER")
        if t.SetWordWrap then t:SetWordWrap(true) end
        t:SetJustifyV("TOP")
        t:SetText(text)
        o.texts[i] = t
        if win.trinkets then
            o.pics[i] = Trinket(o:CreateTexture(nil, "ARTWORK"), PICTURES[i][1], PICTURES[i][2], 84, 88)
            o.pics[i]:SetSize(42 * BIG, 44 * BIG)
        end
    end
    if win.trinkets then
        -- a sprig of fir on each side of the words over them
        o.sprigs = {}
        for i, side in ipairs({ "RIGHT", "LEFT" }) do
            local t = o:CreateTexture(nil, "ARTWORK")
            o.sprigs[i] = t
            if i == 1 then Trinket(t, 128, 72, 104, 48) else Trinket(t, 232, 72, -104, 48) end
            t:SetSize(52, 24)
            t:SetPoint(side, o.head, i == 1 and "LEFT" or "RIGHT", i == 1 and -7 or 7, 0)
        end
        -- a glint of gold here, then there
        local over = CreateFrame("Frame", nil, o)
        over:SetAllPoints()
        local star = Trinket(over:CreateTexture(nil, "OVERLAY"), 92, 52, 32, 32)
        star:SetBlendMode("ADD")
        star:SetVertexColor(1.0, 0.95, 0.78)
        star:SetAlpha(0)
        o.star, o.t, o.spot = star, 0, 0
        o:SetScript("OnUpdate", function(self, elapsed)
            self.t = self.t + math.min(elapsed, 0.1)
            if self.spot == 0 or self.t > 1.7 then
                self.t, self.spot = 0, (self.spot + math.random(#GLINTS - 1) - 1) % #GLINTS + 1 -- (never the same twice)
                local s = GLINTS[self.spot]
                star:SetPoint("CENTER", self.pics[s[1]], "TOPLEFT", s[2] * BIG, -s[3] * BIG)
            end
            local up = self.t < 1 and math.sin(math.pi * self.t) or 0
            star:SetSize(6 + 11 * up, 6 + 11 * up)
            star:SetAlpha(up)
        end)
    end
    function o.fit()
        local y = -o.head.fit(wide - 140, 14)
        o.head:ClearAllPoints()
        o.head:SetPoint("TOP", 0, 0)
        y = y - 7
        local column = wide / 3
        for i, t in ipairs(o.pics) do t:SetPoint("TOP", o, "TOPLEFT", column * (i - 0.5), y) end
        if #o.pics > 0 then y = y - math.ceil(44 * BIG) - 3 end
        UI.FitLines(o.texts, column - 6, 2, 10)
        local tall = 0
        for i, t in ipairs(o.texts) do
            t:ClearAllPoints()
            t:SetPoint("TOP", o, "TOPLEFT", column * (i - 0.5), y)
            tall = math.max(tall, math.ceil(t:GetStringHeight()))
        end
        y = y - tall - 10
        local h = o.foot.fit(wide - 40, 12)
        o.foot:ClearAllPoints()
        o.foot:SetPoint("TOP", 0, y)
        o.tall = h - y
        o:SetHeight(o.tall)
    end
    return o
end

-- a word on a red ribbon, a gold line fading out on each side of it
local function Ribbon(text)
    local o = CreateFrame("Frame", nil, win)
    local wide = W + 2 - 2 * SIDE
    o:SetSize(wide, 34)
    o.tall, o.gap = 34, 13
    if win.trinkets then
        o.band = Trinket(o:CreateTexture(nil, "ARTWORK", nil, 1), 218, 0, 28, 68)
        o.ends = { Trinket(o:CreateTexture(nil, "ARTWORK", nil, 2), 128, 0, 80, 68), Trinket(o:CreateTexture(nil, "ARTWORK", nil, 2), 208, 0, -80, 68) }
        for _, t in ipairs(o.ends) do t:SetSize(40, 34) end
        o.word = UI.Text(o, 20, { 1.0, 0.95, 0.80 }, "CENTER")
        o.word:SetShadowColor(0.22, 0, 0.03, 1)
        o.word:SetShadowOffset(1, -1)
        o.word:SetText(text)
        o.word:SetPoint("CENTER", 0, 2) -- (the middle of the ribbon itself: its tails hang lower)
    else
        o.word = Title(o, text, 20)
        o.word:SetPoint("CENTER", 0, 0)
    end
    o.rules = {}
    for i, side in ipairs({ "LEFT", "RIGHT" }) do
        local l = UI.HLine(o, P.accent)
        UI.Gradient(l, "HORIZONTAL", P.accent, i == 1 and 0 or 0.7, i == 1 and 0.7 or 0)
        l:SetPoint(side, 0, 2)
        o.rules[i] = l
    end
    function o.fit()
        local w
        if o.band then
            UI.SetTitleFont(o.word, 20, 220, 12)
            -- between its ends: they are 26 of ribbon each, the word over them too
            w = math.max(12, 2 * math.ceil((o.word:GetStringWidth() + 26 - 52) / 2))
            o.band:SetSize(w + 2, 34)
            o.band:SetPoint("CENTER")
            o.ends[1]:SetPoint("RIGHT", o, "CENTER", -w / 2, 0)
            o.ends[2]:SetPoint("LEFT", o, "CENTER", w / 2, 0)
            w = w / 2 + 40
        else
            o.word.fit(220, 12)
            w = o.word:GetWidth() / 2 + 8
        end
        for i, l in ipairs(o.rules) do l:SetPoint(i == 1 and "RIGHT" or "LEFT", o, "CENTER", i == 1 and -w - 6 or w + 6, 2) end
    end
    return o
end

---------------------------------------------------------------------------
-- The author's door: his lantern, his name, a whisper to him
---------------------------------------------------------------------------
local Layout -- (the window laid out anew: below)

-- is the player in his region: in another one that name may be somebody else's
local function Near()
    local function Says(fn, ...)
        if type(fn) ~= "function" then return nil end
        local ok, v = pcall(fn, ...)
        return ok and v or nil
    end
    return Says(GetCurrentRegion) == 3 or Says(GetCurrentRegionName) == "EU" or Says(GetCVar, "portal") == "EU"
end

-- the game's chat line aimed at him, a whisper: the player's own Enter opens it. Opened by an addon it would count as the
-- addon's until a reload - what the player writes in a fight then is refused (seen in WoW Forever by another addon's
-- author). Whom it is aimed at are attributes of the line: those carry nothing of ours. What was typed stays.
local function Whisper()
    local chat = ChatFrameUtil
    local box = chat and chat.ChooseBoxForSend and chat.ChooseBoxForSend()
    if not (box and box.SetChatType and box.SetTellTarget) then
        FT.Print(AUTHOR .. " (" .. table.concat(AT, ", ") .. ")")
        return
    end
    box:SetChatType("WHISPER")
    box:SetTellTarget(AUTHOR)
    local open = chat.GetActiveWindow ~= nil and chat.GetActiveWindow() == box
    if open and box.UpdateHeader then box:UpdateHeader() end -- (the line open already: it says so)
    win.door.Say(string.format(open and L["The chat line is open: write, it goes to %s."] or L["Now press Enter and write: it goes to %s."], AUTHOR))
end

local WARM = { 1.0, 0.62, 0.24 }
local function Door(pic)
    local d = CreateFrame("Button", nil, win)
    local near, drawn = Near(), win.trinkets
    local wide = W + 2 - 2 * SIDE
    d:SetSize(wide, 80)
    d.gap = 14
    UI.Fill(d, P.bg1)
    UI.Border(d, EDGE, 0.75)
    d.near = near

    local left = 16
    if drawn then
        left = 72
        -- the light on the wall, the lantern in it, its flame
        local wall = d:CreateTexture(nil, "BORDER", nil, -2)
        UI.Gradient(wall, "HORIZONTAL", WARM, 0.22, 0)
        wall:SetPoint("TOPLEFT", 1, -1)
        wall:SetPoint("BOTTOMLEFT", 1, 1)
        wall:SetWidth(wide * 0.62)
        d.lantern = Trinket(d:CreateTexture(nil, "ARTWORK", nil, 2), 0, 0, 88, 128)
        d.lantern:SetSize(52, 75.6)
        d.lantern:SetPoint("BOTTOMLEFT", 10, -3)
        d.flame = Trinket(d:CreateTexture(nil, "ARTWORK", nil, 3), 92, 0, 32, 48)
        d.halo = UI.Glow(d, "ARTWORK", 150, WARM[1], WARM[2], WARM[3], 1)
        -- the windows of the cabin on the picture: they shine up as the lantern is pointed at
        d.panes = CreateFrame("Frame", nil, pic)
        d.panes:SetAllPoints()
        d.panes:SetFrameLevel(pic:GetFrameLevel() + 1)
        for _, at in ipairs(PANES) do
            UI.Glow(d.panes, "ARTWORK", 44, 1.0, 0.66, 0.26, 0.9):SetPoint("CENTER", pic, "TOPLEFT", at[1], -at[2])
            UI.Glow(d.panes, "OVERLAY", 15, 1.0, 0.90, 0.62, 0.9):SetPoint("CENTER", pic, "TOPLEFT", at[1], -at[2])
        end
        -- a flame is never still
        d.t, d.warm = 0, 0
        local function Burn()
            local t = d.t
            local up = 0.5 + 0.20 * math.sin(t * 2.3) + 0.14 * math.sin(t * 5.9 + 1.3) + 0.10 * math.sin(t * 13.1 + 2.1) -- 0.06..0.94
            local tall = 21 + 3.4 * up + 1.6 * d.warm
            d.flame:SetSize(tall * (0.70 - 0.07 * up), tall)
            d.flame:SetPoint("BOTTOM", d.lantern, "TOPLEFT", 26 + 0.45 * math.sin(t * 3.7), -47.4)
            d.halo:SetPoint("CENTER", d.lantern, "TOPLEFT", 26, -38)
            d.halo:SetAlpha(0.24 + 0.14 * up + 0.20 * d.warm)
            d.panes:SetAlpha(0.10 + 0.14 * up + 0.76 * d.warm)
        end
        d:SetScript("OnUpdate", function(self, elapsed)
            elapsed = math.min(elapsed, 0.1)
            self.t = self.t + elapsed
            self.warm = self.warm + ((self.over and 1 or 0) - self.warm) * math.min(1, elapsed * 7)
            Burn()
        end)
        Burn()
    end

    d.line = UI.Text(d, 12, P.text)
    -- what he says; after a click: what to do next (nil: as at first)
    function d.Say(text)
        d.line:SetText(text or L["There is always a light on in my cabin - drop by any time!"])
        UI.SetTextColor(d.line, text and P.accent or P.text)
        if d.said ~= text then
            d.said = text
            Layout()
        end
    end
    d.Say()
    if d.line.SetWordWrap then d.line:SetWordWrap(true) end
    d.line:SetJustifyV("TOP")
    d.name = UI.Text(d, 19, P.accent)
    d.name:SetText(AUTHOR)
    d.at = {}
    for i, text in ipairs(AT) do
        local tag = CreateFrame("Frame", nil, d)
        UI.Border(tag, P.accent, 0.55)
        tag.text = UI.Text(tag, 10, P.accent, "CENTER")
        tag.text:SetPoint("CENTER")
        tag.text:SetText(text)
        d.at[i] = tag
    end
    d.who = UI.Text(d, 11, P.muted)
    d.who:SetText(L["the author of ForeverTrading, lives in Azeroth"])

    if near then
        d.go = UI.Button(d, L["Whisper"], 80, 26, "default", Whisper)
        d.go.style = { bg = P.bg2, hover = P.accent, text = P.accent, hoverText = { 0.08, 0.08, 0.08 } }
        UI.Border(d.go, P.accent, 0.7)
        d.go.label:SetShadowOffset(0, 0)
        d.go:SetActive(false)
        d.go:EnableMouse(false) -- (all of the plate is the button)
        -- the plate and the cabin on the picture: one button
        local cabin = CreateFrame("Button", nil, pic)
        cabin:SetFrameLevel(pic:GetFrameLevel() + 4)
        cabin:SetSize(CABIN[3], CABIN[4])
        cabin:SetPoint("CENTER", pic, "TOPLEFT", CABIN[1], -CABIN[2])
        cabin:SetShown(drawn and true or false)
        d.cabin = cabin
        local function Leave(self)
            d.over = nil
            d.go:GetScript("OnLeave")(d.go)
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        end
        for _, b in ipairs({ d, cabin }) do
            b:RegisterForClicks("LeftButtonUp")
            b:SetScript("OnClick", Whisper)
            b:SetScript("OnEnter", function(self)
                d.over = true
                d.go:GetScript("OnEnter")(d.go)
                UI.TipText(self, L["Drop by"], string.format(L["Click, then press Enter: the chat line opens with a whisper to %s."], AUTHOR))
            end)
            b:SetScript("OnLeave", Leave)
            b:SetScript("OnHide", Leave) -- (closed with the mouse on it)
            -- the card is dragged by them too
            b:RegisterForDrag("LeftButton")
            b:SetScript("OnDragStart", function() win:GetScript("OnDragStart")(win) end)
            b:SetScript("OnDragStop", function() win:GetScript("OnDragStop")(win) end)
        end
    else
        d:EnableMouse(false)
    end

    -- the texts one under another, as tall as they are; what is beside the button shrinks to fit
    function d.fit()
        local room = wide - left - 14
        UI.Fit(d.line, room, UI.TextSize(12) - 2, true) -- (a line, if the letters may be a little smaller; else two)
        d.line:SetWidth(room)
        d.line:ClearAllPoints()
        d.line:SetPoint("TOPLEFT", left, -12)
        local y = -12 - math.ceil(d.line:GetStringHeight()) - 7
        if near then
            d.go:SetWidth(math.max(80, math.ceil(d.go.label:GetStringWidth()) + 30))
            room = room - d.go:GetWidth() - 12
        end
        local tags = 0
        for _, tag in ipairs(d.at) do
            tag:SetSize(math.ceil(tag.text:GetStringWidth()) + 10, math.ceil(tag.text:GetStringHeight()) + 4)
            tags = tags + tag:GetWidth() + 5
        end
        UI.Fit(d.name, room - tags - 5, 12)
        UI.Fit(d.who, room, 9)
        local h = math.ceil(d.name:GetStringHeight())
        d.name:ClearAllPoints()
        d.name:SetPoint("TOPLEFT", left, y)
        local x = left + math.ceil(d.name:GetStringWidth()) + 10
        for _, tag in ipairs(d.at) do
            tag:ClearAllPoints()
            tag:SetPoint("LEFT", d, "TOPLEFT", x, math.floor(y - h / 2))
            x = x + tag:GetWidth() + 5
        end
        d.who:ClearAllPoints()
        d.who:SetPoint("TOPLEFT", left, y - h - 3)
        local low = y - h - 3 - math.ceil(d.who:GetStringHeight())
        if near then
            d.go:ClearAllPoints()
            d.go:SetPoint("RIGHT", d, "TOPRIGHT", -14, math.floor((y + low) / 2))
        end
        d.tall = math.max(80, 12 - low)
        d:SetHeight(d.tall)
    end
    return d
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local function Names(list)
    local out = {}
    for _, c in ipairs(list) do out[#out + 1] = c[1] .. " (" .. c[2] .. ")" end
    return table.concat(out, ", ")
end

-- a text in lines of about one length: as narrow as it can be without one more line (no last line of a single word)
local function Even(t)
    local wide = W + 2 - 2 * SIDE
    t:SetWidth(wide)
    local h = t:GetStringHeight()
    local small, big = wide / 2, wide
    while big - small > 3 do
        local mid = math.floor((small + big) / 2)
        t:SetWidth(mid)
        if t:GetStringHeight() > h + 1 then small = mid else big = mid end
    end
    t:SetWidth(math.min(wide, big + 2))
end

-- the texts one under another, each as tall as it is; the window as tall as all of them
local function Place()
    local y = -(win.pic:GetHeight() + 12)
    for _, t in ipairs(win.texts) do
        y = y - (t.gap or 0)
        if t.fit then t.fit() elseif not t.tall then Even(t) end
        t:ClearAllPoints()
        t:SetPoint("TOP", win, "TOP", 0, y)
        y = y - (t.tall or math.ceil(t:GetStringHeight()))
    end
    win.go:ClearAllPoints()
    win.go:SetPoint("TOP", win, "TOP", 0, y - 16)
    local h = -y + 16 + win.go:GetHeight() + 18
    win:SetHeight(h)
    win.head.fit(W - 72, 12) -- (beside the button that closes it)
    return h
end

-- all of it on the screen, whatever the size of the letters: smaller as a whole. In another scale the letters are of other
-- whole pixels, their lines may break elsewhere: placed anew in each, only ever smaller, until it fits
function Layout()
    if not win then return end
    local scale = FT.S.scale or 1
    for _ = 1, 6 do
        UI.Scale(win, scale)
        local most = (UIParent:GetHeight() - 16) / (Place() + UI.CorniceRoom("newyear"))
        if scale <= most + 0.0001 then break end
        scale = most
    end
    UI.Settle(win)
end

local function Build()
    UI.ResolveFont()
    win = CreateFrame("Frame", "ForeverTradingCard", UIParent)
    win:SetFrameStrata("DIALOG")
    win:SetToplevel(true)
    win:SetClampedToScreen(true)
    win:SetMovable(true)
    win:EnableMouse(true)
    win:SetSize(W + 2, 400)
    win:SetPoint("CENTER", UIParent, "CENTER", 0, 10)
    UI.Fill(win, P.bg0)
    UI.Border(win, EDGE)
    table.insert(UISpecialFrames, "ForeverTradingCard")
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", function(self) self:StartMoving() end)
    win:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        UI.Settle(self)
    end)
    UI.Cornice(win, nil, EDGE, nil, "newyear")
    win:SetScript("OnHide", function(self)
        if self:IsShown() then return end -- gone with the whole interface (Alt+Z): it comes back with it
        if FT.db then FT.db.greeted = YEAR end
        FT.Fire("FT_CARD_SHOWN", false)
        local after = self.after
        self.after = nil
        if after then after() end
    end)

    local pic = CreateFrame("Frame", nil, win)
    local drawn = UI.KnownPicture("card") and UI.KnownPicture("lights") -- (updated while the game ran: it may not be)
    pic:SetPoint("TOPLEFT", 1, -1)
    pic:SetSize(W, drawn and PIC_H or 52)
    win.pic = pic
    if drawn then
        Picture(pic:CreateTexture(nil, "ARTWORK"), 0, 0, W, PIC_H):SetAllPoints()
        pic.lit = Lights(pic)
        pic.snow = Snow(pic)
    end
    win.trinkets = drawn and UI.KnownPicture("trinkets") -- the small things under the picture
    -- over the snow
    local top = CreateFrame("Frame", nil, pic)
    top:SetAllPoints()
    top:SetFrameLevel(pic:GetFrameLevel() + 5)
    win.head = Title(top, string.format(L["Happy New Year %d and Merry Christmas!"], YEAR), 27, 8)
    win.head:SetPoint("CENTER", pic, "TOP", 0, -33)
    local close = UI.Button(top, "×", 24, 24, "ghost", function() win:Hide() end)
    UI.SetFont(close.label, 18)
    close.style = { bg = P.bg0, bgA = 0.45, hover = P.bg2, hoverA = 1, text = P.muted, hoverText = P.text }
    close:SetActive(false)
    close:SetPoint("TOPRIGHT", -8, -10)

    local function Line(size, color, text, gap)
        local t = UI.Text(win, size, color, "CENTER")
        if t.SetWordWrap then t:SetWordWrap(true) end
        t:SetJustifyV("TOP")
        t:SetText(text)
        t.gap = gap
        return t
    end
    local function Thanks(title, list)
        return FT.C(UI.Hex(P.muted), title .. ": ") .. FT.C(UI.Hex(P.text), Names(list))
    end
    local who = FT.Credits()
    win.wishes, win.ribbon = Wishes(), Ribbon(L["Thank you"])
    win.texts = {
        win.wishes,
        win.ribbon,
        Line(14, P.accent, L["for trading with ForeverTrading, for your reports, your ideas and your support!"], 5),
        Line(12, P.text, Thanks(L["For ideas and help"], who.people), 8),
        Line(12, P.text, Thanks(L["Special thanks"], who.special), 3),
        Line(12, P.text, L["Enjoying the addon? Tell your friends about it: the more of you in a guild, the fresher everyone's prices!"], 10),
        Door(pic),
    }
    win.door = win.texts[#win.texts]

    win.go = UI.Button(win, L["What's new"], 180, 28, "primary", function()
        C.Hide() -- (a first install isn't offered the tour after it: that window has the tour's button)
        FT.News.Show()
    end)
    win.go.style = { bg = P.accent, hover = { 1.0, 0.85, 0.47 }, text = { 0.08, 0.08, 0.08 } }
    win.go.label:SetShadowOffset(0, 0) -- (dark letters: a shadow smears them)
    win.go:SetActive(false)
    if win.go.label:GetStringWidth() + 40 > 180 then win.go:FitText(40) end
end

-- away, with nothing after it (the tour starts)
function C.Hide()
    if not win then return end
    win.after = nil
    win:Hide()
end

-- are these its days
function C.Holidays()
    local today = FT.Season and FT.Season.Today() or tonumber(date("%Y%m%d"))
    return today >= FIRST and today <= LAST
end

-- is it to be shown by itself: in the holidays, not seen yet
function C.Due()
    return FT.db ~= nil and FT.db.greeted ~= YEAR and C.Holidays()
end

FT.On("FT_FONT", function() if win and win:IsShown() then Layout() end end)

-- after: called once it is closed (not by the button to what's new)
function C.Show(after)
    if not win then Build() end
    win.after = after
    win.door.Say()
    Layout()
    win:Show()
    win:Raise()
    FT.Fire("FT_CARD_SHOWN", true)
    -- once more when the game has laid it out (a font loaded the first time measures anew)
    C_Timer.After(0, Layout)
    C_Timer.After(0.3, Layout)
end

function C.IsOpen()
    return win ~= nil and win:IsShown()
end

-- open: closed as by its x (what comes after it comes)
function C.Toggle()
    if C.IsOpen() then win:Hide() else C.Show() end
end

---------------------------------------------------------------------------
-- The card in its envelope: a button for the window's header, on its days (UI/Main.lua puts it in its place and takes it
-- away). Under the mouse the card comes out a little, now and then its star glints; while it is open the envelope is empty.
---------------------------------------------------------------------------
local PEEP, GONE = 3.5, 11 -- units the card is out of the envelope: under the mouse; opened (it fades on the way)
local LEAN = 0.07          -- it leans to the left: a unit up is so much to the side
function C.Button(parent)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(34, 34)
    b.out = 0
    local function Part(frame, layer, sub, x, y, size)
        local t = UI.Loose(frame:CreateTexture(nil, layer, nil, sub))
        t:SetTexture(FT.MEDIA .. "envelope.tga")
        t:SetTexCoord(x / 128, (x + size) / 128, y / 128, (y + size) / 128)
        t:SetSize(size / 2, size / 2)
        return t
    end
    local function Place() end
    if UI.KnownPicture("envelope") then
        if UI.KnownPicture("lights") then
            b.glow = UI.Glow(b, "BACKGROUND", 64, 1.0, 0.70, 0.30, 1)
            b.glow:SetPoint("CENTER")
        end
        b.back, b.card, b.front = Part(b, "ARTWORK", 0, 0, 0, 64), Part(b, "ARTWORK", 1, 64, 0, 64), Part(b, "ARTWORK", 2, 0, 64, 64)
        b.back:SetPoint("CENTER")
        b.front:SetPoint("CENTER")
        b.glint = CreateFrame("Frame", nil, b)
        b.glint:SetSize(16, 16)
        b.glint:SetPoint("CENTER", b.card, "TOPLEFT", 15.3, -6)
        b.glint:SetAlpha(0)
        local star = Part(b.glint, "OVERLAY", 0, 64, 64, 32)
        star:SetPoint("CENTER")
        star:SetBlendMode("ADD")
        star:SetVertexColor(1.0, 0.95, 0.78)
        UI.Pulse(b.glint, 1, "glint")
        function Place()
            local out = b.out
            b.card:SetPoint("CENTER", -LEAN * out, out)
            b.card:SetAlpha(1 - math.max(0, out - PEEP) / (GONE - PEEP))
            b.glint:SetShown(out <= PEEP)
            if b.glow then b.glow:SetAlpha(0.42 * math.min(1, out / PEEP)) end
        end
    else
        -- (updated while the game ran: the file isn't known to it yet, and would show as a green square)
        b.icon = UI.Icon(b, 24)
        b.icon:SetIcon("Interface\\Icons\\INV_Holiday_Christmas_Present_01")
        b.icon:SetPoint("CENTER")
    end
    local function Move(self, elapsed)
        local to = C.IsOpen() and GONE or self.over and PEEP or 0
        local way = to - self.out
        if math.abs(way) < 0.05 then
            self.out = to
            self:SetScript("OnUpdate", nil)
        else
            self.out = self.out + way * math.min(1, elapsed * 11)
        end
        Place()
    end
    local function Follow() b:SetScript("OnUpdate", Move) end
    local function Leave(self)
        self.over = nil
        Follow()
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    local function Enter(self)
        self.over = true
        Follow()
        UI.TipText(self, L["New Year's card"], C.IsOpen() and L["Click: close it."] or L["Click: open it. It is here until January 14."])
    end
    b:SetScript("OnEnter", Enter)
    b:SetScript("OnLeave", Leave)
    b:SetScript("OnHide", Leave) -- (gone with the mouse on it)
    b:SetScript("OnClick", C.Toggle)
    FT.On("FT_CARD_SHOWN", function()
        Follow()
        if b.over then Enter(b) end
    end)
    Place()
    return b
end
