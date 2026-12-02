//
//  Solution.swift
//  Day 02
//
//  Copyright © 2026 peter bohac. All rights reserved.
//

import Foundation

// MARK: - Part 1

enum Part1 {
  static let waypoints = Array("roygbv")

  static func run(_ source: InputData) {
    let program = source.data
    var currentPosition = 0
    var distance = 0
    for instruction in program {
      let index = waypoints.firstIndex(of: instruction)!
      if index > currentPosition {
        distance += index - currentPosition
      } else {
        distance += waypoints.count - (currentPosition - index)
      }
      currentPosition = index
    }
    print("Part 1 (\(source)): \(distance)")
  }
}

// MARK: - Part 2

enum Part2 {
  static let waypoints = Array("roygbv")

  static func run(_ source: InputData) {
    var instructions = source.data.reduce(into: [:]) { result, instruction in
      result[instruction, default: 0] += 1
    }
    func nextBestInstruction(from waypoint: Character) -> Character {
      let next: Character = switch waypoint {
      case "r": "v"
      case "o": "r"
      case "y": "o"
      case "g": "y"
      case "b": "g"
      case "v": "b"
      default: fatalError()
      }
      if instructions[next] != nil {
        return next
      }
      return nextBestInstruction(from: next)
    }
    var currentPosition = 0
    var distance = 0
    while instructions.isEmpty == false {
      let currentWaypoint = waypoints[currentPosition]
      let remainingInstructionCount = instructions[currentWaypoint, default: 0]
      if remainingInstructionCount > 0 {
        distance += waypoints.count
        instructions[currentWaypoint] = remainingInstructionCount > 1 ? remainingInstructionCount - 1 : nil
      } else {
        let newWaypoint = nextBestInstruction(from: currentWaypoint)
        let index = waypoints.firstIndex(of: newWaypoint)!
        if index > currentPosition {
          distance += index - currentPosition
        } else {
          distance += waypoints.count - (currentPosition - index)
        }
        let remainingInstructionCount = instructions[newWaypoint]!
        instructions[newWaypoint] = remainingInstructionCount > 1 ? remainingInstructionCount - 1 : nil
        currentPosition = index
      }
    }
    print("Part 2 (\(source)): \(distance)")
  }
}
