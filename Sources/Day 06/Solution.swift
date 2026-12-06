//
//  Solution.swift
//  Day 06
//
//  Copyright © 2026 peter bohac. All rights reserved.
//

import Foundation

// MARK: - Part 1

func parseInput(_ lines: [String]) -> [Int: Set<Int>] {
  lines.reduce(into: [:]) { result, line in
    let parts = line.components(separatedBy: "-")
    let left = Int(parts[0])!
    for right in parts[1].components(separatedBy: ",").compactMap(Int.init) {
      result[left, default: []].insert(right)
      result[right, default: []].insert(left)
    }
  }
}

enum Part1 {
  static func run(_ source: InputData) {
    let lights = parseInput(source.lines)

    // defined by only having 2 links
    func isCorner(_ light: Int) -> Bool {
      lights[light]?.count == 2
    }

    // find a corner
    let corner = lights.keys.first(where: isCorner)!

    // walk the exterior edge to an adjacent corner
    var edge = [corner]
    while edge.count < 2 || isCorner(edge.last!) == false {
      let current = edge.last!
      for next in lights[current]! {
        // skip non-corner and non-edge lights
        guard lights[next]!.count < 4 else {
          continue
        }
        // don't loop back
        if edge.contains(next) == false {
          edge.append(next)
          break
        }
      }
    }

    let midLength = edge.count / 2
    let mid = edge[midLength]

    // walk towards the center, as defined as midLength items perpendicular to the edge
    var seen: Set = [edge[midLength - 1], mid, edge[midLength + 1]]
    var current = mid
    for _ in 1 ... midLength {
      let links = lights[current]!.subtracting(seen)
      for next in links {
        // keep moving perpendicular to edge by selecting a next that is in the same direction of travel
        let connections = lights[next]!.subtracting([current])
        if connections.isDisjoint(with: seen) {
          current = next
        } else {
          seen.insert(next)
        }
      }
    }

    print("Part 1 (\(source)): \(current)")
  }
}

// MARK: - Part 2

struct Coordinate: Hashable, CustomStringConvertible {
  let x: Int
  let y: Int
  var description: String { "\(x),\(y)" }
}

func -(lhs: Coordinate, rhs: Coordinate) -> Coordinate {
  .init(x: lhs.x - rhs.x, y: lhs.y - rhs.y)
}
func +(lhs: Coordinate, rhs: Coordinate) -> Coordinate {
  .init(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
}

struct Light {
  let id: Int
  var coordinate: Coordinate
}

struct GridTransform: Sendable {
  var method: @Sendable (_ grid: inout [Int: Light]) -> Void

  func callAsFunction(_ grid: inout [Int: Light]) -> Void {
    method(&grid)
  }
}
extension GridTransform {
  static let rotate = Self { grid in
    let size = grid.values.map(\.coordinate.x).max()!
    for light in grid.values {
      let c = light.coordinate
      grid[light.id]?.coordinate = .init(
        x: c.y,
        y: size - c.x
      )
    }
  }
  static let flip = Self { grid in
    let size = grid.values.map(\.coordinate.x).max()!
    for light in grid.values {
      let c = light.coordinate
      grid[light.id]?.coordinate = .init(
        x: size - c.x,
        y: c.y
      )
    }
  }

  static func draw(_ grid: [Int: Light]) {
    let size = grid.values.map(\.coordinate.x).max()! + 1
    var ordered = Array(
      repeating: Array(repeating: 0, count: size),
      count: size
    )
    for light in grid.values {
      ordered[light.coordinate.y][light.coordinate.x] = light.id
    }
    for row in ordered {
      for id in row {
        print("\(id) ", terminator: "")
      }
      print("")
    }
    print("")
  }
}

enum Part2 {
  enum Constants {
    static let exampleCoords = [
      Coordinate(x: 0, y: 0), // placeholder so index == id
      Coordinate(x: 11, y: 20),
      Coordinate(x: 10, y: 22),
      Coordinate(x: 12, y: 20),
    ]
    static let exampleId = 7
    static let challengeCoords = [
      Coordinate(x: 0, y: 0), // placeholder so index == id
      Coordinate(x: 47, y: 30),
      Coordinate(x: 29, y: 59),
      Coordinate(x: 56, y: 35),
    ]
    static let challengeId = 2026
  }

  static func run(_ source: InputData) {
    let lights = parseInput(source.lines)

    // defined by only having 2 links
    func isCorner(_ light: Int) -> Bool {
      lights[light]?.count == 2
    }

    // find a corner
    let corner = lights.keys.first(where: isCorner)!

    // walk the exterior edge to an adjacent corner
    var edge = [corner]
    while edge.count < 2 || isCorner(edge.last!) == false {
      let current = edge.last!
      for next in lights[current]! {
        // skip non-corner and non-edge lights
        guard lights[next]!.count < 4 else {
          continue
        }
        // don't loop back
        if edge.contains(next) == false {
          edge.append(next)
          break
        }
      }
    }

    var grid: [Int: Light] = [:]
    var previousString: [Int]?
    var y = 0
    for id in edge {
      var string = [id]
      var x = 0
      while true {
        let current = string[x]
        grid[current] = .init(
          id: current,
          coordinate: .init(x: x, y: y)
        )
        x += 1
        if let previousString {
          if x >= previousString.count {
            break
          }
          let linksFromCurrent = lights[current]!
          let linksFromNextNeighbour = lights[previousString[x]]!
          let next = linksFromCurrent
            .intersection(linksFromNextNeighbour)
            .subtracting([previousString[x-1]])
            .first!
          string.append(next)
        } else {
          if x > 1 && isCorner(current) {
            break
          }
          let links = lights[current]!
          for link in links {
            if edge.contains(link) || string.contains(link) || lights[link]!.count > 3 {
              continue
            }
            string.append(link)
            break
          }
        }
      }
      previousString = string
      y += 1
    }

    let (coords, target) = if source.name == "challenge" {
      (Constants.challengeCoords, Constants.challengeId)
    } else {
      (Constants.exampleCoords, Constants.exampleId)
    }

    let transforms: [GridTransform] = [
      .rotate, .rotate, .rotate, .rotate, .flip, .rotate, .rotate, .rotate, .rotate
    ]
    for transform in transforms {
      let diff = coords[1] - grid[1]!.coordinate

//      print("1 @ \(grid[1]!.coordinate + diff)")
//      print("2 @ \(grid[2]!.coordinate + diff)")
//      print("3 @ \(grid[3]!.coordinate + diff)")
//      print("")

      if
        grid[2]!.coordinate + diff == coords[2],
        grid[3]!.coordinate + diff == coords[3]
      {
        let targetCoords = grid[target]!.coordinate + diff
        print("Part 2 (\(source)): \(targetCoords)")
        break
      }

      transform(&grid)
    }
  }
}
