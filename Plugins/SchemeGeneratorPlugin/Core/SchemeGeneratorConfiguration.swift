// `public`: `FileURL` (an alias of `URL`) appears in public declarations (SE-0409).
public import Foundation

// `Sendable` (SE-0302), like `ToolConfiguration` and `SchemePlan`: plain values the async `performCommand` may pass
// across isolation domains.
public struct SchemeGeneratorConfiguration: Codable, CustomStringConvertible, Sendable {
  var schemesDirectory: FileURL?
  var verbose: Bool
  var excludedSchemes: [String]
  var overwriteAlreadyGeneratedSchemes: Bool
  var removeNotGeneratedSchemes: Bool
  
  public var description: String {
    """
SchemeGeneratorConfiguration:
schemesDirectory: \(schemesDirectory?.path ?? "nil")
verbose: \(verbose)
overwriteAlreadyGeneratedSchemes: \(overwriteAlreadyGeneratedSchemes)
removeNotGeneratedSchemes: \(removeNotGeneratedSchemes)
"""
  }
  
  public init(schemesDirectory: FileURL? = nil, verbose: Bool = false, excludedSchemes: [String] = [], overwriteAlreadyGeneratedSchemes: Bool = false, removeNotGeneratedSchemes: Bool = false) {
    self.schemesDirectory = schemesDirectory
    self.verbose = verbose
    self.excludedSchemes = excludedSchemes
    self.overwriteAlreadyGeneratedSchemes = overwriteAlreadyGeneratedSchemes
    self.removeNotGeneratedSchemes = removeNotGeneratedSchemes
  }
}
