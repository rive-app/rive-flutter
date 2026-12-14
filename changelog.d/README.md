# Changelog fragments

PRs never edit `CHANGELOG.md` directly. A PR that changes the `rive` package for the people who use it adds a fragment file here, and the release turns the fragments into the new version's section with `dev/combine_flutter_changelog.py` in the rive monorepo. Concurrent PRs no longer conflict on the changelog.

## When to add one

Only for a change someone using `rive` in their app will notice: a bug fix, a breaking change, a new or changed public API, or a performance improvement.

No fragment for a feature or change made for the Rive editor, a refactor, tests or CI. C++ runtime changes get none either: the release covers them with one runtime update bullet. When in doubt, ask whether a Flutter developer reading the release notes needs to know.

A fix for an issue reported on [rive-app/rive-flutter](https://github.com/rive-app/rive-flutter/issues) gets a fragment ending with `See [#N](https://github.com/rive-app/rive-flutter/issues/N).` It goes here and in the monorepo's `packages/rive_native/changelog.d` when it changed `rive_native` code, C++ included, and here alone when it changed only the `rive` package. Other `rive_native` changes that users of `rive` see also get a fragment in both packages.

## Writing one

Name the file `<branch>.<section>.md`: your branch name with `/` replaced by `-`, and a section of `changes`, `performance` or `fixes`. For example `flutter-file-loader-dispose.fixes.md`. A PR with entries in two sections adds two files. Never add a bullet to someone else's fragment: two PRs editing one file conflict again.

The file holds one or more `- ` bullets, written as they will appear in the changelog. Start with the platform when the change is platform-specific, say what happens now and what happened before, and start breaking changes with `Breaking:`. Indent a bullet's wrapped lines and code blocks with spaces; the script refuses any other line, preview included.

```markdown
- Web: `File.enums` returns an empty list after `dispose()`, as on native. It threw a `TypeError`.
```

To see the section the next release would write, pass its version (not the current one) and run from the monorepo root:

```sh
dev/combine_flutter_changelog.py packages/rive_flutter <version> --preview
```
