local _, ns = ...
ns.Helper = {}
local H = ns.Helper
local GetAuraDataByIndex = C_UnitAuras and C_UnitAuras.GetAuraDataByIndex
local MANA = Enum and Enum.PowerType and Enum.PowerType.Mana or 0

local function aura(unit, filter, name)
    if GetAuraDataByIndex then
        for index = 1, 40 do
            local data = GetAuraDataByIndex(unit, index, filter); if not data then break end
            if not name or data.name == name then return data end
        end
        return nil
    end
    local getter = filter:find("HELPFUL") and UnitBuff or UnitDebuff
    for index = 1, 40 do
        local auraName, _, count, debuffType, duration, expiration = getter(unit, index, filter:find("PLAYER") and "PLAYER" or nil)
        if not auraName then break end
        if not name or auraName == name then
            return { name = auraName, applications = count, dispelName = debuffType, duration = duration, expirationTime = expiration }
        end
    end
end
local function remaining(data)
    if not data then return 0 end
    if not data.expirationTime or data.expirationTime == 0 then return math.huge end
    return math.max(0, data.expirationTime - GetTime())
end
local function hostileTarget()
    return UnitExists("target") and not UnitIsDead("target") and UnitCanAttack("player", "target")
end
local function percent(unit, power)
    local maximum = power and UnitPowerMax(unit, power) or UnitHealthMax(unit)
    local current = power and UnitPower(unit, power) or UnitHealth(unit)
    return maximum and maximum > 0 and current / maximum * 100 or 100
end
local function offCooldown(name)
    local start, duration = GetSpellCooldown(name)
    return not start or not duration or duration <= 1.5 or start + duration <= GetTime()
end
local function affordable(name)
    local spellID = select(7, GetSpellInfo(name)); if not spellID or not GetSpellPowerCost then return true end
    for _, cost in ipairs(GetSpellPowerCost(spellID) or {}) do
        if (cost.cost or 0) > UnitPower("player", cost.type) then return false end
    end
    return true
end
local function targetCasting()
    if not hostileTarget() then return false end
    local name, _, _, _, _, _, _, blocked = UnitCastingInfo("target"); if name then return not blocked end
    local channel, _, _, _, _, _, channelBlocked = UnitChannelInfo("target")
    return channel and not channelBlocked or false
end
local function canWand() return GetSpellInfo("Shoot") and GetInventoryItemLink("player", 18) ~= nil end

function H:Buff(name) return aura("player", "HELPFUL", name) end
function H:Debuff(name, anySource)
    return hostileTarget() and aura("target", anySource and "HARMFUL" or "HARMFUL|PLAYER", name) or nil
end
function H:DebuffRemaining(name) return remaining(self:Debuff(name)) end
function H:FearRemaining() return remaining(self:Debuff("Fear", true)) end
function H:PrimarySpell(mode) return mode == "destruction" and "Immolate" or "Shadow Bolt" end

function H:Compute(mode)
    local result = {}
    local manaPercent, healthPercent = percent("player", MANA), percent("player")
    local targetPercent = hostileTarget() and percent("target") or 100
    local inCombat = UnitAffectingCombat and UnitAffectingCombat("player") or InCombatLockdown()

    if targetCasting() and GetSpellInfo("Spell Lock") and offCooldown("Spell Lock") then
        result["Spell Lock"] = { hard = true, independent = true }
    end
    if healthPercent <= 35 and ns.Abilities:Item("healthstone", true) then
        result.Healthstone = { hard = true, independent = true }
    end
    if manaPercent <= 25 and healthPercent >= 45 and GetSpellInfo("Life Tap") then
        result["Life Tap"] = { hard = true, independent = true }
    end
    if not self:Buff("Demon Armor") and not self:Buff("Demon Skin") then
        local armor = GetSpellInfo("Demon Armor") and "Demon Armor" or (GetSpellInfo("Demon Skin") and "Demon Skin")
        if armor then result[armor] = { hard = true } end
    end
    if not hostileTarget() then return result end

    local best
    if targetPercent <= 25 and GetSpellInfo("Drain Soul") then
        best = "Drain Soul"
    elseif mode == "affliction" then
        if GetSpellInfo("Immolate") and self:DebuffRemaining("Immolate") <= 2 then best = "Immolate"
        elseif GetSpellInfo("Corruption") and self:DebuffRemaining("Corruption") <= 3 then best = "Corruption"
        elseif GetSpellInfo("Curse of Agony") and self:DebuffRemaining("Curse of Agony") <= 3 then best = "Curse of Agony"
        elseif not IsInGroup() and canWand() then best = "Shoot"
        elseif GetSpellInfo("Siphon Life") and self:DebuffRemaining("Siphon Life") <= 3 then best = "Siphon Life"
        else best = "Shadow Bolt" end
    elseif not IsInGroup() and canWand() and (manaPercent <= 12 or targetPercent <= 8) then best = "Shoot"
    elseif mode == "destruction" then
        if GetSpellInfo("Immolate") and self:DebuffRemaining("Immolate") <= 2 then best = "Immolate"
        elseif GetSpellInfo("Conflagrate") and self:Debuff("Immolate") and offCooldown("Conflagrate") then best = "Conflagrate"
        else best = "Shadow Bolt" end
    else
        if GetSpellInfo("Corruption") and self:DebuffRemaining("Corruption") <= 3 then best = "Corruption"
        elseif GetSpellInfo("Curse of Agony") and self:DebuffRemaining("Curse of Agony") <= 3 then best = "Curse of Agony"
        else best = "Shadow Bolt" end
    end
    if best and GetSpellInfo(best) and offCooldown(best) and affordable(best) then result[best] = { hard = true, optimal = true } end
    if targetPercent <= 20 and GetSpellInfo("Shadowburn") and GetItemCount(ns.Abilities.SOUL_SHARD) > 0 and offCooldown("Shadowburn") then
        result.Shadowburn = { soft = true, independent = true }
    end
    if inCombat then
        for _, name in ipairs({ "Amplify Curse", "Demonic Sacrifice" }) do
            if GetSpellInfo(name) and offCooldown(name) then result[name] = { soft = true, independent = true } end
        end
    end
    return result
end
