def run_logistics(filename, val)
  acc = val
  IO.readlines(filename).each do |line|
    eval(line)
  end
  acc
end

puts run_logistics("input-test.txt", 2026)
puts run_logistics("input.txt", 2026)