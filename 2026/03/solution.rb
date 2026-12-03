# frozen_string_literal: true
require 'set'

matrix = INPUT.each_line(chomp: true).map(&:chars)
nodes = matrix.map { |l| l.each_with_index.map { |c, ci| ci if c == "#" }.compact }
count = 0
nodes.each_with_index do |n, ni|
  next if n.nil? || n.empty?

  ((ni + 1..(nodes.count - 1))).each do |nni|
    next if nodes[nni].nil? || nodes[nni].empty?

    intersections = n & nodes[nni]
    combos = intersections.combination(2).to_a

    combos.each { |combo| count += 1 if combo.reduce(&:-).abs == (nni - ni) }
  end
end
p count

nodes = Set.new
matrix.each_with_index { |l, li| l.each_with_index { |c, ci| nodes.add([ci, li]) if c == "#" } }
combos = nodes.to_a.combination(2).to_a
count = 0
combos.each do |a, b|
  x_diff = b[0] - a[0]
  y_diff = b[1] - a[1]

  # only move right and down
  next unless x_diff > 0 && y_diff >= 0

  turn = [-y_diff, x_diff]
  c = [b[0] + turn[0], b[1] + turn[1]]
  d = [a[0] + turn[0], a[1] + turn[1]]

  count += 1 if nodes.member?(c) && nodes.member?(d)
end

p count
