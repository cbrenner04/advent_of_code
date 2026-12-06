# frozen_string_literal: true

def press_button(button, display)
  lld = case button
  when /\*\d/
    ld = display.to_i * button.delete("*").to_i
    ld.to_s.size > 4 ? display : ld
  when /\/\d/
    display.to_i / button.delete("/").to_i
  when /\d->\d/
    matched = button.match(/(\d)->(\d)/)
    display.to_s.gsub(matched[1], matched[2])
  when "oct"
    ld = display.to_i.to_s(8)
    ld.to_s.size > 4 ? display : ld
  when "bksp"
    display.to_s.size == 1 ? 0 : display.to_s.chop
  else
    ld = display.to_i.zero? ? button : display.to_s + button
    ld.to_s.size > 4 ? display : ld
  end
  lld
end

buttons = INPUT.split(" ").map { |b| b.delete("[").delete("]") }

combos = buttons.repeated_permutation(3).to_a.flat_map do |perm|
  (0..perm.length).to_a.combination(1).map do |i, j|
    perm[i...j]
  end.select do |a|
    !a.empty?
  end
end.uniq

numbers = combos.map do |combo|
  display = 0
  combo.each do |button|
    display = press_button(button, display)
  end
  display.to_i
end

p numbers.uniq.reduce(&:+)

remaining = Set.new
seen = [0]
waiting = [0]

while waiting.size.positive?
  current = waiting.pop
  buttons.each do |button|
    result = press_button(button, current).to_i
    if result && seen.index(result).nil?
      seen.push(result)
      waiting.push(result)
      remaining.add(result)
    end
  end
end

p remaining.reduce(&:+)