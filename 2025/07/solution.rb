# frozen_string_literal: true

require 'set'

INPUT = ".......S.......
...............
.......^.......
...............
......^.^......
...............
.....^.^.^.....
...............
....^.^...^....
...............
...^.^...^.^...
...............
..^...^.....^..
...............
.^.^.^.^.^...^.
..............."

def traverse(matrix, start_point, splitters)
  continue_y = start_point.last + 1

  return if matrix.length == continue_y

  continue_x = start_point.first
  splitters.add([continue_x, continue_y])

  traverse(matrix, [continue_x, continue_y], splitters) if (matrix[continue_x, continue_y] != '^')
end

starter = []
matrix = INPUT.each_line.map.each_with_index do |line, l_index|
  chars = line.chomp.chars

  unless starter.count > 0
    chars.each_with_index do |char, c_index|
      if char == 'S'
        starter = [c_index, l_index]
      end
    end
  end

  chars
end

splitters = Set.new()
traverse(matrix, starter, splitters)

p splitters
p splitters.to_a.count
