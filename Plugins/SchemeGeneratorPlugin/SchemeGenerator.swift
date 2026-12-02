import Foundation
import PackagePlugin

struct SchemeGenerator {
  // MARK: - Public
  static func generateSchemes(_ packageDirectory: FileURL, _ arguments: [String], _ productNames: [String], _ packageTempFolder: FileURL) {
    /// Load Tool Configuration
    let toolConfigFileURL: FileURL = packageTempFolder.appendingPathComponent("config.json")
    var toolConfig = getDefaultConfigurationName(toolConfigFileURL)
    
    /// Prepare configuration
    toolConfig = updateDefaultConfigFileName(arguments, toolConfig)
    saveToolConfig(toolConfig, toolConfigFileURL)
    let configurationFileURL = getConfigurationFileURL(packageDirectory, arguments, toolConfig.defaultConfigFileName)
    if FileManager.default.fileExists(atPath: configurationFileURL.path) == false {
      createDefaultConfiguration(configurationFileURL)
    }
    let config = loadConfiguration(configurationFileURL)
    let schemesDirectory = validateConfiguration(config, configurationFileURL)
    
//    if config.verbose { print("toolConfigFileURL:", toolConfigFileURL.path) }
    if config.verbose { print(toolConfig) }

    /// Prepare productNames
    toolConfig = testProductNamesContent(productNames, packageTempFolder, config, toolConfig)
    saveToolConfig(toolConfig, toolConfigFileURL)

    let filteredProductNames = filterUsefullProducts(productNames, config, schemesDirectory)
    if config.verbose {
      print("Schemes that will be created:")
      print(filteredProductNames.joined(separator: "\n"))
    }
    
    // Generate Schemes Files
    generateSchemesFiles(filteredProductNames, schemesDirectory)
  }
  
  // MARK: - Private

  // MARK: Tool Configuration
  private static func saveToolConfig(_ toolConfig: ToolConfiguration, _ toolConfigFileURL: FileURL) {
    do {
      let data = try JSONEncoder().encode(toolConfig)
      try data.write(to: toolConfigFileURL, options: [.atomic])
    } catch {
      Diagnostics.emit(.warning, "Failed to write ToolConfiguration file.")
    }
  }
  
  private static func getDefaultConfigurationName(_ toolConfigFileURL: FileURL) -> ToolConfiguration {
    if FileManager.default.fileExists(atPath: toolConfigFileURL.path) {
      do {
        let data = try Data(contentsOf: toolConfigFileURL)
        let toolConfig = try JSONDecoder().decode(ToolConfiguration.self, from: data)
        return toolConfig
      } catch {
        Diagnostics.emit(.error, "Failed to load ToolConfiguration file.")
      }
    }
    let toolConfig = ToolConfiguration()
    saveToolConfig(toolConfig, toolConfigFileURL)
    return toolConfig
  }

  // MARK: Configuration
  private static func updateDefaultConfigFileName(_ arguments: [String], _ toolConfig: ToolConfiguration) -> ToolConfiguration {
    var toolConfig = toolConfig
    toolConfig.defaultConfigFileName = PluginArguments.configurationFileName(arguments, current: toolConfig.defaultConfigFileName)
    return toolConfig
  }
  
  private static func getConfigurationFileURL(_ packageDirectory: FileURL, _ arguments: [String], _ configurationFileName: String) -> FileURL {
    let configurationFileURL = packageDirectory.appendingPathComponent(configurationFileName)
    return configurationFileURL
  }

  private static func createDefaultConfiguration(_ configurationFileURL: FileURL) {
    if FileManager.default.fileExists(atPath: configurationFileURL.path) == false {
      Diagnostics.emit(.error, "Missing a configuration file at \(configurationFileURL.path)(example: https://github.com/mackoj/SchemeGeneratorPlugin/blob/main/schemeGenerator.json).")
      Diagnostics.emit(.error, "We will generate a default one for you but you will need to set it schemesDirectory value.")
      let defaultConf: Data
      do {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        defaultConf = try encoder.encode(SchemeGeneratorConfiguration())
      } catch {
        fatalError(.error, "Failed to encode a default configuration.")
      }
      do {
        try defaultConf.write(to: configurationFileURL, options: [.atomic])
      } catch {
        fatalError(.error, "Failed to encode write a default configuration at \(configurationFileURL.path)")
      }
    }
  }

  private static func loadConfiguration(_ configurationFileURL: FileURL) -> SchemeGeneratorConfiguration{
    var config: SchemeGeneratorConfiguration
    do {
      config = try JSONDecoder().decode(SchemeGeneratorConfiguration.self, from: try Data(contentsOf: configurationFileURL))
    } catch {
      fatalError(.error, "Failed to decode JSON file \(configurationFileURL.path)")
    }
    
    if config.verbose { print(config) }
    return config
  }

  /// The configured `schemesDirectory`, unwrapped once here so the steps after it need no force unwrap.
  private static func validateConfiguration(_ config: SchemeGeneratorConfiguration, _ configurationFileURL: FileURL) -> FileURL {
    guard let schemesDirectory = config.schemesDirectory else {
      fatalError(.error, "schemesDirectory in \(configurationFileURL.path) should not be empty")
    }
    return schemesDirectory
  }
  
  // MARK: Product Names
  private static func testProductNamesContent(_ productNames: [String], _ packageTempFolder: FileURL, _ config: SchemeGeneratorConfiguration, _ toolConfig: ToolConfiguration) -> ToolConfiguration {
    var toolConfig = toolConfig
    if productNames.isEmpty {
      fatalError(.warning, "No products found.")
    }
    Diagnostics.emit(.remark, "Found \(productNames.count) products.")
    
    let hash = ProductNamesHash.hash(productNames)
    
    if toolConfig.lastProductNamesHash != hash {
      toolConfig.lastProductNamesHash = hash
    } else if config.overwriteAlreadyGeneratedSchemes == false {
      fatalError(.remark, "There is no change in products list.")
    } else {
      print("Schemes will be overwritten")
    }
    return toolConfig
  }

  private static func filterUsefullProducts(_ productNames: [String], _ config: SchemeGeneratorConfiguration, _ schemesDirectory: FileURL) -> [String] {
    if FileManager.default.fileExists(atPath: schemesDirectory.path) == false {
      do {
        try FileManager.default.createDirectory(at: schemesDirectory, withIntermediateDirectories: true)
      } catch {
        fatalError(.error, "Schemes output directory(\(schemesDirectory.path)) don't exist and failed to created it.")
      }
    }
    
    // List all the already present schemes files
    // Compare to what to generate and following config update only what necessary
    var content: [FileURL]
    do {
      content = try FileManager.default.contentsOfDirectory(at: schemesDirectory, includingPropertiesForKeys: nil)
    } catch {
      fatalError(.error, "Failed to get contentsOfDirectory at \(schemesDirectory.path)")
    }
    let existingSchemes = content.compactMap { SchemeNaming.schemeName(fileName: $0.lastPathComponent) }
    let plan = SchemePlan(
      productNames: productNames,
      existingSchemes: existingSchemes,
      excludedSchemes: config.excludedSchemes,
      overwriteAlreadyGeneratedSchemes: config.overwriteAlreadyGeneratedSchemes,
      removeNotGeneratedSchemes: config.removeNotGeneratedSchemes
    )

    // force overwrite already existing schemes
    if config.overwriteAlreadyGeneratedSchemes {
      print("Schemes that will be overwriten:")
      print(plan.toOverwrite.joined(separator: "\n"))
    }
    
    // remove obsolete schemes
    if plan.toRemove.isEmpty == false, config.verbose {
      print("Schemes that will be removed:")
      print(plan.toRemove.joined(separator: "\n"))
    }
    for libraryName in plan.toRemove {
      let schemeToDeleteURL = schemesDirectory.appendingPathComponent(SchemeNaming.fileName(scheme: libraryName))
      do {
        try FileManager.default.removeItem(at: schemeToDeleteURL)
      } catch {
        Diagnostics.emit(.error, "Failed to delete scheme \(libraryName) at \(schemeToDeleteURL.path)")
      }
    }
    return plan.toWrite
  }
  
  // MARK: Generate Schemes
  private static func generateSchemesFiles(_ productNames: [String], _ schemesDirectory: FileURL) {
    for libraryName in productNames {
      let librarySchemeURL = schemesDirectory.appendingPathComponent(SchemeNaming.fileName(scheme: libraryName))
      FileManager.default.createFile(atPath: librarySchemeURL.path, contents: nil)
      var libraryScemeFileHandle: FileHandle
      do {
        libraryScemeFileHandle = try FileHandle(forWritingTo: librarySchemeURL)
      } catch {
        fatalError(.error, "Failed to create fileHandle for \(libraryName) at \(librarySchemeURL.path)")
      }
      
      let outputData = XcschemeTemplate.renderData(productName: libraryName)
      do {
        try libraryScemeFileHandle.write(contentsOf: outputData)
      } catch {
        let bf = ByteCountFormatter()
        fatalError(.error, "Failed to write \(bf.string(fromByteCount: Int64(outputData.count))) in fileHandle for \(libraryName) at \(librarySchemeURL.path)")
      }
      do {
        try libraryScemeFileHandle.close()
      } catch {
        fatalError(.error, "Failed to close fileHandle for \(libraryName) at \(librarySchemeURL.path)")
      }
    }
  }
}
