local _, ns = ...
ns.Abilities = {}
local A = ns.Abilities
A.COLUMNS = 7
A.SOUL_SHARD = 6265

local function spell(name, options)
    options = options or {}; options.name = name; return options
end

-- Row one is single-target; row two is setup and area damage. Learned spells pack left per row.
A.combat = {
    affliction = {
        spell("Shoot", { special = "wand", petAttack = true }), spell("Immolate", { rule = "immolate", rankOne = true, petAttack = true }),
        spell("Corruption", { rule = "corruption", rankOne = true }), spell("Curse of Agony", { rule = "agony", rankOne = true }),
        spell("Shadow Bolt", { rule = "filler", rankOne = true }), spell("Drain Life", { rankOne = true }),
        spell("Drain Soul", { rule = "drain_soul", rankOne = true }), spell("Siphon Life", { talentOnly = true, rule = "siphon", rankOne = true }),
        spell("Amplify Curse", { talentOnly = true, rule = "cooldown" }), spell("Dark Pact", { talentOnly = true }),
        spell("Life Tap", { rule = "life_tap", rankOne = true }),
        spell("Howl of Terror", { rankOne = true }), spell("Rain of Fire", { rankOne = true }), spell("Hellfire", { rankOne = true }),
    },
    demonology = {
        spell("Shoot", { special = "wand", petAttack = true }), spell("Shadow Bolt", { rule = "filler", rankOne = true }),
        spell("Corruption", { rule = "corruption", rankOne = true }), spell("Curse of Agony", { rule = "agony", rankOne = true }),
        spell("Soul Fire", { rule = "opener", rankOne = true, shard = true }), spell("Drain Life", { rankOne = true }),
        spell("Drain Soul", { rule = "drain_soul", rankOne = true }), spell("Demonic Sacrifice", { talentOnly = true, rule = "cooldown" }),
        spell("Soul Link", { talentOnly = true }), spell("Life Tap", { rule = "life_tap", rankOne = true }),
        spell("Howl of Terror", { rankOne = true }), spell("Rain of Fire", { rankOne = true }),
        spell("Hellfire", { rankOne = true }), spell("Inferno", { shard = true }),
    },
    destruction = {
        spell("Shoot", { special = "wand", petAttack = true }), spell("Shadow Bolt", { rule = "filler", rankOne = true }),
        spell("Immolate", { rule = "immolate", rankOne = true, petAttack = true }), spell("Searing Pain", { rankOne = true }),
        spell("Shadowburn", { talentOnly = true, rule = "execute", rankOne = true, shard = true }),
        spell("Conflagrate", { talentOnly = true, rule = "conflagrate" }), spell("Soul Fire", { rule = "opener", rankOne = true, shard = true }),
        spell("Life Tap", { rule = "life_tap", rankOne = true }), spell("Rain of Fire", { rankOne = true }),
        spell("Hellfire", { rankOne = true }),
    },
}
A.combatRows = { affliction = { 7, 7 }, demonology = { 7, 7 }, destruction = { 7, 3 } }

A.control = {
    spell("Fear", { rankOne = true }), spell("Death Coil", { rule = "panic" }), spell("Banish", { rankOne = true }),
    spell("Drain Mana", { rankOne = true }), spell("Curse of Tongues", { rankOne = true }),
    spell("Curse of Weakness", { rankOne = true }), spell("Curse of Recklessness", { rankOne = true }),
    spell("Healthstone", { special = "conjured_item", itemKind = "healthstone", rule = "healthstone" }),
    spell("Soulstone", { special = "conjured_item", itemKind = "soulstone" }),
    spell("Health Funnel", { rankOne = true }),
}
A.controlRows = { 7, 7 }

A.utility = {
    spell("Demon Armor", { target = "self", rule = "armor" }),
    spell("Demon Skin", { target = "self", rule = "armor", hideIfKnown = "Demon Armor" }),
    spell("Detect Greater Invisibility", { target = "friendly" }),
    spell("Detect Invisibility", { target = "friendly", hideIfKnown = "Detect Greater Invisibility" }),
    spell("Detect Lesser Invisibility", { target = "friendly", hideIfKnown = "Detect Invisibility" }),
    spell("Unending Breath", { target = "friendly" }), spell("Eye of Kilrogg"), spell("Ritual of Summoning", { shard = true }),
    spell("Ritual of Doom", { shard = true }), spell("Summon Imp"), spell("Summon Voidwalker", { shard = true }),
    spell("Summon Succubus", { shard = true }), spell("Summon Felhunter", { shard = true }), spell("Summon Felsteed"),
    spell("Summon Dreadsteed"), spell("Create Healthstone", { special = "create_item", itemKind = "healthstone", shard = true }),
    spell("Create Soulstone", { special = "create_item", itemKind = "soulstone", shard = true }),
    spell("Create Firestone", { special = "create_item", itemKind = "firestone", shard = true }),
    spell("Create Spellstone", { special = "create_item", itemKind = "spellstone", shard = true }),
}

A.racials = {
    Human = { "Perception" }, Gnome = { "Escape Artist" }, Orc = { "Blood Fury" },
    Scourge = { "Will of the Forsaken", "Cannibalize" },
}

A.items = {
    healthstone = {
        { spell = "Create Healthstone (Major)", rank = 5, item = "Major Healthstone", itemID = 19013 },
        { spell = "Create Healthstone (Major)", rank = 5, item = "Major Healthstone", itemID = 19012 },
        { spell = "Create Healthstone (Major)", rank = 5, item = "Major Healthstone", itemID = 9421 },
        { spell = "Create Healthstone (Greater)", rank = 4, item = "Greater Healthstone", itemID = 19011 },
        { spell = "Create Healthstone (Greater)", rank = 4, item = "Greater Healthstone", itemID = 19010 },
        { spell = "Create Healthstone (Greater)", rank = 4, item = "Greater Healthstone", itemID = 5510 },
        { spell = "Create Healthstone", rank = 3, item = "Healthstone", itemID = 19009 },
        { spell = "Create Healthstone", rank = 3, item = "Healthstone", itemID = 19008 },
        { spell = "Create Healthstone", rank = 3, item = "Healthstone", itemID = 5509 },
        { spell = "Create Healthstone (Lesser)", rank = 2, item = "Lesser Healthstone", itemID = 19007 },
        { spell = "Create Healthstone (Lesser)", rank = 2, item = "Lesser Healthstone", itemID = 19006 },
        { spell = "Create Healthstone (Lesser)", rank = 2, item = "Lesser Healthstone", itemID = 5511 },
        { spell = "Create Healthstone (Minor)", rank = 1, item = "Minor Healthstone", itemID = 19005 },
        { spell = "Create Healthstone (Minor)", rank = 1, item = "Minor Healthstone", itemID = 19004 },
        { spell = "Create Healthstone (Minor)", rank = 1, item = "Minor Healthstone", itemID = 5512 },
    },
    soulstone = {
        { spell = "Create Soulstone (Major)", rank = 5, item = "Major Soulstone", itemID = 16896 },
        { spell = "Create Soulstone (Greater)", rank = 4, item = "Greater Soulstone", itemID = 16895 },
        { spell = "Create Soulstone", rank = 3, item = "Soulstone", itemID = 16893 },
        { spell = "Create Soulstone (Lesser)", rank = 2, item = "Lesser Soulstone", itemID = 16892 },
        { spell = "Create Soulstone (Minor)", rank = 1, item = "Minor Soulstone", itemID = 5232 },
    },
    firestone = {
        { spell = "Create Firestone (Major)", rank = 4, item = "Major Firestone", itemID = 13701 },
        { spell = "Create Firestone (Greater)", rank = 3, item = "Greater Firestone", itemID = 13700 },
        { spell = "Create Firestone", rank = 2, item = "Firestone", itemID = 13699 },
        { spell = "Create Firestone (Lesser)", rank = 1, item = "Lesser Firestone", itemID = 1254 },
    },
    spellstone = {
        { spell = "Create Spellstone (Major)", rank = 3, item = "Major Spellstone", itemID = 13604 },
        { spell = "Create Spellstone (Greater)", rank = 2, item = "Greater Spellstone", itemID = 13603 },
        { spell = "Create Spellstone", rank = 1, item = "Spellstone", itemID = 5522 },
    },
}

function A:List(mode) return self.combat[mode] or self.combat.affliction end
function A:CombatMap(mode, include) return self:SlotMap(self:List(mode), self.combatRows[mode], include) end
function A:SlotMap(list, rows, include)
    rows = rows or { 7, 7 }; local slots, dataIndex = {}, 1
    for rowIndex, rowSize in ipairs(rows) do
        local slotIndex = (rowIndex - 1) * self.COLUMNS + 1
        for index = dataIndex, dataIndex + rowSize - 1 do
            local ability = list[index]
            if ability and (not include or include(ability)) then slots[slotIndex] = ability; slotIndex = slotIndex + 1 end
        end
        dataIndex = dataIndex + rowSize
    end
    return slots
end
function A:UtilityList() return self.utility end
function A:UtilityMap(list) local slots = {}; for index, ability in ipairs(list) do slots[index] = ability end; return slots end

function A:Item(kind, needItem)
    local entries = self.items[kind] or {}; if #entries == 0 then return nil end
    if needItem then
        for _, entry in ipairs(entries) do if GetItemCount(entry.itemID) > 0 then return entry end end
        return nil
    end
    -- Classic Era names each rank as its own spell, e.g. "Create Healthstone (Minor)"; entries run highest first.
    for _, entry in ipairs(entries) do if GetSpellInfo(entry.spell) then return entry end end
    return nil
end
function A:IsAvailable(ability)
    if not ability then return false end
    if ability.special == "conjured_item" or ability.special == "create_item" then return self:Item(ability.itemKind, false) ~= nil end
    if ability.hideIfKnown and GetSpellInfo(ability.hideIfKnown) then return false end
    return GetSpellInfo(ability.name) ~= nil
end
function A:ActiveSpell(ability)
    if not ability then return nil end
    if ability.special == "conjured_item" then
        local entry = self:Item(ability.itemKind, true) or self:Item(ability.itemKind, false)
        return entry and entry.spell or nil
    end
    if ability.special == "create_item" then local entry = self:Item(ability.itemKind, false); return entry and entry.spell or nil end
    return ability.name
end
local function spellInfoWithRank(info)
    local rank, spellID = info[2], info[7]
    if (not rank or rank == "") and spellID then
        if GetSpellSubtext then rank = GetSpellSubtext(spellID)
        elseif C_Spell and C_Spell.GetSpellSubtext then rank = C_Spell.GetSpellSubtext(spellID) end
        if (not rank or rank == "") and GetSpellRank then rank = GetSpellRank(spellID) end
    end
    return info[1], rank, info[3], info[4], info[5], info[6], spellID
end
function A:SpellInfo(ability, controlHeld)
    local name = self:ActiveSpell(ability); if not name then return nil end
    if controlHeld and ability.rankOne then
        local info = { GetSpellInfo(name .. "(Rank 1)") }; if info[1] then return spellInfoWithRank(info) end
    end
    return spellInfoWithRank({ GetSpellInfo(name) })
end
function A:ItemCount(ability)
    local entry = ability and self:Item(ability.itemKind, true)
    return entry and GetItemCount(entry.itemID) or 0
end
