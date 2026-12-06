package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

Pair :: struct {
	number: int,
	amount: int,
}

main :: proc() {
	filepath := "./input.txt"
	data, err := os.read_entire_file(filepath, context.allocator)
	if err != nil {
		return
	}
	defer delete(data, context.allocator)

	str_data := string(data)
	str_data = strings.trim(str_data, "\n\t")
	str_data = strings.trim_space(str_data)
	str_data = strings.trim_null(str_data)
	lines, _ := strings.split_lines(str_data)

	part1_ans := part1(lines)
	fmt.println(part1_ans)

	part2_ans := part2(lines)
	fmt.println(part2_ans)
}

part1 :: proc(lines: []string) -> int {
	store := make(map[int]int)
	defer delete(store)

	for line in lines {
		num, parse_error := strconv.parse_int(line)
		if !parse_error {
			return -1
		}

		ok := num in store
		if !ok {
			store[num] = 1
		} else {
			store[num] += 1
		}
	}


	pairs := make([dynamic]Pair, 0, len(store))
	defer delete(pairs)

	for key, value in store {
		pair := Pair {
			number = key,
			amount = value,
		}
		append(&pairs, pair)
	}

	slice.sort_by(pairs[:], proc(a, b: Pair) -> bool {
		return a.amount > b.amount
	})

	fmt.println(pairs[0:3])

	return pairs[0].number * pairs[1].number * pairs[2].number
}


part2 :: proc(lines: []string) -> int {
	store := make(map[int]int)
	defer delete(store)

	for line in lines {
		num, parse_error := strconv.parse_int(line)
		if !parse_error {
			return -1
		}

		ok := num in store
		if !ok {
			store[num] = 1
		} else {
			store[num] += 1
		}
	}

	pairs := make([dynamic]Pair, 0, len(store))
	defer delete(pairs)

	for key, value in store {
		pair := Pair {
			number = key,
			amount = value,
		}
		append(&pairs, pair)
	}

	slice.sort_by(pairs[:], proc(a, b: Pair) -> bool {
		return a.amount < b.amount
	})

	fmt.println(pairs[0:3])

	return pairs[0].number * pairs[1].number * pairs[2].number
}
