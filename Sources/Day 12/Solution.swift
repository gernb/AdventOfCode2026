//
//  Solution.swift
//  Day 12
//
//  Copyright © 2026 peter bohac. All rights reserved.
//

import Foundation

enum Tile: Character {
  case empty = "."
  case wall = "#"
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
}

func parseGrid<Tile>(from lines: [String], using builder: (Character) -> Tile?) -> [Coordinate: Tile] {
  lines.enumerated().reduce(into: [:]) { result, pair in
    let y = pair.offset
    result = pair.element.enumerated().reduce(into: result) { result, pair in
      let coord = Coordinate(x: pair.offset, y: y)
      result[coord] = builder(pair.element)
    }
  }
}

enum Edge: CaseIterable, Comparable, Hashable {
  case left, top, right, bottom
  var opposite: Self {
    switch self {
    case .left: .right
    case .top: .bottom
    case .right: .left
    case .bottom: .top
    }
  }
}
extension Edge: CustomStringConvertible {
  var description: String {
    switch self {
    case .left: "left"
    case .top: "top"
    case .right: "right"
    case .bottom: "bottom"
    }
  }
}

struct CoordinateAndEdge: Hashable {
  let coord: Coordinate
  let edge: Edge
}
extension CoordinateAndEdge: CustomStringConvertible {
  var description: String {
    "{ C: \(coord), E: \(edge) }"
  }
}

func findShortestPath<Node: Hashable>(from start: Node, using getNextNodes: ((Node) -> [(node: Node, cost: Int)]?)) -> ([Node], Int)? {
  typealias Path = [Node]
  var visited: [Node: Int] = [:]
  var queue: [Node: (path: Path, cost: Int)] = [start: ([], 0)]

  while let (node, (path, currentCost)) = queue.min(by: { $0.value.cost < $1.value.cost }) {
    queue.removeValue(forKey: node)
    guard let nextNodes = getNextNodes(node) else {
      return (path + [node], currentCost)
    }
    let newPath = path + [node]
    for (nextNode, cost) in nextNodes {
      let newCost = currentCost + cost
      if let previousCost = visited[nextNode], previousCost <= newCost {
        continue
      }
      if let queued = queue[nextNode], queued.cost <= newCost {
        continue
      }
      queue[nextNode] = (newPath, newCost)
    }
    visited[node] = currentCost
  }

  // No possible path exists
  return nil
}

final class Room {
  let name: String
  let template: [String]
  let mundane: [String]
  let mundaneGrid: [Coordinate: Tile]
  let recursedGrid: [Coordinate: String]

  init(name: String, template: [String], mundane: [String]) {
    self.name = name
    self.template = template
    self.mundane = mundane
    self.mundaneGrid = parseGrid(from: mundane, using: Tile.init)
    self.recursedGrid = parseGrid(from: template, using: String.init)
  }
}

extension Room {
  convenience init(lines: [String]) {
    let parts = lines.split(separator: "")
    let name = parts[0][0].components(separatedBy: "\"")[1]
    self.init(
      name: name,
      template: Array(parts[1]),
      mundane: Array(parts[2])
    )
  }
}

extension InputData {
  func parseRooms() -> [String: Room] {
    let rooms = data.split(separator: "\n\n\n").map {
      Room(lines: $0.components(separatedBy: .newlines))
    }
    .reduce(into: [:]) { result, room in
      result[room.name] = room
    }
    return rooms
  }
}

func findAllConnections(schematic: [String], nextNodes: (_ node: CoordinateAndEdge) -> [(node: CoordinateAndEdge, cost: Int)]) -> [Edge: [Edge: Int]] {
  var result: [Edge: [Edge: Int]] = [:]
  for startEdge in Edge.allCases {
    for n in 0 ..< schematic.count {
      let start = switch startEdge {
      case .left: CoordinateAndEdge(coord: .init(x: 0, y: n), edge: startEdge)
      case .top: CoordinateAndEdge(coord: .init(x: n, y: 0), edge: startEdge)
      case .right: CoordinateAndEdge(coord: .init(x: schematic.count - 1, y: n), edge: startEdge)
      case .bottom: CoordinateAndEdge(coord: .init(x: n, y: schematic.count - 1), edge: startEdge)
      }
      guard nextNodes(start).isEmpty == false else {
        continue
      }
      for endEdge in Edge.allCases where endEdge != startEdge {
        let shortest = findShortestPath(from: start) { current in
          switch (endEdge, current.coord.x, current.coord.y) {
          case (.left, -1, _): return nil
          case (.top, _, -1): return nil
          case (.right, schematic.count, _): return nil
          case (.bottom, _, schematic.count): return nil
          default:
            break
          }
          return nextNodes(current)
        }
        guard let shortest else {
          continue
        }
        let previous = result[startEdge, default: [:]][endEdge, default: .max]
        result[startEdge, default: [:]][endEdge, default: .max] = min(previous, shortest.1)
      }
    }
  }
  return result
}

// MARK: - Part 1

enum Part1 {
  static func run(_ source: InputData) {
    let rooms = source.parseRooms()

    struct Cache: Hashable {
      let level: Int
      let room: String
    }
    var cache: [Cache: [Edge: [Edge: Int]]] = [:]

    for room in rooms.values {
      let connections = findAllConnections(schematic: room.mundane) { node in
        guard room.mundaneGrid[node.coord] == .empty else {
          return []
        }
        return node.coord.neighbours.compactMap { exit in
          room.mundaneGrid[exit] != .wall ? (CoordinateAndEdge(coord: exit, edge: .left), 1) : nil
        }
      }
      cache[.init(level: 0, room: room.name)] = connections
    }

    for level in 1 ... 9 {
      for room in rooms.values {
        let connections = findAllConnections(schematic: room.template) { node in
          guard let name = room.recursedGrid[node.coord] else {
            return []
          }
          let connections = cache[.init(level: level - 1, room: name)]!
          let exits = connections[node.edge, default: [:]]
          return exits.map { edge, count in
            let coord = switch edge {
            case .left: node.coord.left
            case .top: node.coord.up
            case .right: node.coord.right
            case .bottom: node.coord.down
            }
            return (CoordinateAndEdge(coord: coord, edge: edge.opposite), count)
          }
        }
        cache[.init(level: level, room: room.name)] = connections
      }
    }

    let result = cache[.init(level: 9, room: "T")]!
    print("Part 1 (\(source)): \(result[.left]?[.right].map { $0 - 1 }, default: "???")")
  }
}

// MARK: - Part 2

enum Part2 {
  static func run(_ source: InputData) {
  }
}
