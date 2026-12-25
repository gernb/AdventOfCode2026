//
//  Solution.swift
//  Day 09
//
//  Copyright © 2026 peter bohac. All rights reserved.
//

import Foundation

// MARK: - Part 1

struct Tile: Equatable {
  let character: Character

  static let obstruction = Self(character: "#")
  static let damage = Self(character: ".")
  static let vertical = Self(character: "|")
  static let horizontal = Self(character: "-")
  static let belowRight = Self(character: "F")
  static let belowLeft = Self(character: "7")
  static let aboveRight = Self(character: "L")
  static let aboveLeft = Self(character: "J")
}
extension Tile {
  // microseconds
  var printTime: Int {
    switch self {
    case .obstruction, .damage: 0
    case .vertical: 2
    case .horizontal: 3
    case .belowRight: 5
    case .belowLeft: 7
    case .aboveRight: 11
    case .aboveLeft: 13
    default: fatalError()
    }
  }
}

struct Coordinate: Hashable, CustomStringConvertible {
  var x: Int
  var y: Int

  var description: String { "(\(x), \(y))" }

  var up: Self { .init(x: x, y: y - 1) }
  var down: Self { .init(x: x, y: y + 1) }
  var left: Self { .init(x: x - 1, y: y) }
  var right: Self { .init(x: x + 1, y: y) }

  var neighbours: [Self] { [up, left, right, down] }
  static let zero = Self(x: 0, y: 0)
}
extension Coordinate {
  var positionFactor: Int {
    1 + y + 1000 * x
  }
}

typealias Mainboard = [Coordinate: Tile]

func parseGrid(from lines: [String], using builder: (Coordinate, Character) -> Tile) -> Mainboard {
  lines.enumerated().reduce(into: [:]) { result, pair in
    let y = pair.offset
    result = pair.element.enumerated().reduce(into: result) { result, pair in
      let coord = Coordinate(x: pair.offset, y: y)
      result[coord] = builder(coord, pair.element)
    }
  }
}

extension Collection where Element: Comparable {
  func range() -> ClosedRange<Element> {
    precondition(count > 0)
    let sorted = self.sorted()
    return sorted.first! ... sorted.last!
  }
}

extension Mainboard where Key == Coordinate {
  var xRange: ClosedRange<Int> { keys.map { $0.x }.range() }
  var yRange: ClosedRange<Int> { keys.map { $0.y }.range() }

  func draw() {
    let xRange = self.xRange
    for y in yRange {
      for x in xRange {
        let pixel = self[Coordinate(x: x, y: y)]!
        print(pixel.character, terminator: "")
      }
      print("")
    }
  }
}

enum Status {
  case unknown, blocked, connected
}

extension Mainboard {
  mutating func fillTraces() {
    var updated = true
    while updated {
      updated = false
      for (position, tile) in self where tile == .damage {
        // [above, left, right, below]
        var status = Array(repeating: Status.unknown, count: 4)
        let neighbours = position.neighbours.map { self[$0, default: .obstruction] }
        status[0] = switch neighbours[0] {
        case .obstruction, .horizontal, .aboveLeft, .aboveRight: .blocked
        case .vertical, .belowLeft, .belowRight: .connected
        default: .unknown
        }
        status[1] = switch neighbours[1] {
        case .obstruction, .vertical, .aboveLeft, .belowLeft: .blocked
        case .horizontal, .aboveRight, .belowRight: .connected
        default: .unknown
        }
        status[2] = switch neighbours[2] {
        case .obstruction, .vertical, .aboveRight, .belowRight: .blocked
        case .horizontal, .aboveLeft, .belowLeft: .connected
        default: .unknown
        }
        status[3] = switch neighbours[3] {
        case .obstruction, .horizontal, .belowLeft, .belowRight: .blocked
        case .vertical, .aboveLeft, .aboveRight: .connected
        default: .unknown
        }
        // (left, above, right, below)
        switch (status[1],status[0],status[2],status[3]) {
        case (.blocked, .blocked, _, _), (_, _, .connected, .connected):
          self[position] = .belowRight
          updated = true
        case (_, .blocked, .blocked, _), (.connected, _, _, .connected):
          self[position] = .belowLeft
          updated = true
        case (.blocked, _, _, .blocked), (_, .connected, .connected, _):
          self[position] = .aboveRight
          updated = true
        case (_, _, .blocked, .blocked), (.connected, .connected, _, _):
          self[position] = .aboveLeft
          updated = true
        case (.blocked, _, .blocked, _), (_, .connected, _, .connected):
          self[position] = .vertical
          updated = true
        case (_, .blocked, _, .blocked), (.connected, _, .connected, _):
          self[position] = .horizontal
          updated = true
        default:
          break
        }
      }
    }
  }
}

enum Part1 {
  static func run(_ source: InputData) {
    var mainboard = parseGrid(from: source.lines, using: { Tile(character: $1) })
    mainboard.fillTraces()
    let printTime = mainboard
      .map { $0.value.printTime * $0.key.positionFactor }
      .reduce(0, +)
    print("Part 1 (\(source)): \(printTime), expected: \(source.expectedPart1PrintTime, default: "???")")
  }
}

// MARK: - Part 2

final class Vertex {
  enum State {
    case blocked, connected
  }

  var left: State?
  var up: State?
  var right: State?
  var down: State?

  init(left: State? = nil, up: State? = nil, right: State? = nil, down: State? = nil) {
    self.left = left
    self.up = up
    self.right = right
    self.down = down
  }

  convenience init(tile: Tile) {
    switch tile {
    case .vertical: self.init(left: .blocked, up: .connected, right: .blocked, down: .connected)
    case .horizontal: self.init(left: .connected, up: .blocked, right: .connected, down: .blocked)
    case .aboveLeft: self.init(left: .connected, up: .connected, right: .blocked, down: .blocked)
    case .aboveRight: self.init(left: .blocked, up: .connected, right: .connected, down: .blocked)
    case .belowLeft: self.init(left: .connected, up: .blocked, right: .blocked, down: .connected)
    case .belowRight: self.init(left: .blocked, up: .blocked, right: .connected, down: .connected)
    case .obstruction: self.init(left: .blocked, up: .blocked, right: .blocked, down: .blocked)
    case .damage: self.init()
    default: fatalError()
    }
  }

  var tile: Tile {
    switch (left, up, right, down) {
    case (.blocked, .connected, .blocked, .connected): .vertical
    case (.connected, .blocked, .connected, .blocked): .horizontal
    case (.connected, .connected, .blocked, .blocked): .aboveLeft
    case (.blocked, .connected, .connected, .blocked): .aboveRight
    case (.connected, .blocked, .blocked, .connected): .belowLeft
    case (.blocked, .blocked, .connected, .connected): .belowRight
    case (.blocked, .blocked, .blocked, .blocked): .obstruction
    default: .damage
    }
  }

  var connectedCount: Int {
    [left, up, right, down].count(where: { $0 == .connected })
  }
  var unknownCount: Int {
    [left, up, right, down].count(where: { $0 == nil })
  }
  var blockedCount: Int {
    [left, up, right, down].count(where: { $0 == .blocked })
  }
  var isPathEnd: Bool {
    connectedCount == 1
  }
  var guesses: [Vertex] {
    [
      up != .blocked && down != .blocked ? Vertex(tile: .vertical) : nil,
      left != .blocked && right != .blocked ? Vertex(tile: .horizontal) : nil,
      up != .blocked && left != .blocked ? Vertex(tile: .aboveLeft) : nil,
      up != .blocked && right != .blocked ? Vertex(tile: .aboveRight) : nil,
      down != .blocked && left != .blocked ? Vertex(tile: .belowLeft) : nil,
      down != .blocked && right != .blocked ? Vertex(tile: .belowRight) : nil,
    ].compactMap(\.self)
  }
}

extension Dictionary where Key == Coordinate, Value == Vertex {
  func deepCopy() -> Self {
    var copy = Self()
    for (key, value) in self {
      copy[key] = .init(left: value.left, up: value.up, right: value.right, down: value.down)
    }
    return copy
  }
}

enum Part2 {
  static func run(_ source: InputData) {
    var mainboard = parseGrid(from: source.lines, using: { Tile(character: $1) })
    mainboard.fillTraces()

    var verticies: [Coordinate: Vertex] = [:]
    for y in mainboard.yRange {
      for x in mainboard.xRange {
        let c = Coordinate(x: x, y: y)
        verticies[c] = .init()
      }
    }
    for x in mainboard.xRange {
      verticies[Coordinate(x: x, y: 0)]?.up = .blocked
      verticies[Coordinate(x: x, y: mainboard.yRange.upperBound)]?.down = .blocked
    }
    for y in mainboard.yRange {
      verticies[Coordinate(x: 0, y: y)]?.left = .blocked
      verticies[Coordinate(x: mainboard.xRange.upperBound, y: y)]?.right = .blocked
    }
    for (c, tile) in mainboard where tile != .damage {
      let v = Vertex(tile: tile)
      verticies[c] = v
      verticies[c.left]?.right = v.left
      verticies[c.up]?.down = v.up
      verticies[c.right]?.left = v.right
      verticies[c.down]?.up = v.down
    }

    func search(_ verticies: [Coordinate: Vertex]) -> [Coordinate: Vertex]? {
      var previousCount = verticies.count
      while true {
        var paths: [Coordinate: Coordinate] = verticies.reduce(into: [:]) { result, entry in
          let c = entry.key
          guard entry.value.isPathEnd && result[c] == nil else {
            return
          }
          var current = c
          var visited: Set<Coordinate> = [current]
          func next(for coord: Coordinate) -> Coordinate? {
            let v = verticies[coord]!
            let connected = [
              v.left == .connected ? coord.left : nil,
              v.up == .connected ? coord.up : nil,
              v.right == .connected ? coord.right : nil,
              v.down == .connected ? coord.down : nil,
            ].compactMap { $0 }
            return connected.filter { visited.contains($0) == false }.first
          }
          while let nextCoord = next(for: current) {
            current = nextCoord
            visited.insert(current)
          }
          result[c] = current
          result[current] = c
        }

        var unconnected = Set(verticies.compactMap { $0.value.unknownCount > 0 ? $0.key : nil })
        var updated = false
        repeat {
          updated = false
          for c in unconnected {
            let v = verticies[c]!
            if v.unknownCount == 0 {
              guard v.connectedCount == 2 && v.blockedCount == 2 else {
                return nil
              }
              updated = true
              unconnected.remove(c)
              if let farEnd = paths[c] {
                paths[c] = nil
                paths[farEnd] = nil
              }
            } else if v.unknownCount == 1 {
              assert(v.connectedCount <= 2)
              let state = v.connectedCount == 2 ? Vertex.State.blocked : .connected
              if v.left == nil {
                v.left = state
                verticies[c.left]?.right = state
              } else if v.up == nil {
                v.up = state
                verticies[c.up]?.down = state
              } else if v.right == nil {
                v.right = state
                verticies[c.right]?.left = state
              } else if v.down == nil {
                v.down = state
                verticies[c.down]?.up = state
              }
              guard v.connectedCount == 2 && v.blockedCount == 2 else {
                return nil
              }
              updated = true
              unconnected.remove(c)
              if let farEnd = paths[c] {
                paths[c] = nil
                paths[farEnd] = nil
              }
            } else {
              if v.blockedCount == 2 || v.connectedCount == 2 {
                assert(v.unknownCount == 2)
                if v.up != nil && v.up == v.down {
                  let state = v.up == .blocked ? Vertex.State.connected : .blocked
                  v.left = state
                  v.right = state
                  verticies[c.left]?.right = state
                  verticies[c.right]?.left = state
                }
                if v.up != nil && v.up == v.right {
                  let state = v.up == .blocked ? Vertex.State.connected : .blocked
                  v.left = state
                  v.down = state
                  verticies[c.left]?.right = state
                  verticies[c.down]?.up = state
                }
                if v.up != nil && v.up == v.left {
                  let state = v.up == .blocked ? Vertex.State.connected : .blocked
                  v.down = state
                  v.right = state
                  verticies[c.down]?.up = state
                  verticies[c.right]?.left = state
                }
                if v.left != nil && v.left == v.right {
                  let state = v.left == .blocked ? Vertex.State.connected : .blocked
                  v.up = state
                  v.down = state
                  verticies[c.up]?.down = state
                  verticies[c.down]?.up = state
                }
                if v.down != nil && v.down == v.right {
                  let state = v.down == .blocked ? Vertex.State.connected : .blocked
                  v.up = state
                  v.left = state
                  verticies[c.up]?.down = state
                  verticies[c.left]?.right = state
                }
                if v.down != nil && v.down == v.left {
                  let state = v.down == .blocked ? Vertex.State.connected : .blocked
                  v.up = state
                  v.right = state
                  verticies[c.up]?.down = state
                  verticies[c.right]?.left = state
                }
                guard v.connectedCount == 2 && v.blockedCount == 2 else {
                  return nil
                }
                updated = true
                unconnected.remove(c)
                if let farEnd = paths[c] {
                  paths[c] = nil
                  paths[farEnd] = nil
                }
              } else if let farEnd = paths[c] {
                if v.left == nil && c.left == farEnd {
                  v.left = .blocked
                  verticies[c.left]?.right = .blocked
                  updated = true
                }
                if v.up == nil && c.up == farEnd {
                  v.up = .blocked
                  verticies[c.up]?.down = .blocked
                  updated = true
                }
                if v.right == nil && c.right == farEnd {
                  v.right = .blocked
                  verticies[c.right]?.left = .blocked
                  updated = true
                }
                if v.down == nil && c.down == farEnd {
                  v.down = .blocked
                  verticies[c.down]?.up = .blocked
                  updated = true
                }
                assert(v.blockedCount <= 2)
              }
            }
          }
        } while updated
        if unconnected.isEmpty {
          return verticies.values.map(\.tile).count(where: {$0 == .damage}) == 0 ? verticies : nil
        }
        if unconnected.count == previousCount {
          let firstIncomplete = verticies
            .compactMap { $0.value.unknownCount > 0 ? (coord: $0.key, count: $0.value.unknownCount) : nil }
            .sorted(by: { $0.count < $1.count} )
            .first!
          for guess in verticies[firstIncomplete.coord]!.guesses {
            let c = firstIncomplete.coord
            var newVerticies = verticies.deepCopy()
            newVerticies[c] = guess
            assert(newVerticies[c]!.connectedCount <= 2)
            newVerticies[c.left]?.right = guess.left
            assert(newVerticies[c.left] == nil || newVerticies[c.left]!.connectedCount <= 2)
            newVerticies[c.up]?.down = guess.up
            assert(newVerticies[c.up] == nil || newVerticies[c.up]!.connectedCount <= 2)
            newVerticies[c.right]?.left = guess.right
            assert(newVerticies[c.right] == nil || newVerticies[c.right]!.connectedCount <= 2)
            newVerticies[c.down]?.up = guess.down
            assert(newVerticies[c.down] == nil || newVerticies[c.down]!.connectedCount <= 2)
            if let result = search(newVerticies) {
              return result
            }
          }
          return nil
        }
        previousCount = unconnected.count
      }
    }
    verticies = search(verticies)!

    let printTime = verticies
      .map { $0.value.tile.printTime * $0.key.positionFactor }
      .reduce(0, +)
    print("Part 2 (\(source)): \(printTime), expected: \(source.expectedPart2PrintTime, default: "???")")
  }
}
