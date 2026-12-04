def load_map(filename)
  IO.readlines(filename).map do |line|
    line.chomp.split("")
  end
end

def count_squares_from_pos(x,y,map, with_rotation = false)
  squares = 0
  1.upto(map.length - y - 1) do |size|
    next unless x + size < map.first.length
    squares += 1 if map[y][x] == "#" && map[y+size][x] == "#" && map[y+size][x+size] == "#" && map[y][x+size] == "#"
    squares += count_rotations(x, y, size, map) if with_rotation
  end
  squares
end

def count_rotations(x, y, size, map)
  # puts "#{x},#{y},#{size}"
  count = 0
  1.upto(size - 1) do |rot|
    corners = map[y][x+rot] + map[y+rot][x+size] + map[y+size][x+size-rot] + map[y+size-rot][x]
    # puts "rot: #{rot}; corners: #{corners}"
    count += 1 if corners == "####"
  end
  count
end

def count_squares(filename, with_rotation = false)
  map = load_map(filename)
  count = 0
  0.upto(map.length - 2) do |y|
    0.upto(map.first.length - 2) do |x|
      count += count_squares_from_pos(x,y,map, with_rotation)
    end
  end
  count
end

puts count_squares("input-1.txt")
puts count_squares("input-2.txt")
puts count_squares("input-3.txt")
puts count_squares("input-4.txt")
puts count_squares("input-5.txt")
puts count_squares("input-6.txt")
puts count_squares("input-7.txt")
puts count_squares("input-8.txt")
puts count_squares("input-9.txt")
puts count_squares("input-10.txt")
puts count_squares("input.txt")

puts "PART TWO"
puts count_squares("input-part2-1.txt", true)
puts count_squares("input-part2-2.txt", true)
puts count_squares("input-part2-3.txt", true)
puts count_squares("input-part2-4.txt", true)
puts count_squares("input-part2-5.txt", true)
puts count_squares("input-part2-6.txt", true)
puts count_squares("input-part2-7.txt", true)
puts count_squares("input-part2-8.txt", true)
puts count_squares("input.txt", true)