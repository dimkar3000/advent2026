package day10

import "core:fmt"
import "core:os"
import "core:strings"

import "bfs"
import "broadcast"

Region :: struct {
	grid:     [][]u8,
	robots:   []bfs.Position,
	shelters: []bfs.Position,
}

Puzzle :: struct {
	regions: []Region,
}

finish_region :: proc(
	regions: ^[dynamic]Region,
	grid: ^[dynamic][]u8,
	robots: ^[dynamic]bfs.Position,
	shelters: ^[dynamic]bfs.Position,
) {
	if len(grid^) == 0 {
		return
	}

	append(regions, Region{grid^[:], robots^[:], shelters^[:]})

	grid^ = make([dynamic][]u8)
	robots^ = make([dynamic]bfs.Position)
	shelters^ = make([dynamic]bfs.Position)
}

read_input :: proc(filepath: string) -> Puzzle {
	data, err := os.read_entire_file(filepath, context.allocator)
	assert(err == nil)
	defer delete(data)

	lines := strings.split(string(data), "\n")
	defer delete(lines)

	regions: [dynamic]Region
	grid: [dynamic][]u8
	robots: [dynamic]bfs.Position
	shelters: [dynamic]bfs.Position

	for raw_line in lines {
		line := strings.trim_right(raw_line, "\r")

		if len(line) == 0 {
			finish_region(&regions, &grid, &robots, &shelters)
			continue
		}

		row := make([]u8, len(line))
		copy(row, line)

		for ch, column in row {
			switch ch {
			case '@':
				append(&robots, bfs.Position{len(grid), column})
			case 'S':
				append(&shelters, bfs.Position{len(grid), column})
			}
		}

		append(&grid, row)
	}

	finish_region(&regions, &grid, &robots, &shelters)

	return Puzzle{regions[:]}
}

popcount :: proc(mask: int) -> int {
	n := mask
	count := 0
	for n != 0 {
		if n & 1 != 0 {
			count += 1
		}
		n >>= 1
	}
	return count
}

assignment_cost :: proc(costs: [dynamic][dynamic]int, robots, shelters: int) -> int {
	INF :: 1 << 30
	size := 1 << uint(shelters)

	dp := make([dynamic]int, size)
	for i in 0..<size {
		dp[i] = INF
	}
	dp[0] = 0

	for mask in 0..<size {
		robot_index := popcount(mask)
		if robot_index >= robots {
			continue
		}
		if dp[mask] == INF {
			continue
		}
		for shelter in 0..<shelters {
			if mask & (1 << uint(shelter)) != 0 {
				continue
			}
			cost := costs[robot_index][shelter]
			if cost < 0 {
				continue
			}
			new_mask := mask | (1 << uint(shelter))
			if dp[mask] + cost < dp[new_mask] {
				dp[new_mask] = dp[mask] + cost
			}
		}
	}

	best := INF
	for mask in 0..<size {
		if popcount(mask) == robots && dp[mask] < best {
			best = dp[mask]
		}
	}

	return best
}

solve_region :: proc(region: Region) -> int {
	grid := bfs.Grid{region.grid}
	costs := make([dynamic][dynamic]int, 0, len(region.robots))

	for robot in region.robots {
		row := bfs.distances_to_shelters(&grid, robot, region.shelters)
		append(&costs, row)
	}

	return assignment_cost(costs, len(region.robots), len(region.shelters))
}

solve_p1 :: proc(puzzle: Puzzle) -> int {
	product := 1
	for region in puzzle.regions {
		cost := solve_region(region)
		// fmt.printf("Region %d: %d\n", i + 1, cost)
		product *= cost
	}

	return product
}

solve_p2 :: proc(puzzle: Puzzle) -> int {
	product := 1
	for region in puzzle.regions {
		grid := bfs.Grid{region.grid}
		cost := broadcast.solve(&grid, region.robots, region.shelters)
		product *= cost
	}

	return product
}

run :: proc(filepath: string) {
	puzzle := read_input(filepath)

	fmt.println("Part 1:", solve_p1(puzzle))
	fmt.println("Part 2:", solve_p2(puzzle))
}
