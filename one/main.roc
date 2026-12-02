import "input.csv" as input_csv : Str

main! = |_args| {
	lines = input_csv.split_on("\n")
	# dbg "Line count of input_csv: ${Str.inspect(lines.len())}"

	# nums = {
	# 	var $out = []
	# 	for line in lines {
	# 		$out = $out.append_if_ok(I64.from_str(line))
	# 	}
	# 	$out
	# }

	nums = lines.keep_oks(U64.from_str)
	# dbg "nums.len(): ${nums.len().to_str()}"
	expect nums.len() > 0

	counts = {
		$cdict : Dict(U64, U64)
		var $cdict = Dict.empty()
		for n in nums {
			$cdict = $cdict.update(
				n,
				|my_count| {
					match my_count {
						Err(_) => Ok(1)
						Ok(count) => Ok(count + 1)
					}
				},
			)
			# dbg "number ${n.to_str()} seen ${($cdict.get(n) ?? 0).to_str()} times"
		}
		$cdict
	}

	expect counts.len() > 0
	if (counts.len() <= 0) return Ok({})
	dbg "first 5 in insertion order: ${Str.inspect(counts.to_list().take_first(5))}"

	sorted = counts
		.to_list()
		.sort_by(|(_num, times)| times)
	first_three = sorted.take_first(3)
	echo!("the rarest three are: ${Str.inspect(first_three)}\n")
	rarest_product = first_three.map(|pair| pair.0).fold(1, |p, n| p * n)
	echo!("their product is: ${Str.inspect(rarest_product)}\n")
	last_three = sorted.take_last(3)
	echo!("the commonest three are: ${Str.inspect(last_three)}\n")
	commonest_product = last_three.map(|pair| pair.0).fold(1, |p, n| p * n)
	echo!("their product is: ${commonest_product.to_str()}\n")

	Ok({})
}
