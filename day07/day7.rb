Location = Struct.new(:key, :op, :x, :y, :from_key, :to_key, :offset_x, :offset_y) do
  def to_s
    if x
      "#{key}-#{op} at #{x},#{y}"
    else
      "#{key}-#{op} #{[from_key, to_key].compact.join(",")}"
    end
  end
end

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

def already_found(key, map)
  found = map[key].select{|loc| loc.x && loc.y }.first
  [found.x, found.y] if found
end

def unsolved_keys(map, location)
  unsolved = []
  if location.from_key
    unsolved << location.from_key unless already_found(location.from_key, map)
  end
  if location.to_key
    unsolved << location.to_key unless already_found(location.to_key, map)
  end
  unsolved
end

def lookup_val(map, location)
  return [location.x, location.y] if location.x && location.y
  newx = newy = nil

  fromx, fromy = already_found(location.from_key, map)
  tox, toy = already_found(location.to_key, map) if location.to_key

  if location.op == "offset"
    if fromx && fromy
      newx = fromx + location.offset_x
      newy = fromy + location.offset_y
    end
  elsif location.op == "between"
    if fromx && fromy && tox && toy
      newx = (tox - fromx)/2 + fromx
      newy = (toy - fromy)/2 + fromy
    end
  elsif location.op == "between_lower"
    if fromx && fromy && tox && toy
      newx = 2*fromx - tox
      newy = 2*fromy - toy
    end
  elsif location.op == "between_higher"
    if fromx && fromy && tox && toy
      newx = 2*tox - fromx
      newy = 2*toy - fromy
    end
  end
  [newx, newy] if newx && newy
end

# def resolve_original_key(original_key, map, visited = [])
#   unsolved_stack = [original_key]
#   i = 0

#   loop do 
#     key = unsolved_stack.pop

#     next if already_found(key, map)

#     if map[key].length > 1
#       puts "MULTIPLE KEYS for #{key}"
#       map[key].each{|loc| puts loc.to_s}
#     end

#     map[key].each do |location|
#       puts location
#       unsolved = unsolved_keys(map, location) 
#       if unsolved.length > 0
#         ([key] + unsolved).each do |k|
#           unsolved_stack << k if !unsolved_stack.include?(k)
#         end
#       else
#         x, y = lookup_val(map, location)
#         puts "Found #{key} - #{x},#{y}"
#         map[key].first.x = x 
#         map[key].first.y = y 
#       end
#     end

#     puts unsolved_stack.join(" ")
#     break if unsolved_stack.length == 0
#     i += 1
#     break if i > 20
#   end
#   already_found(original_key, map)
# end

# def find_shovel(filename, key="SHOVEL")
#   map = parse_file(filename)
#   enhance_map(map) # for part 2
#   x, y = resolve_original_key(key, map)
  
#   puts "#{x},#{y}"
# end

# find_shovel("input-test.txt")
# find_shovel("input.txt")

def solve_all_keys(filename)
  map = parse_file(filename)
  enhance_map(map)
  known_keys = {}
  loop do
    solved_any = false
    map.each do |key, locations|
      next if known_keys[key]
      locations.each do |location|
        if unsolved_keys(map, location).length == 0
          x, y = lookup_val(map, location)
          puts "Found #{key} - #{x},#{y}"
          known_keys[key] = true
          map[key].first.x = x 
          map[key].first.y = y 
          solved_any = true
        end
      end
    end
    if !solved_any
      puts "Found #{known_keys.length} of #{map.length}"
      i = 0
      map.each do |key, locations|
        next if known_keys[key]
        i += 1
        puts "UNSOLVED KEY: #{key}"
        locations.each do |location|
          puts location
        end
        # break if i > 100
      end
      break
    end
  end
end
# solve_all_keys("input-test.txt")
solve_all_keys("input.txt")
