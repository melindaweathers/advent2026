def most_common_ids(hash)
  hash.sort_by{|k,v| -v}.first(3).map(&:first)
end

def least_common_ids(hash)
  hash.sort_by{|k,v| v}.first(3).map(&:first)
end

def read_file(filename)
  hash = Hash.new(0)
  IO.readlines(filename).each{|id| hash[id.to_i] += 1}
  hash
end

puts most_common_ids(read_file('input-test.txt')).inject(&:*)

puts most_common_ids(read_file('input.txt')).inject(&:*)

puts least_common_ids(read_file('input-test.txt')).inject(&:*)

puts least_common_ids(read_file('input.txt')).inject(&:*)