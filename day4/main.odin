package main 

import "core:fmt"
import "core:os"
import "core:bufio"
import "core:strings"
import "core:slice"
import "core:unicode/utf8"

Puzzle :: struct {
    lines: [dynamic][]rune
}

FILENAME :: "./input.txt" 

read_input :: proc(filepath: string) -> Puzzle {
    file, f_err := os.open(filepath)
    assert(f_err == nil)
    defer os.close(file)

    reader: bufio.Reader
    bufio.reader_init(&reader, os.to_stream(file))
    defer bufio.reader_destroy(&reader)
    
    lines: [dynamic][]rune

    for {
        line, err := bufio.reader_read_string(&reader, '\n')
        if err != nil {
            line = strings.trim_space(line)
            append(&lines, utf8.string_to_runes(line))
            break
        }
        defer delete(line)

        line = strings.trim_space(line)
        append(&lines, utf8.string_to_runes(line))
    }

    return Puzzle{lines}
}

minum_length :: proc(line: []rune) -> int {
    window:= 1 // How many characters we 
    window_data: []rune

    for window < len(line){

        window_data := make([]rune, window)
        defer delete(window_data)
        copy_slice(window_data, line[:window])

        success := true
        for c, i in line[window:] {
            ci := i % window // get the index to match in the window

            // fmt.println("c:", c, "ci:", ci)
            if c == window_data[ci] || c == '?' {
                continue
            } else if c != '?' && window_data[ci] == '?' {
                // From now on the character in that position need to stay like this to match the pattern
                window_data[ci] = c 
                continue
            } else {
                // no match we need to start again with a bigger window
                window += 1
                success = false
                break
            }
        }
        // fmt.println("window_data", window_data)

        if success {
            return window
        }
    }

    return len(line)
}

solve_p1 :: proc(puzzle: Puzzle) -> int {
    sum := 0 
    for test in puzzle.lines {
        size := minum_length(test)
        // fmt.println("word:", test, "size:", size)
        sum += size
    }
    return sum
}

solve_p2 :: proc(puzzle: Puzzle) -> int {
    all, _ := slice.concatenate(puzzle.lines[:])
    return minum_length(all)
}

main :: proc() {
    puzzle := read_input(FILENAME)
    // fmt.println(puzzle)
    solution_p1 := solve_p1(puzzle)
    solution_p2 := solve_p2(puzzle)

    fmt.println("Part 1:", solution_p1)
    fmt.println("Part 2:", solution_p2)

}