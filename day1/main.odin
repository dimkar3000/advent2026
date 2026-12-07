package main 

import "core:fmt"
import "core:os"
import "core:slice"
import "core:bufio"
import "core:strings"
import "core:strconv"


Puzzle :: struct {
    collection: map[int]int,
}

Tuple :: struct {
    key: int,
    value: int
}


PuzzleError :: enum {
    FailedToOpenFile
}

FILENAME :: "input.txt" 

read_input :: proc(filepath: string) -> (Puzzle, PuzzleError) {
    file, file_error := os.open(filepath)
    if file_error != nil {
        return {}, PuzzleError.FailedToOpenFile
    }
    defer os.close(file)

    reader: bufio.Reader
    bufio.reader_init(&reader, os.to_stream(file))
    defer bufio.reader_destroy(&reader)

    collection := make(map[int]int)

    for {
        line, err := bufio.reader_read_string(&reader, '\n', context.allocator)
        if err != nil {
            break
        }
        defer delete(line, context.allocator)

        line = strings.trim_right(line, "\r")
        line = strings.trim_right(line, "\n")
        number, conversion_err := strconv.parse_int(line)
        if !conversion_err {
            fmt.println("failed to convert line to number:", line)
            continue
        }

        if(number in collection) {
            collection[number] += 1
        } 
        else {
            collection[number] = 1
        }
    }

    return {collection}, nil;
}

common :: proc(puzzle: Puzzle) -> [dynamic]Tuple {
    collection : [dynamic]Tuple
    reserve_dynamic_array(&collection, len(puzzle.collection))

    for key, value in puzzle.collection {
        append(&collection, {key, value})
    }


    slice.sort_by(collection[:], proc(a,b: Tuple) -> bool {
        return a.value >= b.value;
    })

    return collection
}

solve_p1 :: proc(collection: [dynamic]Tuple) -> int { 
    a := collection[0].key
    b := collection[1].key
    c := collection[2].key

    return a * b * c
}

solve_p2 :: proc(collection: [dynamic]Tuple) -> int { 
    a := collection[len(collection) - 1].key
    b := collection[len(collection) - 2].key
    c := collection[len(collection) - 3].key

    return a * b * c
}

main :: proc() {
    puzzle, err := read_input(FILENAME)

    collection := common(puzzle)

    result1 := solve_p1(collection)
    result2 := solve_p2(collection)

    fmt.println("Part 1:", result1)
    fmt.println("Part 2:", result2)
}