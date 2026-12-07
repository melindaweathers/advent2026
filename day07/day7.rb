Location = Struct.new(:key, :op, :x, :y, :from_key, :to_key, :offset_x, :offset_y)

def parse_file(filename)
  IO.readlines(filename).map do |line|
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
    [key, location]
  end.to_h
end

def resolve_key(key, map)
  location = map[key]
  puts "UNKOWN KEY #{key}" unless location
  if location.x
    nil # no action needed, just return the value
  elsif location.op == "offset"
    x, y = resolve_key(location.from_key, map)
    map[key].x = x + location.offset_x
    map[key].y = y + location.offset_y
  elsif location.op == "between"
    fromx, fromy = resolve_key(location.from_key, map)
    tox, toy = resolve_key(location.to_key, map)
    map[key].x = (tox - fromx)/2 + fromx
    map[key].y = (toy - fromy)/2 + fromy
  end
  puts "#{key}: #{map[key].x}, #{map[key].y}"
  return [map[key].x, map[key].y]
end

def find_shovel(filename, key="SHOVEL")
  map = parse_file(filename)
  resolve_key(key, map)
  puts "#{map[key].x},#{map[key].y}"
end

find_shovel("input-test.txt")
find_shovel("input.txt")

# FKN is between FSWWJM and X
find_shovel("input.txt", "FKN")
find_shovel("input.txt", "FFSWWJMKN")