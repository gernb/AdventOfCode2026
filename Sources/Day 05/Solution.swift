//
//  Solution.swift
//  Day 05
//
//  Copyright © 2026 peter bohac. All rights reserved.
//

import Foundation

// MARK: - Part 1

struct Button {
  // display: the value on the display before pressing the button
  // returns the value on the display after pressing the button
  var press: (_ display: Int) -> Int
}

extension Button {
  // [A]
  static func input(_ value: Int) -> Self {
    .init { display in
      display * 10 + value
    }
  }

  // [*A]
  static func multiply(_ value: Int) -> Self {
    .init { display in
      display * value
    }
  }

  // [/A]
  static func divide(_ value: Int) -> Self {
    .init { display in
      display / value
    }
  }

  // [A->B]
  static func replace(_ value: Int, with other: Int) -> Self {
    .init { display in
      let newDisplay = String(display).replacingOccurrences(of: String(value), with: String(other))
      return Int(newDisplay)!
    }
  }

  // [oct]
  static func octal() -> Self {
    .init { display in
      let newDisplay = String(display, radix: 8)
      return Int(newDisplay)!
    }
  }

  // [bksp]
  static func backspace() -> Self {
    .init { display in
      display / 10
    }
  }
}

extension Button {
  static func parse(_ line: String) -> [Self] {
    line.components(separatedBy: " ").map {
      if let match = $0.wholeMatch(of: /\[(?<value>\d)\]/), let value = Int(match.value) {
        return .input(value)
      }
      if let match = $0.wholeMatch(of: /\[\*(?<value>\d)\]/), let value = Int(match.value) {
        return .multiply(value)
      }
      if let match = $0.wholeMatch(of: /\[\/(?<value>\d)\]/), let value = Int(match.value) {
        return .divide(value)
      }
      if let match = $0.wholeMatch(of: /\[(?<A>\d)->(?<B>\d)\]/), let a = Int(match.A), let b = Int(match.B) {
        return .replace(a, with: b)
      }
      if $0 == "[oct]" {
        return .octal()
      }
      if $0 == "[bksp]" {
        return .backspace()
      }
      fatalError()
    }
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

extension Collection {
  func combinations(length: Int) -> CombinationsSequence<Self> {
    .init(source: self, length: length)
  }
}

enum Part1 {
  static func run(_ source: InputData) {
    let buttons = Button.parse(source.data)
    var numbers: Set = [0]
    for combination in buttons.combinations(length: 3) {
      var display = 0
      for button in combination {
        display = button.press(display)
        numbers.insert(display)
      }
    }
    print("Part 1 (\(source)): \(numbers.reduce(0, +))")
  }
}

// MARK: - Part 2

enum Part2 {
  static func run(_ source: InputData) {
    let buttons = Button.parse(source.data)
    var numbers: Set = [0]
    var queue = [0]
    while let display = queue.popLast() {
      let nextDisplays = buttons.compactMap { button in
        let result = button.press(display)
        return result <= 9999 ? result : nil
      }
      for next in nextDisplays {
        if numbers.insert(next).inserted {
          queue.append(next)
        }
      }
    }
    print("Part 2 (\(source)): \(numbers.reduce(0, +))")
  }
}
