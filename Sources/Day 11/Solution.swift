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

func clip(lower: Int, upper: Int, op: String, opValue: Int, satisfied: Bool) -> ClosedRange<Int>? {
  var lower = lower
  var upper = upper
  if satisfied {
    if op == "<" {
      upper = min(upper, opValue - 1)
    } else /* op == ">" */ {
      lower = max(lower, opValue + 1)
    }
  } else /* satisfied == false */ {
    if op == "<" {
      lower = max(lower, opValue)
    } else /* op == ">" */ {
      upper = min(upper, opValue)
    }
  }
  return lower <= upper ? lower...upper : nil
}

func merge(ranges: [ClosedRange<Int>]) -> [ClosedRange<Int>] {
  guard ranges.count > 1 else {
    return ranges
  }
  let sorted = ranges.sorted(by: { $0.lowerBound < $1.lowerBound })
  var merged = [sorted[0]]
  for range in sorted.dropFirst() {
    let prev = merged.last!
    if range.lowerBound <= prev.upperBound + 1 {
      merged.removeLast()
      merged.append(prev.lowerBound ... max(prev.upperBound, range.upperBound))
    } else {
      merged.append(range)
    }
  }
  return merged
}

enum Part2 {
  static func run(_ source: InputData) {
    var ranges: [ClosedRange<Int>] = [2026...2026]
    for line in source.lines.reversed() {
      let parts = line.components(separatedBy: " ")
      let values = parts.compactMap { Int($0) }
      let op = parts[3]
      let conditional = parts.count > 5 ? parts[7] : nil

      var next: [ClosedRange<Int>] = []
      for range in ranges {
        let (lower, upper) = if op == "+" {
          (range.lowerBound - values[0], range.upperBound - values[0])
        } else {
          (values[0] - range.upperBound, values[0] - range.lowerBound)
        }
        if let conditional {
          if let taken = clip(lower: lower, upper: upper, op: conditional, opValue: values[1], satisfied: true) {
            next.append(taken)
          }
          if let skipped = clip(lower: range.lowerBound, upper: range.upperBound, op: conditional, opValue: values[1], satisfied: false) {
            next.append(skipped)
          }
        } else {
          next.append(lower ... upper)
        }
      }
      ranges = merge(ranges: next)
    }
    let count = ranges.map(\.count).reduce(0,+)
    print("Part 2 (\(source)): \(count)")
  }
}
