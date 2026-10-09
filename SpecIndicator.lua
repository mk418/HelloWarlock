local _, ns = ...
ns.SpecIndicator = {}
local SI = ns.SpecIndicator
local labels = { affliction = "AFFLICT", demonology = "DEMON", destruction = "DESTRO" }
local modes = { affliction = true, demonology = true, destruction = true }

function SI:IsMode(value) return modes[value] == true end
function SI:Detect()
    local points = {}
    for index, mode in ipairs({ "affliction", "demonology", "destruction" }) do
        points[mode] = select(3, GetTalentTabInfo(index)) or 0
    end
    local result = "affliction"
    for _, mode in ipairs({ "demonology", "destruction" }) do if points[mode] > points[result] then result = mode end end
    self.current = result; if self.text then self.text:SetText(labels[result]) end; return result
end
function SI:Current()
    local selected = HelloWarlockCharDB and HelloWarlockCharDB.selectedMode
    if modes[selected] then self.current = selected; return selected end
    return self.current or self:Detect()
end
function SI:Select(mode)
    if not modes[mode] then return false end
    HelloWarlockCharDB.selectedMode = mode; self.current = mode
    if self.text then self.text:SetText(labels[mode]) end; return true
end
function SI:Next(mode)
    if mode == "affliction" then return "demonology" end
    if mode == "demonology" then return "destruction" end
    return "affliction"
end
function SI:Label(mode) return labels[mode] or labels.affliction end
function SI:Build(parent)
    local frame = CreateFrame("Frame", nil, parent); frame:SetSize(74, 22)
    local text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); text:SetPoint("CENTER")
    self.frame, self.text = frame, text; self:Detect(); return frame
end
