//
//  Solution.swift
//  Day 03
//
//  Copyright © 2026 peter bohac. All rights reserved.
//

import Foundation

func parseGrid<Tile>(from lines: [String], using builder: (Character) -> Tile) -> [[Tile]] {
  lines.reduce(into: [[]]) { result, line in
    let row = line.map(builder)
    result.append(row)
  }
}

enum Tile: Character {
  case tree = "#"
  case ground = "."
}

// MARK: - Part 1

enum Part1 {
  static func run(_ source: InputData) {
    let rows = parseGrid(from: source.lines) { char in
      Tile(rawValue: char)!
    }
    var squares = 0
    for (top, row) in rows.enumerated().dropLast() {
      for (left, topLeft) in row.enumerated().dropLast() {
        guard topLeft == .tree else {
          continue
        }
        for right in (left + 1) ..< row.count {
          guard row[right] == .tree else {
            continue
          }
          let length = right - left
          let bottom = top + length
          guard bottom < rows.count else {
            break
          }
          if rows[bottom][left] == .tree && rows[bottom][right] == .tree {
            squares += 1
          }
        }
      }
    }
    print("Part 1 (\(source)): \(squares), expected: \(source.expectedSquareCount, default: "???")")
  }
}

// MARK: - Part 2

struct Coordinate: Hashable {
  let x: Int
  let y: Int
}

func parseGrid<Tile>(from lines: [String], using builder: (Character) -> Tile?) -> Set<Coordinate> {
  lines.enumerated().reduce(into: []) { result, pair in
    let y = pair.offset
    result = pair.element.enumerated().reduce(into: result) { result, pair in
      let coord = Coordinate(x: pair.offset, y: y)
      if builder(pair.element) != nil {
        result.insert(coord)
      }
    }
  }
}

enum Part2 {
  static func squares(from coord: Coordinate, size: Int) -> [Set<Coordinate>] {
    var result: [Set<Coordinate>] = []
    var size = size
    var x = size
    var y = 0
    while size > 0 {
      let square = Set([
        Coordinate(x: coord.x + x, y: coord.y + y),
        Coordinate(x: coord.x + x - y, y: coord.y + y + x),
        Coordinate(x: coord.x - y, y: coord.y + x),
      ])
      result.append(square)
      x -= 1
      y += 1
      size -= 1
    }
    return result
  }

  static func run(_ source: InputData) {
    let trees = parseGrid(from: source.lines) { char in
      char == "#" ? Tile.tree : nil
    }
    var count = 0
    for tree in trees {
      for size in 1 ... max(source.lines.count, source.lines[0].count) - 1 {
        for square in squares(from: tree, size: size) {
          if square.isSubset(of: trees) {
            count += 1
          }
        }
      }
    }
    print("Part 2 (\(source)): \(count), expected: \(source.expectedSquareCount, default: "???")")
  }
}
