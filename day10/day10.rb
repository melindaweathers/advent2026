

INF = 100000000
DIRS = [[-1,0],[1,0],[0,-1],[0,1]]
Node = Struct.new(:key, :visited, :distance)

def parse_maps(filename)
  region_strs = IO.read(filename).split("\n\n")
  region_strs.map do |str|
    region = {}
    lines = str.split("\n").map(&:chomp)
    0.upto(lines.length - 1) do |y|
      0.upto(lines.first.length - 1) do |x|
        region[[x,y]] = lines[y][x]
      end
    end
    region
  end
end

def closest_unvisited_node(unvisited, distances)
  closest_key = nil
  closest_dist = INF
  unvisited.each do |key|
    if distances[key].distance < closest_dist
      closest_key = key
      closest_dist = distances[key].distance
    end
  end
  distances[closest_key]
end

def unvisited_neighbor_keys(key, unvisited)
  neighbors = []
  DIRS.each do |x, y|
    potential_key = [x + key[0], y + key[1]]
    neighbors << potential_key if unvisited.include?(potential_key)
  end
  neighbors
end

def shortest_path(subregion)
  goal_key = subregion.select{|k, v| v == "S"}.keys.first
  start_key = subregion.select{|k, v| v == "@"}.keys.first
  distances = {start_key => Node.new(start_key, false, 0), goal_key => Node.new(goal_key, false, INF)}
  subregion.select{|k, v| v == "."}.keys.each{|key| distances[key] = Node.new(key, false, INF)}
  unvisited = Set.new(distances.keys)

  loop do
    current_node = closest_unvisited_node(unvisited, distances)
    return current_node.distance if current_node.key == goal_key
    unvisited_neighbor_keys(current_node.key, unvisited).each do |key|
      new_distance = current_node.distance + 1
      distances[key].distance = [new_distance, distances[key].distance].min
    end
    distances[current_node.key].visited = true
    unvisited.delete(current_node.key)
  end
end

def subregions(region)
  start_keys = region.select{|k, v| v == "@"}.keys
  start_keys.map do |key|
    goal_key = region.select{|k, v| v == "S" && k[0] > key[0] }.keys.min
    region.select do |k, v|
      x, y = k
      x.between?(key[0]-1,goal_key[0]+1) && y.between?(key[1]-1,goal_key[1]+1)
    end
  end
end

def moves_for_region(region)
  subregions(region).map{|subregion| shortest_path(subregion)}.sum
end

def moves_for_all_regions(filename)
  regions = parse_maps(filename)
  regions.map{|region| moves_for_region(region)}.inject(&:*)
end

puts moves_for_all_regions("input-test.txt")
puts moves_for_all_regions("input.txt")