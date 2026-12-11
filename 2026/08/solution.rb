# frozen_string_literal: true

lines = INPUT.each_line(chomp: true).map { |e| e.split(": ") }
seed = lines.first.last
pw_start = lines[1].last.to_i
pw_length = lines.last.last.to_i

def make_that_pw(seed, p_start, p_length)
  step = 1

  until seed.size >= p_start + p_length
    new_seed = seed[step - 1...(step + step) - 1].reverse
    seed = seed + new_seed
    step += 1
  end
  
  seed
end

# part 1
p make_that_pw(seed, pw_start, pw_length)[pw_start - 1..pw_start + pw_length - 2]
# part 2 - Not working; Far too slow to be useful
pw_start += 100_000_000_000_000
p make_that_pw(seed, pw_start, pw_length)[pw_start - 1..pw_start + pw_length - 2]
