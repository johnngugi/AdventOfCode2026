package main

import "core:fmt"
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

Location :: struct {
	x:           int,
	y:           int,
	instruction: string,
	params:      []string,
}

part1 :: proc(lines: []string) -> (int, int) {
	store := build_locations(lines)
	return resolve(store, "SHOVEL")
}

part2 :: proc(lines: []string) -> (int, int) {
	store := build_locations(lines)
	return resolve(store, "X")
}

build_locations :: proc(lines: []string) -> map[string]Location {
	store := make(map[string]Location)

	for line in lines {
		parts := strings.split(line, " ")

		if index, found := slice.linear_search(parts, "at"); found {
			coordinates_string := parts[index + 1]
			coordinates := strings.split(coordinates_string, ",")
			x, _ := strconv.parse_int(coordinates[0], 10)
			y, _ := strconv.parse_int(coordinates[1], 10)

			location := Location {
				x           = x,
				y           = y,
				instruction = "at",
			}

			store[parts[0]] = location
		} else if index, found := slice.linear_search(parts, "from"); found {
			vector_string := parts[index - 1]
			vectors := strings.split(vector_string, ",")
			x, _ := strconv.parse_int(vectors[0], 10)
			y, _ := strconv.parse_int(vectors[1], 10)
			origin := parts[len(parts) - 1]
			params := make([]string, 1)
			params[0] = origin

			location := Location {
				x           = x,
				y           = y,
				instruction = "from",
				params      = params,
			}
			store[parts[0]] = location
		} else if index, found := slice.linear_search(parts, "between"); found {
			bounds := parts[index + 1:]
			letters := make([]string, 2)
			letters[0] = bounds[0]
			letters[1] = bounds[2]

			location := Location {
				instruction = "between",
				params      = letters,
			}
			store[parts[0]] = location
		}
	}

	return store
}

resolve :: proc(locations: map[string]Location, letter: string) -> (int, int) {
	location, ok := locations[letter]
	if !ok {
		return 0, 0
	}

	if location.instruction == "at" {
		return location.x, location.y
	}

	if location.instruction == "from" {
		x, y := resolve(locations, location.params[0])
		return location.x + x, location.y + y
	}

	if location.instruction == "between" {
		a_x, a_y := resolve(locations, location.params[0])
		b_x, b_y := resolve(locations, location.params[1])

		x := (a_x + b_x) / 2
		y := (a_y + b_y) / 2

		return x, y
	}

	return 0, 0
}
