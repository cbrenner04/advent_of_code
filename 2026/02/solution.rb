# frozen_string_literal: true


def step_count(char, current_char, reverse = false)
  roygbv = reverse ? "rvbgyo" : "roygbv" 
  ci = roygbv.index(char)
  cci = roygbv.index(current_char)

  if (char == current_char)
    c = 6
  else
    diff = ci - cci
    
    if (diff.negative?)
      c = diff + 6
    else
      c = diff
    end
  end

  c
end

chars = INPUT.chars
current_char = "r"
steps = 0
chars.each do |char|
  steps += step_count(char, current_char)
  current_char = char
end
p steps

current_char = "r"
steps = 0
"rvbgyo".chars.each do |char|
  n = chars.count(char)
  next unless n.positive?

  if char == current_char
    steps += n * 6
  else
    # one of the rounds will not be full and you need to subtract steps from 6 cuz backwards
    steps += ((n - 1) * 6) + (6 - step_count(char, current_char, true))
  end

  current_char = char
end
p steps