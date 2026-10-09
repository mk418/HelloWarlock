local ADDON_NAME, ns = ...
ns.ADDON_NAME = ADDON_NAME
ns.eventFrame = CreateFrame("Frame")
ns.eventHandlers = {}

ns.eventFrame:SetScript("OnEvent", function(_, event, ...)
    if event ~= "ADDON_LOADED" and event ~= "PLAYER_LOGIN" and not ns.enabled then return end
    local handlers = ns.eventHandlers[event]
    if not handlers then return end
    for index = 1, #handlers do handlers[index](...) end
end)

function ns:On(event, handler)
    if not self.eventHandlers[event] then
        self.eventHandlers[event] = {}
        self.eventFrame:RegisterEvent(event)
    end
    table.insert(self.eventHandlers[event], handler)
end

ns.eventFrame:RegisterEvent("ADDON_LOADED")
ns.eventFrame:RegisterEvent("PLAYER_LOGIN")

ns:On("ADDON_LOADED", function(name)
    if name == ADDON_NAME then ns.Config:Init() end
end)

ns:On("PLAYER_LOGIN", function()
    local _, class = UnitClass("player")
    if class ~= "WARLOCK" then return end
    ns.enabled = true
    ns.Config:CreatePanel()
    print("|cff9482c9HelloWarlock|r loaded")
end)

SLASH_HELLOWARLOCK1 = "/hwl"
SLASH_HELLOWARLOCK2 = "/hellowarlock"
SlashCmdList.HELLOWARLOCK = function(message)
    message = (message or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
    local command, argument = message:match("^(%S+)%s*(.*)$")
    command = command or ""
    if command == "reset" then
        HelloWarlockDB, HelloWarlockCharDB = nil, nil
        ReloadUI()
    elseif command == "config" and ns.enabled then
        ns.Config:OpenPanel()
    elseif command == "bars" and ns.enabled then
        local show = argument == "on" or (argument ~= "off" and HelloWarlockCharDB.showBars == false)
        ns.ActionBar:SetVisible(show)
    elseif command == "castbar" and ns.enabled then
        local show = argument == "on" or (argument ~= "off" and HelloWarlockCharDB.showCastBar == false)
        ns.CastBar:SetVisible(show)
    elseif command == "pos" and ns.enabled then
        if argument == "reset" then ns.ActionBar:ResetPosition()
        elseif argument == "lock" then ns.ActionBar:SetLocked(true)
        elseif argument == "unlock" then ns.ActionBar:SetLocked(false)
        else ns.ActionBar:SetLocked(not HelloWarlockCharDB.locked) end
    elseif command == "keys" and ns.enabled then
        if argument == "clear" then ns.Keybinds:ClearAll()
        elseif argument == "reset" then ns.Keybinds:ResetDefaults()
        else ns.Keybinds:ToggleMode() end
    elseif (command == "spec" or command == "mode") and ns.enabled then
        if ns.SpecIndicator:IsMode(argument) then ns.ActionBar:SetMode(argument)
        else print("|cff9482c9HelloWarlock|r modes: affliction, demonology, destruction") end
    elseif command == "utility" and ns.enabled then
        if argument == "on" then ns.ActionBar:SetUtilityVisible(true)
        elseif argument == "off" then ns.ActionBar:SetUtilityVisible(false)
        else ns.ActionBar:SetUtilityVisible(HelloWarlockCharDB.showUtility == false) end
    else
        print("|cff9482c9HelloWarlock|r commands:")
        print("  /hwl config || /hwl reset")
        print("  /hwl bars [on||off]   /hwl castbar [on||off]")
        print("  /hwl pos [lock||unlock||reset]   /hwl keys [clear||reset]")
        print("  /hwl spec <affliction||demonology||destruction>")
        print("  /hwl utility [on||off]")
    end
end
