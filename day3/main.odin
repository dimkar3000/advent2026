package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:unicode/utf8"

FILENAME :: "input.txt" 

Puzzle :: struct { 
    width: int,
    height: int,
    grid: []rune,
}

puzzle_get_at :: proc(puzzle: Puzzle, position_x, position_y: int) -> (rune, bool) {
    if position_x >= puzzle.width {
        return ' ', false
    }

    position := position_y * puzzle.width + position_x
    if position >= len(puzzle.grid) {
        return ' ', false
    }

    return puzzle.grid[position], true
} 

read_input :: proc(path: string) -> Puzzle {
    bytes, _ := os.read_entire_file(path, context.allocator);
    input := string(bytes)
 
    width := strings.index_rune(input, '\n')
    height := strings.count(input, "\n") + 1
 
    lines := strings.split(input, "\n")

    builder := strings.builder_make()
    for line in lines {
        strings.write_string(&builder, line)
    }

    ss := strings.to_string(builder)
    runes := utf8.string_to_runes(ss)
    return Puzzle{width, height, runes}
}

is_square :: proc(puzzle: Puzzle, start_x, start_y, size:int) -> bool {

    return are_all_good(puzzle, start_x, start_y, start_x + size, start_y + size)
}

are_all_good :: proc(puzzle: Puzzle, start_x, start_y, end_x, end_y: int) -> bool {

    // fmt.println("start_x:", start_x,"start_y:", start_y)
    top_left, ok_top_left := puzzle_get_at(puzzle, start_x, start_y)
    bottom_right, ok_bottom_right := puzzle_get_at(puzzle, end_x, end_y)
    top_right, ok_top_right := puzzle_get_at(puzzle, end_x, start_y)
    bottom_left, ok_bottom_left := puzzle_get_at(puzzle, start_x, end_y)

    // fmt.println("ok_top_left:", ok_top_left,"ok_bottom_right:", ok_bottom_right,"ok_top_right:", ok_top_right,"ok_bottom_left:", ok_bottom_left)

    if !ok_top_left || !ok_bottom_right || !ok_top_right || !ok_bottom_left {
        return false
    }

    return top_left == '#' && bottom_right == '#' && top_right == '#'&& bottom_left == '#'
}

is_good :: proc(puzzle: Puzzle, p_x, p_y: int) -> bool {
    if p_x < 0 || p_y < 0 {
        return false
    }
    c, ok := puzzle_get_at(puzzle, p_x, p_y)

    return ok && c == '#'
}

solve_p1 :: proc(puzzle: Puzzle) -> int {
    count := 0
    for x:= 0; x<puzzle.width; x += 1 {
        for y:= 0; y<puzzle.height; y += 1 {
            // Squares on increasing size in the remaining space
            for w:= 1; w + x < puzzle.width; w += 1{
                r := is_square(puzzle, x, y, w)
                // fmt.println("Size:", w , "is square:", r)
                if r {
                    count += 1
                }
            } 
        }
    }

    return count;
}

solve_p2 :: proc(puzzle: Puzzle) -> int {
    count := 0
    for x:= 0; x<puzzle.width; x += 1 {
        for y:= 0; y<puzzle.height; y += 1 {
            for w:= 1; w < puzzle.width; w += 1{
                for r:= 0; r < w ; r += 1 {

                    dx := w - r // 3 
                    dy := r // 1

                    p1_x := x // 1
                    p1_y := y // 0
                    
                    if !is_good(puzzle, p1_x, p1_y) {
                        continue
                    }
                    
                    p2_x := p1_x + dx // 4
                    p2_y := p1_y + dy // 1

                    if !is_good(puzzle, p2_x, p2_y) {
                        continue
                    }

                    p3_x := p2_x - dy // 3
                    p3_y := p2_y + dx // 4 
                    if !is_good(puzzle, p3_x, p3_y) {
                        continue
                    }

                    p4_x := p3_x - dx // 0
                    p4_y := p3_y - dy // 3
                    if !is_good(puzzle, p4_x, p4_y) {
                        continue
                    }

                    // fmt.println("Square:")
                    // fmt.println("p1:", p1_x, p1_y)
                    // fmt.println("p2:", p2_x, p2_y)
                    // fmt.println("p3:", p3_x, p3_y)
                    // fmt.println("p4:", p4_x, p4_y)
                    count += 1
                }

            } 
        }
    }

    return count;
}

main :: proc() {
    puzzle := read_input(FILENAME)

    // fmt.println(puzzle)

    solution_p1 := solve_p1(puzzle)
    solution_p2 := solve_p2(puzzle)

    fmt.println("Part 1:", solution_p1)
    fmt.println("Part 2:", solution_p2)
}