# Scheme Generator

[![CI](https://github.com/mackoj/SchemeGeneratorPlugin/actions/workflows/ci.yml/badge.svg)](https://github.com/mackoj/SchemeGeneratorPlugin/actions/workflows/ci.yml)
[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fmackoj%2FSchemeGeneratorPlugin%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/mackoj/SchemeGeneratorPlugin)
[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fmackoj%2FSchemeGeneratorPlugin%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/mackoj/SchemeGeneratorPlugin)

**[Website](https://mackoj.github.io/SchemeGeneratorPlugin/)** ·
**[Performance](docs/performance.md)** ·
**[Architecture rules](docs/architecture-rules.md)**

Scheme Generator is a Swift Package Manager command plugin that writes a shared Xcode scheme (`.xcscheme`) for every
product in your `Package.swift`, and removes the schemes of products that are gone. It is a great tool for a project
that is modularized or that uses TCA.

* [Installation](#installation)
* [Basic usage](#basic-usage)
* [Configuration](#configuration)
* [CI](#ci)
* [How does it work?](#how-does-it-work)
* [Contributing](#contributing)

## Installation

Add it to the dependencies of the package whose products need schemes:

```swift
.package(url: "https://github.com/mackoj/SchemeGeneratorPlugin.git", from: "0.5.8"),
```

_Requires Xcode 26 or later, or another Swift 6.2+ toolchain (swift-tools-version 6.2). The package that uses the plugin
may keep an older swift-tools-version._

## Basic usage

The plugin will display messages and errors in **Xcode Report navigator**. 

| step | description | img |
| --- | --- | --- |
| 0 | To run it right click on the package you want to run it on. | ![Capture d’écran 2022-10-21 à 13 16 35](https://user-images.githubusercontent.com/661647/197189715-d810a52d-ce88-4371-9c9d-09d6d41fe883.png) |
| 1 | It will propose you to run it you can provide an optional argument(`--confFile newName.json`) that will allow you to change the name of the configuration file. Once change the new configuration file name will be stored |  ![Capture d’écran 2022-10-21 à 13 38 29](https://user-images.githubusercontent.com/661647/197189807-327b51b5-5f5b-4162-a433-a4c3215e67ec.png) |
| 2 | At first launch, it will ask for permission to write files into the schemesDirectory for it to work you have to select "Allow Command to Change Files". | <img width="361" alt="Capture d’écran 2022-10-21 à 01 35 07" src="https://user-images.githubusercontent.com/661647/200274173-e3e1e1f7-9d93-4a5e-ac4e-062e6cbc5200.png"> |

_If the `schemesDirectory` point to inside a workspace `project.xcworkspace/xcshareddata/xcschemes` you might need to restart Xcode to see all your schemes updated._

### How to use in CLI

You can then invoke the plugin from the root of your repository like so:

`swift package --allow-writing-to-package-directory scheme-generator`

This will generate schemes for all compatible targets defined in your package and write them in `schemesDirectory`.

The `--allow-writing-to-package-directory` option is required: without it SwiftPM stops the plugin, since writing to the package directory without explicit permission is a sandbox violation.

You can pass `--confFile newName.json` to `scheme-generator` in order to change the default path for the configuration. It will be saved so that you will not be required to input the configuration fileName at each launch.

## Configuration

To use it you have to set a configuration file at the root of your project named `schemeGenerator.json`.
This file contains these keys:
- `schemesDirectory`: A string that represents where the schemes will be saved(if you use TCA you can put it in workspace)
- `removeNotGeneratedSchemes`: A bool that represents if it should remove schemes that are no longer in Package.swift
- `overwriteAlreadyGeneratedSchemes`: A bool that represents if it should force the overwrite of schemes already present scheme
- `excludedSchemes`: An array of String that represents the **name** of the schemes files that already exist and should never be removed
- `verbose`: A bool that represents if it should print more information in the console

```json
{
  "schemesDirectory": "Project/project.xcworkspace/xcshareddata/xcschemes",
  "excludedSchemes": ["Target1Tests", "Target2Tests"],
  "removeNotGeneratedSchemes": true,
  "overwriteAlreadyGeneratedSchemes": false,
  "verbose": true
}
```

If a new configuration filename is used as explained in #basic-usage step 1. It will be saved so that you will not be required to input the configuration fileName at each launch. 

## CI

You can use it in CI to automatically generate your schemes.

`swift package --allow-writing-to-package-directory scheme-generator`

## How Does it Work?

It loads its configuration to figure out `what` it can do and `where` to apply it. Then it loads all the products from the `Package.swift`. Apply a filter to do just what is required then wrote the files in the `schemesDirectory`.

The scheme is based on a template. A run with an unchanged product list stops early (set `overwriteAlreadyGeneratedSchemes` to force it).

## Contributing

- `swift build --build-tests && swift test` tests the plugin's pure core (`Plugins/SchemeGeneratorPlugin/Core`, shared with the test target through a symlink); `scripts/smoke-test.sh` runs the plugin on a sample package.
- `swift test --package-path Architecture` checks the [architecture rules](docs/architecture-rules.md) written with [swift-llm-check](https://github.com/mackoj/swift-llm-check); see `CODING_STANDARDS.md`.
- `swift package --package-path Benchmarks benchmark` runs the benchmarks; see [docs/performance.md](docs/performance.md).
