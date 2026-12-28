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
    targets.map {|r| (r.begin - num.to_i)..(r.end - num.to_i)}
  elsif op == "-"
    if first == "acc"
      targets.map {|r| (second.to_i + r.begin)..(second.to_i + r.end)}
    else
      targets.map {|r| (first.to_i - r.end)..(first.to_i - r.begin)}
    end
  end
end

def recombine_ranges(ranges)
  sorted_ranges = ranges.sort_by(&:begin)
  combined_ranges = [sorted_ranges.first]
  1.upto(sorted_ranges.length - 1) do |i|
    prev_range = combined_ranges.last
    if prev_range.end + 1 >= sorted_ranges[i].begin
      combined_ranges[combined_ranges.length - 1] = (prev_range.begin)..(sorted_ranges[i].end)
    else
      combined_ranges << sorted_ranges[i]
    end
  end
  combined_ranges
end

def trim_ranges(ranges, op, num)
  ranges.map do |range|
    if op == :< && range.end < num || op == :<= && range.end <= num
      range
    elsif op == :> && range.begin > num || op == :>= && range.begin >= num
      range
    elsif op == :< && range.begin >= num || op == :<= && range.begin > num
      nil
    elsif op == :> && range.end <= num || op == :>= && range.end < num
      nil
    elsif op == :<
      (range.begin)..(num - 1)
    elsif op == :<=
      (range.begin)..(num)
    elsif op == :>
      (num + 1)..(range.end)
    elsif op == :>=
      (num)..(range.end)
    else
      raise "What happened - #{op}, #{range}, #{num}"
    end
  end.compact
end

def count_locations(filename, val)
  lines = IO.readlines(filename).reverse.map(&:chomp)
  targets = [val..val]
  i = 0

  lines.each do |line|
    _, _, first, op, second, _, _, gtlt, comp = line.split(" ")
    if gtlt == ">"
      new_targets = trim_ranges(targets, :<=, comp.to_i) + trim_ranges(step_backwards(targets, first, op, second), :>, comp.to_i)
      targets = recombine_ranges(new_targets)
      puts "i = #{i}, targets - #{targets.map(&:size).sum}"
      # puts targets.map(&:to_s).join(",")
    elsif gtlt == "<"
      new_targets = trim_ranges(targets, :>=, comp.to_i) + trim_ranges(step_backwards(targets, first, op, second), :<, comp.to_i)
      targets = recombine_ranges(new_targets)
      puts "i = #{i}, targets - #{targets.map(&:size).sum}"
      # puts targets.map(&:to_s).join(",")
    else
      targets = step_backwards(targets, first, op, second)
    end
    i += 1
  end
  targets.map(&:size).sum
end

puts count_locations("input-test.txt", 2026)
puts count_locations("input.txt", 2026)