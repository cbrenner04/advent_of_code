# frozen_string_literal: true

# # fewest instructions for each is 28, 36, 48. When multiplied that equals 48384
# INPUT = "###################
# #@#...#@....#@....#
# #.#.#.#.###.#.#####
# #...#.#.#.#.#.#...#
# #.#####.#.#.#.#.#.#
# #....S#...#S#...#S#
# ###################

# #########################
# #@..#.#@....#@..#.#@....#
# #.###.#.#####.#.#.#####.#
# #.....#.#...#.#.#.#.#...#
# #####.#.#.###.###.#.#.###
# #....S#....S#....S#....S#
# #########################

# #########################
# #@..#...#@....#.#@......#
# #.#.#.#.#.#####.#.#.#####
# #.#...#.#.#.....#.#.....#
# #.#######.#.###.#.#####.#
# #...#...#.#...#.#.#...#.#
# #.#.#.###.###.#.#.###.#.#
# #.#....S#.....#S#...#..S#
# #########################"

def locate(grid, char)
  locations = []
  grid.each_with_index do |line, line_index|
    line.each_with_index { |cell, cell_index| locations.push([cell_index, line_index]) if cell == char }
  end
  locations
end

def get_to_shelter(map, robot, shelter, steps = 0)
  local_map = Marshal.load(Marshal.dump(map))

  return steps if robot == shelter

  previous_cell = robot
  steps += 1
  offsets = [[0, 1], [0, -1], [1, 0], [-1, 0]]

  loop do
    possibles = []
    offsets.each do |off_x, off_y|
      cell = [robot.first + off_x, robot.last + off_y]

      next if cell.any?(&:negative?) || cell.any? { |c| c > map.first.count - 1 } || cell == previous_cell

      value = map[cell.last][cell.first]
      possibles.push(cell) if value == "." || value == "S"
    end

    return nil if possibles.count.zero?

    possibles.each do |possible|
      local_map[possible.last][possible.first] = "x"
      got_it = get_to_shelter(local_map, possible, shelter, steps)

      return got_it unless got_it.nil?
    end

    return nil
  end
end

maps = INPUT.split("\n\n").map { |a| a.each_line(chomp: true).map { |b| b.split("") } }
robot = "@"
shelter = "S"
path = "."
crystal = "#"
instruction_counts = []

maps.each do |map|
  path_lengths = []
  robot_locations = locate(map, robot)
  shelter_locations = locate(map, shelter)
  robot_locations.each do |robot|
    shelter_locations.each do |shelter|
      path_length = get_to_shelter(map, robot, shelter)
      path_lengths.push(path_length) unless path_length.nil?
    end
  end

  instruction_counts.push(path_lengths.reduce(&:+))
end

p instruction_counts.reduce(&:*)