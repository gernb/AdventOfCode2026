//
//  Solution.swift
//  Day 07
//
//  Copyright © 2026 peter bohac. All rights reserved.
//

import Foundation

// MARK: - Part 1

struct Coordinate: Hashable, CustomStringConvertible {
  let x: Int
  let y: Int
  var description: String { "\(x),\(y)" }

  func between(_ other: Self) -> Self {
    let xDiff = x - other.x
    let yDiff = y - other.y
    return .init(x: x - xDiff / 2, y: y - yDiff / 2)
  }
}
extension Coordinate {
  init?(string: any StringProtocol) {
    let parts = string.components(separatedBy: ",")
    guard parts.count == 2 else {
      return nil
    }
    guard let x = Int(parts[0]), let y = Int(parts[1]) else {
      return nil
    }
    self.x = x
    self.y = y
  }
}

func +(lhs: Coordinate, rhs: Coordinate) -> Coordinate {
  .init(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
}

enum Instruction {
  case coordinate(Coordinate)
  case delta(Coordinate, fromId: String)
  case between(String, String)

  init?(line: any StringProtocol) {
    let parts = line.components(separatedBy: " ")
    if line.starts(with: "is at") {
      let coord = Coordinate(string: parts[2])!
      self = .coordinate(coord)
      return
    }
    if line.starts(with: "is between") {
      let a = parts[2]
      let b = parts[4]
      if a < b {
        self = .between(a, b)
      } else {
        self = .between(b, a)
      }
      return
    }
    if line.starts(with: "is") {
      let coord = Coordinate(string: parts[1])!
      let other = parts[3]
      self = .delta(coord, fromId: other)
      return
    }
    return nil
  }
}

final class Location {
  let id: String
  let instruction: Instruction
  var resolved: Coordinate?

  init(id: String, instruction: Instruction) {
    self.id = id
    self.instruction = instruction
  }

  init(line: String) {
    let firstSpace = line.firstIndex(of: " ")!
    self.id = String(line.prefix(upTo: firstSpace))
    self.instruction = Instruction(line: line.dropFirst(id.count + 1))!
  }

  func coordinate(using locations: [String: Location]) -> Coordinate {
    if let resolved {
      return resolved
    }

    let coord: Coordinate
    switch instruction {
    case .coordinate(let c):
      coord = c
    case .delta(let diff, let otherItem):
      coord = locations[otherItem]!.coordinate(using: locations) + diff
    case .between(let itemA, let itemB):
      let a = locations[itemA]!.coordinate(using: locations)
      let b = locations[itemB]!.coordinate(using: locations)
      coord = a.between(b)
    }

    resolved = coord
    return coord
  }
}

enum Part1 {
  static func run(_ source: InputData) {
    let locations: [String: Location] = source.lines.reduce(into: [:]) { result, line in
      let location = Location(line: line)
      result[location.id] = location
    }
    let coordinate = locations["SHOVEL"]!.coordinate(using: locations)
    print("Part 1 (\(source)): \(coordinate)")
  }
}

// MARK: - Part 2

import SwiftZ3

extension Int {
  func asReal(_ context: Z3Context) -> Z3Real {
    context.makeNumeral(number: "\(self)", sort: RealSort.self)
  }
}
extension Z3Real {
  func asInt(_ model: Z3Model) -> Int? {
    guard let (numerator, denominator) = model.eval(self, completion: true)?.getNumeralSmall() else {
      return nil
    }
    return Int(numerator / denominator)
  }
}

enum Part2 {
  static func run(_ source: InputData) {
    let locations: [String: [Location]] = source.lines.reduce(into: [:]) { result, line in
      let location = Location(line: line)
      result[location.id, default: []].append(location)
    }

    let context = Z3Context()
    let solver = context.makeSolver()

    var memo: [String: (x: Z3Real, y: Z3Real)] = [:]
    func z3variable(for id: String) -> (x: Z3Real, y: Z3Real) {
      if let v = memo[id] {
        return v
      }
      let v = (
        context.makeConstant(name: id + "-x", sort: RealSort.self),
        context.makeConstant(name: id + "-y", sort: RealSort.self)
      )
      memo[id] = v
      return v
    }

    let z3two = 2.asReal(context)
    for location in locations.values.joined() {
      let v = z3variable(for: location.id)
      switch location.instruction {
      case .coordinate(let coord):
        solver.assert(v.x == coord.x.asReal(context))
        solver.assert(v.y == coord.y.asReal(context))
      case .delta(let diff, let fromId):
        let from = z3variable(for: fromId)
        solver.assert(v.x == from.x + diff.x.asReal(context))
        solver.assert(v.y == from.y + diff.y.asReal(context))
      case .between(let idA, let idB):
        let a = z3variable(for: idA)
        let b = z3variable(for: idB)
        solver.assert(z3two * v.x == a.x + b.x)
        solver.assert(z3two * v.y == a.y + b.y)
      }
    }

    guard solver.check() == .satisfiable, let model = solver.getModel() else {
      fatalError()
    }

    let z3x = z3variable(for: "X")
    let x = Coordinate(
      x: z3x.x.asInt(model)!,
      y: z3x.y.asInt(model)!
    )

    print("Part 2 (\(source)): \(x)")
  }
}
