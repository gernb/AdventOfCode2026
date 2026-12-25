//
//  InputData.swift
//  Day 09
//
//  Copyright © 2026 peter bohac. All rights reserved.
//

struct InputData: CustomStringConvertible {
    static let day = 9
    static func part1(_ challengeData: String?) -> [Self?] {[
      .example, .example2, .example3,
      challengeData.map { Self(name: "challenge", data: $0) }
    ]}
    static func part2(_ challengeData: String?) -> [Self?] {[
      .example, .example3,
      challengeData.map { Self(name: "challenge", data: $0) }
    ]}

    let name: String
    var expectedPart1PrintTime: Int? = nil
    var expectedPart2PrintTime: Int? = nil
    let data: String

    var lines: [String] { data.components(separatedBy: .newlines) }
    var description: String { name }

  static let example = Self(
    name: "example",
    expectedPart1PrintTime: 290521,
    expectedPart2PrintTime: 662985,
    data:
"""
...#..
......
F...F.
L..7..
......
...#..
""")
  static let example2 = Self(
    name: "example2",
    expectedPart1PrintTime: 50104,
    data:
"""
F-7
|#|
L-J
""")
  static let example3 = Self(
    name: "example3",
    expectedPart1PrintTime: 1853455,
    expectedPart2PrintTime: 2663193,
    data:
"""
..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
..........
""")
}
