def run_logistics(filename, val)
  acc = val
  IO.readlines(filename).each do |line|
    eval(line)
  end
  acc
end

puts run_logistics("input-test.txt", 2026)
puts run_logistics("input.txt", 2026)

# Part 2
def step_backwards(targets, first, op, second)
  if op == "+"
    num = first == "acc" ? second : first
    targets.map {|t| t - num.to_i}
  elsif op == "-"
    if first == "acc"
      targets.map {|t| second.to_i + t}
    else
      targets.map {|t| first.to_i - t}
    end
  end
end

def count_locations(filename, val)
  lines = IO.readlines(filename).reverse.map(&:chomp)
  targets = [val]

  # acc = acc + 48 if acc < 460
  lines.each do |line|
    new_targets = Set.new
    _, _, first, op, second, _, _, gtlt, comp = line.split(" ")
    if gtlt == ">"
      new_targets = targets.select{|t| t <= comp.to_i} + step_backwards(targets, first, op, second).select{|t| t > comp.to_i}
      puts "new_targets - #{new_targets.length}, uniq - #{new_targets.uniq.length}"
    elsif gtlt == "<"
      new_targets = targets.select{|t| t >= comp.to_i} + step_backwards(targets, first, op, second).select{|t| t < comp.to_i}
      puts "new_targets - #{new_targets.length}, uniq - #{new_targets.uniq.length}"
    else
      new_targets = step_backwards(targets, first, op, second)
    end
    puts new_targets.join(",")
    targets = new_targets.uniq
  end
  targets.length
end

puts count_locations("input-test.txt", 2026)