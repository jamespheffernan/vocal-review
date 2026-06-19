import Foundation

public enum ReviewFixtures {
  public static let project = ProjectSnapshot(
    id: "p_fixture",
    name: "Turf Review packet publish",
    folder: "Turf Review",
    remainingTaskCount: 3,
    stalled: true,
    tasks: [
      TaskSnapshot(id: "t_fixture_1", name: "Publish repo-backed review packet", tags: ["Turf Review", "Computer"]),
      TaskSnapshot(id: "t_fixture_2", name: "Verify native queue shows pending decisions", flagged: true, tags: ["iPad"]),
      TaskSnapshot(id: "t_fixture_3", name: "Add the review URL to the digest", tags: ["Turf Review", "Reference"])
    ],
    obsidianExcerpt: "## Pulse Check - 2026-06-14\nNeeds source provenance and a real Turf Review URL before review."
  )
}
