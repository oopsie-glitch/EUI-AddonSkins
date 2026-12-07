# Upstream update compatibility audit

Audit baseline: PR #114 `f543129469663523f6a2f4be9c4e346529b44472`; main `5648e521a89d4715128aaf7fa3c7427790203b5e` (v1.6.9). Scope: all 51 catalogued skin factories, DetailsNative.lua and shared loader/settings/widget helpers. This is a complete static inventory of this repository's guards, not certification of every upstream addon release or live Retail/Forever execution.

## Findings and classification

| Restriction or version-like value | Classification | Decision / evidence |
|---|---|---|
| SPF GetAddOnMetadata Version exactly v1.51.4 / 1.51.4 | Replaceable | Removed. Both actual released panels are identical; source/ownership/capability checks replace the number gate. |
| SPF and Posty GetBuildInfo interface 16000..19999 | Necessary client boundary | Keep. These adapters target the Forever client and its UI contracts, not arbitrary addon patch releases. Retail must remain inactive for these modules. |
| AtlasLoot displayed Classic frame and !Nav.active | Necessary mode/ownership boundary | Keep. Forever Bronze/Atlas Nav are excluded; pending SavedVariables selections are not an active-mode indicator. |
| DBM iconScaleVersion ~= 2 | Necessary internal schema migration | Keep. EUI icon-scale settings schema, not a DBM version restriction. |
| LibStub Ace*-3.0, LibSharedMedia-3.0, LibMVC-1.0, LibAHTab-1-0, LibSFDropDown-1.5, Myslot-5.0, Sushi-3.2, CustomTutorials-2.1 | Necessary API identities | Keep. Major library names identify callable contracts, not exact addon release numbers. Optional missing libraries skip their components. |
| Details Version metadata in native registration diagnostics; definition.version | Not a restriction | No registration allowlist. Preserve collision, media, native API and combat guards. |
| Loader client/addon versions and ns.VERSION | Not a restriction | Diagnostics / our package metadata. No upstream release allowlist. |
| DecorVendor ADDON_NAME and owner-scoped Ace application IDs | Necessary identity/ownership guards | Keep; same-named foreign/shared frames must not be styled by accident. |
| Other addon minimum / maximum / exact release allowlists | None found | All runtime Lua files inspected. No additional confirmed numeric version-lock defect. |
| Unnecessary restriction class | None confirmed beyond replacing SPF gate | No speculative removal of safety guards or unrelated runtime changes. |

The supported-addon catalog and client TOCs identify addon/module identities and client availability. They are not upstream patch-version allowlists. Static texture/atlas names, field names and named-root assumptions remain source-dependent: type checks alone cannot prove lifecycle or semantic ownership. A future break in those contracts requires a focused source review; adding a version allowlist is not a substitute.

## Complete factory inventory

N = necessary identity/API/client/mode guard; R = replaceable version gate corrected here. Every other row has **no addon release-number restriction**.

| Module / source in EUIAddonSkins/Skins | Guard and compatibility boundary | Class |
|---|---|---|
| [AddonMrgl.lua](../EUIAddonSkins/Skins/AddonMrgl.lua) | AddonMgrAddonList normalInit/categoryInit; owned dropdown factory and frames. | N |
| [AllTheThings.lua](../EUIAddonSkins/Skins/AllTheThings.lua) | AllTheThings.Windows and owned windows; GetWindow coroutine deliberately excluded from secure hooks. | N |
| [Altoholic.lua](../EUIAddonSkins/Skins/Altoholic.lua) | Altoholic plus explicit owned roots/rows; optional LibMVC/Ace menus remain capability-guarded. | N |
| [AngrierWorldQuests.lua](../EUIAddonSkins/Skins/AngrierWorldQuests.lua) | AngrierWorldQuests namespace; owned dialogs and scoped AceGUI callbacks. | N |
| [Atlas.lua](../EUIAddonSkins/Skins/Atlas.lua) | Atlas namespace and owned roots; known artwork identities/geometry discriminate cosmetic regions. | N |
| [AtlasLootContinued.lua](../EUIAddonSkins/Skins/AtlasLootContinued.lua) | AtlasLoot.GUI plus displayed classic frame and absence of Nav.active. Keep the verified displayed-mode boundary. | N |
| [Attune.lua](../EUIAddonSkins/Skins/Attune.lua) | Attune namespace and owned windows; graph/content exclusions retained. | N |
| [Auctionator.lua](../EUIAddonSkins/Skins/Auctionator.lua) | Tabs.State; AuctionHouseFrame capability distinguishes clients; LibAHTab owner-scoped tab creation. | N |
| [BtWQuests.lua](../EUIAddonSkins/Skins/BtWQuests.lua) | BtWQuests and BtWQuestsFrame; owned window callbacks. | N |
| [BugSack.lua](../EUIAddonSkins/Skins/BugSack.lua) | BugSack namespace, owned window and explicit native tab references. | N |
| [CheapUpgrades.lua](../EUIAddonSkins/Skins/CheapUpgrades.lua) | CreateUI/AttachAHButton APIs; owned pages and LibAHTab lifecycle. | N |
| [CraftSim.lua](../EUIAddonSkins/Skins/CraftSim.lua) | CraftSimAPI.GetCraftSim; optional class constructors and native scrollbar shapes. | N |
| [DBM.lua](../EUIAddonSkins/Skins/DBM.lua) | DBM/DBM_GUI plus owned options frame; optional demo API and secret-safe widget checks. | N |
| [DecorVendor.lua](../EUIAddonSkins/Skins/DecorVendor.lua) | DVD.ADDON_NAME identity plus owned panels; identity protects against an unrelated DVD global. | N |
| [Details.lua](../EUIAddonSkins/Skins/Details.lua) | GetAllInstances and verified instance/plugin structures; native experimental skin registration separately capability-checked. | N |
| [ForeverCompanion.lua](../EUIAddonSkins/Skins/ForeverCompanion.lua) | ForeverCompanionAPI; owned roots and optional title controls. | N |
| [ForeverDungeonJournal.lua](../EUIAddonSkins/Skins/ForeverDungeonJournal.lua) | Namespace ToggleJournal API plus owned journal frames. | N |
| [Gargul.lua](../EUIAddonSkins/Skins/Gargul.lua) | Gargul.Interface; scoped owned frames and optional constructors. | N |
| [GTFO.lua](../EUIAddonSkins/Skins/GTFO.lua) | GTFO namespace; lazy config roots and stateful control checks. | N |
| [GuildRosterManager.lua](../EUIAddonSkins/Skins/GuildRosterManager.lua) | GRM_UI and GRM namespaces; owned windows and tabs. | N |
| [Guildy.lua](../EUIAddonSkins/Skins/Guildy.lua) | Owned Guildy roots and tab-parent/name checks. | N |
| [HandyNotes.lua](../EUIAddonSkins/Skins/HandyNotes.lua) | HandyNotes namespace; owner-scoped Ace app IDs and dialogs. | N |
| [HekiLight.lua](../EUIAddonSkins/Skins/HekiLight.lua) | HekiLightST namespace; owned main/settings controls. | N |
| [HomeBound.lua](../EUIAddonSkins/Skins/HomeBound.lua) | HB_MainFrame; owned controls and safe widget helpers. | N |
| [HuntersFieldGuide.lua](../EUIAddonSkins/Skins/HuntersFieldGuide.lua) | Guide.ShowExport API; native Forever/Classic visual capability branches. Existing main accent-history limitation is not a version gate; PR97 stays excluded. | N |
| [ItemRack.lua](../EUIAddonSkins/Skins/ItemRack.lua) | ItemRack namespace; owned windows, native icon and state references. | N |
| [ItemTree.lua](../EUIAddonSkins/Skins/ItemTree.lua) | ItemTree.Theme.colors; owned panels and theme lifecycle. | N |
| [KiwiFarm.lua](../EUIAddonSkins/Skins/KiwiFarm.lua) | KiwiFarm namespace; AceLocale API-major identity and owned options. | N |
| [LFGForever.lua](../EUIAddonSkins/Skins/LFGForever.lua) | LFGForever_ToggleWindow public entry point; owned controls, constructors and dynamic row lifecycles. | N |
| [LiteMount.lua](../EUIAddonSkins/Skins/LiteMount.lua) | LiteMountBasePanel; scoped owned settings. | N |
| [Myslot.lua](../EUIAddonSkins/Skins/Myslot.lua) | Myslot-5.0 library API identity; native app/window references. | N |
| [NovaInstanceTracker.lua](../EUIAddonSkins/Skins/NovaInstanceTracker.lua) | NIT namespace; owner-scoped Ace application IDs and owned windows. | N |
| [OneForAll.lua](../EUIAddonSkins/Skins/OneForAll.lua) | OneForAll.UI; excludes secure craft actions, defers owned cosmetics in combat. | N |
| [PallyPower.lua](../EUIAddonSkins/Skins/PallyPower.lua) | PallyPower namespace; scoped Ace options and owned frames. | N |
| [Pawn.lua](../EUIAddonSkins/Skins/Pawn.lua) | PawnUIFrame; owned control and tab capabilities. | N |
| [PostyForever.lua](../EUIAddonSkins/Skins/PostyForever.lua) | Forever client interface family plus PostyForever.IterateModules; owned module UI. | N |
| [PremadeGroupsFilter.lua](../EUIAddonSkins/Skins/PremadeGroupsFilter.lua) | PremadeGroupsFilter namespace and dialog; owned controls. | N |
| [QuestCompletist.lua](../EUIAddonSkins/Skins/QuestCompletist.lua) | qcQuestCompletistUI root and owned controls. | N |
| [Questie.lua](../EUIAddonSkins/Skins/Questie.lua) | Questie plus QuestieJourney module API; scoped option/dialog ownership. | N |
| [RareScanner.lua](../EUIAddonSkins/Skins/RareScanner.lua) | RARESCANNER_BUTTON or RSExplorerFrame; scoped addon-owned controls and Ace app IDs. | N |
| [RCLootCouncil.lua](../EUIAddonSkins/Skins/RCLootCouncil.lua) | UI.GetCreatedFramesOfType API; owner-scoped Ace options and frame pools. | N |
| [RXPGuides.lua](../EUIAddonSkins/Skins/RXPGuides.lua) | RXP.LoadActiveTheme API; scoped app IDs, theme/owned UI callbacks. | N |
| [Scrap.lua](../EUIAddonSkins/Skins/Scrap.lua) | Scrap namespace; optional Sushi-3.2 and CustomTutorials-2.1 API identities. | N |
| [ShortestPathForever.lua](../EUIAddonSkins/Skins/ShortestPathForever.lua) | Forever client family; replace exact 1.51.4 gate with verified parent, atlas, object methods and independent component structures. | R → N |
| [ShortestPathForeverCompass.lua](../EUIAddonSkins/Skins/ShortestPathForeverCompass.lua) | Forever client family; complete owned named compass and child contract; supported native settings/public API discovery; no numeric addon version restriction. Anonymous Direction Arrow remains native. | N |
| [ShortestPathForeverTracker.lua](../EUIAddonSkins/Skins/ShortestPathForeverTracker.lua) | Forever client family; public host Attach/IsAttached; exact SPF section and line template; owned header/viewport. No addon version restriction; incompatible tracker remains native. | N |
| [ShortestPathForeverUtilities.lua](../EUIAddonSkins/Skins/ShortestPathForeverUtilities.lua) | Forever client and owned, completed PortraitFrame/list structure; no addon metadata gates. Public slash completion plus bound owned-list refresh; optional incompatible controls remain native. | Necessary structural/ownership guards; append-only pools verified in pinned sources. |
| [Simulationcraft.lua](../EUIAddonSkins/Skins/Simulationcraft.lua) | AceAddon Simulationcraft and GetMainFrame API. | N |
| [Spy.lua](../EUIAddonSkins/Skins/Spy.lua) | Spy.CreateMainWindow API; owner-scoped Ace registry and dialogs. | N |
| [TalentLoadoutManager.lua](../EUIAddonSkins/Skins/TalentLoadoutManager.lua) | TalentLoadoutManager namespace; optional library APIs and owned roots. | N |
| [ThreatClassic2.lua](../EUIAddonSkins/Skins/ThreatClassic2.lua) | Owned ThreatClassic2 bar frame and scoped settings; capability-based options handling. | N |
| [TwitchEmotes.lua](../EUIAddonSkins/Skins/TwitchEmotes.lua) | EmoticonMiniMapDropDown owned entry point. | N |
| [WhatsTraining.lua](../EUIAddonSkins/Skins/WhatsTraining.lua) | WhatsTrainingFrame or native addon-loaded state; owned UI construction. | N |
| [WorldQuestsList.lua](../EUIAddonSkins/Skins/WorldQuestsList.lua) | WorldQuestList.UpdateList API and owned frames. | N |

## SPF evidence and runtime contract

- [1.51.4 release commit e21632b](https://github.com/cjber/shortest-path-forever/commit/e21632b6b49b11a9af7219be7c782bf7142ba6ff); prior source-shaped fixtures at a2300c706c89fae738bc8df55d082d620bead465 were verified against that exact packaged body.
- [1.51.5 release commit 776994e](https://github.com/cjber/shortest-path-forever/commit/776994e32e6f4b6a675af5eff6562ff627e45325), matching ForeverCore v1.17.8 at 9b00dd312003bd2cef967599e9f04bb7651a26af.
- Official ZIP SHA-256: 1.51.4 `dd6792a7c55b9cf53cb58107bca68fc93d482897cac921a8a6188263e9511efc`; 1.51.5 `5c91d6dc9cf2d2a1032c9ca051cda0364d3d41754b32615d4788ad6d800c6639`.
- UI/ServicesPanel.lua and UI/Art.lua, completed Refresh layout, append-only row pool and source fixtures are unchanged. Pins and hashes belong to reproducible tests, never runtime acceptance rules.
- 1.51.5 UI/Nearby.lua permits opening its own tab over a map already opened by the player in gamepad mode. It still refuses to open Blizzard's map itself in gamepad mode. The adapter does not open maps, manipulate gamepad focus, replace scripts or touch navigation.
- Required root: native frame ShortestPathForeverServicesPanel, direct parent QuestMapFrame, nonsecret/nonforbidden/nonprotected objects, one direct QuestLog-main-background texture. A name alone is insufficient.
- Optional search: unique owned EditBox with expected search regions. Unknown/ambiguous search retains native art; other compatible components still style.
- Optional scrollbar: owned Track/Thumb/Back/Forward with recognized native atlas families; unknown art stays native. Native controls/geometry/scripts remain unchanged.
- Optional dynamic list: unique owned scroll child/content/list structure; verified append-only pool. Only this structure receives the existing completed content:SetHeight post-hook. If it is ambiguous/missing, list/rows remain native; background/search/recognized scrollbar may still style.
- Optional ornament/header: unique known regions/structure only. A changed header does not disable a compatible list, and a changed list does not disable the surface.
- Row fields must have expected object kinds and direct row ownership. Unknown rows/foreign or protected child controls are skipped.
- Discovery remains bounded to the owned static subtree (48 nodes / depth 3), at existing activation/map-load/login/explicit-refresh boundaries. No new hook, event, recurring timer or navigation callback.
- If an optional component is unavailable at the discovery boundary, it can remain native for that session. There is no promise of automatic discovery for a future asynchronous constructor or same-count pool replacement; those lifecycle changes require source review. Rare late load paths can still require explicit /euiskins refresh. Cosmetic capability detection cannot certify a fundamentally changed lifecycle.
- Restoration and theme refresh remain weak-key, scoped and idempotent. No SavedVariables/profile migration, upstream modifications, new media or version bump.

## Verification and limits

Dedicated CI verifies both exact official release archives, executes the complete actual upstream ServicesPanel spec against each, and runs upstream 1.51.5 nearby_gamepad_spec.lua with its real source dependencies. Client/EUI frame behavior is simulated with pinned native/public helper bodies: these hosted tests are not live taint, secure-action, pixel-rendering or FPS verification.

Coverage includes future v99.0.0 with unchanged UI, root ownership/surface rejection, independent unknown search/scrollbar/list fallback, early/late/deferred/explicit/embedded loading, missing/disabled/Retail/protected/secret cases, combat recovery, native checkbox/input/scroll actions, pool reuse, 2,000 alternating theme changes and zero warm cosmetic rewrites. The prior PR head must fail the future-version regression.

Five fresh LuaJIT states per configuration, JIT disabled, compare native, approved pre-fix f543129 and corrected skin using identical fixtures and workloads. Both skinned configurations keep the full approved checkbox, chrome, restoration and action assertions enabled; the historical visual-assertion bypass is not used for this comparison. Results are reported in PR #114 and CI output; no host timing is an in-game performance claim. Full package validation covers Retail/Forever manifests and all existing registered suites; it does not prove all third-party combinations in a client.

In-game review: both SPF releases; existing approved appearance; first open and late map load; gamepad map closed/open behavior; checkboxes/search/scrolling; theme/opacity; reload/combat; missing optional components should retain native behavior. Keep unrelated draft PRs and upstream repositories unchanged.

Compass extension: the current catalog contains 53 factories. The historical audit baseline above is retained; the added compass uses capability and ownership checks, not release-number acceptance gates.
