Location = Struct.new(:key, :op, :x, :y, :from_key, :to_key, :offset_x, :offset_y)

def parse_file(filename)
  map = Hash.new { |hash, key| hash[key] = [] }
  IO.readlines(filename).each do |line|
    words = line.chomp.split(" ")
    key = words[0]
    # SHOVEL is between F and C
    location = if words[2] == "between"
      Location.new(key:, op: "between", from_key: words[3], to_key: words[5])
    # F is at 9960,13817
    elsif words[2] == "at"
      x, y = words[3].split(",").map(&:to_i)
      Location.new(key:, op: "at", x:, y:)
    # C is -91,+60 from D
    else 
      x, y = words[2].split(",").map(&:to_i)
      Location.new(key:, op: "offset", from_key: words[4], offset_x: x, offset_y: y)
    end
    map[key] << location
  end
  map
end

# Enhance for part 2
def enhance_map(map)
  loop do
    found_more = false
    map.keys.each do |k|
      map[k].each do |v|
        if v.op == "offset" && map[v.from_key].empty?
          map[v.from_key] = [Location.new(key: v.from_key, op: "offset", offset_x: -1*v.offset_x, offset_y: -1*v.offset_y, from_key: v.key)]
          found_more = true
        end
        if v.op == "between" && map[v.from_key].empty?
          map[v.from_key] = [Location.new(key: v.from_key, op: "between_lower", from_key: v.key, to_key: v.to_key)]
          found_more = true
        end
        if v.op == "between" && map[v.to_key].empty?
          map[v.to_key] = [Location.new(key: v.to_key, op: "between_higher", from_key: v.from_key, to_key: v.key)]
          found_more = true
        end
        if v.op == "between_lower" && map[v.from_key].empty?
          map[v.from_key] = [Location.new(key: v.from_key, op: "between", from_key: v.key, to_key: v.to_key)]
          found_more = true
        end
        if v.op == "between_lower" && map[v.to_key].empty?
          map[v.to_key] = [Location.new(key: v.to_key, op: "between_higher", from_key: v.key, to_key: v.from_key)]
          found_more = true
        end
        if v.op == "between_higher" && map[v.from_key].empty?
          map[v.from_key] = [Location.new(key: v.from_key, op: "between_lower", from_key: v.to_key, to_key: v.key)]
          found_more = true
        end
        if v.op == "between_higher" && map[v.to_key].empty?
          map[v.to_key] = [Location.new(key: v.to_key, op: "between", from_key: v.from_key, to_key: v.key)]
          found_more = true
        end
      end
    end
    break unless found_more
  end
end

def resolve_key(key, map, visited = [])
  locations = map[key]
  puts "UNKOWN KEY #{key}" unless locations
  specified = locations.select{|loc| [loc.x, loc.y] if loc.x}.first
  return [specified.x, specified.y] if specified
  return nil if visited.include?(key)
  visited << key
  
  locations.each do |location|
    if location.op == "offset"
      x, y = resolve_key(location.from_key, map, visited)
      if x && y
        newx = x + location.offset_x
        newy = y + location.offset_y
      end
    elsif location.op == "between"
      fromx, fromy = resolve_key(location.from_key, map, visited)
      tox, toy = resolve_key(location.to_key, map, visited)
      if fromx && fromy && tox && toy
        newx = (tox - fromx)/2 + fromx
        newy = (toy - fromy)/2 + fromy
      end
    elsif location.op == "between_lower"
      fromx, fromy = resolve_key(location.from_key, map, visited)
      tox, toy = resolve_key(location.to_key, map, visited)
      if fromx && fromy && tox && toy
        newx = 2*fromx - tox
        newy = 2*fromy - toy
      end
    elsif location.op == "between_higher"
      fromx, fromy = resolve_key(location.from_key, map, visited)
      tox, toy = resolve_key(location.to_key, map, visited)
      if fromx && fromy && tox && toy
        newx = 2*tox - fromx
        newy = 2*toy - fromy
      end
    end
    if newx
      map[key].first.x = newx
      map[key].first.y = newy
      puts "#{key}: #{newx}, #{newy}"
      return [newx, newy]
    end
  end
end

def find_shovel(filename, key="SHOVEL")
  map = parse_file(filename)
  enhance_map(map) # for part 2
  x = y = nil
  loop do
    x, y = resolve_key(key, map)
    break if x
  end
  
  puts "#{x},#{y}"
end

# find_shovel("input-test.txt")
# find_shovel("input.txt")

find_shovel("input.txt", "X")
