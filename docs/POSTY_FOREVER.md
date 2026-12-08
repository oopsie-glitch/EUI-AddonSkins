# Posty Forever skin (in-game acceptance pending)

## Source and ownership

Target: Posty (Forever) **1.0.15**, interface **16001**, CurseForge file **9847401**, by Daeler (Postal authors credited upstream).
Source: https://www.curseforge.com/wow/addons/posty-forever/files/9847401
Archive SHA-256: `86069de0bdc4ab30ab711f50ea4c839042b58749cc9e65c5510cd3e8eb7bd54c`.

The public EfkaBz/Posty-Forever snapshot `b47e356986d738feaf5a13158ac6b14705599da9` identifies itself as 1.0.14. CI compared the actual release: core/private-dropdown construction and the other modules match; 1.0.15 adds inline class coloring in BlackBook and QuickRecipients. Those strings and native icons are preserved. Source and artwork are All Rights Reserved: neither is redistributed. CI stages the verified archive in ephemeral storage, executes only its private-dropdown implementation in an isolated, secret-free mocked client, and checks the other relevant constructor contracts.

Posty augments the native mailbox; it has no independent main mail window. Its own UI consists of module/OpenAll/BlackBook menu buttons, OpenAll and Select batch actions, seven inbox checks, Forward, seventeen Forever QuickAttach icons, dynamic QuickRecipients, CarbonCopy and expiry-action icons, private PostyDDList menus and an About/Copy window.

## Cosmetic responsibility

| Component | Implementation |
| --- | --- |
| Buttons, icons and menu arrows | Public Button/PageButton via CreateSoftSkin; icon keep-lists; native geometry and actions unchanged |
| Inbox checks | Public Checkbox; compact accent artwork inside the existing native click target |
| Recipient popout | Public Panel using current EUI theme, with native class-colored names and icons |
| Posty-only dropdowns | Public Panel container, reused native highlight/check/uncheck regions; no row boxes, replacement menu, visibility or callback changes |
| About/Copy | Public Shell without a top stripe, native edit/copy behavior, close and scrollbar helpers |
| Typography | Entirely native: Posty owns all text, fonts, sizes, colours and processing states; no EUI state-label helper or text-builder hook |

Private menus are built by PostyDDM_Toggle -> initialize -> AddButton -> Layout -> Show. One addon-specific post-hook styles the completed active level. Posty's AddButton and Layout own all text and width measurement; no text-builder hook or font override is installed. Rows reuse native check visibility and native hover behavior; a row click repairs only the check artwork reset by native UpdateCheck. Current active rows alone are visited. Nested menu anchors, dismissal, radio values and callbacks remain native.

Completed module OnEnable paths discover a fixed set of verified owned controls. QR.Refresh inspects only its direct recipient pool after native entries are assigned. CarbonCopy and About have narrow first-construction hooks. No mail data/update/processing paths, global frame constructors, mailbox layout, shared dropdowns or OnUpdate handlers are hooked.

Theme refresh uses a generation cache; warm discovery does not repaint known controls. One combat-recovery listener coalesces pending cosmetic work. The normal loader handles addon/API arrival and enable gating. Retail never activates the adapter. Turning an active skin off follows the existing reload-bound EUI convention.

## Deliberate native boundaries

- Blizzard MailFrame, InboxFrame, SendMailFrame, attachments, recipient input/autocomplete, shared GameTooltip and StaticPopup confirmations remain native.
- Express uses native attachment slots/tooltips and business logic rather than constructing a separate panel.
- About can borrow ChatterCopyFrame: that foreign window is deliberately left native.
- Module settings/profiles/languages and recipient selection use Posty's private menus, styled without changing their actions.
- No automatic mail actions, profile writes, attachment/gold manipulation or upstream changes.

## Validation and acceptance

Run `python3 scripts/package.py` for the complete suite, or source validation with `python3 scripts/inspect_posty.py` then `POSTY_SOURCE=/tmp/posty-source python3 scripts/package.py`. `POSTY_BENCH=1 POSTY_SOURCE=/tmp/posty-source python3 scripts/benchmark_posty.py` runs five fresh-state trials. Timings and retained heap are hosted Lua fixtures, not WoW CPU, rendering, FPS or taint proof. Regression coverage checks dynamic ownership, action returns, geometry, semantic text/icons, private menu interaction, combat recovery, disabled/Retail gates and 2,000 theme cycles without object/hook growth.

In WoW Forever with Posty 1.0.15:
1. Open/reopen the mailbox and reload; enable/disable every Posty module through its menu.
2. Test nested filters, BlackBook/QuickRecipients, checkbox/radio and disabled states, selection, Escape and outside dismissal.
3. Check batch actions, forwarding, copy, QuickAttach and recipient icons. Use controlled test mail for sending, gold and confirmation behavior.
4. Check class-colored names, tooltips and native autocomplete; verify other mailbox addons stay unaffected.
5. Change theme/accent, opacity and UI scale; test combat entry/recovery and disabling the skin with reload.
6. Review screenshots, Lua errors and taint logging before approval. No live validation is claimed.

## Native text ownership correction

The published 1.6.9 adapter changed fonts on owned action buttons, checkbox
labels, recipients, the About edit box and private menu entries. It also opted
action buttons into EUI StateButtonLabel, which writes white/gray text at setup
and on native enable/disable transitions. These writes compete with Posty's
native text-state colours during bulk mail processing. The report establishes
the ownership conflict; hosted fixtures cannot visually prove every reported
flicker comes from it.

Remove the local Font helper/callers, StateButtonLabel opt-in, and private
PostyDDM_AddButton text hook. Keep every other cosmetic function and lifecycle.
Public EUI Button/Shell/Panel/Checkbox primitives retain native text; the optional
StateButtonLabel helper is intentionally not invoked. No replacement colours,
font snapshots/restoration, settings migration, timers or new hooks are added.

An isolated regression models repeated native processing enable/disable colours
and font customization; source CI runs EUI's actual state-label helper to
demonstrate the published override. Private Posty 1.0.15 dropdown tests keep
native menu fonts/measurements, class strings and actions. Theme and ordinary
refreshes must not write font tuples or text colours. Surfaces/checkmarks/icons
continue following EUI themes. Mail body, status text, native semantic colours
and user text preferences are Posty's responsibility.

Install the test ZIP then /reload to discard the previous session's hooks.
Check Open All/batch selection with safe test mail, status/button colours,
disabled/enabled states, private menus, recipients, About/Copy and theme changes.
Actual mail processing, rendering and taint need WoW Forever verification.
