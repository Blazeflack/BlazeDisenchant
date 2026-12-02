local _, ns = ...
local version = GetBuildInfo()
if ns.IsSecret(version) or type(version) ~= "string" or not version:match("^1%.60%.") then return end

local DISENCHANT = 13262
local itemSlotType = (Enum.LootSlotType and Enum.LootSlotType.Item) or 1
local cast, session

local function isString(value)
    return not ns.IsSecret(value) and type(value) == "string" and value ~= ""
end

local function isQuantity(value)
    return not ns.IsSecret(value) and type(value) == "number"
        and value > 0 and value < math.huge and value % 1 == 0
end

local function itemID(link)
    return isString(link) and tonumber(link:match("|Hitem:(%d+)")) or nil
end

local function onSpellcast(event, unit, arg2, arg3, arg4)
    if not isString(unit) or unit ~= "player" then return end
    local castGUID, spellID = arg2, arg3
    if event == "UNIT_SPELLCAST_SENT" then castGUID, spellID = arg3, arg4 end
    if ns.IsSecret(spellID) or spellID ~= DISENCHANT or not isString(castGUID) then return end

    if event == "UNIT_SPELLCAST_SENT" then
        cast, session = { guid = castGUID, locked = {} }, nil
    elseif cast and cast.guid == castGUID then
        if event == "UNIT_SPELLCAST_SUCCEEDED" then
            cast.succeeded = true
        else
            -- Interrupted and failed events can be repeated for the same cast.
            cast = nil
        end
    end
end

local function rememberLockedItem(bag, slot)
    if not cast or ns.IsSecret(bag) or type(bag) ~= "number" or not isQuantity(slot) then return end
    local link = C_Container.GetContainerItemLink(bag, slot)
    if not itemID(link) then return end
    local guid = C_Item.GetItemGUID(ItemLocation:CreateFromBagAndSlot(bag, slot))
    if isString(guid) then cast.locked[guid] = link end
end

local function lootSource(quantity, ...)
    if select("#", ...) > 2 then return nil, "unrelated" end
    local guid, count = ...
    if not isString(guid) or not isQuantity(count) then return nil, "unavailable" end
    if count ~= quantity or not cast.locked[guid] then return nil, "unrelated" end
    return guid
end

local function readLoot()
    local slots = GetNumLootItems()
    if not isQuantity(slots) then return nil, "unavailable" end

    local loot = { materials = {}, order = {}, remaining = 0, seenLines = {} }
    local sourceGUID
    for slot = 1, slots do
        local slotType = GetLootSlotType(slot)
        if ns.IsSecret(slotType) or slotType == nil then return nil, "unavailable" end
        if slotType ~= itemSlotType then return nil, "unrelated" end

        local link = GetLootSlotLink(slot)
        local id = itemID(link)
        local _, _, quantity = GetLootSlotInfo(slot)
        if not id or not isQuantity(quantity) then return nil, "unavailable" end

        local guid, reason = lootSource(quantity, GetLootSourceInfo(slot))
        if not guid then return nil, reason end
        if sourceGUID and guid ~= sourceGUID then return nil, "unrelated" end
        sourceGUID = guid

        local material = loot.materials[id]
        if not material then
            material = { id = id, link = link, expected = 0, received = 0 }
            loot.materials[id] = material
            loot.order[#loot.order + 1] = material
        end
        material.expected = material.expected + quantity
        loot.remaining = loot.remaining + quantity
    end
    loot.sourceLink = cast.locked[sourceGUID]
    return loot
end

local function onLootWindow()
    -- Duplicated LOOT_READY calls while open must not reset received counts.
    -- A new loot window ends the grace period for a closed window.
    if session and session.closed then session = nil end
    if session or not cast or not cast.succeeded then return end
    local loot, reason = readLoot()
    if reason == "unavailable" then return end
    cast, session = nil, loot
end

local function normalize(text)
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[%w_]+:", ""):gsub("|r", "")
    return (text:gsub("|Hitem:(%d+)[^|]*|h.-|h", "<item:%1>"))
end

local function matchesMessage(text, template, token, quantity)
    if not isString(template) then return false end
    -- Some locales number their placeholders and put the count before
    -- the link. The placeholder type identifies each value in either order.
    template = template:gsub("%%%d+%$([sd])", "%%%1")
    local formatted = template:gsub("%%([sd%%])", function(kind)
        if kind == "s" then return token end
        if kind == "d" then return tostring(quantity) end
        return "%"
    end)
    return text == normalize(formatted)
end

local function receivedQuantity(message, id)
    local text = normalize(message)
    local token = "<item:" .. id .. ">"
    if matchesMessage(text, LOOT_ITEM_SELF, token, 1) then return 1 end

    -- Extract candidate counts outside hyperlinks, then require a full
    -- match with the client's localized receipt format.
    local withoutItem = text:gsub("<item:%d+>", "")
    for digits in withoutItem:gmatch("%d+") do
        local count = tonumber(digits)
        if isQuantity(count) and matchesMessage(text, LOOT_ITEM_SELF_MULTIPLE, token, count) then
            return count
        end
    end
end

local function estimate(link)
    local _, _, quality, level, _, _, _, _, _, _, _, classID = C_Item.GetItemInfo(link)
    if ns.IsSecret(quality) or ns.IsSecret(level) or ns.IsSecret(classID)
        or type(quality) ~= "number" or type(level) ~= "number"
        or type(classID) ~= "number" then return end

    local results, unverified = ns.Results(itemID(link), quality, level, classID)
    if not results then return end
    local _, average = ns.Values(results)
    return average, unverified
end

local function printReport(loot)
    local chat = DEFAULT_CHAT_FRAME
    chat:AddMessage("|cff8fc7ffBlazeDisenchant|r: " .. loot.sourceLink)

    local total, complete = 0, true
    for _, material in ipairs(loot.order) do
        local text = "   " .. material.received .. " × " .. material.link
        local price = ns.Price(material.id)
        if price then
            local value = material.received * price
            total = total + value
            text = text .. "  " .. ns.Money(value)
        else
            complete = false
            text = text .. "  (price unavailable)"
        end
        chat:AddMessage(text)
    end

    if not complete then return end
    local text = "   |cff8fc7ffTotal|r  " .. ns.Money(total)
    local average, unverified = estimate(loot.sourceLink)
    if average then
        text = text .. "  (estimated avg. " .. ns.Money(average)
        if unverified then text = text .. ", Unverified" end
        text = text .. ")"
    end
    chat:AddMessage(text)
end

local function onLootMessage(message, lineID, guid)
    if not session or not isString(guid) or not isQuantity(lineID) or session.seenLines[lineID] then return end
    local playerGUID = UnitGUID("player")
    if not isString(playerGUID) or guid ~= playerGUID then return end

    local id = itemID(message)
    local material = id and session.materials[id]
    if not material then return end
    local quantity = receivedQuantity(message, id)
    if not quantity or quantity > material.expected - material.received then return end

    session.seenLines[lineID] = true
    material.received = material.received + quantity
    session.remaining = session.remaining - quantity
    if session.remaining == 0 then
        local completed = session
        session = nil
        printReport(completed)
    end
end

local frame = CreateFrame("Frame")
frame:SetScript("OnEvent", function(_, event, ...)
    if event == "ITEM_LOCKED" then
        rememberLockedItem(...)
    elseif event == "LOOT_READY" or event == "LOOT_OPENED" then
        onLootWindow()
    elseif event == "LOOT_CLOSED" then
        -- Forever can deliver the receipt after one or more LOOT_CLOSED events.
        if session then session.closed = true end
        cast = nil
    elseif event == "CHAT_MSG_LOOT" then
        local message = ...
        local lineID, guid = select(11, ...)
        onLootMessage(message, lineID, guid)
    elseif event == "PLAYER_ENTERING_WORLD" then
        cast, session = nil, nil
    else
        onSpellcast(event, ...)
    end
end)

local events = {
    "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_INTERRUPTED",
    "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_FAILED_QUIET",
    "ITEM_LOCKED", "LOOT_READY", "LOOT_OPENED", "LOOT_CLOSED", "CHAT_MSG_LOOT",
    "PLAYER_ENTERING_WORLD",
}

function ns.SetDisenchantReportingEnabled(enabled)
    frame:UnregisterAllEvents()
    cast, session = nil, nil
    if enabled then
        for _, event in ipairs(events) do frame:RegisterEvent(event) end
    end
end
