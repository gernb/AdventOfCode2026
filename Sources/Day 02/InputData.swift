//
//  InputData.swift
//  Day 02
//
//  Copyright © 2026 peter bohac. All rights reserved.
//

struct InputData: CustomStringConvertible {
    static let day = 2
    static func part1(_ challengeData: String?) -> [Self?] {[
      .example1, .example2, .example3, .example4,
        challengeData.map { Self(name: "challenge", data: $0) }
    ]}
    static func part2(_ challengeData: String?) -> [Self?] {[
      .example5, .example6, .example7, example8,
        challengeData.map { Self(name: "challenge", data: $0) }
    ]}

    let name: String
    let data: String

    var lines: [String] { data.components(separatedBy: .newlines) }
    var description: String { name }

  static let example1 = Self(
    name: "example1",
    data: "obbvb"
  )
  static let example2 = Self(
    name: "example2",
    data: "roygbv"
  )
  static let example3 = Self(
    name: "example3",
    data: "vbgyor"
  )
  static let example4 = Self(
    name: "example4",
    data: "vvvvvv"
  )

  static let example5 = Self(
    name: "example5",
    data: "rybryb"
  )
  static let example6 = Self(
    name: "example6",
    data: "vrvbvg"
  )
  static let example7 = Self(
    name: "example7",
    data: "groovyyoyo"
  )
  static let example8 = Self(
    name: "example8",
    data: "roygbvroygbvroygbv"
  )
}
