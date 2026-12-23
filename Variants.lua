-- ForeverTrading: the versions of an item. Gear with a random enchantment ("<Random enchantment>") rolls one of its
-- suffixes - "Jungle Necklace of Nature Protection", "of the Monkey" - and the auction house lists each version apart:
-- its own item key (item, item level, suffix), its own price and order book (issue #14: one price for all of them
-- valued a necklace at the cheapest of any version). Each version has a price key of its own here, a negative
-- number - -(itemID * SPAN + suffix + HALF) - so that it lives in the price history as an item does (an ordinary item's
-- key is its itemID); the market's lists and the exchange pass over negative keys (the item there: any version).
-- Which version an item is: the auction house's own key of it (the game's sell window takes the same one), else its
-- name - a version's name as the auction house showed it, learned here (in the game's language).
local ADDON, FT = ...

local V = {}
FT.Var = V

local SPAN, HALF = 1048576, 524288 -- 2^20; a suffix from -HALF to HALF - 1
V.HALF = HALF

-- the price key of an item's version (suffix 0: the item itself)
function V.Key(itemID, suffix)
    if type(itemID) ~= "number" or not suffix or suffix == 0 then return itemID end
    return -(itemID * SPAN + suffix + HALF)
end

-- a version's key?
function V.Is(key)
    return type(key) == "number" and key < 0
end

-- the item of a key (an item's key: itself)
function V.Base(key)
    if V.Is(key) then return math.floor(-key / SPAN) end
    return key
end

-- the suffix of a version's key (0: not a version)
function V.Suffix(key)
    if V.Is(key) then return (-key) % SPAN - HALF end
    return 0
end

---------------------------------------------------------------------------
-- What is learned: versions' names (in this game language) and item levels (for searching them by their key)
---------------------------------------------------------------------------
local names, index -- key -> name; name -> key (made when first asked)
local function Names()
    if not names then
        FT.db.vnames = FT.db.vnames or {}
        local lang = GetLocale and GetLocale() or "enUS"
        FT.db.vnames[lang] = FT.db.vnames[lang] or {}
        names = FT.db.vnames[lang]
    end
    return names
end
local function Levels()
    FT.db.vlevel = FT.db.vlevel or {}
    return FT.db.vlevel
end
local function Index()
    if not index then
        index = {}
        for key, name in pairs(Names()) do index[name] = key end
    end
    return index
end

-- the name shown in a link: "|cff1eff00|Hitem:...|h[Jungle Necklace of Nature Protection]|h|r"
function V.Shown(link)
    return type(link) == "string" and link:match("|h%[(.-)%]|h") or nil
end

-- a version of an item is called `name` (its item level: level); suffix 0 - the item itself, under a name of its own
-- (a name no other than the item's own says nothing: not kept)
function V.Learn(itemID, suffix, name, level)
    if type(itemID) ~= "number" or type(name) ~= "string" or name == "" then return end
    local key = V.Key(itemID, suffix or 0)
    if V.Is(key) and type(level) == "number" and level > 0 and Levels()[key] ~= level then Levels()[key] = level end
    local base = FT.Name(itemID)
    if name == base then return end
    local book = Names()
    if book[key] ~= name then
        local old = book[key]
        book[key] = name
        if index then
            if old and index[old] == key then index[old] = nil end
            index[name] = key
        end
    end
end

-- the name of a version (nil: not learned, or not a version)
function V.Name(key)
    if not V.Is(key) then return nil end
    return Names()[key]
end

-- the item level a version is listed under (nil: not known)
function V.Level(key)
    return Levels()[key]
end

-- the key of the auction house's item key (its item level kept for searching that version again)
function V.FromItemKey(k)
    if type(k) ~= "table" or type(k.itemID) ~= "number" then return nil end
    local key = V.Key(k.itemID, k.itemSuffix or 0)
    if V.Is(key) and type(k.itemLevel) == "number" and k.itemLevel > 0 and Levels()[key] ~= k.itemLevel then
        Levels()[key] = k.itemLevel
    end
    return key
end

-- an item key's name as the auction house has it (when the game has it already: never thousands of questions)
function V.LearnKey(k)
    if type(k) ~= "table" or not k.itemSuffix or k.itemSuffix == 0 then return end
    local AH = C_AuctionHouse
    if not (AH and AH.GetItemKeyInfo) then return end
    local ok, info = pcall(AH.GetItemKeyInfo, k)
    if ok and type(info) == "table" and type(info.itemName) == "string" then
        V.Learn(k.itemID, k.itemSuffix, info.itemName, k.itemLevel)
    end
end

-- The key of an item shown under a name, and whether it is known: a version is known once its name was seen on the
-- auction house (an item named as the item itself is no version). Not known: nil price, never another version's.
function V.Of(id, shown)
    if type(id) ~= "number" then return nil, false end
    if type(shown) ~= "string" or shown == "" then return id, true end
    local key = Index()[shown]
    if key and V.Base(key) == id then return key, true end
    local base = FT.Name(id)
    if not base or shown == base then return id, true end
    return id, false
end

-- the key of a version by its name alone (a letter about a sale has no link); nil: no version known by it
function V.ByName(name)
    return type(name) == "string" and Index()[name] or nil
end

-- weapons and armor (necklaces and rings too): the items that can have versions
local GetInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
function V.Equipment(itemID)
    if not (GetInstant and type(itemID) == "number" and itemID > 0) then return false end
    local classID = select(6, GetInstant(itemID))
    return classID == 2 or classID == 4
end

-- a link without a name in it ("[]"): the game hasn't loaded the item yet
function V.Nameless(link)
    return V.Shown(link) == ""
end

-- the key of the item a link shows, and whether it is known (as V.Of). Nameless weapons and armor may be any version
function V.FromLink(link)
    local id = FT.ItemIDFromLink(link)
    if V.Nameless(link) then return id, not V.Equipment(id) end
    return V.Of(id, V.Shown(link))
end

-- the item in a bag slot (id, its link): its key, and whether it is known. The auction house's own key of it first
-- (exact; its name learned with it), else its name.
function V.ForSlot(bag, slot, id, link)
    local AH = C_AuctionHouse
    if id and AH and AH.GetItemKeyFromItem and ItemLocation and ItemLocation.CreateFromBagAndSlot and V.Equipment(id) then
        local ok, k = pcall(function() return AH.GetItemKeyFromItem(ItemLocation:CreateFromBagAndSlot(bag, slot)) end)
        if ok and type(k) == "table" and k.itemID == id then
            local key = V.FromItemKey(k)
            local shown = V.Shown(link)
            if shown then V.Learn(id, k.itemSuffix or 0, shown, k.itemLevel) end
            -- no suffix for an item named as a version: not trusted (the game may not tell it away from the auction
            -- house) - its name decides
            if V.Is(key) or not shown or shown == FT.Name(id) then return key, true end
        end
    end
    return V.FromLink(link)
end

-- the item key a version is searched by (nil: its item level isn't known)
function V.ItemKey(key)
    if not V.Is(key) then return nil end
    local AH = C_AuctionHouse
    local level = V.Level(key)
    if not (AH and AH.MakeItemKey and level) then return nil end
    local ok, k = pcall(AH.MakeItemKey, V.Base(key), level, V.Suffix(key))
    return ok and type(k) == "table" and k or nil
end

-- the language changed (a /reload): the names of the other one
FT.On("FT_LOGIN", function() names, index = nil, nil end)
