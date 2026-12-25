//
//  Solution.swift
//  Day 10
//
//  Copyright © 2026 peter bohac. All rights reserved.
//

import Foundation

// MARK: - Part 1

enum Tile: Character {
  case path = "."
  case crystal = "#"
  case robot = "@"
  case shelter = "S"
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

typealias Region = [Coordinate: Tile]
extension Region {
  func robots() -> [Coordinate] {
    self.filter { $0.value == .robot }.map(\.key)
  }
}

func parseGrid(from lines: ArraySlice<String>, using builder: (Character) -> Tile?) -> Region {
  lines.enumerated().reduce(into: [:]) { result, pair in
    let y = pair.offset
    result = pair.element.enumerated().reduce(into: result) { result, pair in
      let coord = Coordinate(x: pair.offset, y: y)
      result[coord] = builder(pair.element)
    }
  }
}

func parseRegions(from lines: [String]) -> [Region] {
  lines.split(separator: "").map {
    parseGrid(from: $0, using: Tile.init(rawValue:))
  }
}

func findShortestPath<Node: Hashable>(from start: Node, using getNextNodes: ((Node) -> [Node]?)) -> [Node]? {
  typealias Path = [Node]
  var visited: [Node: Path] = [:]
  var queue: [(node: Node, path: Path)] = [(start, [])]

  while queue.isEmpty == false {
    var (node, path) = queue.removeFirst()
    guard let nextNodes = getNextNodes(node) else {
      return path
    }
    path.append(node)
    for nextNode in nextNodes {
      if let previousPath = visited[nextNode], previousPath.count <= path.count {
        continue
      }
      if queue.contains(where: { $0.node == nextNode } ) {
        continue
      }
      queue.append((nextNode, path))
    }
    visited[node] = path
  }

  // No possible path exists
  return nil
}

enum Part1 {
  static func run(_ source: InputData) {
    let regions = parseRegions(from: source.lines)
    let instructionCounts = regions.map { region in
      let robots = region.robots()
      let instructions = robots.map { start in
        findShortestPath(from: start) { current in
          if region[current] == .shelter {
            return nil
          }
          return current.neighbours.filter {
            region[$0] != .crystal
          }
        }!
      }
      return instructions.map { $0.count }.reduce(0, +)
    }
    print("Part 1 (\(source)): \(instructionCounts.reduce(1, *))")
  }
}

// MARK: - Part 2

enum Part2 {
  static func run(_ source: InputData) {
    print("Part 2 (\(source)): TODO")
  }
}
