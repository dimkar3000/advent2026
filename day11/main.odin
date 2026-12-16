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
    SubOp,
}

Puzzle :: struct {
    ops: []Op,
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
    acc: [dynamic][2]i64
    scratch: [dynamic][2]i64

    append(&acc, {2026, 2026})

    for i := len(puzzle.ops) - 1; i >= 0; i -= 1 {
        op := puzzle.ops[i]

        is_add: bool
        n, reference: i64
        r_cond: rune

        switch y in op {
        case AddOp:
            is_add = true
            n = y.n
            reference = y.con_n
            r_cond = y.con_r
        case SubOp:
            is_add = false
            n = y.n
            reference = y.con_n
            r_cond = y.con_r
        }

        reserve(&scratch, 2 * len(acc))

        for r in acc {
            start, end := r[0], r[1]

            prev_start, prev_end: i64
            if is_add {
                prev_start = start - n
                prev_end   = end - n
            } else {
                prev_start = n - end
                prev_end   = n - start
            }

            switch r_cond {
            case '<':
                if end >= reference {
                    append(&scratch, {max(start, reference), end})
                }
                if prev_start < reference {
                    append(&scratch, {prev_start, min(prev_end, reference - 1)})
                }
            case '>':
                if start <= reference {
                    append(&scratch, {start, min(end, reference)})
                }
                if prev_end > reference {
                    append(&scratch, {max(prev_start, reference + 1), prev_end})
                }
            case:
                append(&scratch, {prev_start, prev_end})
            }
        }

        slice.sort_by(scratch[:], proc(a, b: [2]i64) -> bool {return a[0] < b[0]})

        merged := 0
        for r in scratch {
            if merged > 0 && r[0] <= scratch[merged - 1][1] + 1 {
                if r[1] > scratch[merged - 1][1] {
                    scratch[merged - 1][1] = r[1]
                }
            } else {
                scratch[merged] = r
                merged += 1
            }
        }
        resize(&scratch, merged)

        acc, scratch = scratch, acc
        clear(&scratch)
    }

    sum := i64(0)
    for r in acc {
        sum += r[1] - r[0] + 1
    }

    delete(acc)
    delete(scratch)
    return sum
}
run :: proc(filename: string) {
    puzzle := read_input(filename)

    solution1 := solve_p1(puzzle)
    fmt.println("Part 1:", solution1)

    solution2 := solve_p2(puzzle)
    fmt.println("Part 2:", solution2)
}