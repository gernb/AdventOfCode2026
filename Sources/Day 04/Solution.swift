//
//  Solution.swift
//  Day 04
//
//  Copyright © 2026 peter bohac. All rights reserved.
//

import Foundation

// MARK: - Part 1

typealias Barcode = String

func makeBarcode(length: Int, instructions: String) -> Barcode {
  let count = Int(ceil(Float(length) / Float(instructions.count)))
  return String(repeating: instructions, count: count)
}

extension Barcode {
  func instructions() -> Set<Character> {
    reduce(into: []) { result, char in
      result.insert(char)
    }
  }

  func findShortestSubstring() -> Self {
    guard let first = first else {
      return ""
    }
    let indicies = self.indices.compactMap { self[$0] == first ? $0 : nil }
    for index in indicies.dropFirst() {
      let instructions = String(self[startIndex ..< index])
      let barcode = makeBarcode(length: count, instructions: instructions)
      if barcode.matches(self) {
        return instructions
      }
    }
    return self
  }

  func matches(_ barcode: Barcode) -> Bool {
    guard count >= barcode.count else {
      return false
    }
    let characters = Array(self)
    for (index, char) in barcode.enumerated() {
      if char == "?" {
        continue
      }
      if characters[index] != char {
        return false
      }
    }
    return true
  }
}

struct CombinationsSequence<C: Collection>: Sequence, IteratorProtocol {
  let source: C
  var firstIteration = true
  var finished: Bool
  var positions: [C.Index]

  init(source: C, length: Int) {
    self.source = source
    self.finished = source.isEmpty
    self.positions = Array(repeating: source.startIndex, count: length)
  }

  mutating func next() -> [C.Element]? {
    if firstIteration {
      firstIteration = false
    } else {
      // Update indices for next combination.
      finished = true
      for i in positions.indices.reversed() {
        source.formIndex(after: &positions[i])
        if positions[i] != source.endIndex {
          finished = false
          break
        } else {
          positions[i] = source.startIndex
        }
      }
    }
    return finished ? nil : positions.map { source[$0] }
  }
}

extension Set {
  func combinations(length: Int) -> CombinationsSequence<Self> {
    CombinationsSequence(source: self, length: length)
  }
}

enum Part1 {
  static func run(_ source: InputData) {
    let instructions = source.lines.map { input in
      var tokens = input.instructions()
      if tokens.subtracting("?").count <= 1 {
        let instruction = tokens.first(where: { $0 != "?" }) ?? "r"
        return String(instruction)
      }
      if tokens.contains("?") == false {
        return input.findShortestSubstring()
      }
      tokens.remove("?")
      var length = tokens.count
      while true {
        for combination in tokens.combinations(length: length) {
          let instructions = String(combination)
          if makeBarcode(length: input.count, instructions: instructions).matches(input) {
            return instructions
          }
        }
        length += 1
      }
    }
    let answer = instructions.map(\.count).reduce(0, +)
    print("Part 1 (\(source)): \(answer)")
  }
}

// MARK: - Part 2

extension Array {
  func chunked(into size: Int) -> [[Element]] {
    stride(from: 0, to: count, by: size).map {
      Array(self[$0 ..< Swift.min($0 + size, count)])
    }
  }
}

enum Part2 {
  static func run(_ source: InputData) {
    let input = Array(source.lines.joined())

    func allMatch(_ chunks: [[Character]]) -> Bool {
      for index in chunks[0].indices {
        let column = chunks.map { index < $0.endIndex ? $0[index] : "?" }
        let chars = column.reduce(into: Set()) { result, char in
          if char != "?" {
            result.insert(char)
          }
        }
        if chars.count > 1 {
          return false
        }
      }
      return true
    }

    var length = 2
    while true {
      let chunks = input.chunked(into: length)
      if allMatch(chunks) {
        break
      }
      length += 1
    }

    print("Part 2 (\(source)): \(length)")
  }
}
