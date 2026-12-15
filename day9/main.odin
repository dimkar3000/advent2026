package day9

import "core:fmt"
import "core:os"
import "core:bufio"
import "dsu"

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
    dsu: dsu.DSU,
    queue: [dynamic]int,
    remaining_dots: int,
    solved: bool,
    dead: bool,
}

solver_init :: proc(s: ^Solver, grid: [][]u8) -> bool {
    s.grid = grid
    s.width = len(grid[0])
    s.height = len(grid)

    size := s.width * s.height
    s.trail = make([dynamic]Change, 0, size)
    dsu.init(&s.dsu, size)
    s.queue = make([dynamic]int, 0, size)

    for row in 0..<s.height {
        for column in 0..<s.width {
            if s.grid[row][column] == '.' {
                s.remaining_dots += 1
            }
        }
    }

    // Link the fixed tiles. Each edge is visited once (right/down only).
    cycle := false
    for row in 0..<s.height {
        for column in 0..<s.width {
            c := s.grid[row][column]
            if c == '.' || c == '#' {
                continue
            }

            links := tile_links(c)
            index := row * s.width + column

            if (links & DIR_RIGHT) != 0 && column + 1 < s.width {
                neighbor := s.grid[row][column + 1]
                if neighbor != '.' && neighbor != '#' {
                    if !dsu.merge(&s.dsu, index, index + 1) {
                        cycle = true
                    }
                }
            }

            if (links & DIR_DOWN) != 0 && row + 1 < s.height {
                neighbor := s.grid[row + 1][column]
                if neighbor != '.' && neighbor != '#' {
                    if !dsu.merge(&s.dsu, index, index + s.width) {
                        cycle = true
                    }
                }
            }
        }
    }

    if cycle && s.remaining_dots > 0 {
        s.dead = true
    }

    return !s.dead
}

solver_destroy :: proc(s: ^Solver) {
    delete(s.trail)
    dsu.destroy(&s.dsu)
    delete(s.queue)
}

place_tile :: proc(s: ^Solver, row, column: int, c: u8) -> bool {
    append(&s.trail, Change{i32(row), i32(column), s.grid[row][column]})
    s.grid[row][column] = c
    s.remaining_dots -= 1

    links := tile_links(c)
    index := row * s.width + column

    neighbors: [2]int
    count := 0

    if (links & DIR_LEFT) != 0 {
        if column == 0 {
            return false
        }
        neighbor := s.grid[row][column - 1]
        if neighbor == '#' {
            return false
        }
        if neighbor != '.' {
            neighbors[count] = index - 1
            count += 1
        }
    }

    if (links & DIR_RIGHT) != 0 {
        if column + 1 >= s.width {
            return false
        }
        neighbor := s.grid[row][column + 1]
        if neighbor == '#' {
            return false
        }
        if neighbor != '.' {
            neighbors[count] = index + 1
            count += 1
        }
    }

    if (links & DIR_UP) != 0 {
        if row == 0 {
            return false
        }
        neighbor := s.grid[row - 1][column]
        if neighbor == '#' {
            return false
        }
        if neighbor != '.' {
            neighbors[count] = index - s.width
            count += 1
        }
    }

    if (links & DIR_DOWN) != 0 {
        if row + 1 >= s.height {
            return false
        }
        neighbor := s.grid[row + 1][column]
        if neighbor == '#' {
            return false
        }
        if neighbor != '.' {
            neighbors[count] = index + s.width
            count += 1
        }
    }

    cycle := count == 2 && dsu.find(&s.dsu, neighbors[0]) == dsu.find(&s.dsu, neighbors[1])

    if count == 1 {
        dsu.merge(&s.dsu, index, neighbors[0])
    } else if count == 2 {
        dsu.merge(&s.dsu, index, neighbors[0])
        dsu.merge(&s.dsu, index, neighbors[1])
    }

    if cycle {
        if s.remaining_dots == 0 {
            s.solved = true
            return true
        }
        return false
    }

    return true
}

Mark :: struct {
    trail: int,
    dsu: int,
}

solver_mark :: proc(s: ^Solver) -> Mark {
    return Mark{trail = len(s.trail), dsu = dsu.mark(&s.dsu)}
}

undo :: proc(s: ^Solver, mark: Mark) {
    for len(s.trail) > mark.trail {
        change := pop(&s.trail)
        s.grid[int(change.row)][int(change.column)] = change.old
        if change.old == '.' {
            s.remaining_dots += 1
        }
    }
    dsu.undo(&s.dsu, mark.dsu)
    s.solved = false
}

enqueue_neighbors :: proc(s: ^Solver, row, column: int) {
    if row > 0 && s.grid[row - 1][column] == '.' {
        append(&s.queue, (row - 1) * s.width + column)
    }
    if row + 1 < s.height && s.grid[row + 1][column] == '.' {
        append(&s.queue, (row + 1) * s.width + column)
    }
    if column > 0 && s.grid[row][column - 1] == '.' {
        append(&s.queue, row * s.width + column - 1)
    }
    if column + 1 < s.width && s.grid[row][column + 1] == '.' {
        append(&s.queue, row * s.width + column + 1)
    }
}

propagate :: proc(s: ^Solver) -> bool {
    for len(s.queue) > 0 {
        index := pop(&s.queue)
        row := index / s.width
        column := index % s.width

        // It may have been filled by another propagation in the meantime.
        if s.grid[row][column] != '.' {
            continue
        }

        mask := allowed_shapes(s.grid, row, column, s.width, s.height)
        if mask == 0 {
            return false
        }
        if mask & (mask - 1) != 0 {
            continue
        }

        forced: u8
        for shape, k in SHAPES {
            if mask == 1 << u8(k) {
                forced = shape.char
                break
            }
        }

        if !place_tile(s, row, column, forced) {
            return false
        }
        enqueue_neighbors(s, row, column)
    }

    return true
}

// Propagate the constraints created by placing the cell at (row, column).
pass :: proc(s: ^Solver, row, column: int) -> bool {
    clear(&s.queue)
    enqueue_neighbors(s, row, column)
    return propagate(s)
}

// Initial propagation: every dot is a candidate.
initial_pass :: proc(s: ^Solver) -> bool {
    clear(&s.queue)
    for row in 0..<s.height {
        for column in 0..<s.width {
            if s.grid[row][column] == '.' {
                append(&s.queue, row * s.width + column)
            }
        }
    }
    return propagate(s)
}

// The board is one loop when every open tile is in the same component. With
// two links per tile, a single component is a single cycle.
solved_board :: proc(s: ^Solver) -> bool {
    root := -1
    for row in 0..<s.height {
        for column in 0..<s.width {
            if s.grid[row][column] == '#' {
                continue
            }
            r := dsu.find(&s.dsu, row * s.width + column)
            if root == -1 {
                root = r
            } else if r != root {
                return false
            }
        }
    }
    return root != -1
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

search :: proc(s: ^Solver, scan_row, scan_column: int) -> bool {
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

    // No dot is left: either the board is one loop or this branch is dead.
    if row == -1 {
        return solved_board(s)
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

        mark := solver_mark(s)
        if place_tile(s, row, column, shape.char) {
            if s.solved {
                if solved_board(s) {
                    return true
                }
            } else if pass(s, row, column) {
                if s.solved {
                    if solved_board(s) {
                        return true
                    }
                } else if search(s, next_row, next_column) {
                    return true
                }
            }
        }

        undo(s, mark)
    }

    return false
}

test_and_try :: proc(s: ^Solver) -> [][]u8 {
    if search(s, 0, 0) {
        blocked := count_blocked(s.grid)
        if !walk(s.grid, blocked) {
            fmt.eprintln("day9: internal error: DSU solution failed the loop walk")
        }
    } else {
        fmt.eprintln("day9: no solution found")
    }

    return s.grid
}

run :: proc(input: string) {
    puzzle := read_input(input)

    solver := Solver{}
    defer solver_destroy(&solver)

    if !solver_init(&solver, puzzle.grid) {
        fmt.eprintln("day9: initial board is already contradictory")
        return
    }

    if !initial_pass(&solver) {
        fmt.eprintln("day9: initial propagation is contradictory")
        return
    }

    fmt.println("Part 1:", print_time(solver.grid))
    fmt.println("Part 2:", print_time(test_and_try(&solver)))
}
