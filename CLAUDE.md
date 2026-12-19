# WMATAUI.swift

SwiftUI colors, fonts, and roundel views for Washington Metro (WMATA) lines, built on
[WMATA.swift](https://github.com/emma-k-alexandra/WMATA.swift). Library-only Swift package; there is no app target.

## Build and test

```sh
swift build
swift test                                   # macOS only
swift test --enable-code-coverage            # profile: .build/out/Products/Debug/codecov/default.profdata
```

`swift test` can't target simulators or Mac Catalyst. Use `xcodebuild` for those, matching the CI matrix in
`.github/workflows/swift.yml` (iOS, macOS, Mac Catalyst, tvOS, visionOS, watchOS):

```sh
xcodebuild test -scheme WMATAUI -destination 'platform=iOS Simulator,name=iPhone 17'
xcodebuild test -scheme WMATAUI -destination 'platform=macOS,variant=Mac Catalyst'
```

When running several destinations in parallel, give each its own `-derivedDataPath`.

Docs: `swift package generate-documentation --target WMATAUI --include-extended-types`.

Lint: run `swiftlint` from the repo root before committing, and don't add new warnings. Neither CI nor
pre-commit runs it. `.build` and `.swiftpm` are excluded in `.swiftlint.yml`; without that exclusion SwiftLint
also lints every fetched dependency.

## Platform support

Minimums in `Package.swift`: iOS 15, macOS 12, Mac Catalyst 15, tvOS 15, watchOS 8, visionOS 1. Keep the
"Supported Platforms" list in `README.md` in sync. Don't add `@available` attributes at or below these minimums.

Platform-specific behavior to keep in mind:
- `WMATAUIFont` is `NSFont` on macOS and `UIFont` everywhere else, including Mac Catalyst.
- On tvOS, `.largeTitle` maps to `.title1`.
- `Font.TextStyle.extraLargeTitle`/`extraLargeTitle2` exist only on visionOS and fall through to `.body` in
  `WMATAUIFont.TextStyle.with(textStyle:)`.

## Code conventions

- Colors use `Color(.sRGB, red: n / 255, ...)`. Every non-0/1 component must be divided by 255.
- `Line.newStyle` uses the single-letter line names introduced 22 June 2025. Don't revert to two-letter codes.
- `Line` gets a retroactive `Comparable` conformance from `Line.allCases` (map legend order). Avoid force
  unwraps; a line missing from `allCases` sorts last.
- Use `#Preview` macros, not `PreviewProvider` structs. Previews in `PreviewProvider` count against coverage.
- SwiftLint config is in `.swiftlint.yml`: defaults, plus `.build`/`.swiftpm` excluded, URL-tolerant line length,
  `id` allowed as an identifier, and `cyclomatic_complexity` ignoring `switch` cases. Prefer config changes or
  `disable:next`/`disable:this` over blanket `swiftlint:disable` comments.
- pre-commit runs gitleaks, end-of-file-fixer, and trailing-whitespace.

## Documentation

DocC builds with no warnings; keep it that way. When writing ``` ``symbol`` ``` links:
- Separate path components with `/`, not `.` (``` ``WMATA/Line`` ```, not ``` ``WMATA.Line`` ```).
- Extended types are under their defining module: ``` ``SwiftUICore/Color`` ```, ``` ``SwiftUICore/Font`` ```,
  ``` ``WMATA/Line`` ```, ``` ``AppKit/NSFont/TextStyle`` ```. `Color` and `Font` are in SwiftUICore, not SwiftUI.
- Types without a page in this archive (standard library, `Font.TextStyle`, `UIFont` types in macOS-built docs,
  members accessed through the `WMATAUIFont` typealias) can't be linked; use code font instead.
- Document parameters by their internal name (`relativeTo style:` is documented as `- style:`).

## Tests

- Tests use XCTest plus [ViewInspector](https://github.com/nalexn/ViewInspector) (pinned exact) for view
  assertions. Migration to Swift Testing is tracked in #321. Until then, match the existing XCTest style.
- Assert on view contents, not existence: `XCTAssertNotNil` on a non-optional `some View` can never fail.
- Fonts set with `.font(_:)` are read with `.font()` on images and `.attributes().font()` on `Text`.
  Failure messages print every `Font` identically, so check the expected factor arithmetic carefully.
- Color tests must state the brand-guide value independently. Don't copy the constant from the source.
- `testDotSize` renders real windows and is skipped on Mac Catalyst and watchOS. Its expected sizes are
  per-platform.

## Git and PRs

- Never commit to `main`. Create a feature branch first. Changes land through PRs.
- Commit messages follow Conventional Commits (`feat:`, `fix:`, `refactor:`, `test:`, `chore:`, `chore(deps):`).
- Every commit in a PR needs a DCO `Signed-off-by:` trailer from a human (`git commit -s`), checked by
  `.github/workflows/dco.yml` and configured in `.github/dco-check.toml`. Only bots listed in `bots.allow` are
  exempt. AI agents must never add their own `Signed-off-by:`; the check rejects those commits.
- Dependabot handles dependency updates. Avoid hand-editing `Package.resolved` or pinned action SHAs.
