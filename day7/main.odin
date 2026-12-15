package day7

import "core:fmt"
import "core:strings"
import "core:strconv"
import "core:bufio"
import "core:os"

LocationOp :: struct {id: string, x, y: int}
FromOp :: struct {id, other: string, x, y: int}
BetweenOp :: struct{id, a, b: string}

Op :: union {
	LocationOp,
	FromOp,
	BetweenOp,
}

parse_instruction :: proc(line: string) -> Op {
	ss := strings.split(line, " is ")
	id := ss[0]

	if ss[1][0] == 'a' {
		right := strings.trim_left(ss[1], "at ")
		nums := strings.split(right, ",")

		x, ok_x := strconv.parse_int(nums[0])
		assert(ok_x)

		y, ok_y := strconv.parse_int(nums[1])
		assert(ok_y)

		return LocationOp{id, x, y}
	} else if ss[1][0] == 'b' {
		right := strings.trim_left(ss[1], "between ")
		right_parts := strings.split(right, " and ")

		return BetweenOp{id, right_parts[0], right_parts[1]}
	}
	else {
		right := ss[1]
		right_parts := strings.split(right, " from ")

		nums := strings.split(right_parts[0], ",")

		x, ok_x := strconv.parse_int(nums[0])
		assert(ok_x)

		y, ok_y := strconv.parse_int(nums[1])
		assert(ok_y)

		return FromOp{id, right_parts[1],x,y}
	}

}

read_input :: proc(filepath: string) -> Puzzle {
	puzzle := Puzzle{}

	file, f_err := os.open(filepath)
	assert(f_err == nil)
	defer os.close(file)

	reader: bufio.Reader
	bufio.reader_init(&reader, os.to_stream(file))
	defer bufio.reader_destroy(&reader)

	for {
		data, err := bufio.reader_read_slice(&reader, '\n')
        line := strings.trim_space(string(data))

		parts := strings.split(string(data), " is ")

		puzzle.intructions[strings.clone(parts[0])] = strings.clone(line)

        // Error on file end
        if err != nil {
			break
		}
	}

	return puzzle
}

Puzzle :: struct {
	intructions: map[string]string,
}

Tuple :: struct {key :string, value: Maybe(Op)}

solve_p1 :: proc(puzzle: Puzzle) -> string {
	locations : map[string][2]int

	stack : [dynamic]Tuple
	append(&stack, {"SHOVEL", nil})


	for len(stack) > 0 {
		item := pop(&stack)
        // fmt.println("item:",item)

        name := item.key
        op, ok := item.value.?

        if ok {
            // fmt.println("op:",op)
            new_location : Maybe([2]int)
            switch instr in op {
                case LocationOp:
                    // fmt.println("LocationOp: Should not happen")
                    assert(false)
                case FromOp:
                    // fmt.println("FromOp",instr)
                    other := locations[instr.other]
                    new_location = {other.x + instr.x, other.y + instr.y}

                case BetweenOp:
                    // fmt.println("BetweenOp",instr)
                    a := locations[instr.a]
                    b := locations[instr.b]
                    new_location = {a.x + b.x, a.y + b.y} / 2
            }
            l, l_ok := new_location.?
            assert(l_ok)
            locations[name] = l
        } else {
            // fmt.println("no op")
            inst := puzzle.intructions[name]
            p := parse_instruction(inst)
            switch op in p {
                case LocationOp:
                    // fmt.println("LocationOp:",p)
                    locations[name] = {op.x, op.y}
                case FromOp:
                    // fmt.println("FromOp",p)
                    append(&stack, {name, op})
                    append(&stack, {op.other, nil})
                case BetweenOp:
                    // fmt.println("BetweenOp",p)
                    append(&stack, {name, op})
                    append(&stack, {op.a, nil})
                    append(&stack, {op.b, nil})
            }
        }
    }
    r := locations["SHOVEL"]
    return fmt.tprintf("%d,%d", r[0], r[1])
}

run :: proc(filepath: string) {
	puzzle := read_input(filepath)

	solution_p1 := solve_p1(puzzle)
	fmt.println("Part 1:", solution_p1)
	fmt.println("Part 2:", "run python solver. These types of problems suck ")
}
