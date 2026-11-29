# Native Baganator skin investigation

Requested display name: EllesmereUI. Separate experimental branch from published
main; no current skin selection, profiles, inventory logic or runtime modified.

Verified historical author example:
[TheMouseNest/Baganator-Example-Skin](https://github.com/TheMouseNest/Baganator-Example-Skin/tree/ffca5cb4e20a499a79127eef008e8daff9b7515d),
2024-08-12. Its documented public APIs are
`Baganator.API.Skins.RegisterListener(callback)` and
`Baganator.API.Skins.GetAllFrames()`. It dispatches region types and tags,
including item buttons, frames, search inputs, tabs, categories and scrollbars.
That example does **not** register a selectable skin or document restoration.

A historical 2024 fork still exposes the same listener architecture. It is not
proof of the current Retail or Forever distribution, registration schema or
switching lifecycle. Do not implement against it as if it were current.

The original plusmouse/Baganator public repository and TheMouseNest/Baganator
are unavailable via the GitHub API. The curseforge-mirror repository returns
HTTP 451 referring to a takedown of proprietary redistributed packages.
Do not use that blocked mirror as the source or copy its releases.
The author-distributed CurseForge package is the preferred source; cloud-only
metadata inspection is attempted in a read-only, secret-free Actions job.
No upstream code is executed, bundled or emitted wholesale into logs.

Implementation gate: verify current supported external native-dropdown
registration, provider availability, selection persistence, initialization,
per-region lifecycle, restoration/reload behavior, and Retail/Forever versions.
A listener that runs after every selected native skin is an overlay and does not
meet this task. Do not append private skin tables, rewrite built-ins, force skin
settings, retain recycled buttons or add global inventory hooks to approximate
native registration.

Pending exact client/version source verification. No runtime test ZIP represents
an implemented Baganator provider yet. No merge/tag/publication.
