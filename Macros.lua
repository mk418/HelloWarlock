local _, ns = ...
ns.Macros = {}
local M = ns.Macros

local function castLine(ability)
    if ability.rankOne then return "/cast [mod:ctrl] " .. ability.name .. "(Rank 1); " .. ability.name end
    if ability.target == "self" then return "/cast [@player] " .. ability.name end
    if ability.target == "friendly" then return "/cast [help,nodead] " .. ability.name .. "; [@player] " .. ability.name end
    return "/cast " .. ability.name
end

function M:For(ability)
    if not ability then return "" end
    if ability.special == "conjured_item" then
        local carried = ns.Abilities:Item(ability.itemKind, true)
        if carried then return "#showtooltip item:" .. carried.itemID .. "\n/use item:" .. carried.itemID end
        local available = ns.Abilities:Item(ability.itemKind, false)
        return available and ("#showtooltip " .. available.spell .. "\n/cast " .. available.spell) or ""
    end
    if ability.special == "create_item" then
        local available = ns.Abilities:Item(ability.itemKind, false)
        return available and ("#showtooltip " .. available.spell .. "\n/cast " .. available.spell) or ""
    end
    local prefix = "#showtooltip " .. ability.name .. "\n"
    if ability.petAttack then prefix = prefix .. "/petattack [harm,nodead]\n" end
    return prefix .. castLine(ability)
end
