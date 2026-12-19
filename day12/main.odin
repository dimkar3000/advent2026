package day12

import "core:bufio"
import "core:bytes"
import "core:container/priority_queue"
import "core:container/queue"
import "core:fmt"
import "core:os"

Grid :: [][]u8
Tuple :: [2]int
Pair :: struct {
	key:   int,
	value: Tuple,
}

Solution :: map[Tuple][]Pair

Node :: struct {
	cell: Tuple,
	door: Tuple,
}

Heap_Item :: struct {
	steps: int,
	node:  Node,
}

Room :: struct {
	name:      u8,
	recursive: Grid,
	mundane:   Grid,

	solved: map[int]Solution,
}

Puzzle :: struct {
	rooms: map[u8]Room,
	order: []u8,
}

read_input :: proc(filepath: string) -> Puzzle {
	f, ferr := os.open(filepath)
	assert(ferr == nil)
	defer os.close(f)

	reader: bufio.Reader
	buffer: [4096]byte
	bufio.reader_init_with_buf(&reader, os.to_reader(f), buffer[:])
	defer bufio.reader_destroy(&reader)

	rooms := make(map[u8]Room)
	order: [dynamic]u8

	current_name: u8
	recursive_grid: [dynamic][]u8
	mundane_grid: [dynamic][]u8
	// 0 = waiting for room header, 1 = reading recursive grid, 2 = reading mundane grid
	stage := 0

	for {
		raw_line, err := bufio.reader_read_slice(&reader, '\n')
		if err != nil && len(raw_line) == 0 {
			break
		}

		line := bytes.trim_space(raw_line)

		if len(line) == 0 {
			if stage == 1 {
				if len(recursive_grid) > 0 {
					stage = 2
				}
			} else if stage == 2 && len(mundane_grid) > 0 {
				rooms[current_name] = Room{
					current_name,
					recursive_grid[:],
					mundane_grid[:],
					make(map[int]Solution),
				}
				append(&order, current_name)
				recursive_grid = make([dynamic][]u8)
				mundane_grid = make([dynamic][]u8)
				stage = 0
			}
		} else if stage == 0 && bytes.has_prefix(line, []u8{'R', 'o', 'o', 'm'}) {
			// Room "T":
			quote_start := bytes.index_byte(line, '"')
			quote_end := bytes.index_byte(line[quote_start + 1:], '"') + quote_start + 1
			assert(quote_start >= 0 && quote_end > quote_start)
			name := line[quote_start + 1:quote_end]
			assert(len(name) == 1)
			current_name = name[0]
			stage = 1
		} else {
			row := make([]u8, len(line))
			copy(row, line)

			if stage == 1 {
				append(&recursive_grid, row)
			} else if stage == 2 {
				append(&mundane_grid, row)
			} else {
				assert(false)
			}
		}

		if err != nil {
			break
		}
	}

	if stage == 2 && len(mundane_grid) > 0 {
		rooms[current_name] = Room{
			current_name,
			recursive_grid[:],
			mundane_grid[:],
			make(map[int]Solution),
		}
		append(&order, current_name)
	}

	return Puzzle{rooms, order[:]}
}

get_doors :: proc(grid_size: int) -> [4]Tuple {
	mid := grid_size / 2
	return {{0, mid}, {grid_size - 1, mid}, {mid, 0}, {mid, grid_size - 1}}
}

door_direction :: proc(door: Tuple, n: int) -> Tuple {
	if door[0] == 0 {
		return {-1, 0}
	} else if door[0] == n - 1 {
		return {1, 0}
	} else if door[1] == 0 {
		return {0, -1}
	} else {
		return {0, 1}
	}
}

print_puzzle :: proc(puzzle: Puzzle) {
	for name, i in puzzle.order {
		room := puzzle.rooms[name]

		if i > 0 {
			fmt.print("\n\n")
		}

		fmt.printfln("Room \"%c\":", rune(name))
		fmt.print("\n")

		for row in room.recursive {
			fmt.println(string(row))
		}

		fmt.print("\n")

		for row, j in room.mundane {
			if i == len(puzzle.order) - 1 && j == len(room.mundane) - 1 {
				fmt.print(string(row))
			} else {
				fmt.println(string(row))
			}
		}
	}
	fmt.println()
}

bfs_mundane :: proc(grid: Grid) -> Solution {
	grid_size := len(grid)
	doors := get_doors(grid_size)

	result := make(Solution)

	for entry in doors {
		visited := make(map[Tuple]int)
		visited[entry] = 0

		q: queue.Queue(Tuple)
		queue.init(&q)
		queue.push_back(&q, entry)

		for queue.len(q) > 0 {
			item := queue.pop_front(&q)
			steps := visited[item]

			y := item[0]
			x := item[1]

			new_directions := [4]Tuple{{y, x - 1}, {y, x + 1}, {y - 1, x}, {y + 1, x}}

			for next in new_directions {
				ny := next[0]
				nx := next[1]

				if ny < 0 || nx < 0 || ny >= grid_size || nx >= grid_size {
					continue
				}

				if grid[ny][nx] != '.' {
					continue
				}

				if _, exists := visited[next]; exists {
					continue
				}

				visited[next] = steps + 1
				queue.push_back(&q, next)
			}
		}

		exits: [dynamic]Pair
		for exit in doors {
			if exit == entry {
				continue
			}
			if length, ok := visited[exit]; ok {
				append(&exits, Pair{length, exit})
			}
		}
		result[entry] = exits[:]

		queue.destroy(&q)
	}

	return result
}

heap_less :: proc(a, b: Heap_Item) -> bool {
	return a.steps < b.steps
}

relax :: proc(
	dist: ^map[Node]int,
	heap: ^priority_queue.Priority_Queue(Heap_Item),
	node: Node,
	steps: int,
) {
	if old, exists := dist^[node]; exists && old <= steps {
		return
	}
	dist^[node] = steps
	priority_queue.push(heap, Heap_Item{steps, node})
}

dijkstra_recursive :: proc(grid: Grid, sub_rooms: ^map[u8]Solution) -> Solution {
	grid_size := len(grid)
	doors := get_doors(grid_size)
	result := make(Solution)

	for entry in doors {
		start := Node{entry, entry}
		dist := make(map[Node]int)
		dist[start] = 0

		heap: priority_queue.Priority_Queue(Heap_Item)
		priority_queue.init(
			&heap,
			heap_less,
			priority_queue.default_swap_proc(Heap_Item),
		)
		priority_queue.push(&heap, Heap_Item{0, start})

		for priority_queue.len(heap) > 0 {
			item := priority_queue.pop(&heap)
			steps := item.steps
			node := item.node

			if old, exists := dist[node]; exists && old < steps {
				continue
			}

			cell := node.cell
			door := node.door

			room_solution := sub_rooms^[grid[cell[0]][cell[1]]]
			for edge in room_solution[door] {
				relax(&dist, &heap, Node{cell, edge.value}, steps + edge.key)
			}

			delta := door_direction(door, grid_size)
			ny := cell[0] + delta[0]
			nx := cell[1] + delta[1]
			if ny >= 0 && nx >= 0 && ny < grid_size && nx < grid_size {
				opposite := Tuple{
					grid_size - 1 - door[0],
					grid_size - 1 - door[1],
				}
				relax(&dist, &heap, Node{Tuple{ny, nx}, opposite}, steps + 1)
			}
		}

		exits: [dynamic]Pair
		for exit in doors {
			if exit == entry {
				continue
			}
			if length, ok := dist[Node{exit, exit}]; ok {
				append(&exits, Pair{length, exit})
			}
		}
		result[entry] = exits[:]

		priority_queue.destroy(&heap)
	}

	return result
}

recursive_solve :: proc(recursive_level: int, rooms: ^map[u8]Room) {
	sub_rooms := make(map[u8]Solution)

	if recursive_level == 0 {
		for name, room in rooms^ {
			sub_rooms[name] = bfs_mundane(room.mundane)
		}
	} else {
		recursive_solve(recursive_level - 1, rooms)
		for name, room in rooms^ {
			sub_rooms[name] = room.solved[recursive_level - 1]
		}
	}

	names: [dynamic]u8
	for name in rooms^ {
		append(&names, name)
	}

	for name in names {
		room := rooms^[name]
		solution := dijkstra_recursive(room.recursive, &sub_rooms)
		room.solved[recursive_level] = solution
		rooms^[name] = room
	}

	delete(names)
}

solve_p1 :: proc(puzzle: ^Puzzle) -> int {
	recursive_solve(8, &puzzle.rooms)

	room := puzzle.rooms['T']
	doors := get_doors(len(room.recursive))
	left := doors[2]
	right := doors[3]

	solution := room.solved[8]
	for exit in solution[left] {
		if exit.value == right {
			return exit.key
		}
	}

	assert(false, "No path from the left door to the right door")
	return -1
}

run :: proc(input: string) {
	puzzle := read_input(input)
	solution1 := solve_p1(&puzzle)
	fmt.println("Part 1:", solution1)
}
