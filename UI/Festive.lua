-- ForeverTrading: the holidays' styles (Settings > Style; by itself on the days the game's calendar has the holiday:
-- Season.lua). Each is dark, in colours of its own, and hangs a garland over every window: a ledge with something on
-- it (snow, the eaves of a gate, grass...), a cord hanging from the ledge, the holiday's things along the cord, their
-- light coming and going. It stands above the window: nothing inside moves. The coin in the header wears something too.
-- The pictures (media/lights, cord and one for each holiday) are drawn by ForeverTrading-tests/tools/make-festive.py
-- and fit the numbers here.
local ADDON, FT = ...
local UI = FT.UI
local L = FT.L

local LEDGE = 20                 -- how tall the ledge is (units), without what lies on it
local HANG, CORD_H = 124, 16     -- one hang of the cord: about this wide (it stretches to fit), its picture this tall
local CORD_TOP, SAG = 1.5, 8     -- in it: where the cord begins, how deep it hangs
local BREATH, LOW = 2.6, 0.22    -- a light: seconds from bright to dim, how much of it is left then
local GROUPS = 4                 -- the lights come and go in as many groups, one after another

---------------------------------------------------------------------------
-- What hangs on the cord. cell: its place in the picture (texels). w, h: units. tint: the colour of a grey one. dim:
-- how bright it is without its light. over: a part drawn over it as it is. glow, heart: the light round it and the
-- bright middle { r, g, b, strength, size } - without a glow it has no light of its own.
---------------------------------------------------------------------------
-- a coloured light in its socket
local function Bulb(r, g, b)
    return { file = "lights", cell = { 0, 0, 32, 48 }, w = 12, h = 18, tint = { r, g, b }, dim = 0.34,
        over = { 32, 0, 32, 48 }, glow = { r, g, b, 0.62, 40 },
        heart = { 0.55 + 0.45 * r, 0.55 + 0.45 * g, 0.55 + 0.45 * b, 0.60, 13 } }
end
-- one of the holiday's own three
local function Thing(n, size, o)
    o = o or {}
    o.cell = { (n - 1) * 64, 0, 64, 64 }
    o.w, o.h = size, size
    o.dim = o.glow and (o.dim or 0.55) or 1
    return o
end
local function Flag(r, g, b) return Thing(1, 17, { tint = { r, g, b } }) end
local function Balloon(r, g, b)
    return Thing(2, 16, { tint = { r, g, b }, over = { 0, 96, 32, 32 }, glow = { r, g, b, 0.45, 40 }, dim = 0.62 })
end
local function Leaf(r, g, b) return Thing(1, 17, { tint = { r, g, b }, glow = { r, g, b, 0.34, 40 }, dim = 0.62 }) end

---------------------------------------------------------------------------
-- The styles. palette: as UI.C. cord: its colour. top: the strip on the ledge - h: how tall, up: how much of it stands
-- above the ledge, every: units it repeats after, out: how far it reaches past the window's sides, ends: the picture of
-- its left end. step: units from one thing to the next. pulse: how the four groups of lights go (nil: they all breathe).
-- hat: its size and place on the picture that wears it (parts of the picture's side, from its top left corner).
---------------------------------------------------------------------------
local STYLES = {
    -- a fir wood at night: pine so dark it is nearly black, gold, snow for the texts
    newyear = {
        name = "New Year's",
        palette = {
            bg0 = { 0.024, 0.055, 0.049 }, bg1 = { 0.043, 0.090, 0.080 }, bg2 = { 0.067, 0.133, 0.116 },
            bg3 = { 0.102, 0.196, 0.169 }, line = { 0.118, 0.231, 0.196 }, text = { 0.953, 0.949, 0.918 },
            muted = { 0.651, 0.741, 0.702 }, dim = { 0.451, 0.557, 0.514 }, up = { 0.173, 0.863, 0.553 },
            down = { 1.0, 0.357, 0.376 }, accent = { 0.965, 0.757, 0.290 }, blue = { 0.392, 0.698, 1.0 },
            purple = { 0.741, 0.643, 1.0 },
        },
        cord = { 0.37, 0.63, 0.46 },
        top = { h = 8, up = 4, every = 128, out = 0, ends = { 0, 96, 32, 32 } },
        step = 25,
        things = { Bulb(1.0, 0.25, 0.25), Bulb(1.0, 0.76, 0.28), Bulb(0.26, 0.88, 0.47), Bulb(0.33, 0.66, 1.0) },
        hat = { 0.90, 0.17, -0.05 },
    },
    -- a clear night over red lanterns
    lunar = {
        name = "Lunar Festival",
        palette = {
            bg0 = { 0.022, 0.041, 0.086 }, bg1 = { 0.039, 0.070, 0.137 }, bg2 = { 0.063, 0.106, 0.196 },
            bg3 = { 0.098, 0.157, 0.275 }, line = { 0.125, 0.192, 0.325 }, text = { 0.949, 0.941, 0.918 },
            muted = { 0.659, 0.714, 0.824 }, dim = { 0.471, 0.533, 0.659 }, up = { 0.204, 0.851, 0.561 },
            down = { 1.0, 0.392, 0.361 }, accent = { 1.0, 0.784, 0.384 }, blue = { 0.424, 0.714, 1.0 },
            purple = { 0.757, 0.667, 1.0 },
        },
        cord = { 0.98, 0.72, 0.36 },
        top = { h = 8, up = 3, every = 8, out = 4 },
        step = 25,
        things = {
            Thing(1, 18, { glow = { 1.0, 0.36, 0.20, 0.66, 48 }, heart = { 1.0, 0.78, 0.48, 0.55, 17 } }),
            Thing(3, 16, { glow = { 0.58, 0.72, 1.0, 0.42, 40 }, dim = 0.62 }),
            Thing(2, 18, { glow = { 1.0, 0.72, 0.28, 0.55, 48 }, heart = { 1.0, 0.92, 0.62, 0.50, 17 } }),
            Thing(3, 16, { glow = { 0.58, 0.72, 1.0, 0.42, 40 }, dim = 0.62 }),
        },
        hat = { 0.80, 0.10, 0.04 },
    },
    -- wine and roses
    love = {
        name = "Love is in the Air",
        palette = {
            bg0 = { 0.071, 0.024, 0.043 }, bg1 = { 0.114, 0.043, 0.075 }, bg2 = { 0.169, 0.071, 0.114 },
            bg3 = { 0.243, 0.106, 0.169 }, line = { 0.294, 0.137, 0.208 }, text = { 0.984, 0.941, 0.949 },
            muted = { 0.831, 0.690, 0.741 }, dim = { 0.671, 0.522, 0.580 }, up = { 0.298, 0.871, 0.604 },
            down = { 1.0, 0.420, 0.322 }, accent = { 1.0, 0.584, 0.722 }, blue = { 0.518, 0.737, 1.0 },
            purple = { 0.847, 0.686, 1.0 },
        },
        cord = { 1.0, 0.72, 0.70 },
        top = { h = 9, up = 3, every = 8, out = 0 },
        step = 21,
        things = {
            Thing(1, 17, { glow = { 1.0, 0.22, 0.34, 0.60, 46 }, heart = { 1.0, 0.62, 0.62, 0.35, 14 } }),
            Thing(2, 12, { glow = { 1.0, 0.55, 0.72, 0.42, 32 }, dim = 0.62 }),
            Thing(3, 16, { glow = { 1.0, 0.76, 0.80, 0.34, 40 }, dim = 0.70 }),
            Thing(2, 12, { glow = { 1.0, 0.55, 0.72, 0.42, 32 }, dim = 0.62 }),
        },
        hat = { 0.84, 0.14, 0.02 },
    },
    -- a meadow at dusk, painted eggs
    noblegarden = {
        name = "Noblegarden",
        palette = {
            bg0 = { 0.039, 0.059, 0.024 }, bg1 = { 0.067, 0.098, 0.043 }, bg2 = { 0.102, 0.145, 0.067 },
            bg3 = { 0.153, 0.212, 0.102 }, line = { 0.192, 0.259, 0.129 }, text = { 0.965, 0.965, 0.914 },
            muted = { 0.741, 0.780, 0.639 }, dim = { 0.569, 0.616, 0.463 }, up = { 0.408, 0.898, 0.408 },
            down = { 1.0, 0.451, 0.427 }, accent = { 0.882, 0.722, 1.0 }, blue = { 0.482, 0.761, 1.0 },
            purple = { 1.0, 0.624, 0.761 },
        },
        cord = { 0.62, 0.86, 0.40 },
        top = { h = 11, up = 6, every = 128, out = 0 },
        step = 25,
        things = {
            Thing(1, 17, { glow = { 1.0, 0.52, 0.74, 0.40, 42 }, dim = 0.66 }),
            Thing(2, 17, { glow = { 0.42, 0.72, 1.0, 0.40, 42 }, dim = 0.66 }),
            Thing(3, 17, { glow = { 1.0, 0.86, 0.42, 0.40, 42 }, dim = 0.66 }),
        },
        hat = { 0.84, 0.20, -0.06 },
    },
    -- an evening sky over a children's party
    children = {
        name = "Children's Week",
        palette = {
            bg0 = { 0.018, 0.053, 0.071 }, bg1 = { 0.033, 0.088, 0.116 }, bg2 = { 0.053, 0.133, 0.173 },
            bg3 = { 0.084, 0.196, 0.247 }, line = { 0.106, 0.239, 0.298 }, text = { 0.941, 0.965, 0.973 },
            muted = { 0.643, 0.761, 0.800 }, dim = { 0.451, 0.580, 0.627 }, up = { 0.224, 0.878, 0.545 },
            down = { 1.0, 0.424, 0.435 }, accent = { 0.396, 0.882, 0.941 }, blue = { 0.573, 0.667, 1.0 },
            purple = { 0.902, 0.651, 0.980 },
        },
        cord = { 0.92, 0.94, 0.98 },
        top = { h = 8, up = 4, every = 16, out = 0 },
        step = 20.5,
        things = {
            Flag(0.98, 0.36, 0.36), Flag(1.0, 0.80, 0.27), Balloon(0.34, 0.68, 1.0), Flag(0.36, 0.84, 0.50),
            Flag(1.0, 0.55, 0.24), Thing(3, 17, { glow = { 0.85, 0.90, 1.0, 0.30, 40 }, dim = 0.72 }),
            Flag(0.38, 0.66, 1.0), Flag(0.98, 0.36, 0.36), Balloon(1.0, 0.72, 0.24), Flag(0.74, 0.52, 1.0),
            Flag(0.36, 0.84, 0.50), Balloon(1.0, 0.40, 0.52),
        },
        hat = { 0.80, 0.15, -0.04 },
    },
    -- the night of the bonfires
    midsummer = {
        name = "Midsummer Fire Festival",
        palette = {
            bg0 = { 0.071, 0.033, 0.018 }, bg1 = { 0.116, 0.057, 0.033 }, bg2 = { 0.169, 0.088, 0.051 },
            bg3 = { 0.243, 0.129, 0.075 }, line = { 0.302, 0.165, 0.094 }, text = { 0.992, 0.949, 0.898 },
            muted = { 0.851, 0.725, 0.608 }, dim = { 0.690, 0.561, 0.447 }, up = { 0.361, 0.878, 0.522 },
            down = { 1.0, 0.388, 0.365 }, accent = { 1.0, 0.643, 0.247 }, blue = { 0.486, 0.741, 1.0 },
            purple = { 0.855, 0.698, 1.0 },
        },
        cord = { 0.80, 0.56, 0.36 },
        top = { h = 8, up = 3, every = 128, out = 0 },
        step = 25,
        things = {
            Thing(1, 18, { glow = { 1.0, 0.48, 0.12, 0.72, 52 }, heart = { 1.0, 0.86, 0.46, 0.50, 16 }, dim = 0.66 }),
            Thing(2, 16, { glow = { 1.0, 0.66, 0.20, 0.45, 42 }, dim = 0.66 }),
        },
        pulse = { "flicker", "breathe", "flicker", "breathe" },
        hat = { 0.86, 0.16, 0.0 },
    },
    -- a barn after the harvest
    harvest = {
        name = "Harvest Festival",
        palette = {
            bg0 = { 0.057, 0.045, 0.022 }, bg1 = { 0.096, 0.076, 0.041 }, bg2 = { 0.143, 0.114, 0.065 },
            bg3 = { 0.208, 0.167, 0.096 }, line = { 0.263, 0.212, 0.122 }, text = { 0.976, 0.953, 0.890 },
            muted = { 0.812, 0.749, 0.608 }, dim = { 0.647, 0.580, 0.443 }, up = { 0.467, 0.867, 0.420 },
            down = { 1.0, 0.439, 0.361 }, accent = { 0.945, 0.773, 0.404 }, blue = { 0.502, 0.741, 0.980 },
            purple = { 0.824, 0.690, 0.980 },
        },
        cord = { 0.92, 0.72, 0.42 },
        top = { h = 8, up = 4, every = 16, out = 0 },
        step = 22,
        things = {
            Leaf(1.0, 0.50, 0.14), Thing(2, 15, { glow = { 1.0, 0.32, 0.20, 0.34, 38 }, dim = 0.66 }),
            Leaf(1.0, 0.80, 0.24), Thing(3, 17, { glow = { 1.0, 0.82, 0.32, 0.30, 38 }, dim = 0.70 }),
            Leaf(0.93, 0.26, 0.14), Thing(3, 17, { glow = { 1.0, 0.82, 0.32, 0.30, 38 }, dim = 0.70 }),
        },
        hat = { 0.94, 0.16, -0.01 },
    },
    -- plum black, pumpkin light
    hallows = {
        name = "Hallow's End",
        palette = {
            bg0 = { 0.053, 0.026, 0.057 }, bg1 = { 0.090, 0.045, 0.098 }, bg2 = { 0.137, 0.073, 0.149 },
            bg3 = { 0.200, 0.110, 0.216 }, line = { 0.251, 0.145, 0.271 }, text = { 0.965, 0.941, 0.969 },
            muted = { 0.780, 0.698, 0.800 }, dim = { 0.612, 0.525, 0.639 }, up = { 0.529, 0.886, 0.349 },
            down = { 1.0, 0.373, 0.424 }, accent = { 1.0, 0.584, 0.196 }, blue = { 0.482, 0.718, 1.0 },
            purple = { 0.816, 0.635, 1.0 },
        },
        cord = { 0.66, 0.54, 0.78 },
        top = { h = 10, up = 3, every = 128, out = 0 },
        step = 25,
        things = {
            Thing(1, 18, { glow = { 1.0, 0.50, 0.12, 0.66, 48 }, heart = { 1.0, 0.86, 0.36, 0.50, 16 } }),
            Thing(2, 18),
            Thing(1, 18, { glow = { 1.0, 0.50, 0.12, 0.66, 48 }, heart = { 1.0, 0.86, 0.36, 0.50, 16 } }),
            Thing(3, 16, { glow = { 0.52, 1.0, 0.80, 0.45, 42 }, dim = 0.55 }),
        },
        hat = { 0.92, 0.15, 0.0 },
    },
    -- the Faire's tents after dark
    darkmoon = {
        name = "Darkmoon Faire",
        palette = {
            bg0 = { 0.043, 0.026, 0.092 }, bg1 = { 0.073, 0.047, 0.147 }, bg2 = { 0.112, 0.075, 0.212 },
            bg3 = { 0.167, 0.114, 0.298 }, line = { 0.212, 0.149, 0.361 }, text = { 0.953, 0.941, 0.980 },
            muted = { 0.737, 0.698, 0.855 }, dim = { 0.573, 0.529, 0.718 }, up = { 0.247, 0.871, 0.624 },
            down = { 1.0, 0.388, 0.478 }, accent = { 1.0, 0.784, 0.329 }, blue = { 0.467, 0.718, 1.0 },
            purple = { 0.867, 0.620, 1.0 },
        },
        cord = { 1.0, 0.78, 0.40 },
        top = { h = 10, up = 2, every = 16, out = 0 },
        step = 25,
        things = {
            Thing(1, 17, { glow = { 1.0, 0.74, 0.28, 0.52, 44 }, dim = 0.58 }),
            Thing(2, 18, { glow = { 0.70, 0.34, 1.0, 0.60, 48 }, dim = 0.62 }),
            Thing(1, 17, { glow = { 1.0, 0.74, 0.28, 0.52, 44 }, dim = 0.58 }),
            Thing(3, 16, { glow = { 0.62, 0.54, 1.0, 0.50, 44 }, dim = 0.62 }),
        },
        hat = { 0.88, 0.16, -0.01 },
    },
}

-- in the order of the year, the monthly Faire last
local ORDER = { "newyear", "lunar", "love", "noblegarden", "children", "midsummer", "harvest", "hallows", "darkmoon" }
for _, key in ipairs(ORDER) do
    local p = STYLES[key].palette
    -- a row under the mouse, a chosen row
    p.hl, p.sel = p.bg2, p.accent
    UI.THEMES[key] = p
end

-- for Settings: { key, name }...
function UI.HolidayStyles()
    local out = {}
    for i, key in ipairs(ORDER) do out[i] = { key, L[STYLES[key].name] } end
    return out
end
-- the name of a style (nil: not a holiday's)
function UI.HolidayName(key)
    return STYLES[key] and L[STYLES[key].name]
end

---------------------------------------------------------------------------
-- The style on now, once its pictures are there
---------------------------------------------------------------------------
-- A file that came with an update while the game ran isn't known to the game until it is started again (and shows as a
-- plain square): no garland until then. (round.tga is asked too: a client that can't tell says so of every file.)
local function Known(file)
    if not GetFileIDFromPath then return true end
    local function ID(name)
        local ok, id = pcall(GetFileIDFromPath, FT.MEDIA .. name)
        return ok and id and id ~= 0
    end
    return ID(file .. ".tga") or not ID("round.tga")
end

local ready = {}
-- key: a holiday's style whatever the one on (the New Year's card: UI/Card.lua)
local function Style(key)
    key = key or UI.theme
    local s = STYLES[key]
    if not s then return nil end
    if ready[key] == nil then ready[key] = Known("lights") and Known("cord") and Known(key) end
    return ready[key] and s or nil, key
end

function UI.CorniceRoom(key)
    local s = Style(key)
    if not s then return 0, 0 end
    return LEDGE + s.top.up, LEDGE
end

---------------------------------------------------------------------------
-- Pictures
---------------------------------------------------------------------------
-- where it is placed, not moved to whole pixels: the things stay of one size
local function Loose(tex)
    if tex.SetSnapToPixelGrid then
        tex:SetSnapToPixelGrid(false)
        tex:SetTexelSnappingBias(0)
    end
    return tex
end

-- a part of a picture, in its texels (lights: 128 x 64, the holidays' own: 256 x 128)
local function Part(tex, file, cell)
    local lights = file == "lights"
    local w, h = lights and 128 or 256, lights and 64 or 128
    tex:SetTexture(FT.MEDIA .. file .. ".tga")
    tex:SetTexCoord(cell[1] / w, (cell[1] + cell[3]) / w, cell[2] / h, (cell[2] + cell[4]) / h)
    return Loose(tex)
end

local ROUND = { 64, 0, 64, 64 } -- the light round a thing, in lights.tga

-- a thing on the cord. lit: its number among those with a light (which group it goes with)
local function Make(c, t, lit)
    local r, g, b = unpack(t.tint or { 1, 1, 1 })
    local o = { thing = t, all = {} }
    local file = t.file or c.key
    local function Add(frame, layer, sub, from, cell, w, h)
        local tex = Part(frame:CreateTexture(nil, layer, nil, sub), from, cell)
        tex:SetSize(w, h)
        if o.base then tex:SetPoint("CENTER", o.base, "CENTER", 0, 0) end
        o.all[#o.all + 1] = tex
        return tex
    end
    -- without its light
    o.base = Add(c.garland, "ARTWORK", 1, file, t.cell, t.w, t.h)
    o.base:SetVertexColor(r * t.dim, g * t.dim, b * t.dim)
    if t.glow then
        o.group = (lit - 1) % GROUPS + 1
        local f = c.lit[o.group]
        o.glow = Add(f, "BACKGROUND", 0, "lights", ROUND, t.glow[5], t.glow[5])
        o.glow:SetBlendMode("ADD")
        o.glow:SetVertexColor(t.glow[1], t.glow[2], t.glow[3], t.glow[4])
        o.on = Add(f, "ARTWORK", 0, file, t.cell, t.w, t.h)
        o.on:SetVertexColor(r, g, b)
        if t.heart then
            o.heart = Add(f, "OVERLAY", 0, "lights", ROUND, t.heart[5], t.heart[5])
            o.heart:SetBlendMode("ADD")
            o.heart:SetVertexColor(t.heart[1], t.heart[2], t.heart[3], t.heart[4])
        end
    end
    if t.over then o.over = Add(c.over, "ARTWORK", 0, file, t.over, t.w, t.h) end
    return o
end

---------------------------------------------------------------------------
-- The lights come and go
---------------------------------------------------------------------------
-- { from, to, seconds }...
local FLICKER = { { 1, 0.62, 0.24 }, { 0.62, 0.92, 0.15 }, { 0.92, 0.56, 0.28 }, { 0.56, 1, 0.20 }, { 1, 0.80, 0.34 },
    { 0.80, 1, 0.18 } }
local PULSES = {
    breathe = function(i) return { { 1, LOW, BREATH }, { LOW, 1, BREATH } }, (i - 1) / GROUPS * 2 * BREATH end,
    -- dark, a short gleam, dark again (the New Year's card in its envelope: UI/Card.lua)
    glint = function() return { { 0, 0, 4.5 }, { 0, 1, 0.35 }, { 1, 0, 0.6 } }, 0 end,
    -- fire: quick and uneven, each group at a speed of its own
    flicker = function(i)
        local k, out = 0.85 + 0.17 * i, {}
        for n, p in ipairs(FLICKER) do out[n] = { p[1], p[2], p[3] * k } end
        return out, 0.31 * i
    end,
}

local function Pulse(f, i, kind)
    if not f.CreateAnimationGroup then return end
    local steps, offset = PULSES[kind or "breathe"](i)
    local g = f:CreateAnimationGroup()
    g:SetLooping("REPEAT")
    for order, p in ipairs(steps) do
        local a = g:CreateAnimation("Alpha")
        a:SetOrder(order)
        a:SetFromAlpha(p[1])
        a:SetToAlpha(p[2])
        a:SetDuration(p[3])
        a:SetSmoothing("IN_OUT")
    end
    -- an animation stops when its window is hidden: on again as it is shown
    local function Go() pcall(g.Play, g, false, offset) end
    f:SetScript("OnShow", Go)
    Go()
end

---------------------------------------------------------------------------
-- The cornice
---------------------------------------------------------------------------
-- as wide as the window: hangs of about HANG, the things evenly along all of them, a whole number to each
local function Hang(c)
    local w = c:GetWidth()
    if not w or w < 40 or w == c.hungAt then return end
    c.hungAt = w
    local s = c.style
    -- whole repeats of what lies on the ledge: both its ends the same
    local every, wide = s.top.every, w + 2 * s.top.out
    c.top:SetTexCoord(0, math.max(1, math.floor(wide / every + 0.5)) * every / 128, 0.5, 0.75)
    local hangs = math.max(1, math.floor(w / HANG + 0.5))
    local hw = w / hangs
    local each = math.max(2, math.floor(hw / s.step + 0.5))
    for i = 1, hangs do
        local t = c.cords[i]
        if not t then
            t = Loose(c.garland:CreateTexture(nil, "ARTWORK"))
            t:SetTexture(FT.MEDIA .. "cord.tga")
            t:SetVertexColor(s.cord[1], s.cord[2], s.cord[3])
            t:SetHeight(CORD_H)
            c.cords[i] = t
        end
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", c, "TOPLEFT", (i - 1) * hw, 0)
        t:SetWidth(hw)
        t:Show()
    end
    for i = hangs + 1, #c.cords do c.cords[i]:Hide() end
    local n = hangs * each
    for i = 1, n do
        local o = c.things[i]
        if not o then
            local t = s.things[(i - 1) % #s.things + 1]
            if t.glow then c.lights = (c.lights or 0) + 1 end
            o = Make(c, t, c.lights)
            c.things[i] = o
        end
        local x = (i - 0.5) * hw / each
        local t = (x % hw) / hw
        o.base:ClearAllPoints()
        o.base:SetPoint("TOP", c, "TOPLEFT", x, -(CORD_TOP + 4 * SAG * t * (1 - t)))
        for _, tex in ipairs(o.all) do tex:Show() end
    end
    for i = n + 1, #c.things do
        for _, tex in ipairs(c.things[i].all) do tex:Hide() end
    end
end

-- The cornice of a window (nil in the styles without). handle: what moves the window when dragged - the cornice does
-- too. color: the window's edge; inner: how strong the second line inside it is, where the window has one. key: of that
-- holiday's style, in its colours, whatever the style on
function UI.Cornice(win, handle, color, inner, key)
    local s, name = Style(key)
    if not s then return nil end
    local c = CreateFrame("Frame", nil, win)
    c.style, c.key = s, name
    -- down over the window's top edge and its rounded corners: the two are one
    c:SetPoint("BOTTOMLEFT", win, "TOPLEFT", 0, -UI.RADIUS)
    c:SetPoint("BOTTOMRIGHT", win, "TOPRIGHT", 0, -UI.RADIUS)
    c:SetHeight(LEDGE + UI.RADIUS)
    c:SetFrameLevel(win:GetFrameLevel() + 2)
    UI.Fill(c, s.palette.bg0, nil, "top")
    local function Edge(f, alpha, radius)
        UI.Border(f, color or s.palette.line, alpha, "top", radius)
        f.border[2]:Hide() -- no line at its foot
    end
    Edge(c)
    if inner then
        local e = CreateFrame("Frame", nil, c)
        e:SetPoint("TOPLEFT", 1, -1)
        e:SetPoint("BOTTOMRIGHT", -1, 0)
        Edge(e, inner, UI.RADIUS - 1)
    end
    -- on the screen with its window
    if win.SetClampRectInsets then win:SetClampRectInsets(0, 0, LEDGE + s.top.up, 0) end
    -- dragged: as if the window's own handle was
    handle = handle or win
    c:EnableMouse(true)
    c:RegisterForDrag("LeftButton")
    for _, script in ipairs({ "OnDragStart", "OnDragStop" }) do
        c:SetScript(script, function()
            local fn = handle:GetScript(script)
            if fn then fn(handle) end
        end)
    end
    win.cornice = c

    local level = c:GetFrameLevel()
    local function Layer(n)
        local f = CreateFrame("Frame", nil, c)
        f:SetAllPoints()
        f:SetFrameLevel(level + n)
        return f
    end
    c.garland = Layer(2)
    c.lit = {}
    for i = 1, GROUPS do
        c.lit[i] = Layer(3)
        Pulse(c.lit[i], i, s.pulse and s.pulse[i])
    end
    c.over = Layer(4)
    local top = s.top
    c.top = Loose(c.over:CreateTexture(nil, "OVERLAY"))
    c.top:SetTexture(FT.MEDIA .. name .. ".tga", "REPEAT", "CLAMP")
    c.top:SetPoint("BOTTOMLEFT", c, "TOPLEFT", -top.out, top.up - top.h)
    c.top:SetPoint("BOTTOMRIGHT", c, "TOPRIGHT", top.out, top.up - top.h)
    c.top:SetHeight(top.h)
    -- its ends, over the sides (the right one: the left one mirrored), a unit of them over it: no seam
    if top.ends then
        local e = top.ends
        for i, side in ipairs({ "LEFT", "RIGHT" }) do
            local t = Part(c.over:CreateTexture(nil, "OVERLAY"), name,
                i == 1 and e or { e[1] + e[3], e[2], -e[3], e[4] })
            t:SetSize(top.h, top.h)
            t:SetPoint("BOTTOM" .. (i == 1 and "RIGHT" or "LEFT"), c.top, "BOTTOM" .. side, i == 1 and 1 or -1, 0)
        end
    end
    c.cords, c.things = {}, {}
    c:HookScript("OnSizeChanged", Hang)
    Hang(c)
    return c
end

-- what the coin in the header wears: a red hat at New Year's, a rabbit's ears in Noblegarden...
function UI.Hat(icon)
    local s, name = Style()
    if not s then return nil end
    local f = CreateFrame("Frame", nil, icon)
    f:SetFrameLevel(icon:GetFrameLevel() + 1)
    local side, size, x, y = icon:GetWidth(), unpack(s.hat)
    f:SetSize(side * size, side * size)
    f:SetPoint("CENTER", icon, "TOPLEFT", side * x, -side * y)
    local t = Part(f:CreateTexture(nil, "OVERLAY"), name, { 192, 0, 64, 64 })
    t:SetAllPoints()
    return f
end

---------------------------------------------------------------------------
-- For the New Year's card (UI/Card.lua)
---------------------------------------------------------------------------
UI.KnownPicture, UI.Loose, UI.Pulse = Known, Loose, Pulse
-- light round something
function UI.Glow(frame, layer, size, r, g, b, a)
    local t = Part(frame:CreateTexture(nil, layer), "lights", ROUND)
    t:SetBlendMode("ADD")
    t:SetVertexColor(r, g, b, a)
    t:SetSize(size, size)
    return t
end
