package bfs

Position :: struct {
	row, column: int,
}

Grid :: struct {
	grid: [][]u8,
}

index :: proc(grid: ^Grid, position: Position) -> int {
	return position.row * len(grid.grid[0]) + position.column
}

in_bounds :: proc(grid: ^Grid, row, column: int) -> bool {
	return row >= 0 && column >= 0 && row < len(grid.grid) && column < len(grid.grid[0])
}

passable :: proc(grid: ^Grid, row, column: int) -> bool {
	return in_bounds(grid, row, column) && grid.grid[row][column] != '#'
}

neighbors :: proc(grid: ^Grid, position: Position) -> [dynamic]Position {
	width := len(grid.grid[0])
	row := position.row
	column := position.column
	result := make([dynamic]Position, 0)

	if column > 0 && passable(grid, row, column - 1) {
		append(&result, Position{row, column - 1})
	}
	if column + 1 < width && passable(grid, row, column + 1) {
		append(&result, Position{row, column + 1})
	}
	if row > 0 && passable(grid, row - 1, column) {
		append(&result, Position{row - 1, column})
	}
	if row + 1 < len(grid.grid) && passable(grid, row + 1, column) {
		append(&result, Position{row + 1, column})
	}

	return result
}

distances_from :: proc(grid: ^Grid, start: Position) -> [dynamic]int {
	size := len(grid.grid) * len(grid.grid[0])
	distances := make([dynamic]int, size)
	for i in 0..<len(distances) {
		distances[i] = -1
	}

	q := make([dynamic]Position, 0)
	head := 0

	start_index := index(grid, start)
	distances[start_index] = 0
	append(&q, start)

	for head < len(q) {
		current := q[head]
		head += 1

		current_dist := distances[index(grid, current)]
		for next in neighbors(grid, current) {
			next_index := index(grid, next)
			if distances[next_index] == -1 {
				distances[next_index] = current_dist + 1
				append(&q, next)
			}
		}
	}

	return distances
}

distances_to_shelters :: proc(grid: ^Grid, start: Position, shelters: []Position) -> [dynamic]int {
	distances := distances_from(grid, start)
	result := make([dynamic]int, len(shelters))
	for i in 0..<len(shelters) {
		result[i] = distances[index(grid, shelters[i])]
	}
	return result
}

Direction :: enum {
	Up,
	Down,
	Left,
	Right,
}

DELTAS: [Direction]Position = {
	.Up    = {-1, 0},
	.Down  = {1, 0},
	.Left  = {0, -1},
	.Right = {0, 1},
}

// step moves one cell in direction if passable, otherwise stays put
step :: proc(grid: ^Grid, position: Position, direction: Direction) -> Position {
	delta := DELTAS[direction]
	next_row := position.row + delta.row
	next_column := position.column + delta.column

	if passable(grid, next_row, next_column) {
		return Position{next_row, next_column}
	}

	return position
}

distances_from_shelters :: proc(grid: ^Grid, shelters: []Position) -> [dynamic]int {
	size := len(grid.grid) * len(grid.grid[0])
	distances := make([dynamic]int, size)
	for i in 0..<len(distances) {
		distances[i] = -1
	}

	q := make([dynamic]Position, 0)
	for shelter in shelters {
		shelter_index := index(grid, shelter)
		if distances[shelter_index] == -1 {
			distances[shelter_index] = 0
			append(&q, shelter)
		}
	}

	head := 0
	for head < len(q) {
		current := q[head]
		head += 1

		current_dist := distances[index(grid, current)]
		for next in neighbors(grid, current) {
			next_index := index(grid, next)
			if distances[next_index] == -1 {
				distances[next_index] = current_dist + 1
				append(&q, next)
			}
		}
	}

	return distances
}
