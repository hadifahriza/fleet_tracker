# Contributing

## Branches

| Branch | Purpose |
|---|---|
| `main` | Released code. Always releasable. Changes land only through a pull request from `dev` (or a hotfix) |
| `dev` | Integration branch. All work branches start here and merge back here. Kept green by CI |
| `feat/<short-name>` | New feature, e.g. `feat/geofence-editor` |
| `fix/<short-name>` | Bug fix |
| `docs/…`, `chore/…`, `refactor/…`, `test/…` | Everything else |

### Flow

```mermaid
flowchart LR
  F["feat/… · fix/… · docs/…"] -->|"PR, squash"| D[dev]
  D -->|"release PR, merge commit"| M[main]
  M -.->|"hotfix: merge main back"| D
```

1. **Start from `dev`:** `git switch dev && git pull`, then `git switch -c feat/<short-name>`.
2. **Open the PR against `dev`** (not `main`) and squash-merge it once CI is green.
3. **Release:** open a PR from `dev` to `main` and merge it with a **merge commit**, not a squash. Squashing would give `main` commits that `dev` doesn't have, and the next release PR would show old changes again.
4. **Hotfix:** branch `fix/<short-name>` from `main`, PR it into `main`, then merge `main` back into `dev` so the fix isn't lost on the next release.

## Commit messages: Conventional Commits

```
<type>(<scope>): <summary in imperative, ≤ 72 chars>

<optional body: what and why, not how>
```

- **type:** `feat`, `fix`, `docs`, `refactor`, `test`, `chore`, `perf`, `ci`, `build`
- **scope:** a feature or area: `tracking`, `routes_history`, `auth`, `settings`, `simulator`, `core`, `ci`

Examples:

```
feat(routes_history): add 1200x replay speed
fix(tracking): ignore out-of-order WebSocket samples
docs(adr): record decision to keep location foreground-only
```

Breaking changes: add `!` after the scope and a `BREAKING CHANGE:` footer.

## Code style

- `dart format .` before committing (CI checks hand-written files).
- `flutter analyze` must be clean. Strict casts, inference and raw types are on (`analysis_options.yaml`).
- **No business logic in widgets.** Widgets call controllers, and controllers call use cases.
- **No hard-coded UI text.** Add keys to `lib/l10n/app_en.arb` **and** `app_id.arb`.
- **Domain stays pure Dart.** The architecture test fails otherwise.
- Public classes and functions in `domain/` get `///` docs that explain *why*, not *what*.
- Prefer the simple solution you can explain in one paragraph.

## Generated code

After changing a `@freezed` model, an `@riverpod` provider, a Drift table or an ARB file:

```bash
dart run build_runner build --force-jit
flutter gen-l10n
```

Commit the generated files together with the change (see ADR-009).

## Adding a package

Add a row to the package register in [DECISIONS.md](DECISIONS.md) explaining why, in the same PR. PRs that add a dependency without a reason will be asked to remove it.

## Pull requests

1. Target `dev`. Keep PRs focused: one feature or fix.
2. Fill in **What / Why / How to test**, with screenshots for UI changes (light and dark).
3. Checklist:
   - [ ] `flutter analyze` clean
   - [ ] `flutter test` passes; new use cases have unit tests
   - [ ] Loading, empty and error states handled for new screens
   - [ ] Strings localized (en + id)
   - [ ] README / docs updated if behaviour or setup changed
4. CI (analyze, test, APK build) must be green. At least one review before merging. Squash-merge into `dev` with a Conventional Commit title; release PRs into `main` use a merge commit (see [Flow](#flow)).
