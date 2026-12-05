//
//  InputData.swift
//  Day 04
//
//  Copyright © 2026 peter bohac. All rights reserved.
//

struct InputData: CustomStringConvertible {
    static let day = 4
    static func part1(_ challengeData: String?) -> [Self?] {[
        .example,
        challengeData.map { Self(name: "challenge", data: $0) }
    ]}
    static func part2(_ challengeData: String?) -> [Self?] {[
        .example2,
        challengeData.map { Self(name: "challenge", data: $0) }
    ]}

    let name: String
    let data: String

    var lines: [String] { data.components(separatedBy: .newlines) }
    var description: String { name }

    static let example = Self(
        name: "example",
        data:
"""
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
""")

  static let example2 = Self(
    name: "example2",
    data:
"""
rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r
""")
}
