# v1.7.0 final release verification

Approved original preparation: `5eebc7c6c5b4745ddd37be0414a201441a24519c`,
[PR #117](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/117).
It was prepared as 1.6.10, but never tagged or published. The user approved
final in-game review and explicitly authorized **1.7.0**, merge, tag and stable publication.

## Exact scope and content gate

The six approved PR heads, 40 preference fields, 39 controls, 9 actions and
54 registrations / 51 distinct addons remain as documented in the
[historical combined audit](RELEASE_1.6.10_AUDIT.md).
The [final source manifest](RELEASE_1.7.0_SOURCES.json) pins all 88 installable blobs.

Every installed byte must match the in-game-approved candidate, except exactly
four version declarations: Core and the three identical client TOCs, 1.6.10 → 1.7.0.
No Interface values, skin adapters, shared runtime helpers, settings/defaults,
visuals, navigation or performance behavior are changed. All six source heads
and the integration-specific SPF provider bindings remain intact.

The working branch remains #117's original release/1.6.10 branch. An unrelated
historical release/1.7.0 branch is deliberately not reused, reset or merged.
Historical preparation documents, candidate identifiers and comparisons stay truthful.
The unpublished 1.6.10 changelog entry is replaced by the final 1.7.0 entry;
the complete v1.6.9-and-earlier history and contributor credits are preserved.

## Final checks and publication

The renamed release QA workflow retains every approved combined source suite,
functional/negative regression, benchmark, settings/search/persistence check and
resource test. It adds syntax/credential preflight for publication. The release
checker independently compares the downloaded installation folder with the final commit.

The publisher runs only after successful main-branch Validate addon CI for
the explicit v1.7.0 release merge. It verifies PR #117, both merge parents,
whole-tree identity to the validated PR head, successful exact-head combined CI,
approved-candidate ancestry, immutable installed blobs and all package contents
before creating the annotated v1.7.0 tag. It never tags or publishes 1.6.10.

The GitHub connector cannot directly create release tags or upload release assets,
so the authorized publication uses a guarded Actions step. A draft GitHub
release is populated and its asset independently downloaded/verified before
stable publication. Public download and latest-stable metadata are checked again.
Existing matching assets are reused rather than overwritten or uploaded twice.
The final public ZIP SHA-256 and merge SHA are recorded in the publication artifact
and PR report; they differ from the original candidate after the version change.

GitHub-token tag pushes do not automatically start another Actions run.
The existing Wago workflow is therefore dispatched exactly once for the verified
tag, with its existing normal validation/packaging and no CurseForge upload
credentials. The existing CurseForge tag-only Auto-Packager remains the release
path; no duplicate manual upload is added.

## Existing accepted limitations

The LFG copper flash, certain first Farming Tour manual refresh paths, possible
Compass first-frame native appearance and native Direction Arrow remain.
RareScanner's startup rectangle is currently not reproducible, not confirmed fixed.
Current Core's native subscriber-frame allocations and the explicitly skipped
newest zero-total-object assertion remain documented in the original audit;
matched native/skinned attribution and historical mixed stress are retained.

Hosted timing/resource/guard tests do not certify live FPS or taint safety.
The user has approved final in-game review. Publication does not claim
additional client validation or new runtime fixes.
