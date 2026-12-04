# Part 1.
#
# there is a repeating pattern:
# roygbvroygbvroygbvroygbv...
# a robot reads a program (input) which tells it which color waypoint to proceed to next.
# each input is a color, and the robot will proceed from its present position to
# the next stop which is the given color.
# e.g.: (pos = 0r, input = v) => +6 to position 6v
#       (pos = 6v, input = v) => +7 to position 13v
#       (pos = 13v, input = y) => +3 to position 16y
# for our program P, starting at a red waypoint, what distance would the robot travel?

# iterate or fold over the list. for now we can assume the initial state starts at position 1R.
# at each step, we have to determine how many positions forward the next letter matching the input is.
# that's a relation from (_pos, color) -> Int. each initial color has its own data for this
# relation: R to R is 6, R to Y is 2; Y to G is 1, Y to B is 2, Y to O is 5.
# we got compile time evaluation here, so we can just do that as a constant...
# if it were javascript, i'd just use objects for everything, and have something like
# a nested object where each value inside has color keys and distance values.
# more appropriate would be to just write a function that takes the first position and the second,
# and returns the distance...

import "inpu2.txt" as input : Str

# Color : [R, O, Y, G, B, V] # type alias, not qualified tags
# color_order: List(Color)
# color_order = [R, O, Y, G, B, V]
# color_steps: Dict()

# steps_to_color = |pos, next| {
# 	loop = color_order.concat(color_order)
# 	start = loop.find_first_index(pos) ?
# 	x = loop.drop_first(start)
# }

bad_dec = -1000000000

seq = "roygbv"

colors = ["r", "o", "y", "g", "b", "v"]

color_set = Set.from_list(colors)

# i mean, i could generate this dynamically, and probably will be asked to do so after
# completing this part of the challenge. but for a script kiddie it's fine, right?
# Tolls : { r : Dec, o : Dec, y : Dec, g : Dec, b : Dec, v : Dec } # swapping it out for tuples for part 2
Tolls : List((Str, Dec))

Steps : { r : Tolls, o : Tolls, y : Tolls, g : Tolls, b : Tolls, v : Tolls, no : Tolls }

steps : Steps
steps = {
	r: [
		("r", 6),
		("o", 1),
		("y", 2),
		("g", 3),
		("b", 4),
		("v", 5),
	],
	o: [
		("r", 5),
		("o", 6),
		("y", 1),
		("g", 2),
		("b", 3),
		("v", 4),
	],
	y: [
		("r", 4),
		("o", 5),
		("y", 6),
		("g", 1),
		("b", 2),
		("v", 3),
	],
	g: [
		("r", 3),
		("o", 4),
		("y", 5),
		("g", 6),
		("b", 1),
		("v", 2),
	],
	b: [
		("r", 2),
		("o", 3),
		("y", 4),
		("g", 5),
		("b", 6),
		("v", 1),
	],
	v: [
		("r", 1),
		("o", 2),
		("y", 3),
		("g", 4),
		("b", 5),
		("v", 6),
	],
	no: [ # this'll show 'em
		("r", bad_dec),
		("o", bad_dec),
		("y", bad_dec),
		("g", bad_dec),
		("b", bad_dec),
		("v", bad_dec),
	],
}

prefs_from_position : Steps
prefs_from_position = { # sorts the fields such that the highest toll appears first, lowest last
	r: steps.r.sort_by_reversed(|(_c, toll)| toll),
	o: steps.o.sort_by_reversed(|(_c, toll)| toll),
	y: steps.y.sort_by_reversed(|(_c, toll)| toll),
	g: steps.g.sort_by_reversed(|(_c, toll)| toll),
	b: steps.b.sort_by_reversed(|(_c, toll)| toll),
	v: steps.v.sort_by_reversed(|(_c, toll)| toll),
	no: steps.no,
}

find_tolls : Steps, Str -> Tolls
find_tolls = |s, c| match c {
	"r" => s.r
	"o" => s.o
	"y" => s.y
	"g" => s.g
	"b" => s.b
	"v" => s.v
	_ => s.no # or throw, but... you can only throw in a function, right?
}

# find_toll : (Tolls, Str) ->
find_toll = |t, next| {
	(t.find_first(|(c, _toll)| next == c) ?? ("n", bad_dec)).1
}

instructions : List(Str)
instructions = input.split_on("\n").keep_if(|s| color_set.contains(s))

Wallet : Dict(Str, Dec)

wallet : Wallet
wallet = {
	var $w = Dict.empty()
	for instr in instructions {
		$w = $w.update(
			instr,
			|prev| match prev {
				Ok(have) => Ok(have + 1)
				Err(_nothing) => Ok(1)
			},
		)
	}
	$w
}

main! = |_args| {
	part_two!()
	Ok({})
}

part_two! = || {
	# - produce a dict with fields named for the colors, values count how many
	#   instructions of that color we have. call it wallet
	echo!("Our wallet: ${Str.inspect(wallet.to_list())}\n")
	# - make a mutable copy of the wallet
	var $wallet = wallet
	# - while we have any number of colors to spend, choose the one which
	#   gets us farthest from our present position
	start = { pos: 0, color: "r" }
	var $state = start
	while List.any($wallet.values(), |count| count > 0) {
		# dbg "state ${Str.inspect($state)}"
		tolls = find_tolls(prefs_from_position, $state.color)
		next = tolls.find_first(|(c, _toll)| ($wallet.get(c) ?? 0) > 0) ?? ("no", bad_dec)
		# dbg "next ${Str.inspect(next)}"
		$wallet = $wallet.update(
			next.0,
			|bal| match bal {
				Ok(prev_bal) => Ok(prev_bal - 1)
				Err(_nothing) => Ok(bad_dec)
			},
		)
		$state = { pos: $state.pos + next.1, color: next.0 }
		expect !$wallet.contains("no")
		expect !$wallet.values().contains(bad_dec)
	}
	echo!("Spent ${instructions.len().to_str()} instructions, travelled to position ${$state.pos.to_str()}, ending on ${$state.color}!")
}

part_one! = |_args| {
	# Colors {R, O, Y, G, B, V}
	start_color = "r"
	travel = instructions.fold(
		{ pos_color: start_color, pos: 0 },
		|state, next| {
			{ pos_color, pos } = state
			my_steps = find_tolls(steps, pos_color)
			my_toll = find_toll(my_steps, next)
			new_pos = pos + my_toll
			if new_pos % 6 == 0 {
				dbg state
			}
			{ pos_color: next, pos: pos + my_toll }
		},
	).pos

	echo!("Robot travelled a distance of ${travel.to_str()} in ${instructions.len().to_str()} instructions!\n")
	Ok({})
}
