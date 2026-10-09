# HelloWarlock

HelloWarlock is a lean, opinionated Warlock ability manager for World of Warcraft Classic Era. It follows the interaction model of HelloMage: compact secure action panels, automatic spell discovery while leveling, built-in bindings, a cast bar, and lightweight combat suggestions.

## Features

- Affliction, Demonology, and Destruction layouts, selected automatically from talent points or manually from the header toggle.
- Two-row combat and control panels that compact around unlearned spells and talents.
- Attached utility panel for armor, summons, rituals, mounts, and conjured stones.
- Integrated ten-slot pet action row with cooldown, active-action, autocast, binding, and interrupt indicators.
- Adaptive Healthstone and Soulstone buttons: use the best carried stone, or create one when none is carried.
- Soul Shard counts on shard-consuming actions.
- Suggestions for DoT refreshes, Drain Soul, Life Tap, Healthstone, pet interrupts, armor, and execute tools.
- Ctrl casts Rank 1 for supported spells unless that chord already belongs to a WoW binding, such as the default pet controls.
- Optional cast bar and HelloUI class-bar integration.

## Commands

- `/hwl config` — open settings
- `/hwl bars [on|off]` and `/hwl utility [on|off]`
- `/hwl castbar [on|off]`
- `/hwl pos [lock|unlock|reset]`
- `/hwl keys [clear|reset]`
- `/hwl spec <affliction|demonology|destruction>`
- `/hwl reset` — reset saved settings and reload

## Development

Run `luacheck .` and `lua Tests/test_logic.lua`. In-client smoke testing is still required for protected combat behavior, pet spell availability, and Classic Era API differences.
