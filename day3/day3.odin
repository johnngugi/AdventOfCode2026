package main

import "core:fmt"
import "core:os"
import "core:strings"

Coord :: struct {
	x: int,
	y: int,
}

main :: proc() {
	filepath := "./input.txt"
	data, err := os.read_entire_file(filepath, context.allocator)
	if err != nil {
		return
	}

	input := string(data)
	input = strings.trim(input, "\r\n\t")

	part1_ans := part1(input)
	fmt.println(part1_ans)

	part2_ans := part2(input)
	fmt.println(part2_ans)
}

part1 :: proc(input: string) -> int {
	lines, _ := strings.split_lines(input)
	m := len(lines)
	n := len(lines[0])


	ans := 0

	for i in 0 ..< m {
		for j in 0 ..< n {
			curr := lines[i][j]

			if curr != 35 {
				continue
			}

			size := 1
			for {
				A := Coord {
					x = i,
					y = j,
				}

				B := Coord {
					x = i + size,
					y = j,
				}

				C := Coord {
					x = i,
					y = j + size,
				}

				D := Coord {
					x = i + size,
					y = j + size,
				}

				if is_valid(A, m, n) &&
				   is_valid(B, m, n) &&
				   is_valid(C, m, n) &&
				   is_valid(D, m, n) {

					if is_square(A, B, C, D, lines) {
						ans += 1
					}

					size += 1
				} else {
					break
				}
			}
		}
	}

	return ans
}

part2 :: proc(input: string) -> int {
	lines, _ := strings.split_lines(input)
	m := len(lines)
	n := len(lines[0])


	ans := 0

	for i in 0 ..< m {
		for j in 0 ..< n {
			curr := lines[i][j]

			if curr != 35 {
				continue
			}

			for down := 0; down < m; down += 1 {
				for right := 1; right < n; right += 1 {
					A := Coord {
						x = i,
						y = j,
					}

					B := Coord {
						x = i + down,
						y = j + right,
					}

					C := Coord {
						x = i + down + right,
						y = j + right - down,
					}

					D := Coord {
						x = i + right,
						y = j - down,
					}

					if is_valid(A, m, n) &&
					   is_valid(B, m, n) &&
					   is_valid(C, m, n) &&
					   is_valid(D, m, n) {

						if is_square(A, B, C, D, lines) {
							ans += 1
						}
					} else {
						break
					}
				}
			}
		}
	}

	return ans
}

is_valid :: proc(coord: Coord, max_x: int, max_y: int) -> bool {
	return 0 <= coord.x && coord.x < max_x && 0 <= coord.y && coord.y < max_y
}

is_square :: proc(A: Coord, B: Coord, C: Coord, D: Coord, grid: []string) -> bool {
	a_char := grid[A.x][A.y]
	b_char := grid[B.x][B.y]
	c_char := grid[C.x][C.y]
	d_char := grid[D.x][D.y]

	return a_char == 35 && b_char == 35 && c_char == 35 && d_char == 35
}
