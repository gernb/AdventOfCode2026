//
//  InputData.swift
//  Day 03
//
//  Copyright © 2026 peter bohac. All rights reserved.
//

struct InputData: CustomStringConvertible {
    static let day = 3
    static func part1(_ challengeData: String?) -> [Self?] {[
        .example1, .example2, .example3, .example4, .example5, .example6, .example7, .example8, .example9, .example10,
        challengeData.map { Self(name: "challenge", data: $0) }
    ]}
    static func part2(_ challengeData: String?) -> [Self?] {[
      .example1, .example11, .example12, .example13, .example14, .example15, .example16, .example17,
        challengeData.map { Self(name: "challenge", data: $0) }
    ]}

    let name: String
    var expectedSquareCount: Int? = nil
    let data: String

    var lines: [String] { data.components(separatedBy: .newlines) }
    var description: String { name }

    static let example1 = Self(
        name: "example1",
        expectedSquareCount: 1,
        data:
"""
#...#
.....
.....
.....
#...#
""")
  static let example2 = Self(
    name: "example2",
    expectedSquareCount: 1,
    data:
"""
.#..#
.....
.....
.#..#
.....
""")
  static let example3 = Self(
    name: "example3",
    expectedSquareCount: 1,
    data:
"""
.....
.....
.##..
.##..
.....
""")
  static let example4 = Self(
    name: "example4",
    expectedSquareCount: 1,
    data:
"""
#.###
.##.#
##.##
.#.#.
.##.#
""")
  static let example5 = Self(
    name: "example5",
    expectedSquareCount: 2,
    data:
"""
#..#
.##.
.##.
#..#
""")
  static let example6 = Self(
    name: "example6",
    expectedSquareCount: 2,
    data:
"""
#...#
.....
..#.#
.....
#.#.#
""")
  static let example7 = Self(
    name: "example7",
    expectedSquareCount: 2,
    data:
"""
#...#..
.......
..#...#
.......
#...#..
.......
..#...#
""")
  static let example8 = Self(
    name: "example8",
    expectedSquareCount: 2,
    data:
"""
.##..
.##.#
.....
#.##.
..##.
""")
  static let example9 = Self(
    name: "example9",
    expectedSquareCount: 5,
    data:
"""
#.#.#
.....
#.#.#
.....
#.#.#
""")
  static let example10 = Self(
    name: "example10",
    expectedSquareCount: 30,
    data:
"""
#####
#####
#####
#####
#####
""")

  static let example11 = Self(
    name: "example11",
    expectedSquareCount: 1,
    data:
"""
.#...
....#
.....
#....
...#.
""")
  static let example12 = Self(
    name: "example12",
    expectedSquareCount: 1,
    data:
"""
..#..
.....
#...#
.....
..#..
""")
  static let example13 = Self(
    name: "example13",
    expectedSquareCount: 1,
    data:
"""
....#..
.......
#......
.......
......#
.......
..#....
""")
  static let example14 = Self(
    name: "example14",
    expectedSquareCount: 6,
    data:
"""
#..#..#
.......
.......
#..#..#
.......
.......
#..#..#
""")
  static let example15 = Self(
    name: "example15",
    expectedSquareCount: 6,
    data:
"""
..#....
....#..
.#....#
...#...
#....#.
..#....
....#..
""")
  static let example16 = Self(
    name: "example16",
    expectedSquareCount: 5,
    data:
"""
#.###
.##.#
##.##
.#.#.
.##.#
""")
  static let example17 = Self(
    name: "example17",
    expectedSquareCount: 196,
    data:
"""
#######
#######
#######
#######
#######
#######
#######
""")
}
