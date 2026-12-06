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

def build_row(start, nodes, num, used, prev_row = nil)
  next_node = start
  row = [start[0]]
  upwards = nil
  loop do
    upwards = prev_row[row.length] if prev_row
    node = connected_nodes(next_node, nodes).select{|k, v| (!prev_row || v.include?(upwards)) && v.length == num && !row.include?(k) && !used.include?(k)}.first
    break unless node
    next_node = node
    row << next_node[0]
  end
  next_node = connected_nodes(next_node, nodes).select{|k, v| (!prev_row || v.include?(upwards)) && v.length == num - 1 && !row.include?(k) && !used.include?(k)}.first
  row << next_node[0]
  row
end

def build_half_grid(filename)
  nodes = parse_inputs(filename)
  used = Set.new
  start_node = nodes.select{|k, v| v.length == 2}.first

  grid = [build_row(start_node, nodes, 3, used)]
  used.merge(grid[0])
  width = grid[0].length
  height = nodes.length / width
  prev_start_node = start_node
  prev_row = grid[0]

  puts "width: #{width}; height: #{height}"

  0.upto(height / 2 - 1) do |y|
    prev_start_node = connected_nodes(prev_start_node, nodes).select{|k, v| (v.include?(prev_row[0])) && v.length == 3 && !used.include?(k)}.first
    prev_row = build_row(prev_start_node, nodes, 4, used, prev_row)
    used.merge(prev_row)
    grid << prev_row
  end
  grid
end

def find_center(filename)
  grid = build_half_grid(filename)
  width = grid.last.length
  grid.last[width / 2]
end

puts find_center("input-test.txt")

puts find_center("input.txt")
