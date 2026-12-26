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

extension Region {
  func shelters() -> [Coordinate] {
    self.filter { $0.value == .shelter }.map(\.key)
  }
}

struct State: Hashable {
  let robots: [Coordinate]

  func cost(_ distances: [Coordinate: Int]) -> Int {
    robots.map { distances[$0]! }.max()!
  }

  func allInShelters(for region: Region) -> Bool {
    robots.map { region[$0] == .shelter }.allSatisfy(\.self)
  }

  func nextStates(for region: Region, distances: [Coordinate: Int]) -> [(node: State, cost: Int)] {
    let states = (0 ..< 4).map { idx in
      let nextRobots = robots.map { current in
        let next = current.neighbours[idx]
        return region[next] != .crystal ? next : current
      }
      return State(robots: nextRobots)
    }
    var next = Set(states)
    next.remove(self)
    return next.map { ($0, $0.cost(distances)) }
  }
}

func findShortestDistances(to node: Coordinate, using getNextNodes: ((Coordinate) -> [Coordinate])) -> [Coordinate: Int] {
  var distances: [Coordinate: Int] = [:]
  var queue: [(node: Coordinate, distance: Int)] = [(node, 0)]

  while queue.isEmpty == false {
    var (node, distance) = queue.removeFirst()
    distances[node] = min(distance, distances[node, default: .max])
    let nextNodes = getNextNodes(node)
    distance += 1
    for nextNode in nextNodes {
      if let previousDistance = distances[nextNode], previousDistance <= distance {
        continue
      }
      if queue.contains(where: { $0.node == nextNode && $0.distance <= distance } ) {
        continue
      }
      queue.append((nextNode, distance))
    }
  }

  return distances
}

func findShortestPath<Node: Hashable>(from start: Node, using getNextNodes: ((Node) -> [(node: Node, cost: Int)]?)) -> (path: [Node], cost: Int)? {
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
      let newCost = cost + newPath.count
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

enum Part2 {
  static func run(_ source: InputData) {
    let regions = parseRegions(from: source.lines)
    let instructionCounts = regions.enumerated().map { idx, region in
      let distances = region.shelters()
        .map {
          findShortestDistances(to: $0) { current in
            current.neighbours.filter { region[$0] != .crystal }
          }
        }
        .reduce([:]) { result, distances in
          result.merging(distances, uniquingKeysWith: { _, _ in fatalError() })
        }

      let start = State(robots: region.robots())
      let instructions = findShortestPath(from: start) { current in
        if current.allInShelters(for: region) {
          return nil
        }
        return current.nextStates(for: region, distances: distances)
      }!
      return instructions.path.count - 1
    }
    print("Part 2 (\(source)): \(instructionCounts.reduce(1, *))")
  }
}
