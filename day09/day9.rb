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

def ok_directions(grid, x, y)
  up = y > 0 && %w[F 7 | .].include?(grid[y-1][x])
  down = y < grid.length - 1 && %w[| L J .].include?(grid[y+1][x])
  left =  x > 0 && %w[- F L .].include?(grid[y][x-1])
  right = x < grid.first.length - 1 && %w[- 7 J .].include?(grid[y][x+1])
  [up, down, left, right]
end

def required_directions(grid, x, y, oks)
  up, down, left, right = oks
  up_required = up && %w[F 7 |].include?(grid[y-1][x])
  down_required = down && %w[| L J].include?(grid[y+1][x])
  left_required = left && %w[- F L].include?(grid[y][x-1])
  right_required = right && %w[- 7 J].include?(grid[y][x+1])
  [up_required, down_required, left_required, right_required]
end

def determine_trace(grid, x, y)
  possibles = possible_traces(grid, x, y)
  return possibles.first if possibles&.length == 1
end

def possible_traces(grid, x, y)
  return unless grid[y][x] == "."
  oks = ok_directions(grid, x, y)
  up, down, left, right = oks
  return if oks.count(true) < 2

  requireds = required_directions(grid, x, y, oks)
  up_required, down_required, left_required, right_required = requireds
  return if requireds.count(true) > 2

  possibles = %w[| - F 7 L J]
  # Remove any that are not "ok"
  possibles.delete("|") unless up && down
  possibles.delete("-") unless right && left
  possibles.delete("F") unless right && down
  possibles.delete("7") unless left && down
  possibles.delete("L") unless right && up
  possibles.delete("J") unless left && up

  # Remove any that don't meet all requirements
  possibles &= %w[- F L] if right_required
  possibles &= %w[- 7 J] if left_required
  possibles &= %w[| L J] if up_required
  possibles &= %w[| 7 F] if down_required

  possibles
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

def time_to_print(grid)
  time = 0
  0.upto(grid.length - 1) do |y|
    0.upto(grid.first.length - 1) do |x|
      time += PRINT_TIME[grid[y][x]]*(1 + x*1000 + y)
    end
  end
  time
end

def part_one_print_time(filename)
  grid = parse_file(filename)
  resolve_traces(grid)
  # grid.each{|line| puts line.join(" ")}
  time_to_print(grid)
end

puts part_one_print_time("input-test1.txt")
puts part_one_print_time("input-test2.txt")
puts part_one_print_time("input-test3.txt")
puts part_one_print_time("input.txt")

def next_open_dot(grid)
  0.upto(grid.length - 1) do |y|
    0.upto(grid.first.length - 1) do |x|
      if grid[y][x] == "."
        oks = ok_directions(grid, x, y)
        requireds = required_directions(grid, x, y, oks)
        return [x, y] if requireds.count(true) > 0
      end
    end
  end
end

def set_trace(grid, x, y, trace)
  newrow = (x == 0 ? [] : grid[y].slice(0..(x-1))) + [trace] + grid[y].slice((x+1)..-1)
  (y == 0 ? [] : grid.slice(0..(y-1))) + [newrow] + grid.slice(y+1..-1)
end

def step(grid, x, y, dir)
  if dir == "up"
    [x, y-1]
  elsif dir == "down"
    [x, y+1]
  elsif dir == "left"
    [x-1,y]
  elsif dir == "right"
    [x+1,y]
  end
end

def count_full_loop_size(grid)
  count = 0
  0.upto(grid.length - 1) do |y|
    0.upto(grid.first.length - 1) do |x|
      count += 1 if grid[y][x] != "#"
    end
  end
  count
end

INVERSE_DIRS = {"down" => "up", "up" => "down", "left" => "right", "right" => "left"}
DIRS = {"|" => ["up", "down"], "-" => ["left", "right"], "F" => ["down", "right"], "7" => ["down", "left"], "L" => ["up", "right"], "J" => ["up", "left"]}
def creates_loop?(grid, x, y, full_loop_size)
  visited = [[x, y]]
  dir = DIRS[grid[y][x]].first
  count = 1

  loop do
    x, y = step(grid, x, y, dir)
    return true if visited.include?([x, y]) && visited.length < full_loop_size - 1
    visited << [x, y]
    break if visited.length == full_loop_size
    return false if grid[y][x] == "."
    dir = (DIRS[grid[y][x]] - [INVERSE_DIRS[dir]]).first
  end
  false
end

def close_the_loop(starting_grid)
  full_loop_size = count_full_loop_size(starting_grid)
  frontier_grids = [starting_grid]
  grid = nil

  loop do
    grid = frontier_grids.shift

    # puts; puts
    # grid.each{|line| puts line.join(" ")}
    # puts; puts

    nextx, nexty = next_open_dot(grid)
    break unless nextx && nexty

    possibles = possible_traces(grid, nextx, nexty)
    possibles&.each do |possible|
      possible_grid = set_trace(grid, nextx, nexty, possible)
      frontier_grids << possible_grid unless creates_loop?(possible_grid, nextx, nexty, full_loop_size)
    end
  end
  grid
end

def part_two_close_the_loop(filename)
  grid = parse_file(filename)
  resolve_traces(grid)
  winner = close_the_loop(grid)

  # winner.each{|line| puts line.join(" ")}
  time_to_print(winner)
end

puts part_two_close_the_loop("input-test1.txt")
puts part_two_close_the_loop("input-test3.txt")
puts part_two_close_the_loop("input.txt")