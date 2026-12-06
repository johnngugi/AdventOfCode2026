package main

import "core:fmt"
import "core:os"
import "core:strings"

main :: proc() {
	filepath := "./input.txt"
	data, err := os.read_entire_file(filepath, context.allocator)
	if err != nil {
		return
	}
	defer delete(data)


	str_data := string(data)
	str_data = strings.trim(str_data, "\n\t")
	str_data = strings.trim_space(str_data)
	str_data = strings.trim_null(str_data)

	res_1 := part1(str_data)
	fmt.println(res_1)

	res_2 := part2(str_data)
	fmt.println(res_2)
}

part1 :: proc(input: string) -> int {
	distances := make_distances()
	defer {
		for _, value in distances {
			delete(value)
		}

		delete(distances)
	}

	ans := 0
	curr := 'r'
	for codepoint, index in input {
		ans += distances[curr][codepoint]
		curr = codepoint
	}

	return ans
}


part2 :: proc(input: string) -> int {
	distances := make_distances()
	defer {
		for _, value in distances {
			delete(value)
		}

		delete(distances)
	}

	frequences := make(map[rune]int)
	defer delete(frequences)

	for char, index in input {
		if _, ok := frequences[char]; !ok {
			frequences[char] = 1
		} else {
			frequences[char] += 1
		}
	}

	total := 0
	curr := 'r'

	for _ in 0 ..< len(input) {
		best_color := curr
		best_distance := 0

		for color in "roygbv" {
			if frequences[color] == 0 {
				continue
			}

			distance := distances[curr][color]
			if distance > best_distance {
				best_distance = distance
				best_color = color
			}
		}

		total += best_distance
		curr = best_color

		frequences[best_color] -= 1
	}

	return total
}

make_distances :: proc() -> map[rune]map[rune]int {
	distances := make(map[rune]map[rune]int)

	from_r := make(map[rune]int)
	from_r['r'] = 6
	from_r['o'] = 1
	from_r['y'] = 2
	from_r['g'] = 3
	from_r['b'] = 4
	from_r['v'] = 5
	distances['r'] = from_r

	from_o := make(map[rune]int)
	from_o['r'] = 5
	from_o['o'] = 6
	from_o['y'] = 1
	from_o['g'] = 2
	from_o['b'] = 3
	from_o['v'] = 4
	distances['o'] = from_o

	from_y := make(map[rune]int)
	from_y['r'] = 4
	from_y['o'] = 5
	from_y['y'] = 6
	from_y['g'] = 1
	from_y['b'] = 2
	from_y['v'] = 3
	distances['y'] = from_y

	from_g := make(map[rune]int)
	from_g['r'] = 3
	from_g['o'] = 4
	from_g['y'] = 5
	from_g['g'] = 6
	from_g['b'] = 1
	from_g['v'] = 2
	distances['g'] = from_g

	from_b := make(map[rune]int)
	from_b['r'] = 2
	from_b['o'] = 3
	from_b['y'] = 4
	from_b['g'] = 5
	from_b['b'] = 6
	from_b['v'] = 1
	distances['b'] = from_b

	from_v := make(map[rune]int)
	from_v['r'] = 1
	from_v['o'] = 2
	from_v['y'] = 3
	from_v['g'] = 4
	from_v['b'] = 5
	from_v['v'] = 6
	distances['v'] = from_v

	return distances
}
