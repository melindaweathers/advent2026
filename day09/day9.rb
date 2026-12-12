def parse_file(filename) = IO.readlines(filename).map { |line| line.chomp.split("") }

def trace_from_two(up, down, left, right)
  if up && down then
    "|"
  elsif left && right then
    "-"
  elsif down && right then
    "F"
  elsif down && left then
    "7"
  elsif up && right then
    "L"
  elsif up && left then
    "J"
  end
end

PRINT_TIME = {"|" => 2, "-" => 3, "F" => 5, "7" => 7, "L" => 11, "J" => 13, "." => 0, "#" => 0}

def determine_trace(grid, x, y)
  return unless grid[y][x] == "."
  up = y > 0 && %w[F 7 | .].include?(grid[y-1][x])
  down = y < grid.length - 1 && %w[| L J .].include?(grid[y+1][x])
  left =  x > 0 && %w[- F L .].include?(grid[y][x-1])
  right = x < grid.first.length - 1 && %w[- 7 J .].include?(grid[y][x+1])
  ok_count = [up, down, left, right].count(true)

  up_required = up && %w[F 7 |].include?(grid[y-1][x])
  down_required = down && %w[| L J].include?(grid[y+1][x])
  left_required =  left && %w[- F L].include?(grid[y][x-1])
  right_required = right && %w[- 7 J].include?(grid[y][x+1])
  required_count = [up_required, down_required, left_required, right_required].count(true)

  return if ok_count < 2
  return trace_from_two(up, down, left, right) if ok_count == 2
  return trace_from_two(up_required, down_required, left_required, right_required) if required_count == 2
end

def resolve_traces(grid)
  loop do
    found_changes = false
    0.upto(grid.length - 1) do |y|
      0.upto(grid.first.length - 1) do |x|
        new_trace = determine_trace(grid, x, y)
        if new_trace
          grid[y][x] = new_trace
          found_changes = true
        end
      end
    end
    break unless found_changes
  end
end

def print_time(filename)
  grid = parse_file(filename)
  resolve_traces(grid)
  # grid.each{|line| puts line.join(" ")}
  time = 0
  0.upto(grid.length - 1) do |y|
    0.upto(grid.first.length - 1) do |x|
      time += PRINT_TIME[grid[y][x]]*(1 + x*1000 + y)
    end
  end
  time
end

puts print_time("input-test1.txt")
puts print_time("input-test2.txt")
puts print_time("input-test3.txt")
puts print_time("input.txt")


