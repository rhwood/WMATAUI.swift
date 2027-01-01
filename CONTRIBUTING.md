# Contributing to WMATAUI.swift

Thank you for your interest in contributing! Bug reports, feature requests, and pull requests are welcome.

## Reporting issues

Open an [issue](https://github.com/rhwood/WMATAUI.swift/issues) describing the problem or request. For bugs,
include the platform and OS version, the Xcode or Swift version, and the steps to reproduce.

Don't report security vulnerabilities in public issues. Follow the [security policy](SECURITY.md) instead.

## Developer Certificate of Origin

This project uses the [Developer Certificate of Origin](DCO.txt) (DCO) version 1.1. By contributing, you certify
that you wrote the contribution or otherwise have the right to submit it under this project's
[Apache License 2.0](LICENSE).

Certify each commit by adding a `Signed-off-by` trailer that matches the commit's author name and email:

```text
Signed-off-by: Jane Developer <jane@example.com>
```

Git adds the trailer for you when you commit with `-s` (`--signoff`):

```sh
git commit -s -m "fix: correct Silver line color"
```

A check runs on every pull request and fails if any commit is missing a sign-off. To sign off commits you've
already made:

```sh
git commit --amend --no-edit -s                  # the most recent commit
git rebase --signoff main                        # every commit on your branch
git push --force-with-lease
```

### AI-assisted contributions

You may use AI tools, but you are responsible for everything you submit. Only a person can certify the DCO:
review the AI-generated changes, then sign off yourself. AI tools must never add a `Signed-off-by` trailer,
and the DCO check rejects commits that carry one.

## Making changes

1. Fork the repository and create a branch from `main`.
2. Make your changes, adding or updating tests for any change in behavior.
3. Build and test:

   ```sh
   swift build
   swift test
   ```

   `swift test` runs on macOS only. CI also tests iOS, Mac Catalyst, tvOS, visionOS, and watchOS with
   `xcodebuild`, for example:

   ```sh
   xcodebuild test -scheme WMATAUI -destination 'platform=iOS Simulator,name=iPhone 17'
   ```

4. Run [SwiftLint](https://github.com/realm/SwiftLint) from the repository root and fix any new warnings:

   ```sh
   swiftlint
   ```

5. If you changed public API, check that the documentation builds without warnings:

   ```sh
   swift package generate-documentation --target WMATAUI --include-extended-types
   ```

6. Open a pull request against `main`.

[pre-commit](https://pre-commit.com) hooks are configured in `.pre-commit-config.yaml`. Install them with
`pre-commit install`.

## Commit messages

Use [Conventional Commits](https://www.conventionalcommits.org), for example `feat:`, `fix:`, `refactor:`,
`test:`, `docs:`, or `chore:`, and remember the sign-off:

```text
fix: correct Yellow Green line color

Use the value from the brand guide.

Signed-off-by: Jane Developer <jane@example.com>
```

## Dependencies

Dependabot updates dependencies and GitHub Actions monthly. Please don't edit `Package.resolved` or the pinned
action SHAs by hand.
