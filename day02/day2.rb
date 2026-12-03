def travel_distance(program)
  prev = "r"
  steps = 0
  program.chars.each do |char|
    steps += travel_step(prev, char)
    prev = char
  end
  steps
end

PATTERN = "roygbv"
def travel_step(start, step)
  return PATTERN.length if start == step
  (PATTERN.index(step) - PATTERN.index(start)) % PATTERN.length
end

puts travel_distance("obbvb")
puts travel_distance("roygbv")
puts travel_distance("vbgyor")
puts travel_distance("vvvvvv")

input = "bobbvyororrybbyyyyvvbrobrborrbrybvbbryryrobbryvboyvyrbrbvbyryvvrrbrrybbryryyobrrvrvrbrbyoybbrryoroyvvyyyvyyyyyybyrrrbyvroryyybyyybbybyovyvyyryrrobryvryryyyrryrooyoborvyvrvryrrrryrbrrrybryvrrryryborvrvyvryobryrroroyrryoobvyborybryyoybryoybyrororbyorrbroybbrvybryyyoryryoyrroyorvryoyvyroorrrrobrvvrobvbryyobrobbryyybrrvybrrryryybovorrbryorbrorobbrbbyoybvooyvrvrbyobrrybyyoybrrvryvobborvbrbbybvryrbbrryyyorvoyorbrbyybbyrrbyobybvvobbbrorrbvvrrybbyobvvyvoybyyryorboyybrroorrbrrrbbyvbyrrbobybryvorryoyrrvrryrrrrbbvvryyrrvybbbyybbrbyyvoyyobryybvoyyyrbyvorryyrybvbbyyovyyyoovrobrbyooryybybbrbyryrbbrybyyvyyrrbrbbbbbybyrbroyyyobyrrrbvrbrrvvbboyrbyyrvbovrrrvryyrryybryyorrvyborbbyoyoyyyrvrryyybbyrvvorybryyvbobrbyyrrybybvobbyyryoyyybbyooryrovrrvbvvrovoybyvybyryyyvyrbyyyrobrbbyrybybboyyyrryovoyybrrrroyoyoybryybryrryrrborrrvvrbobrybrvrvvyyrrvobyryyyryborryyvybobryybvrbvvyyorrryvyybrobyyyryrbbrybrbbyrryybryrrvbroryyorrryyyoyvbovoybyvbryvbyvybbrbyrborrbbvryvorrbybbrvorbbyrrovrroybyrob"
puts travel_distance(input)

def furthest_char(prev, available)
  max_letter = ""
  max_dist = 0
  available.chars.each do |letter|
    dist = travel_step(prev, letter)
    if dist > max_dist
      max_dist = dist
      max_letter = letter
    end
  end
  max_letter
end

def rearrange_program(program)
  prev = "r"
  new_program = "r" * program.count("r")
  all_chars = program.chars.uniq.join("").delete("r")

  loop do
    break if all_chars.empty?
    letter = furthest_char(prev, all_chars)
    all_chars = all_chars.delete(letter)
    new_program += letter * program.count(letter)
    prev = letter
  end
  new_program
end

puts "PART TWO"
puts travel_distance(rearrange_program("rybryb"))
puts travel_distance(rearrange_program("vrvbvg"))
puts travel_distance(rearrange_program("groovyyoyo"))
puts travel_distance(rearrange_program("roygbvroygbvroygbv"))
puts travel_distance(rearrange_program(input))