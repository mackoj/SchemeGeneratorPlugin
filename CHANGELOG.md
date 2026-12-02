# Changelog

## Unreleased

### Breaking

- The package now needs Swift 6.2 (Xcode 26) or later: `swift-tools-version` goes from 5.7 to 6.2, so the plugin can
  use the Swift 6 language mode and the `URL`-based PackagePlugin API. The packages that use the plugin may keep an
  older `swift-tools-version`. The command (`scheme-generator`), its `--confFile` argument and the
  `schemeGenerator.json` format are unchanged, and the generated schemes are byte-for-byte the same.

### Changed

- Swift 6 language mode everywhere. The test, benchmark and architecture targets also build with strict memory safety,
  `ExistentialAny`, `InternalImportsByDefault`, `MemberImportVisibility` and warnings as errors; a plugin target takes
  no `swiftSettings`, so the plugin is checked with the same flags through its test target and by hand.
- The plugin reads `pluginWorkDirectoryURL` and `package.directoryURL` instead of the `Path` properties deprecated in
  PackagePlugin 6.0.
- `SchemeGeneratorConfiguration`, `ToolConfiguration` and `SchemePlan` are `Sendable`.
- The "Schemes output directory … failed to create it" error now prints the directory's path instead of
  `Optional(file://…)`.
