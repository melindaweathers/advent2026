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

def obtainables_for_num(buttons, num)
  obtainables = Hash.new
  buttons.repeated_permutation(num).each do |buttons_test|
    obtainables[cook_time(buttons_test)] = true
  end
  obtainables
end

def find_obtainables(buttons)
  obtainables = {0 => true}
  obtainables.merge!(obtainables_for_num(buttons, 1))
  obtainables.merge!(obtainables_for_num(buttons, 2))
  obtainables.merge!(obtainables_for_num(buttons, 3))
  obtainables.keys.sort
end

puts find_obtainables(parse_buttons("[9] [*9] [/2] [1->9] [oct] [bksp]")).sum
puts find_obtainables(parse_buttons("[1->9] [*5] [/3] [2] [0->8] [*7] [bksp] [oct] [9]")).sum

# def find_max_obtainables(buttons)
#   obtainables = {0 => true}
#   i = 1
#   loop do
#     new_obtainables = obtainables_for_num(buttons, i)
#     puts new_obtainables.length
#     exit if new_obtainables.length == 0
#     obtainables.merge!(new_obtainables)
#     i += 1
#   end
#   obtainables.keys.sort
# end

# puts find_max_obtainables(parse_buttons("[9] [*9] [/2] [1->9] [oct] [bksp]")).sum
# puts find_obtainables(parse_buttons("[1->9] [*5] [/3] [2] [0->8] [*7] [bksp] [oct] [9]")).sum