package day8

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

Puzzle :: struct {
    seed: string,
    start: int,
    length: int,
}

read_input :: proc(filepath: string) -> Puzzle {
	input, _ := os.read_entire_file(filepath, context.allocator)

    lines := strings.split(string(input), "\n")

    seed := strings.trim_left(lines[0], "Seed: ")
    start_str := strings.trim_left(lines[1], "Password start: ")
    length_str := strings.trim_left(lines[2], "Password length: ")

    start, start_ok := strconv.parse_int(start_str)
    assert(start_ok)
    length, length_ok := strconv.parse_int(length_str)
    assert(length_ok)

    return Puzzle{seed, start, length}
}

step_end :: proc(step, seed_length: i128) -> i128 {
    letters_added := step * (step + 1) / 2
    return seed_length + letters_added
}

find_step ::proc(position, seed_length: i128) -> i128 {
    low := i128(1)
    high := position

    for low < high {
        middle := (low + high) / 2
        if step_end(middle, seed_length) >= position {
            high = middle
        } else {
            low = middle + 1
        }
    }

    return low
}

char_at :: proc(position: i128, seed: string) -> u8 {
    seed_length := i128(len(seed))

    pos := position
    for pos > seed_length {
        step := find_step(pos, seed_length)
        start := step_end(step - 1, seed_length) + 1
        offset := pos - start
        pos = (2 * step - 1) - offset
    }

    return seed[int(pos -1)]
}

common :: proc(seed:string, password_start, password_legnth: i128) -> string {
    password : [dynamic]u8

    for p := password_start; p < password_start + password_legnth; p += 1 {
        append(&password, char_at(p, seed))
    }

    return string(password[:])
}

solve_p1 :: proc(puzzle: Puzzle) -> string {
    seed := puzzle.seed
    password_start := i128(puzzle.start)
    password_legnth := i128(puzzle.length)

    return common(seed, password_start, password_legnth)
}

solve_p2 :: proc(puzzle: Puzzle) -> string {
    seed := puzzle.seed
    password_start := i128(puzzle.start) + 100000000000000
    password_legnth := i128(puzzle.length)

    return common(seed, password_start, password_legnth)
}

run :: proc(filepath: string) {
    puzzle := read_input(filepath)

    solution_p1 := solve_p1(puzzle)
    fmt.println("Part 1:", solution_p1)

    solution_p2 := solve_p2(puzzle)
    fmt.println("Part 2:", solution_p2)
}
