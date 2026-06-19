import Foundation
import VocalReviewCore

public enum ObsidianRouter {
  public static func somedayScope(for project: ProjectSnapshot) -> SomedayScope {
    somedayScope(
      name: project.name,
      folder: project.folder,
      tags: project.tasks.flatMap(\.tags)
    )
  }

  public static func somedayScope(name: String, folder: String?, tags: [String]) -> SomedayScope {
    let haystack = [
      folder ?? "",
      name,
      tags.joined(separator: " ")
    ].joined(separator: " ").lowercased()

    if haystack.contains("kitchenlux") || haystack.contains("kitchen lux") || haystack.contains("kl ") {
      return .kitchenLux
    }
    return .general
  }
}
