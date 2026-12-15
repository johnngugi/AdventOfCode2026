package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:unicode"

main :: proc() {
	input_file := "./input.txt"
	data, err := os.read_entire_file(input_file, context.allocator)
	if err != nil {
		return
	}

	str_lines := string(data)
	str_lines = strings.trim(str_lines, "\r\n\t ")
	lines, _ := strings.split_lines(str_lines)
	lines = strings.split(lines[0], " ")

	part_1_ans := part1(lines)
	fmt.println(part_1_ans)

	part_2_ans := part2(lines)
	fmt.println(part_2_ans)
}

part1 :: proc(input: []string) -> int {
	curr := make([dynamic]string, 0, 3)
	defer delete(curr)

	paths: [dynamic][]string

	dfs :: proc(input: []string, paths: ^[dynamic][]string, curr: ^[dynamic]string) {
		snapshot := slice.clone(curr^[:])
		append(paths, snapshot)

		if len(curr) == 3 {
			return
		}

		for node in input {
			append(curr, node)
			dfs(input, paths, curr)
			pop(curr)
		}
	}

	dfs(input, &paths, &curr)

	return calculate(paths)
}

calculate :: proc(paths: [dynamic][]string) -> int {
	seen := make(map[int]struct{})
	defer delete(seen)

	for path in paths {
		if len(path) == 0 {
			continue
		}

		curr := 0
		for button in path {
			parts := strings.split(button, "]")
			button_value := parts[0][1:]

			if !unicode.is_digit(rune(button_value[0])) {
				if button_value[0] == '/' {
					int_value, _ := strconv.parse_int(button_value[1:])
					curr = curr / int_value
				} else if button_value[0] == '*' {
					int_value, _ := strconv.parse_int(button_value[1:])
					curr = curr * int_value
				} else if button_value == "bksp" {
					curr = curr / 10
				} else if button_value == "oct" {
					curr = convert_to_oct(curr)
				}
			} else if strings.contains(button_value, "->") {
				curr = convert_digits(curr, button_value)
			} else {
				if curr == 0 {
					curr, _ = strconv.parse_int(button_value)
				} else {
					str := fmt.tprintf("%d%s", curr, button_value)
					curr, _ = strconv.parse_int(str)
				}
			}
		}

		_, ok := seen[curr]
		if !ok {
			seen[curr] = {}
		}
	}

	ans := 0
	for key, _ in seen {
		ans += key
	}

	return ans
}

part2 :: proc(input: []string) -> int {
	seen := make(map[int]struct{})
	defer delete(seen)

	dfs :: proc(input: []string, display: int, seen: ^map[int]struct{}) {
		_, ok := seen[display]
		if ok {
			return
		} else {
			seen[display] = {}
		}

		for button in input {
			parts := strings.split(button, "]")
			button_value := parts[0][1:]

			if !unicode.is_digit(rune(button_value[0])) {
				if button_value[0] == '/' {
					int_value, _ := strconv.parse_int(button_value[1:])
					dfs(input, display / int_value, seen)
				} else if button_value[0] == '*' {
					int_value, _ := strconv.parse_int(button_value[1:])
					next := display * int_value
					if next <= 9999 {
						dfs(input, display * int_value, seen)
					}
				} else if button_value == "bksp" {
					dfs(input, display / 10, seen)
				} else if button_value == "oct" {
					oct := convert_to_oct(display)
					if oct <= 9999 {
						dfs(input, oct, seen)
					}
				}
			} else if strings.contains(button_value, "->") {
				converted := convert_digits(display, button_value)
				dfs(input, converted, seen)
			} else {
				if display == 0 {
					new, _ := strconv.parse_int(button_value)
					dfs(input, new, seen)
				} else {
					str := fmt.tprintf("%d%s", display, button_value)
					curr, _ := strconv.parse_int(str)

					if curr <= 9999 {
						dfs(input, curr, seen)
					}
				}
			}
		}
	}

	dfs(input, 0, &seen)

	ans := 0
	for key, _ in seen {
		ans += key
	}

	return ans
}

convert_to_oct :: proc(val: int) -> int {
	to_oct := fmt.tprintf("%o", val)
	dec, _ := strconv.parse_int(to_oct, 10)
	return dec
}

convert_digits :: proc(val: int, transform: string) -> int {
	to_str := fmt.tprintf("%d", val)
	parts := strings.split(transform, "->")

	sb := strings.builder_make()
	defer strings.builder_destroy(&sb)

	for char in to_str {
		if char == rune(parts[0][0]) {
			strings.write_string(&sb, parts[1])
		} else {
			strings.write_rune(&sb, char)
		}
	}

	res := strings.to_string(sb)
	res_int, _ := strconv.parse_int(res, 10)
	return res_int
}
