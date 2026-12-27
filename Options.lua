local addonName, ns = ...

local defaults = {
    -- Quantity × chance and value range for each material.
    detailsMode = "ALWAYS",
    moneyFormat = "ICONS",
    reportDisenchant = false,
}

local MODES = {ALWAYS = true, NEVER = true, SHIFT = true}

-- Defaults until SavedVariables load.
ns.db = CopyTable(defaults)

function ns.ShowDetails()
    return ns.db.detailsMode == "ALWAYS"
        or (ns.db.detailsMode == "SHIFT" and IsShiftKeyDown()) or false
end

local function registerSettings()
    if not (Settings and Settings.RegisterVerticalLayoutCategory and Settings.RegisterProxySetting) then return end
    local category = Settings.RegisterVerticalLayoutCategory("BlazeDisenchant")

    local function proxy(key, varType, name, onChange)
        return Settings.RegisterProxySetting(category, "BlazeDisenchant_" .. key,
            varType, name, defaults[key],
            function() return ns.db[key] end,
            function(value)
                ns.db[key] = value
                if onChange then onChange(value == true) end
            end)
    end

    local function dropdown(key, name, tooltip, choices)
        local function options()
            local container = Settings.CreateControlTextContainer()
            for _, choice in ipairs(choices) do container:Add(choice[1], choice[2]) end
            return container:GetData()
        end
        return Settings.CreateDropdown(category, proxy(key, Settings.VarType.String, name), options, tooltip)
    end

    dropdown("detailsMode", "Show material details",
        "Choose when to show quantities, chances and value ranges. "
        .. "The tooltip also shows a value summary when market prices are available.",
        {{"ALWAYS", "Always"}, {"NEVER", "Never"}, {"SHIFT", "While holding Shift"}})

    dropdown("moneyFormat", "Price display",
        "Choose coin icons or text (g, s and c). "
        .. "Coin icons also use text while the game's colorblind mode is enabled.",
        {{"ICONS", "Coin icons"}, {"TEXT", "Text"}})

    if ns.SetDisenchantReportingEnabled then
        local report = proxy("reportDisenchant", Settings.VarType.Boolean,
            "Disenchant chat report", ns.SetDisenchantReportingEnabled)
        Settings.CreateCheckbox(category, report,
            "Print the materials you receive from Disenchant and their value when Goldwright or Auctionator prices are available.")
    end

    Settings.RegisterAddOnCategory(category)
    ns.settingsCategory = category
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self, event, name)
    if event == "PLAYER_LOGIN" then
        self:UnregisterEvent(event)
        ns.SelectPriceSource()
        return
    end
    if name ~= addonName then return end
    self:UnregisterEvent("ADDON_LOADED")
    if type(BlazeDisenchantDB) ~= "table" then BlazeDisenchantDB = {} end
    -- Preserve pre-release preferences; former Ctrl/Alt overrides now use Shift.
    if BlazeDisenchantDB.detailsMode == nil and BlazeDisenchantDB.showDetails == false then
        local never = BlazeDisenchantDB.detailsKey == "NONE"
            or (BlazeDisenchantDB.detailsKey == nil and BlazeDisenchantDB.shiftForDetails == false)
        BlazeDisenchantDB.detailsMode = never and "NEVER" or "SHIFT"
    end
    if not MODES[BlazeDisenchantDB.detailsMode] then
        BlazeDisenchantDB.detailsMode = defaults.detailsMode
    end
    BlazeDisenchantDB.showDetails = nil
    BlazeDisenchantDB.detailsKey = nil
    BlazeDisenchantDB.shiftForDetails = nil
    if BlazeDisenchantDB.moneyFormat ~= "ICONS" and BlazeDisenchantDB.moneyFormat ~= "TEXT" then
        BlazeDisenchantDB.moneyFormat = defaults.moneyFormat
    end
    for key, value in pairs(defaults) do
        if BlazeDisenchantDB[key] == nil then BlazeDisenchantDB[key] = value end
    end
    ns.db = BlazeDisenchantDB
    if ns.SetDisenchantReportingEnabled then
        ns.SetDisenchantReportingEnabled(ns.db.reportDisenchant == true)
    end
    registerSettings()
end)

SLASH_BLAZEDISENCHANT1 = "/blazedisenchant"
SLASH_BLAZEDISENCHANT2 = "/bde"
SlashCmdList.BLAZEDISENCHANT = function()
    if ns.settingsCategory then Settings.OpenToCategory(ns.settingsCategory:GetID()) end
end
