# Release process and release-notes rules

Single source for how a version is released and how GitHub release notes are written.
Version numbers live in `pubspec.yaml` + `kAppVersion`; detailed per-version history
lives in [`CHANGELOG.md`](../CHANGELOG.md).

## Release notes: who reads them and what goes in

**Audience:** end users of the app who come to the Releases page to update or install.
Notes are not a status report for maintainers or contributors.

**Shape (keep it short — one screen):**

1. `## <version> — <YYYY-MM-DD>` heading.
2. One or two lines about the download: signed APKs are attached;
   `arm64-v8a` (most phones), `armeabi-v7a`, `x86_64`, `universal`; whether installing
   over the previous version keeps data (only when true); Android only / local sync
   when relevant.
3. `### Changes since <previous version>` (for a first release: `### What's included`)
   with 4–8 short bullets written from the user's side: what they can do now or what
   was fixed. Present tense, plain English.
4. Optional `### Known limitations` only for a first release or when limitations
   change; do not repeat unchanged limitations in every patch.

**Facts only, no internals:**

- Every claim must match shipped code and assets (do not promise unverified behavior).
- No ADR numbers or links, no internal file/docs links, no test counts, no
  `flutter analyze`/`flutter test`/CI/gitleaks mentions, no "Verification" section,
  no commit hashes, no signing-key jargon ("upload key"), no marketing fluff.
- Language: English (primary public language, ADR-082), UTF-8.
- Release notes are a short digest; do not paste the whole `CHANGELOG.md`.
- Published assets are immutable. Notes may be corrected via API/UI for factual errors,
  encoding/formatting glitches or typos.

**Template:**

```markdown
## 1.2.0 — 2026-01-15

Signed APKs are below: `arm64-v8a` (most phones), `armeabi-v7a`, `x86_64`,
`universal`. Installs over 1.1.2 and keeps your data.

### Changes since 1.1.2

- One user-visible change per bullet, concrete and verifiable.
```

## Release checklist

1. Bump `version:` in `pubspec.yaml` and `kAppVersion` in `lib/core/app_info.dart`
   together; update `CHANGELOG.md`; run `tool/docs_check.ps1` after doc edits.
2. `flutter analyze`, then `flutter test --timeout 60s` (separate shell calls).
3. Build split-per-abi + universal; copy
   `TasteMemory-<ver>-<abi|universal>.apk` next to the Gradle outputs; confirm the APK
   is signed with the release keystore (`apksigner verify --print-certs`, not debug).
4. Do not attach a separate checksums file: GitHub shows the SHA-256 digest of every
   release asset on the release page, and the API returns it in the asset `digest`
   field.
5. Before installing, check `adb devices`. If the list is empty, report the missing
   device as a blocker immediately and do not start `adb install` — it waits for a
   device indefinitely instead of failing. Otherwise install
   `TasteMemory-<ver>-arm64-v8a.apk` with `adb install -r`, launch it, verify the
   process stays alive and logcat has no `FATAL EXCEPTION` / `E/flutter`. If no device
   is connected, report it as a blocker instead of claiming the check passed.
6. Commit (Conventional Commit), tag `v<ver>`. Push `main` and tags only when the owner
   asks for a release/push.
7. Create a **draft** GitHub release for tag `v<ver>`, title `TasteMemory <ver>`, body
   per the rules above. Attach the four named APKs while it is a draft (assets from the
   final build; do not rebuild after uploading), then publish it
   (`draft=false`, not prerelease unless the owner asks). Immutable releases are
   enabled for the repository: published assets and the tag are locked, so nothing can
   be added, replaced or deleted afterwards; a bad release needs a new version
   (deleting it does not free the tag name).
8. Verify through the API: tag, 4 APKs (each with a non-empty `digest`), `draft=false`,
   `immutable=true`, and that the body contains no control characters (e.g. `0x1A`)
   and keeps `—`/`→`/Cyrillic intact.

## API/Windows gotchas

- `gh` may be absent; use the GitHub REST API with the token from
  `git credential fill` (`https://github.com`) — never print the token.
- Windows PowerShell mangles non-ASCII literals passed through the console. Write the
  release body to a UTF-8 file first, read it with
  `[System.IO.File]::ReadAllText(path, [Text.Encoding]::UTF8)`, JSON-encode it and send
  the UTF-8 bytes with `Content-Type: application/json; charset=utf-8`.
