# Posty dark-overlay investigation

## Status: unresolved; no speculative runtime correction

The reported Send Mail overlay has **not been reproduced or safely attributed**.
No screenshot was present in the request received by this chat. The user reports
the latest EllesmereUI, but has not confirmed whether the affected installation
is published v1.6.9 or PR #111's test build.

This follow-up changes tests, source inspection and documentation only.
PostyForever.lua remains byte-for-byte identical to PR #111's
a66ac806adb20537e510aec87e0e5939031f901d. Its native font, text and processing-state
color ownership correction is preserved. No unrelated runtime, shared helper,
TOC, settings, version or release change.

Do not describe this build as an overlay fix or the report as a verified cause.

## Verified sources

- Posty Forever 1.0.15 / Interface 16001, official archive:
  https://edge.forgecdn.net/files/9847/401/Posty_Foreverv1.0.15.zip
- Archive SHA-256:
  86069de0bdc4ab30ab711f50ea4c839042b58749cc9e65c5510cd3e8eb7bd54c.
- Current public EUI examined:
  2bf8113866f68e389788e45d0c4ab622a7a3b749; its TOC declares 10.0.7.
  This identifies the inspected source, not a confirmed installed commit.
- Current WindowEngine SHA-256:
  8437f0846d32154f85aa800b9e69523f5be24046b8157e71c49e5ecded2ffec6.
- PixelPerfect SHA-256:
  d7a2650e28fc3e97412afd9d744a31b7eb2465e783cc6788ad3c96d8e0ab5a4e.

The current button/border files are byte-identical to the inspected EUI files
in AtlasLoot PR #115. That does not establish an identical interaction with Posty.
Upstream files are staged only in ephemeral Actions storage, excluded from the
installation and not printed in full in logs.

## Ownership and discovery

| Component | Owner | Adapter operation / boundary |
| --- | --- | --- |
| MailFrame, SendMailFrame, InboxFrame and native send fields/actions | Blizzard | Not skinned by this adapter; Posty-owned descendants only |
| Postal_BlackBookButton and other Postal menu launchers | Posty | Public EUI PageButton, original action/geometry retained |
| Postal_DropDownMenu and PostyDDList level pool | Posty's private dropdown | Owner-gated panel/check/hover cosmetics after completed Toggle; explicit list.buttons, not shared dropdown scanning |
| Recipient rows, names and icons in the private menu | Posty | Native font/color/measurement, selection and scripts preserved |
| PostyQR_Frame / PostyQR_AddButton / direct rows with entry metadata | Posty QuickRecipients | Panel plus direct, parent-verified recipient controls following native Refresh |
| Postal_QuickAttachButton1–17 | Posty QuickAttach | Named owned buttons and original icons only |
| Open All / Select / Forward / CarbonCopy / return controls | Posty | Explicit owned references; no broad SendMail walk |
| Button fill/hover/border and added edge frames | EUI | Decoration, not Posty data or recipient rows |

EUI's actual Button/CompleteSetup/ApplyButton/ButtonBorder creates a border root
at control level +2. The PixelPerfect textured border uses a nested
BackdropTemplate at that same level. Its edge-only backdrop and old four-strip
borders are cosmetic descendants, not recipient controls. Panel and PageButton
also have their own bounded public decoration.

Unlike AtlasLoot's affected recursive visitor, Posty does not recursively style
these border subtrees. Recipients enumerates only the QuickRecipients container's
direct children and requires the known Add button or recipient entry metadata;
Menu uses Posty's explicit active row list. About only handles its known window
and direct buttons. Copying AtlasLoot's scan-exclusion wrapper here would add
machinery without a demonstrated offending scan.

No evidence currently establishes a duplicate fill, native-art suppression,
misordered recipient layer, or public EUI primitive failure as the live cause.
The candidates above are source ownership findings, not identifications of
particular rectangles in an unavailable screenshot.

## Source-backed checks

The extended fixture executes the current public EUI Button, CompleteSetup,
ApplyButton, ButtonBorder, Panel and PageButton functions. Client rendering,
PixelPerfect's documented edge subtree and backdrop internals are modeled.

Checks require:
- Raised EUI decoration is never passed back to Posty button/panel styling.
- No filled BACKGROUND is added inside the raised edge subtree.
- Native edge backdrops remain intact.
- Existing native geometry, icons, recipients, selection and private dropdown
  width calculation/actions remain intact.
- Exact Posty DropDown.lua handles menu opening, nested menus, checks, disabled
  entries, close/Escape/outside dismissal and borrowed/foreign ownership.
- Quick Recipients, Inbox actions, Quick Attach, module toggles and native
  processing-state colors remain covered by source-shaped fixtures.
- Native font/color writes from the skin stay zero on PR #111, including 1,000
  enable/disable processing cycles and theme/ordinary refreshes.
- Warm reopens/module cycles, 2,000 theme cycles, combat recovery, disabled and
  Retail gates remain covered.

The affected PR #111 baseline **passes** the new decoration-ownership assertions.
Therefore there is no reproduced baseline-fail/candidate-pass overlay regression,
and no claim of a runtime fix. The historical published-baseline failure for
POSTY_NATIVE_TEXT still reproduces; that is the separate existing text defect.

## Hosted performance and resources

Measurement run:
https://github.com/oopsie-glitch/EUI-AddonSkins/actions/runs/47693048383.

Five paired fresh hosted Lua 5.4 trials with the actual private dropdown and
current public EUI primitive functions. These compare published v1.6.9 with the
existing #111 native-text fix, **not an overlay before/after correction**.

| 1,000-cycle workload | Published v1.6.9 ms | PR #111 ms |
| --- | ---: | ---: |
| Mailbox reopen | 4.477 | 4.472 |
| Visible recipient refresh | 4.303 | 4.273 |
| Private menu open/close | 19.567 | 14.704 |
| Nested menus | 40.246 | 29.775 |
| Theme refresh | 66.914 | 39.308 |
| Native check clicks | 2.953 | 2.903 |

These medians include test/client adapters. They are not WoW FPS or rendering
latency. Do not treat tiny differences as meaningful improvements.

Warm workloads add zero frames, textures, FontStrings, hooks or event
registrations. Post-GC deltas are small fixture bookkeeping values (for example
+0.125 KiB per reopen workload, +0.250 KiB menu workload); no claim of zero
real-client retention is made. Hidden recipient refresh performs no hierarchy
walk or cosmetic write. No polling/OnUpdate/timer is added.

This investigation has **zero incremental runtime changes** versus a66ac806:
allocation paths, writes, subscriptions and runtime CPU behavior are unchanged.
The new source/test helpers are not packaged.

Full available regressions/package checks run in Actions. Existing unrelated
optional-source skips remain explicit: Spy SharedMedia and Details native
geometry/persistence. All relevant Posty source checks run.
The installable single-folder artifact is downloaded and verified against the
final commit. Hosted mocks cannot certify live taint, font metrics or rendering.

## Required next evidence and in-game checklist

Install the current PR #111 test package and /reload to clear old-session hooks.
Then provide the missing screenshot with Send Mail and the recipient dropdown
open, identifying the covered control. This establishes a known adapter baseline
while retaining the native-text fix.

Check:
1. Black Book dropdown, recipient choice, nested menus and dismissal.
2. Quick Recipients and Quick Attach icons/labels and native button hit areas.
3. Inbox actions, enabled/disabled states and native processing colors.
4. Theme/scale, reopening/reload, combat recovery and another addon's menu.

Do not send/delete mail or change gold/attachments merely to reproduce an artwork
problem. Actual mail operations were never executed in hosted fixtures.

Keep PR #111 draft and Posty incomplete pending reproduction and visual approval.
No merge, tag, version bump or publication.
