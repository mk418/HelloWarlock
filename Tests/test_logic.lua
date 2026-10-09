local state = {
    talents = { 0, 0, 0 }, known = {}, mana = 100, health = 100, targetHealth = 100,
    buffs = {}, debuffs = {}, casting = false, inCombat = false, grouped = false,
    wand = true, items = {}, ranks = {}, now = 100,
}

Enum = { PowerType = { Mana = 0 } }
C_Spell = {}; C_UnitAuras = {}
local spellIDs, spellNames, spellRanks, nextID = {}, {}, {}, 1000
local function auraEntries(unit) return unit == "player" and state.buffs or state.debuffs end
function C_UnitAuras.GetAuraDataByIndex(unit, index) return auraEntries(unit)[index] end
function GetSpellInfo(query)
    local name, rank = query:match("^(.-)%((Rank %d+)%)$"); name, rank = name or query, rank or state.ranks[name or query]
    if not state.known[name] then return nil end
    local key = rank and (name .. "(" .. rank .. ")") or name
    if not spellIDs[key] then nextID = nextID + 1; spellIDs[key], spellNames[nextID] = nextID, name end
    spellRanks[spellIDs[key]] = rank
    return name, nil, "icon-" .. name, nil, nil, nil, spellIDs[key]
end
function GetSpellSubtext(id) return spellRanks[id] end
function GetSpellPowerCost(id)
    if spellNames[id] == "Shoot" then return {} end
    return { { type = 0, cost = 20 } }
end
function GetSpellCooldown() return 0, 0 end
function GetTalentTabInfo(index) return "Tree", nil, state.talents[index] end
function UnitPower() return state.mana end
function UnitPowerMax() return 100 end
function UnitExists(unit) return unit == "target" end
function UnitIsDead() return false end
function UnitCanAttack() return true end
function UnitHealth(unit) return unit == "player" and state.health or state.targetHealth end
function UnitHealthMax() return 100 end
function UnitCastingInfo(unit) if unit == "target" and state.casting then return "Heal", nil, nil, 0, 1000, nil, nil, false end end
function UnitChannelInfo() end
function UnitAffectingCombat() return state.inCombat end
function InCombatLockdown() return state.inCombat end
function IsInGroup() return state.grouped end
function IsInRaid() return false end
function GetInventoryItemLink(_, slot) if slot == 18 and state.wand then return "item:1" end end
function GetItemCount(id) return state.items[id] or 0 end
function GetItemInfoInstant(id) return id, nil, nil, nil, "item-icon-" .. id end
function GetTime() return state.now end
function UnitBuff() end
function UnitDebuff() end

local ns = { eventHandlers = {} }
function ns:On(event, handler)
    self.eventHandlers[event] = self.eventHandlers[event] or {}; self.eventHandlers[event][#self.eventHandlers[event] + 1] = handler
end
assert(loadfile("Abilities.lua"))("HelloWarlock", ns)
assert(loadfile("Macros.lua"))("HelloWarlock", ns)
HelloWarlockCharDB = {}
assert(loadfile("SpecIndicator.lua"))("HelloWarlock", ns)
assert(loadfile("Helper.lua"))("HelloWarlock", ns)
assert(loadfile("Mana.lua"))("HelloWarlock", ns)

local function expect(value, message) if not value then error(message, 2) end end
local function learn(...)
    state.known = {}; for index = 1, select("#", ...) do state.known[select(index, ...)] = true end
end
local function aura(name, remaining)
    return { name = name, duration = 30, expirationTime = state.now + (remaining or 30) }
end
local function contains(list, name)
    for _, ability in ipairs(list) do if ability.name == name then return true end end
end

state.talents = { 0, 0, 0 }; expect(ns.SpecIndicator:Detect() == "affliction", "zero talents should default Affliction")
state.talents = { 5, 25, 10 }; expect(ns.SpecIndicator:Detect() == "demonology", "highest talent tree should select Demonology")
state.talents = { 5, 10, 25 }; expect(ns.SpecIndicator:Detect() == "destruction", "highest talent tree should select Destruction")
expect(ns.SpecIndicator:Select("affliction") and ns.SpecIndicator:Next("affliction") == "demonology", "manual modes should persist and cycle")

learn("Shoot", "Shadow Bolt", "Corruption", "Curse of Agony", "Siphon Life", "Drain Life", "Drain Soul",
    "Life Tap", "Immolate", "Searing Pain", "Shadowburn", "Conflagrate", "Soul Fire", "Rain of Fire", "Hellfire")
local affliction = ns.Abilities:CombatMap("affliction", function(ability) return state.known[ability.name] end)
local destruction = ns.Abilities:CombatMap("destruction", function(ability) return state.known[ability.name] end)
expect(affliction[1].name == "Shoot" and affliction[2].name == "Immolate", "Affliction should keep wand beside its opener")
expect(affliction[3].name == "Corruption" and affliction[4].name == "Curse of Agony", "Affliction should expose its opener in order")
expect(destruction[3].name == "Immolate" and destruction[5].name == "Shadowburn", "Destruction should expose fire setup and execute")
expect(affliction[8].name == "Siphon Life", "Affliction talents should begin the second row")
expect(contains(ns.Abilities:List("demonology"), "Soul Link") and contains(ns.Abilities:List("destruction"), "Conflagrate"),
    "talent-defining spells should remain on their mode pages")
expect(contains(ns.Abilities.control, "Health Funnel"), "Health Funnel should appear on the control panel")
for _, name in ipairs({ "Spell Lock", "Devour Magic", "Seduction", "Sacrifice", "Consume Shadows" }) do
    expect(not contains(ns.Abilities.control, name), name .. " should only appear on the dedicated pet bar")
end

expect(ns.Macros:For({ name = "Fear", rankOne = true }) ==
    "#showtooltip Fear\n/cast [mod:ctrl] Fear(Rank 1); Fear", "Ctrl should cast Rank 1")
expect(ns.Macros:For({ name = "Immolate", rankOne = true, petAttack = true }) ==
    "#showtooltip Immolate\n/petattack [harm,nodead]\n/cast [mod:ctrl] Immolate(Rank 1); Immolate",
    "Immolate should send the pet while preserving the Rank 1 shortcut")
for _, mode in ipairs({ "affliction", "demonology", "destruction" }) do
    expect(ns.Macros:For(ns.Abilities:List(mode)[1]) == "#showtooltip Shoot\n/petattack [harm,nodead]\n/cast Shoot",
        "Shoot should send the pet in " .. mode)
end
expect(ns.Macros:For({ name = "Demon Armor", target = "self" }) ==
    "#showtooltip Demon Armor\n/cast [@player] Demon Armor", "self buffs should target the player")
learn("Create Healthstone (Minor)", "Create Healthstone (Lesser)")
local createHealthstone = { name = "Create Healthstone", special = "create_item", itemKind = "healthstone" }
expect(ns.Abilities:IsAvailable(createHealthstone), "ranked Create Healthstone spells should show the create button")
expect(ns.Macros:For(createHealthstone) == "#showtooltip Create Healthstone (Lesser)\n/cast Create Healthstone (Lesser)",
    "create button should cast the highest known rank")
learn("Create Healthstone (Major)"); state.items[9421] = 1
local healthstone = { name = "Healthstone", special = "conjured_item", itemKind = "healthstone" }
expect(ns.Abilities:Item("healthstone", true).itemID == 9421, "highest carried Healthstone should be selected")
expect(ns.Macros:For(healthstone) == "#showtooltip item:9421\n/use item:9421", "adaptive stone button should use a carried item")
state.items[9421] = 0
expect(ns.Macros:For(healthstone) == "#showtooltip Create Healthstone (Major)\n/cast Create Healthstone (Major)", "missing stone should be created")

learn("Shadow Bolt", "Corruption", "Curse of Agony", "Siphon Life", "Drain Soul", "Immolate", "Conflagrate",
    "Life Tap", "Demon Armor", "Demon Skin", "Create Healthstone (Major)", "Spell Lock", "Shadowburn", "Shoot")
state.buffs, state.debuffs, state.mana, state.health, state.targetHealth = {}, {}, 100, 100, 100
local result = ns.Helper:Compute("affliction")
expect(result["Demon Armor"] and result.Immolate and result.Immolate.optimal, "missing armor and Immolate should be highlighted")
state.buffs = { aura("Demon Armor") }; state.debuffs = { aura("Immolate") }
result = ns.Helper:Compute("affliction"); expect(result.Corruption and result.Corruption.optimal, "Corruption should follow Immolate")
state.debuffs = { aura("Immolate"), aura("Corruption") }
result = ns.Helper:Compute("affliction"); expect(result["Curse of Agony"] and result["Curse of Agony"].optimal, "Curse of Agony should complete the opener")
state.debuffs = { aura("Immolate"), aura("Corruption"), aura("Curse of Agony") }
result = ns.Helper:Compute("affliction"); expect(result.Shoot and result.Shoot.optimal, "solo Affliction should wand after applying its opener")
state.debuffs = {}; result = ns.Helper:Compute("destruction")
expect(result.Immolate and result.Immolate.optimal, "Destruction should open with Immolate")
state.debuffs = { aura("Immolate") }; result = ns.Helper:Compute("destruction")
expect(result.Conflagrate and result.Conflagrate.optimal, "Conflagrate should follow Immolate")
state.targetHealth, state.debuffs = 20, {}
result = ns.Helper:Compute("affliction")
expect(result["Drain Soul"] and result["Drain Soul"].optimal,
    "Drain Soul should take priority over missing DoTs when the target is close to death")
state.targetHealth = 8; result = ns.Helper:Compute("destruction")
expect(result["Drain Soul"] and result["Drain Soul"].optimal,
    "Drain Soul should take priority over wanding for low-health targets in every spec")
state.targetHealth, state.mana, state.health = 100, 20, 80; result = ns.Helper:Compute("affliction")
expect(result["Life Tap"] and result["Life Tap"].independent, "safe low-mana windows should suggest Life Tap")
state.mana, state.health, state.items[9421] = 100, 30, 1; result = ns.Helper:Compute("affliction")
expect(result.Healthstone and result.Healthstone.independent, "low health should suggest a carried Healthstone")
state.health, state.casting = 100, true; result = ns.Helper:Compute("affliction")
expect(result["Spell Lock"] and result["Spell Lock"].independent, "pet interrupt should react to target casts")

state.now = 200; ns.Mana.lastSpend = 0
local shadowBoltID = select(7, GetSpellInfo("Shadow Bolt")); expect(ns.Mana:RecordSpell(shadowBoltID), "mana spells should start the five-second rule")
state.now = 202; expect(ns.Mana:RuleRemaining() == 3, "five-second rule countdown should track mana spend")

print("HelloWarlock logic tests passed")
