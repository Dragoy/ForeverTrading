-- ForeverTrading: what your characters own (bags, bank, mail) and what it is worth at market prices.
local ADDON, FT = ...

local P = {}
FT.Port = P

local holdings = nil
FT.On("FT_INVENTORY_CHANGED", function() holdings = nil end)
FT.On("FT_SOURCES_CHANGED", function() holdings = nil end)

-- itemID -> { id, total, chars = { [name] = { bags, bank, mail } }, vars = { [version key] = count } (gear by its
-- version, "of the Monkey": Variants.lua), unknown (how many are of a version not known yet) }
function P.Holdings()
    if holdings then return holdings end
    local out = {}
    local function Holding(id)
        local h = out[id]
        if not h then
            h = { id = id, total = 0, chars = {}, unknown = 0 }
            out[id] = h
        end
        return h
    end
    local function Add(name, id, n, where)
        if type(id) ~= "number" or type(n) ~= "number" or n <= 0 then return end
        local h = Holding(id)
        h.total = h.total + n
        local c = h.chars[name]
        if not c then
            c = { bags = 0, bank = 0, mail = 0 }
            h.chars[name] = c
        end
        c[where] = c[where] + n
    end
    -- of what is counted above: the versions, and those of a version not known
    local function AddVersions(inv, where)
        for key, n in pairs(inv[where .. "V"] or {}) do
            if type(key) == "number" and type(n) == "number" and n > 0 and FT.Var and FT.Var.Is(key) then
                local h = Holding(FT.Var.Base(key))
                h.vars = h.vars or {}
                h.vars[key] = (h.vars[key] or 0) + n
            end
        end
        for id, n in pairs(inv[where .. "U"] or {}) do
            if type(id) == "number" and type(n) == "number" and n > 0 then
                local h = Holding(id)
                h.unknown = h.unknown + n
            end
        end
    end
    local seen, mailSeen = {}, {}
    -- our own reading (soulbound items left out)
    for guid, inv in pairs(FT.db.inv) do
        local c = FT.db.chars[guid]
        if c and c.side == FT.sideKey and type(inv) == "table" then
            seen[guid] = true
            for id, n in pairs(inv.bags or {}) do Add(c.name or "?", id, n, "bags") end
            for id, n in pairs(inv.bank or {}) do Add(c.name or "?", id, n, "bank") end
            AddVersions(inv, "bags")
            AddVersions(inv, "bank")
            if inv.mailT then
                mailSeen[guid] = true
                for id, n in pairs(inv.mail or {}) do Add(c.name or "?", id, n, "mail") end
                AddVersions(inv, "mail")
            end
        end
    end
    -- Mastercraft's: the alts we haven't seen with ForeverTrading yet, and mailboxes we haven't opened
    if FT.MC.Loaded() then
        FT.MC.EachInventory(function(guid, c, inv)
            local name = c.name or "?"
            if not seen[guid] then
                for id, n in pairs(type(inv.bags) == "table" and inv.bags or {}) do Add(name, id, n, "bags") end
                for id, n in pairs(type(inv.bank) == "table" and inv.bank or {}) do Add(name, id, n, "bank") end
            end
            if not mailSeen[guid] then
                for id, n in pairs(type(inv.mail) == "table" and inv.mail or {}) do Add(name, id, n, "mail") end
            end
        end)
    end
    -- a holding only of versions and none of the item counted (an inventory read before): left out
    for id, h in pairs(out) do
        if h.total <= 0 then out[id] = nil end
    end
    holdings = out
    return out
end

-- What a holding is made of, each priced by itself: the item (copies of no version - goods, gear without one) and its
-- versions; the copies of a version not known yet are no part (they have no price - not another version's).
-- fn(key, count)
function P.EachPart(h, fn)
    local plain = h.total - (h.unknown or 0)
    for key, n in pairs(h.vars or {}) do
        plain = plain - n
        fn(key, n)
    end
    if plain > 0 then fn(h.id, plain) end
end

function P.EachHolding(fn)
    for id in pairs(P.Holdings()) do fn(id) end
end

function P.Count(itemID)
    -- an item's version (Variants.lua): how many of that version
    if FT.Var and FT.Var.Is(itemID) then
        local h = P.Holdings()[FT.Var.Base(itemID)]
        return h and h.vars and h.vars[itemID] or 0
    end
    local h = P.Holdings()[itemID]
    return h and h.total or 0
end

-- gold of this side's characters
function P.Gold()
    local total, seen = 0, {}
    if FT.charKey then
        total = GetMoney()
        seen[FT.charKey] = true
    end
    for guid, c in pairs(FT.db.chars) do
        if not seen[guid] and c.side == FT.sideKey and type(c.money) == "number" then
            total = total + c.money
            seen[guid] = true
        end
    end
    if FT.MC.Loaded() then
        for guid, c in pairs(FT.MC.Chars()) do
            if not seen[guid] and type(c.money) == "number" then
                total = total + c.money
                seen[guid] = true
            end
        end
    end
    return total
end

-- priced holdings, the most valuable first: { id, qty, price, value, ch7, stats, signal, reason, chars } - an item's
-- versions each a row of its own (id: the version's key), at its own price
function P.Rows()
    local out, total, total7 = {}, 0, 0
    for _, h in pairs(P.Holdings()) do
        P.EachPart(h, function(id, qty)
            local s = FT.An.Stats(id)
            if s.price then
                local value = s.price * qty
                local signal, strength, reason = FT.An.SellSignal(s, id)
                out[#out + 1] = { id = id, qty = qty, price = s.price, value = value, ch7 = s.ch7, stats = s,
                    signal = signal, strength = strength, reason = reason, chars = h.chars }
                total = total + value
                total7 = total7 + (s.ch7 and value / (1 + s.ch7) or value)
            end
        end)
    end
    table.sort(out, function(a, b) return a.value > b.value end)
    return out, total, total7
end

-- worth of today's holdings on each of the last `days` days: { { t, value } }
function P.History(days)
    days = days or 14
    local today = FT.Day()
    local sums = {}
    local function Add(id, qty)
        local daily = FT.Hist.Daily(id, days + 3)
        if #daily > 0 then
            -- before its first known day an item counts at its first price (no false jump in the chart)
            local k, last = 1, daily[1].c
            for day = today - days + 1, today do
                while daily[k] and daily[k].day <= day do
                    last = daily[k].c
                    k = k + 1
                end
                if last then sums[day] = (sums[day] or 0) + last * qty end
            end
        end
    end
    for _, h in pairs(P.Holdings()) do P.EachPart(h, Add) end
    local out = {}
    for day = today - days + 1, today do
        if sums[day] then out[#out + 1] = { t = FT.DayStart(day), value = sums[day] } end
    end
    return out
end
