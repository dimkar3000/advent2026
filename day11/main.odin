package day11

import "core:fmt"
import "core:strings"
import "core:os"
import "core:bufio"
import "core:strconv"
import "core:slice"

AddOp :: struct {
    n: i64,
    con_n: i64,
    con_r: rune,
    condition: proc(i64, i64) -> bool,
}

SubOp :: struct {
    n: i64,
    con_n: i64,
    con_r: rune,
    condition: proc(i64, i64) -> bool,
}

Op :: union {
    AddOp,
    SubOp
}

Puzzle :: struct {
    ops: []Op
}

less :: proc (a,b: i64) -> bool { return a < b}
more :: proc (a,b: i64) -> bool { return a > b}

process_line :: proc(line: string) -> Op {
    cond : proc(i64, i64) -> bool
    n : i64
    n_cond : i64
    r_cond : rune
    ok := false

    if strings.contains(line, ">") {
        cond = more
        r_cond = '>'
    } else if strings.contains(line, "<") {
        cond = less
        r_cond = '<'
    }

    if strings.contains(line, "acc +") {
        ss := strings.trim_left(line, "acc = acc + ")

        sss := strings.split(ss, " if ")
        n, ok = strconv.parse_i64_of_base(sss[0], 10)
        assert(ok)

        if len(sss)> 1 {
            aa := strings.split(sss[1], " ")
            // fmt.println(aa[len(aa)-1])
            n_cond, ok = strconv.parse_i64_of_base(aa[len(aa)-1], 10)
            assert(ok)
        }

        return AddOp{n, n_cond, r_cond, cond}
    } else {
        ss := strings.trim_left(line, "acc = ")
        sss := strings.split(ss, " ")
        // fmt.println(sss)
        n, ok = strconv.parse_i64_of_base(sss[0], 10)
        n_cond, ok = strconv.parse_i64_of_base(sss[len(sss)-1], 10)

        return SubOp{n, n_cond, r_cond, cond}
    }
}

read_input :: proc(filepath: string) -> Puzzle {
	f, ferr := os.open(filepath)
	if ferr != nil {
		// handle error appropriately
		assert(false)
	}
	defer os.close(f)

	r: bufio.Reader
	buffer: [1024]byte
	bufio.reader_init_with_buf(&r, os.to_reader(f), buffer[:])
	// NOTE: bufio.reader_init can be used if you want to use a dynamic backing buffer
	defer bufio.reader_destroy(&r)

    ops: [dynamic]Op

	for {
		// This will allocate a string because the line might go over the backing
		// buffer and thus need to join things together
		line, err := bufio.reader_read_string(&r, '\n', context.allocator)
		if err != nil {
			break
		}
		defer delete(line, context.allocator)
		line = strings.trim_space(line)

		// process line
        op := process_line(line)
        append(&ops, op)
	}

    return Puzzle{ops[:]}
}

solve_p1 :: proc(puzzle: Puzzle) -> i64 {
    acc := i64(2026)

    for op in puzzle.ops {
        switch y in op {
            case AddOp:
                // fmt.println("acc:", acc, "Add:", y.n, "Cond number:", y.con_n)
                if y.condition != nil && y.condition(acc, y.con_n){
                    acc += y.n
                } else if y.condition == nil {
                    acc += y.n
                }
            case SubOp:
                // fmt.println("acc:", acc, "Sub:", y.n, "Cond number:", y.con_n)
                if y.condition != nil && y.condition(acc, y.con_n){
                    acc = y.n - acc
                } else if y.condition == nil {
                    acc = y.n - acc
                }
        }
        // fmt.println("After:", acc)
        // fmt.println()
    }

    return acc
}
solve_p2 :: proc(puzzle: Puzzle) -> i64 {
    acc : [dynamic][2]i64
    append(&acc, {2026,2026})

    for i:= 0; i < len(puzzle.ops); i+= 1 {
        // reverse
        op := puzzle.ops[len(puzzle.ops) - 1 - i]
        // fmt.println(op)

        new_acc : [dynamic][2]i64
        // fmt.println("acc processing: ", acc)
        for range in acc {
            prev_start: i64
            prev_end: i64

            start := range[0]
            end := range[1]
            
            r_cond := ' '
            reference := i64(0)

            switch y in op {
                case AddOp:
                    prev_start = start - y.n
                    prev_end = end - y.n
                    r_cond = y.con_r
                    reference = y.con_n
                case SubOp:
                    prev_start = y.n - end
                    prev_end = y.n - start
                    r_cond = y.con_r
                    reference = y.con_n
            }

            if r_cond == '<' {
                // fmt.println("less")
                if end >= reference {
                    limit_start := start
                    if reference > limit_start {
                        limit_start = reference
                    }

                    limit_end := end
                    append(&new_acc, {limit_start, limit_end})
                }

                if prev_start < reference {
                    limit_start := prev_start

                    limit_end := prev_end
                    if reference - 1 < limit_end {
                        limit_end = reference - 1
                    }

                    append(&new_acc, {limit_start, limit_end})
                }
            }
            else if r_cond == '>' {
                // fmt.println("more")
                if start <= reference {
                    limit_start := start

                    limit_end := end
                    if reference < limit_end {
                        limit_end = reference
                    }

                    append(&new_acc, {limit_start, limit_end})
                }

                if prev_end > reference {
                    limit_start := prev_start
                    if reference + 1 > limit_start {
                        limit_start = reference + 1
                    }

                    limit_end := prev_end

                    append(&new_acc, {limit_start, limit_end})
                }
            } else {
                append(&new_acc, {prev_start, prev_end})
                // fmt.println("nothing")
            }

            slice.sort_by(new_acc[:], proc(a,b: [2]i64)->bool {return a[0]< b[0]})
            // fmt.println("after sort:", new_acc)

            for i:= 1; i<len(new_acc); i+= 1 {
                j := len(new_acc) - i

                if new_acc[j - 1][1] + 1 == new_acc[j][0] {
                    new_acc[j-1] = {new_acc[j-1][0], new_acc[j][1]}
                    ordered_remove(&new_acc, j)
                }
            }
        }
        // next op
        delete(acc)
        acc = new_acc
        // fmt.println(acc)
        // fmt.println()
    }

    sum := i64(0)
    for range in acc {
        start := range[0]
        end := range[1]
        sum += end - start + 1
    }

    return sum
}
run :: proc(filename: string) {
    puzzle := read_input(filename)

    solution1 := solve_p1(puzzle)
    fmt.println("Part 1:", solution1)

    solution2 := solve_p2(puzzle)
    fmt.println("Part 2:", solution2)
}