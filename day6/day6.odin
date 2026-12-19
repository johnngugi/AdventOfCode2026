package main

import "core:container/queue"
import "core:fmt"
import "core:os"
import "core:slice"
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

	part1_ans := part1(lines)
	fmt.println(part1_ans)

	part2_ans := part2(lines)
	fmt.println(part2_ans)
}

part1 :: proc(lines: []string) -> string {
	grid := get_grid(lines)
	defer delete(grid)

	distances := make([dynamic]map[string]int, 0, 4)
	defer delete(distances)

	for key, value in grid {
		if len(value) == 2 {
			append(&distances, bfs(grid, key))
		}
	}

	for key, value in grid {
		if len(value) == 4 {
			corner1 := distances[0]
			corner2 := distances[1]
			corner3 := distances[2]
			corner4 := distances[3]

			if corner1[key] == corner2[key] &&
			   corner2[key] == corner3[key] &&
			   corner3[key] == corner4[key] {
				return key
			}
		}
	}

	return ""
}


part2 :: proc(lines: []string) -> string {
	grid := get_grid(lines)
	defer delete(grid)

	corners: [dynamic]string
	distances := make([dynamic]map[string]int, 0, 4)
	defer delete(distances)

	for key, value in grid {
		if len(value) == 2 {
			append(&corners, key)
			append(&distances, bfs(grid, key))
		}
	}

	for i := 0; i < len(corners); i += 1 {
		corner := corners[i]
		others: [dynamic]string

		for j := 0; j < len(corners); j += 1 {
			if corners[j] != corner {
				append(&others, corners[j])
			}
		}

		current_distances := distances[i]
		corner_d := others[0]
		for other in others[1:] {
			if current_distances[other] > current_distances[corner_d] {
				corner_d = other
			}
		}

		corner_b: string
		corner_c: string
		for other in others {
			if other == corner_d {
				continue
			}
			if corner_b == "" {
				corner_b = other
			} else {
				corner_c = other
			}
		}

		for orientation in 0 ..< 2 {
			if orientation == 1 {
				corner_b, corner_c = corner_c, corner_b
			}

			from_b := bfs(grid, corner_b)
			defer delete(from_b)

			m := from_b[corner] + 1
			n := m
			layout := make([][]string, m)

			top_row := make([]string, n)
			top_row[0] = corner

			for col := 1; col < n; col += 1 {
				previous := top_row[col - 1]

				for neighbour in grid[previous] {
					if from_b[neighbour] == from_b[previous] - 1 {
						top_row[col] = neighbour
						break
					}
				}
			}
			layout[0] = top_row


			from_c := bfs(grid, corner_c)
			defer delete(from_c)

			for row := 1; row < m; row += 1 {
				curr := make([]string, n)

				previous := layout[row - 1][0]

				for neighbour in grid[previous] {
					if from_c[neighbour] == from_c[previous] - 1 {
						curr[0] = neighbour
						layout[row] = curr
						break
					}
				}
			}

			for row := 1; row < m; row += 1 {
				for col := 1; col < n; col += 1 {
					left := layout[row][col - 1]
					up := layout[row - 1][col]
					up_left := layout[row - 1][col - 1]

					left_neighbours := grid[left]
					for candidate in grid[up] {
						if candidate != up_left && slice.contains(left_neighbours[:], candidate) {
							layout[row][col] = candidate
							break
						}
					}
				}
			}

			// 1: 47,30
			// 2: 29,59
			// 3: 56,35
			one_row, one_col: int
			for i := 0; i < m; i += 1 {
				for j := 0; j < n; j += 1 {
					if layout[i][j] == "1" {
						one_row = i
						one_col = j
						break
					}
				}
			}

			// fmt.println(one_row, one_col)
			row_offset := 47 - one_row
			col_offset := 30 - one_col

			two_row_candidate := 29 - row_offset
			two_col_candidate := 59 - col_offset

			three_row_candidate := 56 - row_offset
			three_col_candidate := 35 - col_offset

			if two_row_candidate < 0 ||
			   two_row_candidate >= m ||
			   two_col_candidate < 0 ||
			   two_col_candidate >= n ||
			   three_row_candidate < 0 ||
			   three_row_candidate >= m ||
			   three_col_candidate < 0 ||
			   three_col_candidate >= n {
				continue
			}

			if layout[two_row_candidate][two_col_candidate] == "2" &&
			   layout[three_row_candidate][three_col_candidate] == "3" {
				for i := 0; i < m; i += 1 {
					for j := 0; j < n; j += 1 {
						if layout[i][j] == "2026" {
							res := fmt.tprintf("%d,%d", i + row_offset, j + col_offset)
							return res
						}
					}
				}
			}
		}
	}

	return ""
}

get_grid :: proc(lines: []string) -> map[string][dynamic]string {
	grid := make(map[string][dynamic]string)

	for line in lines {
		parts := strings.split(line, "-")
		id := parts[0]
		connections := strings.split(parts[1], ",")

		existing, ok := grid[id]
		if !ok {
			new := make([dynamic]string)
			append(&new, ..connections)
			grid[id] = new
		}

		for connection in connections {
			if !slice.contains(existing[:], connection) {
				append(&existing, connection)
			}

			y, ok2 := grid[connection]
			if !ok2 {
				new := make([dynamic]string)
				append(&new, id)
				grid[connection] = new
			} else {
				if !slice.contains(y[:], id) {
					append(&y, id)
					grid[connection] = y
				}
			}

		}
		grid[id] = existing
	}

	return grid
}

bfs :: proc(grid: map[string][dynamic]string, start: string) -> map[string]int {
	res := make(map[string]int)

	q: queue.Queue(string)
	err := queue.init(&q)
	assert(err == nil)
	defer queue.destroy(&q)

	queue.push_back(&q, start)
	res[start] = 0

	for queue.len(q) > 0 {
		current := queue.pop_front(&q)
		neighbours := grid[current]
		for neighbour in neighbours {
			_, seen := res[neighbour]
			if seen {
				continue
			}

			res[neighbour] = res[current] + 1
			queue.push_back(&q, neighbour)
		}
	}

	return res
}
