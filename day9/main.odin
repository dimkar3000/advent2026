package day9

import "core:fmt"
import "core:os"
import "core:bufio"

Puzzle :: struct {
    grid: [][]u8,
}

read_input :: proc(input: string) -> Puzzle {
    file, file_error := os.open(input)
    assert(file_error == os.ERROR_NONE)
    defer os.close(file)
    
    stream := os.to_stream(file)
    
    reader: bufio.Reader
    bufio.reader_init(&reader, stream)
    defer bufio.reader_destroy(&reader)

    runes: [dynamic][]u8
    line: [dynamic]u8

    for {
        r, _, read_err := bufio.reader_read_rune(&reader)
        // fmt.printf("%c", r)

        if r == '\n' {
            append(&runes,line[:])
            line = make([dynamic]u8)
        } else {
            append(&line,u8(r))
        }

        if read_err != nil {
            append(&line,u8(r))
            break
        }
    }

    return Puzzle{runes[:]}
}

DIR_LEFT :: u8(1 << 0)
DIR_RIGHT :: u8(1 << 1)
DIR_UP :: u8(1 << 2)
DIR_DOWN :: u8(1 << 3)

Shape :: struct {
    links: u8,
    char: u8,
}

SHAPES :: [6]Shape{
    {DIR_LEFT | DIR_RIGHT, '-'},
    {DIR_UP | DIR_DOWN, '|'},
    {DIR_RIGHT | DIR_DOWN, 'F'},
    {DIR_LEFT | DIR_DOWN, '7'},
    {DIR_RIGHT | DIR_UP, 'L'},
    {DIR_LEFT | DIR_UP, 'J'},
}

// Directions in which a tile accepts a connection.
tile_links :: proc(c: u8) -> u8 {
    switch c {
    case '.': return DIR_LEFT | DIR_RIGHT | DIR_UP | DIR_DOWN
    case '-': return DIR_LEFT | DIR_RIGHT
    case '|': return DIR_UP | DIR_DOWN
    case 'F': return DIR_RIGHT | DIR_DOWN
    case '7': return DIR_LEFT | DIR_DOWN
    case 'L': return DIR_RIGHT | DIR_UP
    case 'J': return DIR_LEFT | DIR_UP
    }
    return 0
}

// Bitmask of the shapes that fit at a dot: a shape must only link in allowed
// directions, and must link toward every fixed neighbour that points here.
allowed_shapes :: proc(grid: [][]u8, row, column, width, height: int) -> u8 {
    link: u8
    need: u8

    if column > 0 {
        c := grid[row][column - 1]
        if (tile_links(c) & DIR_RIGHT) != 0 {
            link |= DIR_LEFT
            if c != '.' {
                need |= DIR_LEFT
            }
        }
    }

    if column < width - 1 {
        c := grid[row][column + 1]
        if (tile_links(c) & DIR_LEFT) != 0 {
            link |= DIR_RIGHT
            if c != '.' {
                need |= DIR_RIGHT
            }
        }
    }

    if row > 0 {
        c := grid[row - 1][column]
        if (tile_links(c) & DIR_DOWN) != 0 {
            link |= DIR_UP
            if c != '.' {
                need |= DIR_UP
            }
        }
    }

    if row < height - 1 {
        c := grid[row + 1][column]
        if (tile_links(c) & DIR_UP) != 0 {
            link |= DIR_DOWN
            if c != '.' {
                need |= DIR_DOWN
            }
        }
    }

    mask: u8
    for shape, i in SHAPES {
        if (shape.links & link) == shape.links && (need & shape.links) == need {
            mask |= 1 << u8(i)
        }
    }
    return mask
}

Change :: struct {
    row, column: i32,
    old: u8,
}

Solver :: struct {
    grid: [][]u8,
    width: int,
    height: int,
    trail: [dynamic]Change,
}

set_cell :: proc(s: ^Solver, row, column: int, c: u8) {
    append(&s.trail, Change{i32(row), i32(column), s.grid[row][column]})
    s.grid[row][column] = c
}

undo :: proc(s: ^Solver, mark: int) {
    for len(s.trail) > mark {
        change := pop(&s.trail)
        s.grid[int(change.row)][int(change.column)] = change.old
    }
}

// Force every dot with exactly one possible shape. A dot with no possible
// shape means the board is dead, so false is returned.
pass :: proc(s: ^Solver, start_row, start_column: int) -> bool {
    row := start_row
    column := start_column

    outer: for {
        for i := row; i < s.height; i += 1 {
            first := 0
            if i == row {
                first = column
            }
            for j := first; j < s.width; j += 1 {
                if s.grid[i][j] != '.' {
                    continue
                }

                mask := allowed_shapes(s.grid, i, j, s.width, s.height)
                if mask == 0 {
                    return false
                }
                if mask & (mask - 1) != 0 {
                    continue
                }

                for shape, k in SHAPES {
                    if mask == 1 << u8(k) {
                        set_cell(s, i, j, shape.char)
                        break
                    }
                }

                // A change can affect the cell above and the cells to the
                // left on this row, so resume one row earlier.
                row = max(i - 1, start_row)
                column = 0
                continue outer
            }
        }
        break
    }

    return true
}

print_puzzle :: proc(grid: [][]u8) {
    width := len(grid[0])
    height := len(grid)
    for i:=0; i<height; i+= 1 {
        for j:=0; j<width; j+= 1 {
            fmt.printf("%c", grid[i][j])
        }
        fmt.println()
    }
}

print_time :: proc(grid: [][]u8) -> i64 {
    total: i64 = 0
    width := len(grid[0])
    height := len(grid)
    for i:=0; i<height; i+= 1 {
        for j:=0; j<width; j+= 1 {
            base: i64 = 0
            switch grid[i][j] {
            case '|': base = 2
            case '-': base = 3
            case 'F': base = 5
            case '7': base = 7
            case 'L': base = 11
            case 'J': base = 13
            }
            total += base * i64(1 + i + 1000 * j)
        }
    }
    return total
}

left_move :: [2]int{ 0,-1}
right_move :: [2]int{0,1}
up_move :: [2]int{-1,0}
down_move :: [2]int{1,0}
zero :: [2]int{0,0}

calculate_direction :: proc(character: u8, move: [2]int) -> [2]int {
    if character == '-' {
        return move + left_move + right_move
    }
    else if character == '|' {
        return move + up_move + down_move
    }
    else if character == 'F' {
        return move + right_move + down_move
    }
    else if character == 'L' {
        return move + up_move + right_move
    }
    else if character == 'J' {
        return move + up_move + left_move
    }
    else if character == '7' {
        return move + left_move + down_move
    }else {
        assert(true)
        return zero
    }
}



walk :: proc(grid: [][]u8, blocked_tiles: int) -> bool {
    position : [2]int
    move := right_move

    width := len(grid[0])
    height := len(grid)
    size := width * height
    // fmt.println("width: ", width)
    // fmt.println("height: ", height)

    length := 0
    for {
        // fmt.println("Position: ", position)
        // fmt.println("Move: ", move)

        position += move
        // fmt.println("New Position: ", position)

        // out of bounds
        if position[0] < 0 || position[0] >= height || position[1] <0 || position[1] >= width {
            return false
        }

        character := grid[position[0]][position[1]]
        // fmt.println("character: ", character)
        // fmt.println()

        if character == '.' || character == '#' {
            return false
        }

        move = calculate_direction(character, move)
        length += 1

        // Circled around
        if position == zero {
            // fmt.println("length: ", length)
            return length == size - blocked_tiles
        }
    }

    return false
}

count_blocked :: proc(grid: [][]u8) -> int {
    count := 0
    for row in grid {
        for c in row {
            if c == '#' {
                count += 1
            }
        }
    }
    return count
}

search :: proc(s: ^Solver, blocked: int, scan_row, scan_column: int) -> bool {
    row := -1
    column := -1

    outer: for i := scan_row; i < s.height; i += 1 {
        first := 0
        if i == scan_row {
            first = scan_column
        }
        for j := first; j < s.width; j += 1 {
            if s.grid[i][j] == '.' {
                row = i
                column = j
                break outer
            }
        }
    }

    // A loop cannot be complete while dots remain.
    if row == -1 {
        return walk(s.grid, blocked)
    }

    mask := allowed_shapes(s.grid, row, column, s.width, s.height)
    if mask == 0 {
        return false
    }

    next_row := row
    next_column := column + 1
    if next_column >= s.width {
        next_row = row + 1
        next_column = 0
    }

    for shape, i in SHAPES {
        if mask & (1 << u8(i)) == 0 {
            continue
        }

        mark := len(s.trail)
        set_cell(s, row, column, shape.char)

        if pass(s, next_row, next_column) {
            if search(s, blocked, next_row, next_column) {
                return true
            }
        }

        undo(s, mark)
    }

    return false
}

test_and_try :: proc(s: ^Solver) -> [][]u8 {
    blocked := count_blocked(s.grid)

    search(s, blocked, 0, 0)

    return s.grid
}

run :: proc(input: string) {
    puzzle := read_input(input)

    solver := Solver{
        grid = puzzle.grid,
        width = len(puzzle.grid[0]),
        height = len(puzzle.grid),
    }
    defer delete(solver.trail)

    pass(&solver, 0, 0)

    fmt.println("Part 1:", print_time(solver.grid))
    fmt.println("Part 2:", print_time(test_and_try(&solver)))
}
