package broadcast

import "core:strings"
import pq "core:container/priority_queue"

import bfs "../bfs"

Node :: struct {
	f, g:     int,
	positions: []bfs.Position,
}

node_less :: proc(a, b: Node) -> bool {
	return a.f < b.f
}

encode :: proc(grid: ^bfs.Grid, positions: []bfs.Position, scratch: ^[dynamic]byte) -> string {
	clear(scratch)

	for position in positions {
		cell_index := bfs.index(grid, position)
		assert(cell_index >= 0 && cell_index < 65536)
		append(scratch, byte(cell_index), byte(cell_index >> 8))
	}

	return string(scratch[:])
}

solve :: proc(grid: ^bfs.Grid, starts: []bfs.Position, shelters: []bfs.Position) -> int {
	distances := bfs.distances_from_shelters(grid, shelters)

	heuristic :: proc(grid: ^bfs.Grid, distances: [dynamic]int, positions: []bfs.Position) -> int {
		worst := 0
		for position in positions {
			d := distances[bfs.index(grid, position)]
			if d > worst {
				worst = d
			}
		}
		return worst
	}

	open: pq.Priority_Queue(Node)
	pq.init(&open, node_less, pq.default_swap_proc(Node))
	defer pq.destroy(&open)

	best := make(map[string]int)
	defer delete(best)

	scratch := make([dynamic]byte, 0, len(starts) * 2)
	defer delete(scratch)

	start := make([]bfs.Position, len(starts))
	copy(start, starts)

	start_key := strings.clone(encode(grid, start, &scratch))
	best[start_key] = 0

	pq.push(&open, Node{heuristic(grid, distances, start), 0, start})

	for pq.len(open) > 0 {
		node := pq.pop(&open)

		key := encode(grid, node.positions, &scratch)
		if node.g > best[key] {
			continue
		}

		if heuristic(grid, distances, node.positions) == 0 {
			return node.g
		}

		for direction_int in 0..<4 {
			direction := bfs.Direction(direction_int)

			next_positions := make([]bfs.Position, len(node.positions))
			for i in 0..<len(node.positions) {
				next_positions[i] = bfs.step(grid, node.positions[i], direction)
			}

			next_g := node.g + 1
			next_key := encode(grid, next_positions, &scratch)

			if existing, ok := best[next_key]; ok && existing <= next_g {
				delete(next_positions)
				continue
			}

			if !(next_key in best) {
				best[strings.clone(next_key)] = next_g
			} else {
				best[next_key] = next_g
			}

			pq.push(&open, Node{next_g + heuristic(grid, distances, next_positions), next_g, next_positions})
		}
	}

	return -1
}
