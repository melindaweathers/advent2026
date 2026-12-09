def password_step(input, n)
  input + input[n-1,n].reverse
end

def find_password(seed, start, length)
  input = seed
  n = 1
  loop do
    break if input.length > start + length
    input = password_step(input, n)
    n += 1
  end
  input[start - 1,length]
end


# TEST
puts find_password("abcde", 60, 8)

# INPUT
puts find_password("rqfdhsgw", 1298, 16)


# Find the previous position for this number
# idx = len + sum(1, 2, 3...n-1) + rem 
# where n is the group for idx
def traceback(key, idx)
  len = key.length
  n = Math.sqrt(len).floor
  rem = nil
  loop do
    rem = idx - len - (n**2 - n)/2
    break if rem <= n
    n += 1
  end

  # n is the group that idx is in. where did it come from?
  2*(n) - rem
end

def multi_traceback(key, start)
  idx = start
  loop do
    idx = traceback(key, idx)
    break if idx < 1000
  end
  idx
end

def find_password_long(seed, start, length)
  password = ""
  start.upto(start+length-1) do |idx|
    smaller_idx = multi_traceback(seed, idx)
    password << find_password(seed, smaller_idx, 1)
  end
  password
end

# TEST
puts find_password_long("abcde", 100000000000000 + 60, 8)

# INPUT
puts find_password_long("rqfdhsgw", 100000000000000 + 1298, 16)
