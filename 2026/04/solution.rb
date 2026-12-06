# frozen_string_literal: true

barcodes = INPUT.each_line(chomp: true)

instructions = barcodes.map do |barcode|
  lengths = (1..barcode.length).map do |inst_length|
    chars = barcode.split("")
    # translating to 0 indexed
    all_agree = (0..inst_length - 1).map do |start|
      group = chars.values_at(*(start..barcode.size).step(inst_length)).compact
      group.delete_if { |a| a == "?" }.all?(group.first)
    end
    inst_length if all_agree.all?
  end.compact
  lengths.first
end.compact

p instructions.reduce(&:+)

barcode = barcodes.to_a.join("")
chars = barcode.split("")
(1..barcode.length).map do |inst_length|
  # translating to 0 indexed
  all_agree = (0..inst_length - 1).map do |start|
    group = chars.values_at(*(start..barcode.size).step(inst_length)).compact
    group.delete_if { |a| a == "?" }.all?(group.first)
  end
  break p inst_length if all_agree.all?
end