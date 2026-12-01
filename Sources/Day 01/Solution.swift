//
//  Solution.swift
//  Day 01
//
//  Copyright © 2026 peter bohac. All rights reserved.
//

import Foundation

// MARK: - Part 1

enum Part1 {
  static func run(_ source: InputData) {
    print("Part 1 (\(source)): ID count: \(source.lines.count)")
    let ids = source.lines.compactMap(Int.init)
    let groups = ids.reduce(into: [:]) { result, id in
      result[id, default: 0] += 1
    }
    let sorted = groups.keys.sorted { groups[$0, default: 0] > groups[$1, default: 0] }
    let mostCommon = sorted.prefix(3)
    print("Answer: \(mostCommon.reduce(1, *)), \(mostCommon)")
  }
}

// MARK: - Part 2

enum Part2 {
  static func run(_ source: InputData) {
    let ids = source.lines.compactMap(Int.init)
    let groups = ids.reduce(into: [:]) { result, id in
      result[id, default: 0] += 1
    }
    let sorted = groups.keys.sorted { groups[$0, default: 0] < groups[$1, default: 0] }
    let leastCommon = sorted.prefix(3)
    print("Part 2 (\(source)): \(leastCommon.reduce(1, *)), \(leastCommon)")
  }
}
