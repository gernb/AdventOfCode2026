//
//  Solution.swift
//  Day 11
//
//  Copyright © 2026 peter bohac. All rights reserved.
//

import Foundation

struct Instruction: CustomStringConvertible {
  let description: String
  let conditional: (Int) -> Bool
  let statement: (Int) -> Int
}
extension Instruction {
  init(line: String) {
    let parts = line.components(separatedBy: " ")
    let statement: (Int) -> Int
    if parts[3] == "+" {
      let value = Int(parts[4])!
      statement = { $0 + value }
    } else {
      let value = Int(parts[2])!
      statement = { value - $0 }
    }
    let conditional: (Int) -> Bool
    if parts.count < 6 {
      conditional = { _ in true }
    } else {
      let value = Int(parts[8])!
      conditional = parts[7] == "<" ? { $0 < value } : { $0 > value }
    }
    self.init(description: line, conditional: conditional, statement: statement)
  }
}

// MARK: - Part 1

extension Instruction {
  func evaluate(with acc: Int) -> Int {
    if conditional(acc) {
      statement(acc)
    } else {
      acc
    }
  }
}

enum Part1 {
  static func run(_ source: InputData) {
    let program = source.lines.map(Instruction.init(line:))
    var acc = 2026
    for instruction in program {
      acc = instruction.evaluate(with: acc)
    }
    print("Part 1 (\(source)): \(acc)")
  }
}

// MARK: - Part 2

enum Part2 {
  static func run(_ source: InputData) {
    print("Part 2 (\(source)): TODO")
  }
}
