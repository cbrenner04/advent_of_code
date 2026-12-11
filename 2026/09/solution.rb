# frozen_string_literal: true

def find_possible_traces(grid, x, y)
  change_up = [0, -1]
  change_down = [0, 1]
  change_left = [-1, 0]
  change_right = [1, 0]

  traces = {
    "|": [change_up, change_down, change_left, change_right], # up and down
    "-": [change_left, change_right, change_up, change_down], # left and right
    "F": [change_right, change_down, change_up, change_left], # right and down
    "7": [change_left, change_down, change_up, change_right], # left and down
    "L": [change_right, change_up, change_down, change_left], # right and up
    "J": [change_left, change_up, change_down, change_right] # left and up
  }

  left_joins = ["-", "F", "L", "."]
  right_joins = ["-", "7", "J", "."]
  up_joins = ["|", "F", "7", "."]
  down_joins = ["|", "L", "J", "."]
  left_nots = ["|", "7", "J", ".", "#", nil]
  right_nots =  ["|", "F", "L", ".", "#", nil]
  up_nots = ["-", "L", "J", ".", "#", nil]
  down_nots = ["-", "F", "7", ".", "#", nil]

  joins = {
    "|": [up_joins, down_joins, left_nots, right_nots], # up and down
    "-": [left_joins, right_joins, up_nots, down_nots], # left and right
    "F": [right_joins, down_joins, up_nots, left_nots], # right and down
    "7": [left_joins, down_joins, up_nots, right_nots], # left and down
    "L": [right_joins, up_joins, down_nots, left_nots], # right and up
    "J": [left_joins, up_joins, down_nots, right_nots] # left and up
  }

  possibles = []

  traces.keys.each do |key|
    a, b, c, d = traces[key]
    
    next if [y + a.last, x + a.first, y + b.last, x + b.first].any? { |n| n.negative? || (n > (grid.size - 1)) }
    
    cell_a = grid[y + a.last][x + a.first]
    cell_b = grid[y + b.last][x + b.first]
    cell_c = grid[y + c.last][x + c.first] unless [y + c.last, x + c.first].any? { |n| n.negative? || (n > (grid.size - 1)) }
    cell_d = grid[y + d.last][x + d.first] unless [y + d.last, x + d.first].any? { |n| n.negative? || (n > (grid.size - 1)) }
    
    next if cell_a == "#" || cell_b == "#"
    
    cell_a_good = joins[key][0].include?(cell_a)
    cell_b_good = joins[key][1].include?(cell_b)
    cell_c_good = joins[key][2].include?(cell_c)
    cell_d_good = joins[key][3].include?(cell_d)
    
    possibles.push(key.to_s) if cell_a_good && cell_b_good && cell_c_good && cell_d_good
  end

  possibles
end

def how_long(grid)
  grid.each_with_index.map do |line, line_index|
    line.each_with_index.map do |cell, cell_index|
      ms = {
        "|": 2,
        "-": 3,
        "F": 5,
        "7": 7,
        "L": 11,
        "J": 13
      }[cell.to_sym]

      next unless ms
      
      factor = 1 + line_index + (cell_index * 1000)
      ms * factor
    end.compact
  end.flatten.reduce(&:+)
end

def fill_in_grid(grid)
  change_count = 100 # seeding it with an amount, it gets reset immediately
  dead_end = false

  until change_count.zero?
    change_count = 0
    grid.each_with_index do |line, line_index|
      line.each_with_index do |cell, cell_index|
        if cell == "."
          possible_traces = find_possible_traces(grid, cell_index, line_index)
          
          if possible_traces.size.zero?
            dead_end = true
            next
          elsif possible_traces.size > 1
            next
          end
          
          grid[line_index][cell_index] = possible_traces.first
          change_count += 1
        end
      end
    end
  end

  [grid, dead_end]
end

grid = INPUT.each_line(chomp: true).map { |l| l.split("") }

# part 1
grid, = fill_in_grid(grid)
p how_long(grid)

# part 2 - not working. too slow. ran for an hour without returning

def empty_slots(grid)
  grid.each_with_index.flat_map { |l, li| l.each_with_index.map { |c, ci| [ci, li] if c == "." } }.compact
end

def continuous_loop?(grid, cell = [0, 0])
  start = cell.dup
  count = 0
  previous_cell = cell
  loop do
    count += 1
    current_trace = grid[cell.last][cell.first]
    
    return nil if current_trace == "."
    
    cells_to_check = {
      "|": [[0, -1], [0, 1]],
      "-": [[-1, 0], [1, 0]],
      "F": [[1, 0], [0, 1]],
      "7": [[-1, 0], [0, 1]],
      "L": [[1, 0], [0, -1]],
      "J": [[-1, 0], [0, -1]]
    }[current_trace.to_sym]
   
    next_cell_offset = cells_to_check.find { |c| [cell.first + c.first, cell.last + c.last] != previous_cell }
    previous_cell = cell
    cell = [cell.first + next_cell_offset.first, cell.last + next_cell_offset.last]
    
    break if cell == start
  end
  
  count == grid.flat_map { |l| l.map { |c| c != "#" }.compact }.count(true)
end

def full_fill(grid, current_cell)
  local_grid = Marshal.load(Marshal.dump(grid))
  local_grid, is_dead_end = fill_in_grid(local_grid)
  
  return nil if is_dead_end
  
  short_loop = continuous_loop?(local_grid, current_cell)
  
  return nil if short_loop == false
  
  if empty_slots(local_grid).count.zero?
    if continuous_loop?(local_grid)
      return local_grid
    else
      return nil
    end
  end

  next_slot = empty_slots(local_grid).first
  possibles = find_possible_traces(local_grid, next_slot.first, next_slot.last)

  return nil if possibles.count.zero?
  
  possibles.each do |pos|
    local_grid[next_slot.last][next_slot.first] = pos
    check_it = full_fill(local_grid, next_slot)
  
    return check_it unless check_it.nil?
  end
  
  return nil
end

grid = full_fill(grid, [0, 0])
p how_long(grid)
