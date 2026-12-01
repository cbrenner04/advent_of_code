# frozen_string_literal: true

def get_three_and_reduce(counts)
  counts.take(3).map { |k, v| k }.reduce(&:*)
end

ids = INPUT.each_line.map { |l| l.chomp.to_i }
count_em = ids.uniq.map { |k| [k, ids.count(k)] }.sort_by { |m| -m[1] }
p get_three_and_reduce(count_em) # Part 1
p get_three_and_reduce(count_em.reverse) # Part 2