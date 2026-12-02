import Foundation
import PackagePlugin

@main
struct SchemeGeneratorPlugin: CommandPlugin {
  func performCommand(context: PackagePlugin.PluginContext, arguments: [String]) async throws {
    let productNames = context.package.products.map(\.name)
    // The URL properties replace `Path`-based `pluginWorkDirectory` and `directory`, deprecated in PackagePlugin 6.0.
    let packageTempFolder = context.pluginWorkDirectoryURL
    let packageDirectory = context.package.directoryURL
    
    SchemeGenerator.generateSchemes(packageDirectory, arguments, productNames, packageTempFolder)
    
    Diagnostics.emit(.remark, "Finished")
  }
}

func fatalError(_ severity: PackagePlugin.Diagnostics.Severity, _ description: String, file: StaticString = #file, line: UInt = #line) -> Never {
  Diagnostics.emit(severity, description)
  fatalError(file: file, line: line)
}
