# 5-7,6,2
def parse_inputs(filename)
  nodes = Hash.new{ |hash, key| hash[key] = Set.new }
  IO.readlines(filename).each do |line|
    lights = line.chomp.split("-")
    this_light = lights[0].to_i
    other_lights = lights[1].split(",").map(&:to_i)
    nodes[this_light].merge(other_lights)
    other_lights.each{|o| nodes[o].add(this_light)}
  end
  nodes
end

def connected_nodes(start, nodes)
  start[1].map{|num| [num, nodes[num]]}.to_h
end

def build_row(start, nodes, num, used, prev_row = nil, aligned_second = nil)
  next_node = start
  row = [start[0]]
  upwards = nil
  loop do
    upwards = prev_row[row.length] if prev_row
    if row.length == 1 && aligned_second
      node = [aligned_second, nodes[aligned_second]] 
    else
      node = connected_nodes(next_node, nodes).select{|k, v| (!prev_row || v.include?(upwards)) && v.length == num && !row.include?(k) && !used.include?(k)}.first
    end
    break unless node
    next_node = node
    row << next_node[0]
  end
  next_node = connected_nodes(next_node, nodes).select{|k, v| (!prev_row || v.include?(upwards)) && v.length == num - 1 && !row.include?(k) && !used.include?(k)}.first
  row << next_node[0]
  row
end

def build_grid(filename, aligned_first = nil, aligned_second = nil)
  nodes = parse_inputs(filename)
  used = Set.new

  if aligned_first
    start_node = [aligned_first, nodes[aligned_first]] 
  else
    start_node = nodes.select{|k, v| v.length == 2}.first
  end

  grid = [build_row(start_node, nodes, 3, used, nil, aligned_second)]
  used.merge(grid[0])
  width = grid[0].length
  height = nodes.length / width
  prev_start_node = start_node
  prev_row = grid[0]

  puts "width: #{width}; height: #{height}"

  0.upto(height - 3) do |y|
    prev_start_node = connected_nodes(prev_start_node, nodes).select{|k, v| (v.include?(prev_row[0])) && v.length == 3 && !used.include?(k)}.first
    prev_row = build_row(prev_start_node, nodes, 4, used, prev_row)
    used.merge(prev_row)
    grid << prev_row
  end
  prev_start_node = connected_nodes(prev_start_node, nodes).select{|k, v| (v.include?(prev_row[0])) && v.length == 2 && !used.include?(k)}.first
  prev_row = build_row(prev_start_node, nodes, 3, used, prev_row)
  used.merge(prev_row)
  grid << prev_row
  grid
end

def find_center(filename)
  grid = build_grid(filename)
  row = grid.length / 2
  col = grid.last.length / 2
  grid[row][col]
end

def print_grid(grid)
  grid.each do |row|
    puts row.join(' ')
  end
end

def coords_for_id(grid, id)
  0.upto(grid.length - 1) do |row|
    0.upto(grid.last.length - 1) do |col|
      if grid[row][col] == id
        return col, (grid.length - row - 1)
      end
    end
  end
end

def check_coords(grid, check, x_offset = 0, y_offset = 0)
  x, y = coords_for_id(grid, 1)
  puts "1 is at #{x+x_offset},#{y+y_offset}"
  x, y = coords_for_id(grid, 2)
  puts "2 is at #{x+x_offset},#{y+y_offset}"
  x, y = coords_for_id(grid, 3)
  puts "3 is at #{x+x_offset},#{y+y_offset}"
  x, y = coords_for_id(grid, check)
  puts "#{check} is at #{x+x_offset},#{y+y_offset}"
end

puts find_center("input-test.txt")
puts find_center("input.txt")

# Part 2 -- manually look at the grid and pick the first two numbers
test_grid = build_grid("input-test.txt", 2, 5)
print_grid(test_grid)
check_coords(test_grid, 1)
x,y = coords_for_id(test_grid, 1)
x_offset = 11 - x
y_offset = 20 - y
check_coords(test_grid, 7, x_offset, y_offset)
# light with ID 1 at 11,20, 
# place the light with ID 2 at 10,22,
# and place the light with ID 3 at 12,20
# then the light with ID 7 would end up at coordinates 12,22. 


# grid = build_grid("input.txt", 579, 1126)
grid = build_grid("input.txt", 411, 1550)
print_grid(grid)
check_coords(grid, 1)
x,y = coords_for_id(grid, 1)
x_offset = 47 - x
y_offset = 30 - y
check_coords(grid, 2026, x_offset, y_offset)

# The light with ID 1 goes at coordinates 47,30.
# The light with ID 2 goes at coordinates 29,59.
# The light with ID 3 goes at coordinates 56,35.