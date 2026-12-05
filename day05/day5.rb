Button = Struct.new(:op, :val, :to)

def parse_buttons(str)
  str.split(' ').map do |s|
    val = s[1..-2]
    vals = val.split("->")
    if %w[oct bksp].include?(val)
      Button.new(val, nil, nil)
    elsif %w[* /].include?(val[0])
      Button.new(val[0], val[1..].to_i, nil)
    elsif vals.length == 2
      Button.new("->", vals[0].to_i, vals[1].to_i)
    elsif vals.length == 1
      Button.new("num", vals[0].to_i)
    else
      raise "Invalid button: #{s}"
    end
  end
end

def cook_time(buttons)
  time = 0
  buttons.each do |button|
    orig_time = time
    if button.op == "num"
      time == 0 ? time = button.val : time = (time.to_s + button.val.to_s).to_i
    elsif button.op == "->"
      time = time.to_s.gsub(button.val.to_s,button.to.to_s).to_i
    elsif button.op == "*"
      time = time * button.val
    elsif button.op == "/"
      time = time / button.val
    elsif button.op == "bksp"
      time = time / 10
    elsif button.op == "oct"
      time = time.to_s(8).to_i
    end
    time = orig_time if time > 9999
  end
  time
end

def next_combos(nums, buttons)
  combos = []
  nums.each do |num|
    buttons.each {|button| combos << [Button.new("num", num), button]}
  end
  combos
end

def possible_keys(buttons, n = nil)
  obtainables = {0 => true}
  i = 0
  loop do
    new_obtainables = {}
    next_combos(obtainables.keys, buttons).each do |buttons_test|
      time = cook_time(buttons_test)
      new_obtainables[time] = true unless obtainables[time]
    end
    obtainables.merge!(new_obtainables)
    i += 1
    break if (n && i >= n) || new_obtainables.length == 0
  end
  obtainables.keys.sort
end

puts possible_keys(parse_buttons("[9] [*9] [/2] [1->9] [oct] [bksp]"), 3).sum
puts possible_keys(parse_buttons("[1->9] [*5] [/3] [2] [0->8] [*7] [bksp] [oct] [9]"), 3).sum

puts possible_keys(parse_buttons("[9] [*9] [/2] [1->9] [oct] [bksp]")).sum
puts possible_keys(parse_buttons("[1->9] [*5] [/3] [2] [0->8] [*7] [bksp] [oct] [9]")).sum