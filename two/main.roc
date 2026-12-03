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

seq = "roygbv"
colors = ["r", "o", "y", "g", "b", "v"]
color_set = Set.from_list(colors)

# i mean, i could generate this dynamically, and probably will be asked to do so after
# completing this part of the challenge. but for a script kiddie it's fine, right?
Tolls : { r : Dec, o : Dec, y : Dec, g : Dec, b : Dec, v : Dec }

Steps : { r : Tolls, o : Tolls, y : Tolls, g : Tolls, b : Tolls, v : Tolls }

steps = {
	r: {
		r: 6,
		o: 1,
		y: 2,
		g: 3,
		b: 4,
		v: 5,
	},
	o: {
		r: 5,
		o: 6,
		y: 1,
		g: 2,
		b: 3,
		v: 4,
	},
	y: {
		r: 4,
		o: 5,
		y: 6,
		g: 1,
		b: 2,
		v: 3,
	},
	g: {
		r: 3,
		o: 4,
		y: 5,
		g: 6,
		b: 1,
		v: 2,
	},
	b: {
		r: 2,
		o: 3,
		y: 4,
		g: 5,
		b: 6,
		v: 1,
	},
	v: {
		r: 1,
		o: 2,
		y: 3,
		g: 4,
		b: 5,
		v: 6,
	},
	no: { # this'll show 'em
		r: -1000000000,
		o: -1000000000,
		y: -1000000000,
		g: -1000000000,
		b: -1000000000,
		v: -1000000000,
	},
}

find_steps = |c| match c {
	"r" => steps.r
	"o" => steps.o
	"y" => steps.y
	"g" => steps.g
	"b" => steps.b
	"v" => steps.v
	_ => steps.no # or throw, but... you can only throw in a function, right?
}

main! = |_args| {
	# Colors {R, O, Y, G, B, V}
	start_color = "r"
	instructions : List(Str)
	instructions = input.split_on("\n").keep_if(|s| color_set.contains(s))
	travel = instructions.fold(
		{ pos_color: start_color, pos: 0 },
		|state, next| {
			{ pos_color, pos } = state
			my_steps = find_steps(pos_color)
			inc = match next {
				"r" => my_steps.r
				"o" => my_steps.o
				"y" => my_steps.y
				"g" => my_steps.g
				"b" => my_steps.b
				"v" => my_steps.v
				_ => -1000000000
			}
			# new_pos = pos + inc
			# if new_pos % 6 == 0 {
			# 	dbg state
			# }
			{ pos_color: next, pos: pos + inc }
		},
	).pos

	echo!("Robot travelled a distance of ${travel.to_str()} in ${instructions.len().to_str()} instructions!\n")
	Ok({})
}
