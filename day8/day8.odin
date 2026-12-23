package main

import "core:fmt"
import "core:math"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

main :: proc() {
	filepath := "./input.txt"
	data, err := os.read_entire_file(filepath, context.allocator)
	assert(err == nil)

	str_data := string(data)
	str_data = strings.trim(str_data, "\r\n\t ")

	lines, _ := strings.split_lines(str_data)

	fmt.println(part1(lines))
	fmt.println(part2(lines))
}

part1 :: proc(lines: []string) -> string {
	parts := get_parts(lines)
	fmt.println(parts[:])

	seed := parts[0]
	start, _ := strconv.parse_int(parts[1], 10)
	length, _ := strconv.parse_int(parts[2], 10)

	sb := strings.builder_make()
	defer strings.builder_destroy(&sb)

	strings.write_string(&sb, seed)

	step := 0
	for strings.builder_len(sb) < start + length {
		curr := strings.to_string(sb)
		end := (step * 2) + 1
		new := curr[step:end]
		new_reversed := strings.reverse(new)

		strings.write_string(&sb, new_reversed)
		step += 1
	}

	result := strings.to_string(sb)
	password, err := strings.clone(result[start:start + length + 1])
	assert(err == nil)

	return password
}


part2 :: proc(lines: []string) -> string {
	parts := get_parts(lines)
	fmt.println(parts[:])

	seed := parts[0]
	start, _ := strconv.parse_int(parts[1], 10)
	start += 100000000000000
	length, _ := strconv.parse_int(parts[2], 10)

	sb := strings.builder_make()
	defer strings.builder_destroy(&sb)

	for i in start ..< start + length + 1 {
		step := search(seed, i)
		for step >= len(seed) {
			new_index := step + length - 1
			step = search(seed, step)
		}

		strings.write_rune(&sb, rune(seed[step]))
	}

	result := strings.to_string(sb)
	password, err := strings.clone(result[start:start + length + 1])
	assert(err == nil)

	return password
}

search :: proc(seed: string, index: int) -> int {
	left := 0
	right := int(math.ceil(math.sqrt(f64(2 * index))))

	for left < right {
		mid := left + ((right - left) / 2)
		total := len(seed) + ((mid * (mid + 1)) / 2)

		if total <= index {
			left = mid + 1
		} else if total > index {
			right = mid
		}
	}

	return left
}

get_parts :: proc(lines: []string) -> [dynamic]string {
	parts := make([dynamic]string, 0, 3)
	for line in lines {
		part := slice.last(strings.split(line, ":"))
		part = strings.trim_space(part)
		append(&parts, part)
	}

	return parts
}
