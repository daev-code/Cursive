## [1.6.1-forever-alpha1-mod.1] - 2026-12-30

Changes from Cursive 1.6.1-forever-alpha1:

- Lists nearby enemies as the 1.12 version did: the target always, and only those in combat while you're fighting yourself.
- The "no visible enemies" text only shows while the window can be moved.

# Cursive 1.6.1-forever-alpha1

Target: WoW Forever 1.60.1 (Interface 16001, camelot). This is an independent native adaptation of the uploaded Cursive 1.6 OEVG fork, not the similarly named third-party Cursive Forever project.

## Install
Exit the client. Back up or remove any existing `Interface/AddOns/Cursive` folder, then extract the ZIP into `Interface/AddOns/`. Enable Cursive in the addon list. No Nampower, SuperWoW, ClassicAPI or Ace2 installation is needed. The supplied 1.6 ZIP did not contain its referenced libraries, spell definitions, media or tests; this port does not rely on those missing files.

## Implemented
- Native AuraContainer-based harmful aura icons, expiration text and stack counts. The default filter displays player/pet effects; an option includes other casters. Optional spell-ID allowlist accepts numeric spell IDs (include all relevant ranks). A blank list displays the usual harmful aura group.
- Visible enemy rows using target, focus, pet target, and active nameplate unit tokens. Deduplication uses readable identity only; restricted identities may produce duplicates. Turn on enemy nameplates for multi-enemy tracking.
- Health bars, unit names, target outline, raid markers, optional elite decoration using built-in game textures, and optional flat health texture. Secret health/name values are passed to supported display widgets, never decoded or used for combat decisions.
- Movable tracker and native options panel, minimap button, click-through, row/column sizing, reverse row order, icon and timer sizing, health/bar appearance, ignore list and visibility filters.
- Per-character settings with best-effort migration of compatible direct or Default AceDB profile values. The previous database is retained under the existing saved variable; native settings are in its `forever` field.
- Session-only preview and a best-effort GCD bar (disabled by default; only renders a readable valid cooldown for spell 61304). Structural aura settings require /reload; other layout changes requested in combat are applied after combat.

## Commands
- `/cursive` or `/cur` — options
- `/cursive on`, `/cursive off` — enable or disable
- `/cursive lock`, `/cursive unlock` — movement
- `/cursive test on`, `/cursive test off` — sample rows
- `/cursive status` — diagnostics and reload state
- `/cursive resetpos` — restore default position
- `/cursive ignore NAME`, `/cursive unignore NAME`, `/cursive clearignore` — ignore list
- `/cursive help` — command list

## Differences and limitations
Forever's modern API does not expose the original Nampower GUID event stream or unrestricted combat log. Protected casting and automatic target selection are not portable. The old curse, multicurse, target and multitarget commands only print an explanation. This alpha has no secure click-casting, missing-debuff ghost slots, class-specific spell lists, resist/expiry sounds, shadow vulnerability flash, custom Turtle spell logic, Sacrifice bar, Classic menu skin, custom artwork or original Chinese locale UI. It does not retain off-screen enemies once all supported unit tokens disappear. Native aura availability, filtering, tooltip and timer behavior depend on client restrictions; hidden values are not interpreted as missing debuffs. Some enemy tokens may not be comparable, and some names/raid marks may not be readable. No attempt is made to bypass client restrictions.

## Verification
Both Lua files passed syntax checking using texluac. The included offline mock passed initialization, migration, filtering, identity deduplication, option state, reload staging, preview, secret identity handling and combat-deferred layout tests. The mock does not implement Blizzard's native widget engine or taint enforcement. Actual in-game operation is unverified. If icons fail to initialize, run `/cursive status` and enable `/console scriptErrors 1` before `/reload`; report the first Lua error and client build.

## References used for this adaptation
- https://github.com/ericosg/wow-forever-addons/blob/main/kb/research/secret-values-and-restrictions.md
- https://warcraft.wiki.gg/wiki/API_AuraContainer_AddAuraGroup
- https://warcraft.wiki.gg/wiki/API_AuraContainer_SetAuraGroupLayout
- https://github.com/oUF-wow/oUF/blob/master/elements/auras.lua

The original Cursive code license and attribution are retained in LICENSE.
