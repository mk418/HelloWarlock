# HelloWarlock design

HelloWarlock keeps the UI and secure-action architecture of HelloMage while making the underlying model Warlock-specific.

The combat cluster has three secure states—Affliction, Demonology, and Destruction—and can cycle states in combat without rewriting protected attributes. Each state owns a stable two-row spell map. Missing talents and unlearned ranks compact within their row.

The permanent control panel holds crowd control, curses, and adaptive stone actions. Pet abilities remain exclusively on the dedicated pet row. The attached utility panel holds armor, summons, rituals, mounts, and creation spells. Soul Shard counts are displayed directly on consumers.

The header is followed by a secure ten-slot pet row. It mirrors the current demon's action list, cooldowns, active state, autocast state, Blizzard pet bindings, and relevant recommendation glows while keeping clicks on protected `pet` actions. A secure `[@pet,exists]` visibility driver hides the row without a summoned demon, including during combat. HelloUI suppresses the stock pet bar while the HelloWarlock cluster is visible.

Suggestions are intentionally conservative. The addon highlights missing armor, emergency Healthstones, safe Life Tap windows, interrupt opportunities, expiring core DoTs, Drain Soul range, and spec finishers. It does not attempt to automate encounter-specific curse assignments, pet choice, threat management, or multidot target selection.
