// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "SchemeGeneratorPlugin",
  platforms: [.macOS(.v12)],
  products: [
    .plugin(name: "SchemeGeneratorPlugin", targets: ["Scheme Generator"]),
  ],
  targets: [
    // `Target.plugin(...)` takes no `swiftSettings:`, so the plugin target gets only the Swift 6 language mode below.
    // Its pure core is still compiled with `strictSettings` through the test target and the benchmarks, which link it.
    .plugin(
      name: "Scheme Generator",
      capability: .command(
        intent: .custom(
          verb: "scheme-generator",
          description: "Generate Xcode Schemes based on Package.swift products and schemeGenerator.json"
        ),
        permissions: [
          .writeToPackageDirectory(reason: "This plug-in need to update the schemes in the schemesDirectory folder definied in your configuration file."),
        ]
      ),
      path: "Plugins/SchemeGeneratorPlugin"
    ),
    // The plugin's pure logic, tested on its own: Tests/SchemeGeneratorTests/Core is a symlink to
    // Plugins/SchemeGeneratorPlugin/Core, since a test target cannot depend on a plugin target.
    .testTarget(
      name: "SchemeGeneratorTests",
      path: "Tests/SchemeGeneratorTests",
      swiftSettings: strictSettings
    ),
  ],
  swiftLanguageModes: [.v6]
)

// Swift 6.2 settings (SE-0458 strict memory safety, SE-0335 ExistentialAny, SE-0409 InternalImportsByDefault,
// SE-0444 MemberImportVisibility, SE-0480 warning control), on every first-party target that accepts `swiftSettings`.
var strictSettings: [SwiftSetting] {
  [
    .strictMemorySafety(),
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("InternalImportsByDefault"),
    .enableUpcomingFeature("MemberImportVisibility"),
    .treatAllWarnings(as: .error),
  ]
}
