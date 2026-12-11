# frozen_string_literal: true

def do_the_instructions(value, instructions)
  case
  when value.include?("at")
    value.split(" ").last.split(",").map(&:to_i)
  when value.include?("between")
    s = value.split(" ")
    [s[1], s[3]]
  when value.include?("from")
    value
  else
    throw "shouldn't be here"
  end
end

def build_instructions
  instructions = {}.compare_by_identity
  INPUT.each_line(chomp: true).each do |l, li| 
    the_split = l.split(" is ")
    key = the_split.first
    value = do_the_instructions(the_split.last, instructions)
    
    instructions[key] = value
  end
  instructions
end

def traverse_instructions(key, instructions, value_index = nil)
  current = instructions.select { |k, _v| k == key }.values

  if current.empty?
    new_key = instructions.select { |k, v| v.include?(key) }.keys.first
    new_values = instructions.select { |k, _v| k == new_key }.values
    index_of_bad_value = new_values.index { |e| e.include?(key) }
    # need to identify what to do here
  end
  
  if current.size == 1
    current = current.first
  elsif value_index
    current = current[value_index]
  else
    (0..current.size - 1).each { |i| traverse_instructions(key, instructions, i) }
  end

  return current if current.size == 2 && current.first.is_a?(Integer) && current.last.is_a?(Integer)

  if current.include?("from")
    s = current.split(" ")
    diffs = s.first.split(",")
    sk = s.last
    coords = traverse_instructions(sk, instructions)
    x = eval(coords.first.to_s + diffs.first)
    y = eval(coords.last.to_s + diffs.last)
    instructions[key] = [x, y]
  elsif current.size == 2 && current.first.is_a?(String) && current.last.is_a?(String)
    first_coords = traverse_instructions(current.first, instructions)
    second_coords = traverse_instructions(current.last, instructions)
    x = (first_coords.first + second_coords.first) / 2
    y = (first_coords.last + second_coords.last) / 2
    instructions[key] = [x, y]
  end
end

part_one = build_instructions
p traverse_instructions("SHOVEL", part_one)


part_two = build_instructions
p traverse_instructions("X", part_two)
