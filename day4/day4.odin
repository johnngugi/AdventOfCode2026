package main

import "core:fmt"
import "core:os"
import "core:strings"

main :: proc() {
	input_file := "./input.txt"
	data, err := os.read_entire_file(input_file, context.allocator)
	if err != nil {
		return
	}

	str_lines := string(data)
	str_lines = strings.trim(str_lines, "\r\n\t ")
	lines, _ := strings.split_lines(str_lines)

	part_1_ans := part1(lines)
	fmt.println(part_1_ans)

	part_2_ans := part2(lines)
	fmt.println(part_2_ans)
}

part1 :: proc(lines: []string) -> int {
	ans := make([dynamic]int, 0, len(lines))
	defer delete(ans)

	for line in lines {
		max_len := len(line)
		outer: for i in 1 ..= max_len {
			pattern := make([]rune, i)
			defer delete(pattern)

			for char, index in line[0:i] {
				pattern[index] = char
			}
			pattern_len := len(pattern)
			pattern_index := 0

			for char, index in line {
				if char == '?' {
					pattern_index = (pattern_index + 1) % pattern_len
					continue
				}

				pattern_char := pattern[pattern_index]
				if pattern_char == '?' {
					pattern[pattern_index] = char
					pattern_index = (pattern_index + 1) % pattern_len
					continue
				}

				if pattern_char != char {
					continue outer
				}

				pattern_index = (pattern_index + 1) % pattern_len
			}

			append(&ans, len(pattern))
			break
		}
	}

	res := 0
	for len in ans {
		res += len
	}

	return res
}

part2 :: proc(lines: []string) -> int {
	barcode := strings.join(lines, "")
	ans := 0

	max_len := len(barcode)
	outer: for i in 1 ..= max_len {
		pattern := make([]rune, i)
		defer delete(pattern)

		for char, index in barcode[0:i] {
			pattern[index] = char
		}
		pattern_len := len(pattern)
		pattern_index := 0

		for char, index in barcode {
			if char == '?' {
				pattern_index = (pattern_index + 1) % pattern_len
				continue
			}

			pattern_char := pattern[pattern_index]
			if pattern_char == '?' {
				pattern[pattern_index] = char
				pattern_index = (pattern_index + 1) % pattern_len
				continue
			}

			if pattern_char != char {
				continue outer
			}

			pattern_index = (pattern_index + 1) % pattern_len
		}

		ans = len(pattern)
		break
	}

	return ans
}
