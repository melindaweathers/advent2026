Location = Struct.new(:key, :op, :x, :y, :from_key, :to_key, :offset_x, :offset_y) do
  def to_s
    if x
      "#{key}-#{op} at #{x},#{y}"
    elsif op == "offset"
      "#{key}-offset #{from_key} by #{offset_x},#{offset_y}"
    else
      "#{key}-#{op} #{[from_key, to_key].compact.join(",")}"
    end
  end
end

def parse_file(filename)
  locmap = Hash.new { |hash, key| hash[key] = [] }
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
    locmap[key] << location
  end
  locmap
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

def already_found(key, locmap)
  found = locmap[key].select{|loc| loc.x && loc.y }.first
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

def reduce_dup(map, dup)
  from, to = dup
  raise "missing from or to: from - #{from}, to - #{to}" if !from || !to
  puts "DUPLICATES! Replacing #{from} with #{to}"
  map.keys.each do |key|
    map[key] = map[key].map do |loc|
      loc.from_key = to if loc.from_key == from
      loc.to_key = to if loc.to_key == from
      if loc.from_key && loc.to_key
        loc.from_key, loc.to_key = [loc.from_key, loc.to_key].sort
      end
      loc
    end.uniq
  end
  map[to] = (map[from].map{|loc| loc.key = to; loc} + map[to]).uniq
  # map.except(:from)
  # map[from] = []
  map.delete(from)
end

def find_dups(map, key)
  locations = map[key]
  betweens = locations.select{|loc| loc.op == "between"}

  # Resolves this case
  # BSDPT is between MMVHNT and WCMBT
  # BSDPT is between HCBJTH and WCMBT
  betweens.combination(2).each do |l1, l2|
    next if l1.from_key == l2.from_key && l1.to_key == l2.to_key
    if l1.from_key == l2.from_key
      return [l1.to_key, l2.to_key]
    elsif l1.to_key == l2.to_key
      return [l1.from_key, l2.from_key]
    # BSDPT is between WCMBT and MMVHNT
    # BSDPT is between HCBJTH and WCMBT
    elsif l1.from_key == l2.to_key
      return [l1.to_key, l2.from_key]
    elsif l1.to_key == l2.from_key
      return [l1.from_key, l2.to_key]
    end
  end

  # Resolves this case
  # JGCFP-offset KSRMC by -32,64
  # JGCFP-offset RH by -32,64
  offsets = locations.select{|loc| loc.op == "offset"}
  offsets.combination(2).each do |l1, l2|
    next if l1.from_key == l2.from_key
    if l1.offset_x == l2.offset_x && l1.offset_y == l2.offset_y
      return [l1.from_key, l2.from_key]
    end
  end

  nil
end

def find_same_offsets(locmap)
  offsets = {}
  # MPBKVD is between WP and WS
  # FMTVR is between WS and WP
  locmap.each do |key, locations|
    locations.select{|loc| loc.op == "offset"}.each do |loc|
      offset_key = [loc.offset_x, loc.offset_y]
      if offsets[offset_key] && offsets[offset_key] != key
        puts "FOUND SAME OFFSETS: #{key}, #{offsets[offset_key]}"
        return [[key, offsets[offset_key]]]
      else
        offsets[offset_key] = key
      end
    end
  end
  []
end

def find_same_betweens(locmap)
  betweens = {}
  # MPBKVD is between WP and WS
  # FMTVR is between WS and WP
  locmap.each do |key, locations|
    locations.select{|loc| loc.op == "between"}.each do |loc|
      between_key = [loc.from_key, loc.to_key].sort
      # MMGJ-between TVNMD,TVNMD
      if loc.from_key == loc.to_key && loc.from_key != loc.key
        puts "FOUND BETWEEN SAME THING: #{loc}"
        return [[key, loc.from_key]]
      end
      if betweens[between_key] && betweens[between_key] != key
        puts "FOUND SAME BETWEENS: #{key}, #{betweens[between_key]}"
        return [[key, betweens[between_key]]]
      else
        betweens[between_key] = key
      end
    end
  end
  []
end

def scan_for_dups(map)
  dups = []
  map.keys.each do |key|
    dups << find_dups(map, key)
  end
  dups += find_same_betweens(map)
  dups += find_same_offsets(map)
  dups.compact
end

def solve_all_keys(filename)
  locmap = parse_file(filename)
  enhance_map(locmap)
  known_keys = {}
  loop do
    solved_any = false
    dups = []
    locmap.each do |key, locations|
      next if known_keys[key]
      locations.each do |location|
        if unsolved_keys(locmap, location).length == 0
          x, y = lookup_val(locmap, location)
          puts "Found #{key} - #{x},#{y}"
          known_keys[key] = true
          locmap[key].first.x = x 
          locmap[key].first.y = y 
          solved_any = true
        end
      end
    end
    dups = scan_for_dups(locmap)
    if dups.length > 0
      solved_any = true
      dups.each { |dup| reduce_dup(locmap, dup) }
    end
    if !solved_any
      puts "--- UNSOLVED ---"
      i = 0
      locmap.each do |key, locations|
        next if known_keys[key] || locations.count <= 1
        i += 1
        puts "UNSOLVED KEY: #{key}"
        locations.each do |location|
          puts location
        end
        # break if i > 10
      end
      puts "Found #{known_keys.length} of #{locmap.length}"
      break
    end
  end
end
# solve_all_keys("input-test.txt")
solve_all_keys("input.txt")
