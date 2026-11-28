## [0.5.209] - 2026-11-27

### Added
- New skill `merit-optimize-tokens`: audit and cut a multi-agent fleet's token cost — counted baseline, zero-change analysis, scenario plans with token estimates, and a weekly measurement tracker. Full self-contained SKILL.md with references (token math + tracker template).

## [0.5.208] - 2026-09-22

### Fixed
- Hub: preserve the current V01 operator-tooling behavior in the launcher.

## [0.5.207] - 2026-09-16

### Fixed
- Exact-tag closeout after the receipt-only commit past `skills-v0.5.206`; Hub pin stayed aligned with VERSION.

### Docs
- Synced README, Hub README, CompatSet, law, and OSS bench template pins to `skills-v0.5.207`.

## [0.5.206] - 2026-09-16

### Fixed
- Aligned Hub Raw pin (`skillsPin` / launcher release) with VERSION so cold-start downloads the matching tagged tip.
- Prefer repository `scripts/vercel-v01.ps1` for Vercel link/deploy; block bare `npx vercel` on canonical DIRT.

### Docs
- Synced README, Hub README, CompatSet, and OSS bench template pins to `skills-v0.5.206`.
- Ignored local `test-results/` so closeout does not publish harness receipts.

## [0.5.205] - 2026-09-13

### Fixed
- Refreshed the public MERIT law blob for V01 runtime and terminology rules.

## [0.5.204] - 2026-09-08

### Docs
- Replaced cryptic Hub-only menu references in the student guide with the English action names and retained keys only as optional shortcuts.

## [0.5.203] - 2026-09-08

### Fixed
- Corrected the Hub README consumer IAR link to the canonical merit-demo repository URL.

## [0.5.202] - 2026-09-08

### Fixed
- Reworked the student and docs-root guides to the MERIT documentation standard with accurate public commands, persona flows, evidence, and ownership boundaries.

## [0.5.201] - 2026-09-08

### Fixed
- Aligned the standalone launcher, Hub payload, CompatSet, bench template, and public release references with the tagged release.

## [0.5.200] - 2026-09-08

### Added
- Added a plain-English student guide for the Hub and merit.ps1, with persona paths, evidence checks, and provider-profile guidance.
- Added a docs README and index so first-time readers can find the generic public workflow.

## [0.5.199] - 2026-09-08\n\n### Added\n- Added provider ecosystem profiles with v00 as the default and a guarded switch for future live_public providers such as v01.\n- Parameterized gateway, registration base, and package CDN resolution without embedding consumer IDs.\n\n## [0.5.198] - 2026-09-08

### Docs
- Documented the consumer-owned registration lookup and confirmed that the standard Hub setup path and CLI usage are unchanged.

## [0.5.197] - 2026-09-08

### Fixed
- Removed the remaining hardcoded merit-demo registration URL from the generic Hub 3V helper.
- Hub now reads a consumer registration URL from the OC receipt or the consumer repository contract, so consumer IDs stay outside the public skills distribution.

# CHANGELOG

## [0.5.196] - 2026-09-08

### Fixed
- Removed consumer-specific alpha trial IDs, registration URLs, and live trial tests from the generic skills distribution plane.
- Consumer/provider contract evidence now belongs in the owning consumer repository; public skills remains reusable across consumers.

## [0.5.195] - 2026-09-08

### Added
- Added release validation improvements for hosted consumer workflows without embedding any consumer-specific IDs or provider URLs.

## [0.5.194] - 2026-09-08

### Fixed
- Released the existing 3V PowerShell runner fallback so supported Windows hosts without pwsh receive the fix through the default skills payload.
- Included public CLI and route-check guidance fixes committed after 0.5.193.
- Aligned launcher, Hub, CompatSet, bench template and public release reference to skills-v0.5.194; retained the historical human-validation baseline without claiming fresh human signoff.

## [0.5.193] - 2026-09-07
### Changed
- Renamed the public FAQ pointer to **Standard hosted path** and the demo pointer to standard usage.
- Marked operator provisioning as an advanced reference without labeling the standard guide.
- Promoted `skills-v0.5.193` to the approved default CompatSet.

## [0.5.192] - 2026-09-07
### Changed
- Collapsed screenshot tooling, provider/account tables, platform details, deeper validation, commerce, attribution, and command recipes behind beginner-friendly expandable panels.
- Kept the hosted creator, affiliate, and design-partner journey visible as the recommended default.
- Promoted `skills-v0.5.192` to the approved default CompatSet.

## [0.5.191] - 2026-09-07
### Changed
- Removed the remaining beginner package-manager example and routed users through Hub **3V** validation.
- Added a three-step hosted creator, affiliate, and design-partner journey that stays on OC.
- Hid technical attribution fields behind an optional details panel.
- Promoted `skills-v0.5.191` to the approved default CompatSet.

## [0.5.190] - 2026-09-07
### Changed
- Added a friendly hosted-path FAQ covering consumer IDs, MERIT-managed services, the beginner route, and optional self-hosting.
- Added the same explanation to the `merit-demo` usage guide for consistent messaging.
- Promoted `skills-v0.5.190` to the approved default CompatSet.

## [0.5.189] - 2026-09-07
### Changed
- Clarified that screenshot capture is an optional lab, not part of the normal standard check.
- Corrected the Playwright package description and added a friendly fallback when Node tools are skipped.
- Promoted `skills-v0.5.189` to the approved default CompatSet.

## [0.5.188] - 2026-09-07
### Changed
- Rewrote public start, usage, dinner, deployment, and try-path guides in plain language with three-layer Peel-The-Onion walkthroughs.
- Removed the internal release-review cheatsheet from the public README and repaired the Collaboration destination.
- Promoted `skills-v0.5.188` to the approved default CompatSet.

## [0.5.187] - 2026-09-07
### Changed
- Hub now uses one permanent user-owned state home: `%USERPROFILE%\.MERIT\` / `~/.MERIT/`, independent of tools and app paths.
- New backups, step receipts, state, and Hub history are separated under that home; older backup locations remain untouched and are recorded for review.
- Promoted `skills-v0.5.187` to the approved default CompatSet.

## [0.5.186] - 2026-09-07
### Fixed
- Pristine now refuses a stale `MYMERITAPP` path inside `MYMERITTOOLS`, portable `pwsh`, or the running Hub; it explains the safe recovery through menu **M** without deleting that path.
- Recursive cleanup helpers now time out after 15 seconds instead of blocking the Hub indefinitely on a locked/access-denied tree.
- Promoted `skills-v0.5.186` to the approved default CompatSet.

## [0.5.185] - 2026-09-07
### Changed
- Replaced public `git clone` and manually pinned-release instructions with the Hub-first flow: **1 Setup → 2 Install OSS → 3 Try it**.
- Updated the deployment and usage guides to use Hub-installed `merit.ps1` / `merit.sh` for validation and launch work.
- Promoted `skills-v0.5.185` to the approved default CompatSet.

## [0.5.184] - 2026-09-07
### Fixed
- Fixed the README Collaboration link with an explicit anchor.
### Changed
- Replaced the repetitive adventure diagram/table with a true decision tree and short user-focused route descriptions.
- Removed internal NextRel/vault-instruction language from the public beginner explanation.
- Promoted `skills-v0.5.184` to the approved default CompatSet.

## [0.5.183] - 2026-09-07
### Changed
- Added a plain-language “Which adventure fits you?” decision flowchart and outcome table before the beginner path matrix.
- Promoted `skills-v0.5.183` to the approved default CompatSet; the prior two releases remain available as rollbacks.

## [0.5.182] - 2026-09-07
### Changed
- The concise Hub menu now includes `CLEAN: G scan -> A archive -> P pristine`, with `S` identified as the soft-cleanup alternative.
- Promoted `skills-v0.5.182` to the current approved CompatSet and retained the prior two releases as rollback choices.

## [0.5.181] - 2026-09-07
### Changed
- Hub now defaults to concise receipts, outcomes, and next actions. `-Verbose` or `-v` reveals the full journey map, environment scopes, paths, drill-ins, and diagnostic detail; this preference survives Hub relaunches.

## [0.5.180] - 2026-09-07
### Changed
- Reduced everyday Hub versioning to one public label: `MERIT Skills 0.5.180`. The matching `skills-v0.5.180` Git tag is now documented as tag notation, not a separate track.
- Removed stale `hubVersion`, file timestamp, vault pin, and obsolete `2026.08.3` CompatSet references from normal Hub/README output. Vault and runtime pins remain available only within the advanced operation that uses them.
- Retained menu **K** as the sole advanced exception: it exposes the current payload plus two approved rollback CompatSets and explains a deliberate rollback only when selected.

## [0.5.179] - 2026-09-07
### Fixed
- Aligned the root launcher, Hub menu revision, default CompatSet, and new bench template at 0.5.179 so a fresh device no longer reports an unexplained 0.5.138 Hub revision.
- Replaced the ambiguous version line with an explicit release-identity verdict: launcher, Hub implementation, repository tip, and default payload are shown separately; approved **K** rollbacks are explained as intentional.

## [0.5.178] - 2026-09-07
### Fixed
- Corrected the URI failure diagnosis: `$url?v` is parsed as a variable name in both PowerShell 5.1 and 7; the base URL and renamed launcher were not the cause. Direct URI requests replace that expression.
- Launcher identifies itself before downloading and reads the skills pin from the downloaded file. Downloads are staged, decoded as UTF-8, parsed, then installed; failures preserve the old file without executing it.
- Added executable launcher regressions for fresh installs, refreshes, argument forwarding, network/HTML/syntax failures and a live-download-only check under Windows PowerShell 5.1.

## [0.5.177] - 2026-09-07
### Fixed
- Bootstrap downloads now pass validated `System.Uri` values and no-cache headers, avoiding PowerShell 5.1 URI parsing failures.

## [0.5.176] - 2026-09-07
### Fixed
- Root stub normalizes Markdown-wrapped GitHub URLs before invoking web requests.

## [0.5.175] - 2026-09-07
### Fixed
- Hub and OCV now always refresh their downloaded scripts, report whether an existing copy was found, and print the fetched skills version.

## [0.5.174] - 2026-09-07
### Fixed
- Completed release closeout with an in-repository IAR evidence receipt and promoted this release as the default CompatSet.

## [0.5.173] - 2026-09-07
### Fixed
- Replaced executable Hub panel Unicode borders/arrows with ASCII-safe text for Windows PowerShell 5.1 bootstrap parsing.

## [0.5.172] - 2026-09-07
### Fixed
- Root Hub launcher normalizes the implementation to UTF-8 with BOM so Windows PowerShell 5.1 parses Unicode panels safely.

## [0.5.171] - 2026-09-07
### Added
- Added colored journey panels and a beginner next-action prompt to the Hub interface.

## [0.5.170] - 2026-09-07
### Fixed
- Promoted the current Hub/docs baseline as the default CompatSet and retained only the latest two backups.

## [0.5.169] - 2026-09-07
### Fixed
- Consolidated Hub legend, map, keys, helper options, and recommendations into one compact beginner-friendly journey display.

## [0.5.168] - 2026-09-07
### Fixed
- Rebuilt the Hub legend and map so `3V` is visibly under Try it and `OCV` is visibly under `OC`.

## [0.5.167] - 2026-09-07
### Fixed
- OCV now self-heals a missing `OC-Tutorial.ps1` by downloading the matching helper and reporting the action.

## [0.5.166] - 2026-09-07
### Fixed
- Promoted `skills-v0.5.165` to the supported CompatSet registry and made it the Hub default.

## [0.5.165] - 2026-09-07
### Fixed
- Simplified OC output into clear staged progress and one canonical receipt, suppressing duplicated raw publish summaries.

## [0.5.164] - 2026-09-07
### Fixed
- Promoted `skills-v0.5.163` to the supported CompatSet registry and made it the Hub default.

## [0.5.163] - 2026-09-07
### Fixed
- Removed duplicate beginner shortcuts, updated stale manual pin examples, and added OCV to the Hub Mermaid pathway.

## [0.5.162] - 2026-09-07
### Fixed
- Added one shared legend line to every Hub receipt so Step 2, Step 3, 3V, and OC terminology stays consistent.

## [0.5.161] - 2026-09-07
### Fixed
- Removed duplicate one-line persona sections and added a complete root README quick index.

## [0.5.160] - 2026-09-07
### Fixed
- Step 2 receipts now use the shared legend and explicitly distinguish `3V` validation from optional `O/OCV` hosted steps.

## [0.5.159] - 2026-09-07
### Added
- Applied the Peel-The-Onion three-step cards to the root beginner README, including the basic `1 → 2 → 3 → 3V → O → OCV` journey.

## [0.5.158] - 2026-09-07
### Fixed
- Surface pin mismatches now explain the consequence and the exact repair path.

## [0.5.157] - 2026-09-07
### Added
- Promoted `skills-v0.5.156` to the supported CompatSet registry and made it the Hub default.
- Added the repository IAR evidence directory so closeout receipts remain in-repo when writable.

## [0.5.156] - 2026-09-07
### Added
- Standardized beginner pathway cards in the Hub README and encoded the three-step/three-sub-bullet rule in the exported OSS law blob.

## [0.5.155] - 2026-09-07
### Fixed
- Promoted `skills-v0.5.154` as the default and retained only the latest two backup CompatSets in the curated registry.

## [0.5.154] - 2026-09-07
### Fixed
- Added OCV to the beginner journey, command table, and post-OC acceptance guidance.

## [0.5.153] - 2026-09-07
### Added
- Added receipt-driven `OC-Tutorial.ps1` and Hub `OCV` walkthrough for hosted OC validation.

## [0.5.152] - 2026-09-06
### Fixed
- Hub now reports repository tip versus deployed CompatSet pin and warns when the default pin is not registry-approved.

## [0.5.151] - 2026-09-06
### Fixed
- Made supported `skills-v0.5.149` the default embedded Hub pin for fresh installs.

## [0.5.150] - 2026-09-06
### Added
- Registered `skills-v0.5.149` as the newest supported CompatSet.

## [0.5.149] - 2026-09-06
### Fixed
- Aligned the Hub embedded skills pin and beginner README with the latest released baseline.

## [0.5.148] - 2026-09-06
### Added
- Added post-path acceptance checklists for local demo, OC, Vault/VC, Repo/RC, and Join to the Hub README.

## [0.5.147] - 2026-09-06
### Added
- Consolidated beginner Hub command map, hierarchy, emoji guidance, and Mermaid flow in `Merit-Hub/README.md`.

## [0.5.146] - 2026-09-06
### Fixed
- Standardized second-tier Hub commands as OC, 3V, VC, 5R, and RC; clarified 0 as exit.

## [0.5.145] - 2026-09-06
### Fixed
- Clarified Hub menu hierarchy so `O` (letter) is the only OC command; `0` remains exit.

## [0.5.144] - 2026-09-06
### Added
- Added OC preflight checks for local routes, CompatSet artifacts, merit-prod health, and here.now readiness.

## [0.5.143] - 2026-09-06
### Added
- Registered `skills-v0.5.142` as a supported CompatSet choice.

## [0.5.142] - 2026-09-06
### Added
- Registered `skills-v0.5.141` as a second supported CompatSet choice in Hub.

## [0.5.141] - 2026-09-06
### Fixed
- CompatSet registry and numeric selection released as the new supported Hub baseline.

## [0.5.140] - 2026-09-06
### Added
- Hub now highlights pinned skills and refreshed demo commits and lists supported pins with menu K.

## [0.5.139] - 2026-09-06
### Fixed
- Aligned the OSS bench template and Hub documentation with `skills-v0.5.138`, the first supported pin containing `merit/modules/Merit.Oss.ps1`.
- Prevented fresh devices from cloning a pre-helper tag and then reporting a misleading missing-helper failure.

## [0.5.138] - 2026-09-06
### Added
- Hub identity now prints its own script version separately from the skills pin.

## [0.5.137] - 2026-09-06
### Added
- Hub now prints embedded build pin, file timestamp, and PowerShell host at bootstrap, menu, and run stages.
### Fixed
- Invalid saved environment roots are replaced with process-only defaults before surface mapping; saved User values remain available for menu 1 repair.

## [0.5.136] - 2026-09-06
### Fixed
- Updated the embedded Hub skills pin to the current fixed release `skills-v0.5.135`.

## [0.5.135] - 2026-09-06
### Fixed
- Filtered stale environment inventory before `Join-Path`, preventing unavailable-drive crashes during Hub startup.

## [0.5.134] - 2026-09-06
### Fixed
- Hub ignores stale environment roots whose drive is unavailable, preventing `Join-Path` crashes during PowerShell relaunch.

## [0.5.133] - 2026-09-06
### Fixed
- Hub option 1 now explicitly reconfigures `MYMERITTOOLS` and `MYMERITAPP` instead of silently reusing stale paths.
- Path failures in cleanup/setup options offer recovery and keep the menu open.

## [0.5.132] - 2026-09-06
### Added
- Fresh-device Hub acceptance checklist for `where`, `verify`, `serve`, Hosted Ready, mount, and Register checks.

## [0.5.131] - 2026-09-06
### Changed
- Final alpha documentation scrub: current docs use Hub-first setup and `merit.ps1 skills install`; retired pins and installer commands are confined to historical context.

## [0.5.130] - 2026-09-06
### Changed
- Alpha documentation scrub: Hub-first usage, retired installer wording, README section bands, and cross-repo documentation format standard.
- Hub cleanup actions now return to the interactive menu after elevation.

## [0.5.129] - 2026-09-06
### Changed
- Replaced the cryptic IDE-skills instruction with the full download, PowerShell, `\.\Merit-Hub.ps1`, menu-I, and host-selection flow.

## [0.5.128] - 2026-09-06
### Changed
- Scrubbed current documentation and IAR references for removed installer wrappers and migrated Bootstrap paths.

## [0.5.127] - 2026-09-06
### Changed
- Migrated OSS, law, surface, and template helpers out of `BootStrap/` into `merit/modules` and `cfg`.
- Removed the obsolete `BootStrap/` directory after Hub, law, surface, and verification smoke tests passed.

## [0.5.126] - 2026-09-06
### Changed
- Added confirmed POSIX PowerShell bootstrap support using brew, apt-get, dnf, or yum with explicit user confirmation and re-exec under `pwsh`.

## [0.5.125] - 2026-09-06
### Changed
- Root `Merit-Hub.ps1` now bootstraps the real Hub implementation when downloaded standalone, then delegates prerequisite checks and menu behavior to it.

## [0.5.124] - 2026-09-06
### Changed
- Updated the controlling IAR to reflect root installer removal and the remaining internal Bootstrap migration boundary.

## [0.5.123] - 2026-09-06
### Removed
- Removed obsolete root `install.ps1` and `install.sh`; `merit.ps1 skills install` is now the only supported installer command.

## [0.5.122] - 2026-09-06
### Changed
- Strengthened the IAR consolidation policy: current implementation and acceptance work must be added to the existing controlling documents, not split into new reports without written rationale.

## [0.5.121] - 2026-09-06
### Changed
- Added the complete implementation result, release trail, acceptance evidence, and final operating boundary to the controlling simplification IAR.

## [0.5.120] - 2026-09-06
### Fixed
- Surface reports now include an explicitly configured or standard sibling vault, including edition and operator CLI path.

## [0.5.119] - 2026-09-06
### Changed
- Added the standard `MYMERITAPP\merit-private-vault` sibling to vault discovery candidates.
- Cloned and verified the AgentDraven vault checkout as a clean, read-only validation dependency.

## [0.5.118] - 2026-09-06
### Changed
- Moved the IDE installer implementation into `merit/modules/Merit.SkillsInstall.ps1`.
- Converted root `install.ps1` into a compatibility wrapper routed through `merit.ps1 skills install`.
- Verified install, guarded remove, reinstall, and consumer verification paths.

## [0.5.117] - 2026-09-06
### Changed
- Added guarded `merit.ps1 skills remove --target <Host> --yes` for removing MERIT skill folders without touching unrelated host content.
- Reinstalled and verified the Cursor skill surface after exercising the new removal path.

## [0.5.116] - 2026-09-06
### Changed
- Updated law documentation and the simplification IAR to reflect canonical payload paths and the remaining compatibility-shim boundary.

## [0.5.115] - 2026-09-06
### Changed
- Added explicit, allow-listed `merit.ps1 vault` delegation for operator-only commands.
- No-vault environments now return a clear remediation message instead of silently substituting OSS behavior.

## [0.5.114] - 2026-09-06
### Changed
- Updated the simplification IAR with the actual phase status, canonical law relocation evidence, and Bootstrap migration progress.

## [0.5.113] - 2026-09-06
### Changed
- Law test and export utilities now load the shared law module, reducing direct Bootstrap coupling while preserving compatibility behavior.

## [0.5.112] - 2026-09-06
### Changed
- Hub surface discovery now prefers the shared `merit/modules/Merit.Surface.ps1` module, with the legacy Bootstrap resolver retained as fallback.
- Updated the law manifest to the canonical `merit/merit.blob` payload path.

## [0.5.111] - 2026-09-06
### Changed
- Added compatibility modules for law and surface resolution so the public CLI can migrate away from direct Bootstrap imports without changing consumer commands.
- Kept legacy Bootstrap scripts as a compatibility fallback while migration continues.

## [0.5.110] - 2026-09-06
### Changed
- Completed law-payload relocation to canonical `merit/merit.blob` and removed the legacy root payload.

## [0.5.109] - 2026-09-06
### Changed
- Began law-payload migration: resolver prefers `merit/merit.blob` and warns on legacy root fallback.

## [0.5.108] - 2026-09-06
### Changed
- Extracted the webpage-shell validator into the shared CLI core module.

## [0.5.107] - 2026-09-06
### Changed
- Extracted environment-file generation and branding update helpers into the shared CLI core module.

## [0.5.106] - 2026-09-06
### Changed
- Extracted usage hashing and environment-file update primitives into the shared CLI core module.

## [0.5.105] - 2026-09-06
### Changed
- Extracted consumer slug and usage-environment helpers into the shared CLI core module.

## [0.5.104] - 2026-09-06
### Changed
- Extracted launch configuration parsing and target-path helpers into the shared CLI core module.

## [0.5.103] - 2026-09-06
### Changed
- Extracted target-path, launch-path, and gitignore helpers into the shared CLI core module.

## [0.5.102] - 2026-09-06
### Changed
- Routed Hub IDE skill installation through `merit.ps1 skills install` so the public CLI is the single installation entrypoint.

## [0.5.101] - 2026-09-06
### Added
- Added `merit.ps1 skills list`, `skills status`, and `skills install --target <Host>` as the unified IDE installation entrypoint.

## [0.5.100] - 2026-09-06
### Changed
- Extracted shared argument and JSON/file primitives into `merit/modules/Merit.Core.ps1` while preserving public CLI behavior.

## [0.5.99] - 2026-09-06
### Added
- Added the root `Merit-Hub.ps1` launcher so first-time users can start Hub from the repository root.

## [0.5.98] - 2026-09-06
### Added
- Added the consolidated IAR plan for the unified CLI, root Hub launcher, Bootstrap migration, law payload, and vault precedence.

## [0.5.97] - 2026-09-06
### Changed
- Removed the obsolete root dinner-tutorial stub; Git history remains the archive and `docs/howto/launch-over-dinner.md` is canonical.

## [0.5.96] - 2026-09-06
### Changed
- Finalized the persona-first 3x3 documentation navigation and canonical dinner tutorial links.
### Fixed
- Removed interactive Mermaid navigation that could render as a blank GitHub view.
- Removed the obsolete root dinner-tutorial stub; the `docs/howto/launch-over-dinner.md` page is the sole canonical tutorial.

## [0.5.95] - 2026-09-06
### Changed
- Reworked the README and dinner tutorial diagrams into colorful three-row, three-column learning flows with linked persona sections.
### Fixed
- Portable PowerShell bootstrap now persists the pwsh/shim directories in User PATH, refreshes the current session, and uses the absolute pwsh executable for elevated Hub launches.
### Changed
- Reworked the dinner tutorial into linked three-step flows and removed raw clone/install burden from the beginner path.
- Normalized mojibake text so GitHub renders punctuation correctly.
### Changed
- Reworked README onboarding into persona-based flows with Mermaid navigation and progressive disclosure.
### Changed
- Simplified README cold start to `cd <tools-folder>; .\Merit-Hub.ps1` from any Windows PowerShell version.
### Fixed
- Added an explicit historical release index for older tags that lacked individual changelog sections.
### Added
- Made VERSION/CHANGELOG coverage an explicit release closeout gate.
### Fixed
- Restored explicit entries for every 0.5.78–0.5.87 release instead of grouping them under one heading.

## [0.5.87] - 2026-09-06

### Changed
- Finalized Hub and OSS bench pins at skills-v0.5.86 for new-device baseline testing.

## [0.5.86] - 2026-09-06
### Fixed
- Release closeout now handles a clean working tree without attempting an empty commit.

## [0.5.85] - 2026-09-06
### Changed
- Aligned Hub and OSS bench skills pins with the current released skills baseline.

## [0.5.84] - 2026-09-06
### Fixed
- GitHub auth login now defaults to HTTPS, avoiding duplicate SSH-key upload failures after successful browser authentication.

## [0.5.83] - 2026-09-06
### Added
- Added `admin github auth login` for browser-based authentication of another GitHub account.

## [0.5.82] - 2026-09-06
### Added
- Added `admin github access switch` as an alias for account switching.

## [0.5.81] - 2026-09-06
### Fixed
- Replaced raw GitHub collaborator JSON/error dumps with concise user-facing access guidance.

## [0.5.80] - 2026-09-06
### Changed
- Updated Hub and OSS bench pins to skills-v0.5.79 and documented vault-first authority resolution.

## [0.5.79] - 2026-09-06
### Added
- Added the dependency hierarchy IAR and corrected stale CLI version handling.

## [0.5.78] - 2026-09-06
- Added `admin github auth status|switch` so account selection stays behind the MERIT CLI.

## [0.5.77] - 2026-09-06

### Changed
- Removed the public `ship` command and dead implementation. Plain `merit.ps1 closeout` is the single OSS release operation and handles validation, commit, branch push, and applicable skills version tag push.

## [0.5.66] - 2026-09-05

### Fixed
- Hub Pristine: Foolproof gate once (via New-MeritBackup -BeforeWipe), not twice.

## [0.5.65] - 2026-09-05

### Fixed
- Hub: tolerate missing OSS helpers on Hub 1 (`Import-HubOssHelpers` / `Get-SkillsRepoRoot` Join-Path null guards) so setup does not abort before Hub 2 clones skills.
- Hub: pin `skills-v0.5.65`.

## [0.5.61] - 2026-09-03

### Fixed
- Hub OSS load: Import verifies `Invoke-OssEnsureDemo`; re-dot-source bench `BootStrap\_oss.ps1`; Hub-local `Invoke-HubEnsureDemoFallback` clone so menu **3** works if `_oss` fails.
- Interactive menu **A/P/S** stay open (`Read-HubContinue`); only **0** exits. CLI `-Pristine`/`-Soft`/`-PrePristine` still exit after mode.
- OC message: demo missing -> run **3** (not 2 then 3). `Invoke-GitClonePin` sets `PSNativeCommandUseErrorActionPreference=false` locally.

## [0.5.60] - 2026-09-03

### Changed
- Hub cold-start: pwsh 7 native git/winget errors no longer kill the menu; after a step Hub stays open until **0**.
- Hub **2** is skills pin only; Hub **3** clones public `Mr-PI-Bala/merit-demo` (no GitHub login) and opens play.
- Python on **1**: **V**env / **G**lobal shim / **S**kip; `merit-python` shim helper.
- Next-step hints after **1** / **2** / **3** / **OC**. Download Hub to `C:\Tools` even when `MYMERITTOOLS` is unset.
- `Invoke-OssEnsureDemo` returns bool and fails with the public demo URL.

## [0.5.59] - 2026-09-02

### Changed
- Hub **3** / **OC** auto-seed `merit-demo` when play is missing (forgiving; same seed as Hub **2**).

## [0.5.58] - 2026-09-02

### Changed
- Hub traps menu keys typed at Enter / y-N / PRISTINE prompts: **red WRONG PLACE** banner; Next still runs the key; Confirm/y-N re-asks so the step is not lost.

## [0.5.57] - 2026-09-02

### Changed
- Hub operator menu does the next key after G (type **A** at `Next`) instead of discarding it; agent closeout law is `-Help` only, not every Select screen.

## [0.5.56] - 2026-09-02

### Changed
- Hub pins → `skills-v0.5.56` / `vault-v0.5.56` (env/lmodels + Ollama identity binary checkout).

## [0.5.54] - 2026-08-31

### Changed
- **Merit-Hub menu rationalization** — sprawl scan **G** / `-SprawlScan` (fixes **V** collision with vault); vault clone **4** only.
- **Merit-Hub/README.md** — full menu reference, persona "If you want to…" table, cleanup sequences (G→A→P).
- Root README pin sync; dinner tutorial → `docs/howto/launch-over-dinner.md`.
- Hub embed `vaultPin` → `vault-v0.5.54`.

## [0.5.53] - 2026-08-31

### Added
- **Merit-Hub vestigial sprawl scan** — detects extra MYMERIT* roots, duplicate/stub skills clones, stale Hub copies; interactive archive during **Pre-Pristine** / **Pristine**; menu **V** / `-VestigialScan`. Protects `Setup_LocalModels*` and `backups\`.

## [0.5.52] - 2026-08-31

### Changed
- **Merit-Hub foolproof scrub** — archives under `%MYMERITTOOLS%\backups`; `Install-HubToToolsRoot`; `Write-HubFoolproofGate`; Pristine cold-start uses Tools Hub path.
- **IAR** — `docs/IAR/MAS-IAR-HUB-PP-01.md`; vault `VAULT_EVIDENCE` § merit-hub-pre-pristine.
- Merit-Hub pin: **skills-v0.5.52**.

## [0.5.51] - 2026-08-31

### Changed
- Law blob re-export; Hub foolproof prep (partial — completed in 0.5.52).

## [0.5.50] - 2026-08-31

### Changed
- Removed one-off `scripts/ship-prepristine-049.ps1` helper from main.
- Merit-Hub pin: **skills-v0.5.50**.

## [0.5.49] - 2026-08-31

### Changed
- **Merit-Hub** ? built-in **Pre-Pristine** archive (`-PrePristine` / `-BackupOnly` / menu **A**): env snapshot, Hub copy, `oss-bench.*.json`, `WARNING.txt`, next-step README. **P**/`-Pristine` always archives first with the same pack.
- Merit-Hub pin: **skills-v0.5.49**.

## [0.5.48] - 2026-08-31

### Changed
- **Merit-Hub/README.md** ? CompatSet and embedded pin docs synced; **Pristine restart** checklist; menu **W** documented.
- **`oss-bench.json` template** ? `skillsPin` synced to current Hub pin.
- Merit-Hub pin: **skills-v0.5.48**.

## [0.5.47] - 2026-08-31

### Changed
- **merit.blob** ? re-exported law pack; embedded skills version synced to **0.5.47** (was stale at 0.5.45 in blob).
- **merit.ps1** ? `$MERIT_VERSION` aligned with VERSION file.
- Merit-Hub pin: **skills-v0.5.47**.

## [0.5.46] - 2026-08-31

### Changed
- **Merit-Hub** ? `agentCloseout` embed names full MERIT closeout (`law closeout` ? validate ? `ship` / vault `mXin` + 3-3); printed on surface receipt, help, and OSS install receipt.
- **`Write-MeritSurfaceReport`** ? closeout hint when plane **B** present (`merit.ps1 law closeout`).
- Merit-Hub pin: **skills-v0.5.46**.

## [0.5.45] - 2026-08-30

### Added
- **`merit.blob`** — obfuscated OSS L1 law pack; unpacked in-memory by `merit.ps1 law` only.
- **`cfg/merit_law.json`** — section index + skill→section map.
- **`BootStrap/_law.ps1`** — law unpack/query; **`scripts/export-merit-law-blob.ps1`** for regeneration.
- **`merit.ps1 law`** — `list`, `closeout`, `edition`, `--section`, `--for-skill`.
- **skill `merit-law`** — law router for agents.
- **`scripts/test-merit-law.ps1`**, **`scripts/test-skill-paths.ps1`** — CI law + skill path lint.
- **`docs/merit_law_pack.md`** — public law pack documentation.

### Changed
- **AGENTS.md** — authority = `merit.ps1 law` + `merit.blob`; `closeout` verb = validate only.
- **10 mixed skills** — OSS / Law / Operator (plane C) tiers; no ambiguous `.\scripts\merit.ps1`.
- **`merit-closeout`**, **`merit-surface`**, **`merit-onboard`** — thin index cards → `law closeout`.
- **`docs/bootstrap.design.md`** — OSS `ship` + `law closeout` in operator law table.
- Merit-Hub pin: **`skills-v0.5.45`**.

## [0.5.44] - 2026-08-30

### Added
- **Merit Surface** — `BootStrap/_resolve.ps1`, `cfg/merit_surface.json`, `Get-MeritSurface` for independent A/B/C/H/D discovery.
- **`merit.ps1 where` / `surface`** — surface map + recovery hints; `-NoWrite` for CI.
- **`merit.ps1 ship`** — OSS skills release (commit + `skills-v*` tag + push); vault redirect unless `MERIT_SHIP_OSS=1`.
- **`oss-bench.json` schema v3** — `vaultFolder`, `hubScript`, `ideSkillsHosts`, `surfaceEdition`.
- **`.merit-surface.json`** — IDE host marker from `install.ps1` / Hub **I**.
- **skill `merit-surface`** — matrix + agent path resolution.
- **`docs/merit_surface_matrix.md`** — canonical 8-combo reference.
- **`scripts/test-merit-surface.ps1`** — resolver unit tests + CI `where -NoWrite`.

### Changed
- **Merit-Hub** — menu **W** / `-Surface`, startup surface receipt, embedded pre-B resolver, demo gate on **3**/**OC**, `agentCloseout` OSS tiers.
- **AGENTS.md** / **merit-closeout** — tiered closeout (OSS `ship` vs vault `mXin`).
- Merit-Hub embedded pins: **`skills-v0.5.44`**, **`vault-v0.5.50`**.

## [0.5.43] - 2026-08-30

### Fixed
- **Merit-Hub** — `Import-HubOssHelpers` reloads `BootStrap\_oss.ps1` on demand (steps 2/3 no longer require exit/reopen after skills clone).
- **Merit-Hub Pristine** — wipe all known `MYMERITAPP` / `MYMERITTOOLS` paths (Process/User/Machine, defaults, backup `env-snapshot.json` history) before clearing env; benches/tools wiped before env clear.

### Changed
- Merit-Hub embedded pins: **`skills-v0.5.43`**, **`vault-v0.5.50`**.

## [0.5.42] - 2026-08-30

### Added
- **Merit-Hub/README.md** — architecture + cold-start + branch-path mermaid diagrams; full menu (numbered + ALSO); CompatSet/pins; Pristine preflight.

### Changed
- Merit-Hub embedded pins: **`skills-v0.5.42`**, **`vault-v0.5.50`**.

## [0.5.41] - 2026-08-30

### Changed
- Merit-Hub embedded pins: **`skills-v0.5.41`**, **`vault-v0.5.48`** (CompatSet 2026.08.3 live alignment before Pristine).

## [0.5.40] - 2026-08-30

### Changed
- Merit-Hub aultPin ? **vault-v0.5.46** (Pristine cold-start).
## [0.5.39] - 2026-08-30

### Changed
- Merit-Hub `vaultPin` → **`vault-v0.5.45`**.

## [0.5.38] - 2026-08-30

### Changed
- Merit-Hub embedded pins: **`skills-v0.5.37`**, **`vault-v0.5.45`** (align CompatSet 2026.08.3 before Pristine).

## [0.5.37] - 2026-08-30

### Changed
- Rename marketing skill **`merit-affiliate` → `merit-referral`**; recipe `referral-portal.md`; attribution template uses `referral_code` / `?referral=` (store still accepts legacy `?affiliate=`). Operator `MERIT_AFFILIATE` / MeritAcme unchanged.

## [0.5.35] - 2026-08-30

- Free pins: promote `merit_journal@0.3.0`; drop bare `journal`; bump `merit_workbench` pin to 0.4.10.
## 0.5.34 - 2026-08-30

### Added
- `cfg/live_ecosystems.json` — public bolt-on catalog (default **v00**; **v01** coming_soon until vault publish_gate). README Start-here row.

## 0.5.33 - 2026-08-30

### Changed
- Operator runtime default folder is **MeritAcme** (not MAD/HumanBala). Affiliate Owner default **MeritAcmeOwner**. Public skill `merit-affiliate` stays marketing attribution (`?affiliate=`); only the `MERIT_AFFILIATE` naming-guard example changed.

## 0.5.32 - 2026-08-26

### Changed
- **Hub baselined:** keys 1 2 3 OC 4 VC 5 R RC 6 are wired. OC DualRail product can still be validated separately.
- **6 Join (sign up):** same key after **OC** (store register) or after **4** (operator/partner). Not OC-only.
- README: **VC is not a hosted vault** — private GitHub remote, `git verify`, `runtime verify`. No vault play URL.
- Hub pin **`skills-v0.5.32`**.

## 0.5.31 - 2026-08-26

### Changed
- Hub README: spell out **MOTW (Mark of the Web)** and note that Windows tags a browser download as internet-sourced, which is why a plain run is blocked.
- Hub pin **`skills-v0.5.31`**.

## 0.5.30 - 2026-08-26

### Changed
- Hub **RC** sets `MERIT_OPERATOR_CWD` to the catalog clone before `deploy vercel`, so the laptop clone is deployed (not a stale other-machine `repo_root`).
- Hub pin **`skills-v0.5.30`**.

## 0.5.29 - 2026-08-26

### Added
- **Hub 5 R / RC:** clone catalog consumer or provider repos to `~/dev/<GitHub user>/<folder>` (first consumer: m4fi). RC is that repo's production host (Vercel), not OC DualRail.

### Changed
- **Hub map:** `1 2 3->OC · 4 V->VC · 5 R->RC · 6 Join`. Legend on every run (local letter vs C = hosted). Hub **4** keeps an existing working vault clone (does not detach to the cold-start pin). Join is now **6**.
- Hub pin **`skills-v0.5.29`**. Cold-start vault pin **`vault-v0.5.14`**.

## 0.5.28 - 2026-08-26

### Fixed
- **Hub on Windows PowerShell 5.1:** `.\Merit-Hub.ps1` no longer ParserError on UTF-8 punctuation (OC DualRail em-dash). Source is ASCII-only so 5.1 can parse. If 5.1 starts the file, it prints the `pwsh -NoProfile -ExecutionPolicy Bypass -File ...` command and re-launches when pwsh is found (menu 1 still installs pwsh).

### Changed
- Hub pin **`skills-v0.5.28`**.

## 0.5.27 - 2026-08-25

### Added
- **Multi-creator benches on one laptop:** `MERIT_HUB_NO_PERSIST_ENV=1` keeps `MYMERITAPP` Process-only (does not SET User). Shared `MYMERITTOOLS`. Wrapper `Merit-Hub/oc-bench.ps1 -Name creator-01 -All`. Hub `-NewOc` mints a new `oc-*` instead of reusing `oss-bench.json`. Subscribers still do not get a bench — they join `/store/{id}/register`.

### Changed
- Hub pin **`skills-v0.5.27`**.

## 0.5.26 - 2026-08-25

### Fixed
- **Hub OC exit code:** `-Oc` now exits 1 when publish/activate/portal fails, and still prints the step receipt so the map + drill-in + receipt stay on screen.
- Help line names the freeware face: DualRail play + register + **your marketing site** (MERIT-hosted; here.now is the platform-key upgrade).
- **OC live-checks DualRail + marketing site** before printing `OC_RECEIPT`. Hub `-Oc` streams the CLI output and fails the receipt if play is the "not published" shell.

### Changed
- Hub pin **`skills-v0.5.26`**.

## 0.5.25 - 2026-08-24

### Added
- **Play links the marketing site:** the OC hero gets a `Marketing site` CTA next to `Register free`, injected before `apps publish` so subscribers can round-trip play -> site -> register on the creator's own face.

### Changed
- Hub pin **`skills-v0.5.25`**.

## 0.5.24 - 2026-08-24

### Fixed
- **OC receipt reaches the Hub:** the `oc` dispatcher assigns `Invoke-Oc`'s return value, which was also swallowing the `OC_RECEIPT` line off the success stream. The receipt is written to the host stream now, so the Hub records confirmed URLs instead of warning `OC receipt line not captured` and falling back to expected shapes.

### Changed
- Hub pin **`skills-v0.5.24`**.

## 0.5.23 - 2026-08-24

### Fixed
- **OC no longer trips the free-community quota:** `apps publish` batches files per request instead of one request per file (21 requests -> 2 for the demo). A second OC run in the same hour used to fail with `rate_limited`; the quota message is now plain English with the retry window.
- **Hub shows why OC failed:** the last lines of `merit.ps1 oc` are printed instead of only `exit 1`.

### Changed
- Hub pin **`skills-v0.5.23`**.

## 0.5.22 - 2026-08-24

### Fixed
- **OC receipt parse:** read `OC_RECEIPT` as a scalar so `-match` fills `$Matches`. The Hub now records the real play/register/portal URLs and the here.now state (`pending-gateway-deploy` / `blocked-no-platform-key`) instead of silently falling back to expected URL shapes.

### Changed
- Hub pin **`skills-v0.5.22`**.

## 0.5.21 - 2026-08-24

### Fixed
- **Hub OC on an existing bench:** `Get-OssState` backfills fields a laptop's older `oss-bench.json` never had, so OC no longer dies with `The property 'ocConsumerId' cannot be found on this object` after publishing.

### Changed
- Hub pin **`skills-v0.5.21`**.

## 0.5.20 - 2026-08-24

### Added
- **OC marketing portal is MERIT-hosted:** `merit.ps1 oc` publishes the demo `portal/` tree (index + legal/terms + css/js + ama/journal/subs) to `merit-prod` as `play/site/**`, live at `/apps/<oc-id>/play/site`. Creator gets play + register + a real marketing site with no Vercel and no here.now account.
- **Creator face on the portal:** product name replaces MERIT Demo copy, CTAs point at this tenant's play + register, `Register Plus` becomes `Join free - Community Member $0`, and OC notes replace demo-repo notes.

### Changed
- **here.now is an upgrade, not a gate:** a missing `/api/portal/publish` route or unset platform key is reported (`pending-gateway-deploy` / `blocked-no-platform-key`) instead of failing OC or inventing a slug URL.
- **Hub map** marks `*` you-are-here on every screen; **OC receipt** prints consumer_id, product, play, register, portal, here.now state, and what a subscriber actually gets.
- Hub pin **`skills-v0.5.20`**.

## 0.5.19 - 2026-08-24

### Fixed
- **Hub OC parse:** restore `Set-OcCreatorFace` brace after the DualRail `consumer_id` handoff (0.5.18 tag is unusable).

## 0.5.18 - 2026-08-24

### Fixed
- **OC DualRail register:** PAR scaffold now takes the OC `consumer_id`, so Register free goes to `/store/oc-…/register` instead of showcase `merit-demo` (which redirects to sku-commerce).

## 0.5.17 - 2026-08-24

### Fixed
- **Hub OC helpers:** dot-source `BootStrap/_oss.ps1` at script scope so `Get-OssState` survives `Ensure-HubOssHelpers`. `-Oc` / `-TryIt` no longer die after the helper returns. `MERIT_HUB_NO_ELEVATE=1` skips the interactive close prompt.

## 0.5.16 - 2026-08-24

### Added
- **OC-done:** `merit.ps1 oc --product-name` resyncs DualRail play from PAR, stamps branding, publishes demo `portal/` files through merit-prod `/api/portal/publish` (platform here.now key). Hub OC prints play + register + here.now. Missing platform key is a hard blocker, not a fake URL.

### Changed
- Hub pin **`skills-v0.5.16`** / **`vault-v0.5.8`**.

## 0.5.15 - 2026-08-23

### Added
- **Hub map:** one menu **1 Setup laptop · 2 Install OSS · 3 Try it · OC · 4 Vault · VC · 5 Join MERIT · 0 Stop**. Aliases **J**=2, **V**=4. Drill-in + receipt after each step. Old D/G live inside **2**.
- **OC (OSS in the Cloud):** `merit.ps1 oc` publishes play+cfg and **requires** store `free-community` activate. Prints play + register. Optional `POST merit-prod/api/portal/publish` (platform here.now; laptop never needs a key).
- **VC:** after local vault clone — operator/tenant grade vs freeware OC.

### Removed
- OSS `BootStrap/MERIT_BootStrap.ps1` / `.cmd` / `.sh` and template `MERIT.json`. Internals stay `_oss.ps1` + `oss-bench.json`.

### Changed
- Smoke/closeout: `MERIT_VERIFY_QUIET=1` hides optional community `verify NOTE` lines. Hub pin **`skills-v0.5.15`** / **`vault-v0.5.8`**.

## 0.5.14 - 2026-08-23

### Fixed
- **OSS smoke does not ask for here.now.** Hub **G** / `smoke-freemium` already passed on **merit-prod** PAR (no account). The old footer (`set HERENOW_API_KEY`) was Angle 2 marketing-publish, not freeware validate. Subscriber register stays at `merit-prod.vercel.app/store/{id}/register`. `verify NOTE` community JSON files are optional.

## 0.5.13 - 2026-08-23

### Removed
- **Leftover live OSS BootStrap copy.** Hub never creates `%MYMERITAPP%\BootStrap\` or `%MYMERITAPP%\MERIT_BootStrap.cmd`. Those were a second on-disk product from the old BootStrap installer (36 KB menu, keys 1–4, schema-1 `MERIT.json` pinned to an old tag). They drifted from git and looked like starting over. PHASE 2 lives only in the clone: `%MYMERITAPP%\merit-agent-skills\BootStrap\_oss.ps1`. Hub **J** / **2** / Pristine delete the retired live copy if it reappears. Laptop status is `%MYMERITAPP%\oss-bench.json` only.

### Changed
- Docs and Hub pin: **`skills-v0.5.13`** / **`vault-v0.5.7`**. Cold start is Merit-Hub only. `BootStrap/MERIT_BootStrap.md` (old live-copy table) deleted.

## 0.5.12 - 2026-08-23

### Changed
- **One script, three phases:** Merit-Hub stays the only user entry. OSS BootStrap is internal `_oss.ps1` (PHASE 2, green keys D/G/F/U; PHASE 3 vault is key 3). Laptop menu is PHASE 1 (cyan).
- **OSS status file:** `%MYMERITAPP%\oss-bench.json` uses human names (`benchFolder`, `skillsFolder`, `skillsPin`, `lastValidateOk`, …). Old `MERIT.json` fields are migrated.
- **Agents:** closeout + 3-3 is binding (`AGENTS.md`, alwaysApply rule). Hub config `agentCloseoutRequired`.

## 0.5.11 - 2026-08-23

### Fixed
- **Prereq prompt:** Hub and OSS BootStrap now print **MERIT Python venv MISSING/OK** and separate **Environment** vs **Tools** before asking. `y` lists exactly what will be installed or SET (User `MYMERIT*`).
- **OSS BootStrap Python path:** venv is `%MYMERITTOOLS%\merit-venv` (default `C:\Tools`), not hardcoded `C:\Tools`. Hub already followed the env; BootStrap does now too.

## 0.5.10 - 2026-08-23

### Fixed
- **`$HOME` collision:** leftover scan used `$home = …` which PowerShell treats as the read-only automatic `$HOME`. Scan roots are `C:\`, `C:\Users\<name>`, and `~/dev` only — the profile folder itself is never assigned or deleted.

## 0.5.9 - 2026-08-23

### Added
- **Run history:** `Start-Transcript -Append` to `%MYMERITTOOLS%\backups\Merit-Hub-history.log` (same backups folder as snapshots).
- **Press Enter to close** so the elevated window does not vanish when work finishes.

## 0.5.8 - 2026-08-23

### Fixed
- **Pristine env:** MYMERIT* User/Process/Machine are **cleared on purpose**. Menu now prints Process/User/Machine scopes and explains that the next run will prompt again (Enter = defaults).
- **Stuck deletes:** attrib -R -A -S -H, takeown/icacls when elevated, locking-process insight, then retry — not a silent give-up.

### Changed
- Auto-relaunch via UAC (`Start-Process -Verb RunAs`) when not Administrator (same pattern as other MERIT launchers). Does not bail.
- After Pristine, scan leftover folders (`HumanBala`, `DravenCode.OLD`, `Code`, `*Merit*` under `C:\` and each `C:\Users\<name>`) and **double-confirm** (`DELETE`) before removing.
- Hub pin: **`skills-v0.5.8`** / **`vault-v0.5.6`**.

## 0.5.7 - 2026-08-23

### Fixed
- **Pristine:** remove leftover `%MYMERITTOOLS%\Merit-Hub\` folder (retired cmd/json/HTML-save layout). Always wipe the default OSS bench (`C:\MyMeritApp`) even if `MYMERITAPP` was pointed at Tools (old code kept a child named `Merit-Hub` and never touched MyMeritApp).

### Changed
- Download / README copy: the full `pwsh -NoProfile -ExecutionPolicy Bypass -File C:\Tools\Merit-Hub.ps1` line is **required**. Double-click and `.\Merit-Hub.ps1` are called out as blocked for internet downloads.
- Hub pin: **`skills-v0.5.7`** / **`vault-v0.5.7`**.

## 0.5.6 - 2026-08-23

### Changed
- **Merit-Hub is one file again.** Removed `Merit-Hub.cmd`. Windows entry is a single command: `pwsh -NoProfile -ExecutionPolicy Bypass -File …` (`Bypass` is this process only; script self-`Unblock-File`s after start).
- README name map: public `merit.ps1` vs vault `scripts/merit.ps1` vs `BootStrap/MERIT.json` vs `~/dev/MERIT.json`.
- Hub pin: **`skills-v0.5.6`** / **`vault-v0.5.6`**.

## 0.5.5 - 2026-08-23

### Added
- **`Merit-Hub.cmd`:** Windows launcher next to the `.ps1` — `Unblock-File` (Mark of the Web) + `-ExecutionPolicy Bypass` for this process only. Fixes `not digitally signed` / `PSSecurityException` from `.\Merit-Hub.ps1` after a browser download.

### Changed
- Docs: browser “harmful file” warnings are expected; run the `.cmd`. Do not set machine ExecutionPolicy to Unrestricted.
- Hub pin: **`skills-v0.5.5`** / **`vault-v0.5.5`**.

## 0.5.4 - 2026-08-22

### Fixed
- **Merit-Hub parse:** mojibake em-dashes in double-quoted strings, here-string backticks, and `$Script:IsWindows` colliding with PowerShell's read-only `$IsWindows` — first-run no longer `ParserError` / exit.
- **StrictMode:** Windows detection uses `PSVersionTable.ContainsKey('PSPlatform')` (`$Script:HubOnWindows`).

### Changed
- First interactive run **prompts** for `MYMERITTOOLS` / `MYMERITAPP` when unset; **Enter** accepts defaults (`C:\Tools`, `C:\MyMeritApp`).
- README: download via **Raw** only; ParserError symptom = saved HTML.
- Hub pin: **`skills-v0.5.4`** / **`vault-v0.5.4`**.

## 0.5.3 - 2026-08-22

### Added
- **Merit-Hub menu I / `-InstallSkills`:** built-in skills install (same as `install.ps1`) for Cursor, Codex, Hermes, OpenClaw, Grok, Devin, etc.
- **pwsh guide + portable install:** menu **1** prints download links; optional portable pwsh to `%MYMERITTOOLS%\pwsh\` + `pwsh.cmd` shim.

### Changed
- Merit-Hub **J** prompts for skills install; README documents pwsh requirement and host install paths.
- Hub pin: **`skills-v0.5.3`** / **`vault-v0.5.3`**.

## 0.5.2 - 2026-08-22

### Added
- **`install.ps1` targets:** Hermes, OpenClaw, GrokBot (alias Grok), Devin — promoted to **supported** in `cfg/agent_hosts.json`.
- **Collaboration** section in README — email [meritlabs@protonmail.com](mailto:meritlabs@protonmail.com?subject=MERIT%20host%20suggestion) to suggest AI IDEs / agent harnesses.

### Changed
- **Merit-Hub:** single standalone **`Merit-Hub.ps1`** only (embedded pins; no `.cmd`/`.sh`/`.json`/`install.ps1`).
- README tagline and multi-runtime table list all supported + research hosts; GitHub repo description updated.
- Hub pins: **`skills-v0.5.2`** / **`vault-v0.5.3`**.

## 0.5.1 - 2026-08-21

### Added
- **`Merit-Hub/`** — laptop hub (`Merit-Hub.ps1` / `.cmd` / `.sh` / `.json`) for Pristine v2 cleanup, OSS/vault jumpstart, and MYMERITTOOLS prereqs. Copy to `%MYMERITTOOLS%\Merit-Hub` (default `C:\Tools\Merit-Hub`); run `Merit-Hub.cmd`.
- **`Merit-Hub/install.ps1`** — one-shot copy from repo to local tools root.

### Changed
- README + `docs/bootstrap_pathway.md`: Merit-Hub documented as the easiest cold-start path before/alongside full skills clone.
- Hub pins: **`skills-v0.5.1`** / **`vault-v0.5.2`**.

## 0.5.0 - 2026-08-21

### Changed
- **Alpha baseline (HumanBala-approved MINOR):** product VERSION re-baselined to **0.5.0**. Public pin **`skills-v0.5.0`** (TAG_PREFIX `skills-v`, L1 section E.0).
- Cold-start / BootStrap / README / HowTo / deploy / onboard / mm-upgrade pins scrubbed to `skills-v0.5.0`.
- Partner Private-Vault pin for menu **P** / docs: **`vault-v0.5.0`** (vault new numbering scheme).

### Notes
- Historical `skills-v0.3.*` tags remain valid checkouts; tip for new clones is `skills-v0.5.0`.
- Pairs with vault alpha **vault-v0.5.0**.
## 0.3.58 - 2026-08-21

### Changed
- OSS BootStrap menu **1** installs laptop-shared **`C:\Tools\merit-venv`** (same path as Private-Vault) â€” not assumed pre-installed; helps merit-demo / Flask while public `merit.ps1` stays PowerShell-first.
- Docs: `bootstrap_pathway.md` / BootStrap README / design note.

### Notes
- Pairs with vault **v1.8.73** Tools Python policy.

## 0.3.57 - 2026-08-21

### Added
- `TAG_PREFIX` file (`skills-v`) so vault `mXin` against this repo tags `skills-v{VERSION}`.
- Docs: after first clone, use `merit.ps1` / vault `mXin` â€” not raw git closeout (`bootstrap.design.md`, `bootstrap_pathway.md`).

### Changed
- Public pin â†’ **`skills-v0.3.57`** (pairs with vault **v1.8.72** for operator closeout tooling).

## 0.3.56 - 2026-08-21

### Added
- `docs/bootstrap_pathway.md` â€” annotated OSS BootStrap flowchart (cold start â†’ **T** / **P** handoff). Explicit: no Tools Python, no affiliate / `runtime out` on the public path. Links from BootStrap README, `bootstrap.design.md`, and README Start-here.
- `docs/bootstrap.design.md` â€” L1/L2/L3 host-agnostic instruction chain; **`cfg/agent_hosts.json`** registry (Cursor, ClaudeCode, Codex, VSCode, Hermes, OpenClaw, Paperclip, GrokBot, Devin) with auto-detect design.

### Changed
- Public pin â†’ **`skills-v0.3.56`**; menu **P** seeds vault **`v1.8.71`**.

## 0.3.55 - 2026-08-21

### Changed

- Cold-start docs: clone from bench folder (`mkdir C:\MyMeritApp` / `~/MyMeritApp`) in `BootStrap/README.md`, root README, HowTo Over Dinner, deploy, usage.
- Public pin / Portal tip â†’ **`skills-v0.3.55`**; menu **P** seeds vault **`v1.8.69`**.

### Notes

- `git clone` creates `merit-agent-skills` as a child of the current directory â€” start in the OSS bench folder.

## 0.3.54 - 2026-08-20

### Added

- **OSS device BootStrap** under `BootStrap/` (`MERIT_BootStrap.ps1` / `.cmd` / `.sh`): prereqs, `%MYMERITAPP%` bench (default `C:\MyMeritApp`), demo seed, validate, Private-Vault teaser + menu **P** seed into `~/dev` (pins vault `v1.8.68`).
- Docs: `docs/bootstrap.design.md`; BootStrap section in `docs/design.md`; Start-here row in `README.md`.
- Menu implementations for prereqs / bench skills pin / demo / OSS validate.

### Changed

- Public pin / Portal tip â†’ **`skills-v0.3.54`** (`VERSION`, `merit.ps1`, README, HowTo, deploy, onboard/mm-upgrade skills).
- Bench clone uses tag `skills-v0.3.54` (not floating `main`).

### Notes

- Root `merit.ps1` remains the MERIT CLI. BootStrap does not replace it.
- Cold start: clone this tag â†’ `BootStrap\MERIT_BootStrap.cmd` â†’ menu **T**/**P** with vault GitHub credentials.

## 0.3.53 - 2026-08-17

### Changed

- Pin `merit_ux@0.1.3` in `cfg/par_pins.free.json` (status tooltip + PREVIEW PSCR).
- `apps refresh` resyncs PAR pins + play shell from SSOT (never `app_logic/`).
- UserGuide Â§12 usage scaffold; `cfg/usage.json` template for community baseline.

## 0.3.52 - 2026-08-13

### Added

- Webpage-shell AP-MA-13: `merit.ps1 verify` / closeout FAIL DIY `merit-ux-brand` without `createAppShell`/`createBrandShell`. Play template carries `data-webpage-shell="createAppShell"`. Smoke asserts marker. Checklist: merit-prod `docs/IAR/plans/WEBPAGE_SHELL_COMPLIANCE.md`.
# 0.5.67

- Add cross-harness closeout enforcement contract, runners, adapters, IAR policy, and validation checklist.
- Add safe ownership/evidence handling and explicit host enforcement classifications.
# 0.5.68

- Make explicit release closeout validate, commit, and push before completion.
# 0.5.69

- Add `admin github access status|add|remove` for explicit collaborator permissions.
# 0.5.70

- Infer GitHub repository/user for admin access commands and prompt for permission/confirmation.
# 0.5.71

- Make inferred GitHub access status explicit when GitHub returns an empty 204 response.
# 0.5.72

- Forward consumer admin commands through the merit-demo wrapper and surface GitHub permission errors.
# 0.5.73

- Add shared MERIT access context to `where`, `surface`, and admin GitHub status.
# 0.5.74

- Make plain `merit.ps1 closeout` perform release closeout by default; retain `--validate-only` as the explicit exception.
# 0.5.75

- Ensure lifecycle hooks use validation-only closeout and never publish implicitly.
# 0.5.76

- Emit a CLI 3-3 report at the end of release and validation-only closeout.

## Historical release index

The repository contains older tagged releases whose original changelog sections were not preserved in the file. Their immutable tag history remains authoritative; this index makes the missing coverage explicit.

- `skills-v0.1.0`, `skills-v0.2.0`, and `skills-v0.3.0`–`skills-v0.3.58`: early OSS/Hub/consumer evolution releases.
- `skills-v0.5.0`–`skills-v0.5.34`: initial skills, installer, law-pack, and Hub iterations.
- `skills-v0.5.36`: post-0.5.34 maintenance release.
- `skills-v0.5.37`–`skills-v0.5.61`: skills, Hub, surface, closeout, and enforcement iterations.
- `skills-v0.5.62`–`skills-v0.5.76`: closeout, access, ownership, and release-policy iterations.

For exact historical details, use `git show skills-vX.Y.Z` and the tag annotation. New releases must use a dedicated `## [X.Y.Z]` section and are rejected by closeout when `VERSION` lacks changelog coverage.
