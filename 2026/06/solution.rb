# frozen_string_literal: true

# INPUT = "7-8
# 6-9,8
# 1-4,6
# 5-7,6,2
# 9-2,4
# 3-1
# 8-3"

def build_connections
  connections = {}
  INPUT.each_line(chomp: true) do |rule|
    key, values = rule.split("-")
    value_array = values.split(",")
    pairs = []
    value_array.each { |value| pairs.push([key, value], [value, key]) }
    pairs.each { |k, v| connections[k] ? connections[k].push(v) : connections[k] = [v] }
  end
  connections
end

part_one = build_connections
loop do
  boarder = part_one.keys.map { |key| key unless part_one[key].count == 4 }.compact
  boarder.each { |val| part_one.delete(val) }
  break if part_one.keys.count == 1
  boarder.each do |bk|
    part_one.keys.each { |key| part_one[key].delete(bk) }
  end
end
p part_one.keys.first # 887

part_two = build_connections
positions = {}
positions["1"] = [47, 30]
positions["2"] = [29, 59]
positions["3"] = [56, 35]
corners = part_two.select { |k, v| v.size == 2 }
seen = {}
current = corners.first
current_layer = [current.first]
count = 0
until current_layer.empty?
  next_layer = []
  current_layer.each do |k|
    next if seen.keys.any?(k)
    next_layer.push(part_two[k]) 
    seen[k] = count
  end
  count += 1
  current_layer = next_layer.flatten
end
distances_from_first = {}
corners.keys[1..3].each do |key|
  distances_from_first[key] = seen[key]
end

next_corner = distances_from_first.keys.sort_by { |k| distances_from_first[k] }.first
next_seen = {}
current_layer = [next_corner]
count = 0
until current_layer.empty?
  next_layer = []
  current_layer.each do |k|
    next if next_seen.keys.any?(k)
    next_layer.push(part_two[k]) 
    next_seen[k] = count
  end
  count += 1
  current_layer = next_layer.flatten
end
distances = {}
corners.keys.each do |key|
  distances[key] = next_seen[key]
end

distances_of_one = [seen["1"], next_seen["1"]]
distances_of_two = [seen["2"], next_seen["2"]]
distances_of_three = [seen["3"], next_seen["3"]]

for_comparison = [distances_of_one, distances_of_two, distances_of_three].map do |d, dd|
  total = d + dd
  without_horizontal = total - 40
  down = without_horizontal / 2
  right = d - down
  "[#{right}, #{down}]"
end

# p for_comparison

# manually calculated offsets by examining the output of the 3 above.
x_offset = 20
y_offset = 66

total = seen["2026"] + next_seen["2026"]
without_horizontal = total - 40
down = without_horizontal / 2
right = seen["2026"] - down
p "[#{down + x_offset}, #{y_offset - right}]"
