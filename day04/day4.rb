def min_instructions(barcode)
  1.upto(barcode.length - 1) do |len|
    return len if test_length(barcode, len)
  end
  barcode.length
end

def test_length(barcode, len)
  slices = barcode.chars.each_slice(len).to_a
  0.upto(len - 1) do |i|
    letters_at_idx = slices.map{|slice| slice[i] || ""}.uniq.join("")
    return false if letters_at_idx.delete("?").length > 1
  end
  true
end

def total_min_instructions(filename)
  total = 0
  IO.readlines(filename).each do |line|
    total += min_instructions(line.chomp)
  end
  total
end

def total_large_instruction(filename)
  barcode = IO.readlines(filename).map(&:chomp).join("")
  min_instructions(barcode)
end

puts total_min_instructions("input-test.txt")
puts total_min_instructions("input.txt")

puts "PART TWO"
puts total_large_instruction("input-test2.txt")
puts total_large_instruction("input.txt")