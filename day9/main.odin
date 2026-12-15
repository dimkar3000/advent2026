package day9

import "core:fmt"
import "core:os"
import "core:bufio"
import "core:slice"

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

allows_left :: []u8 { '.', '-', 'F', 'L' }
allows_right :: []u8 { '.', '-', 'J', '7' }
allows_up :: []u8 { '.', '|', 'F', '7' }
allows_down :: []u8 { '.', '|', 'J', 'L' }

common_rules :: proc(grid: [][]u8, row, column, width, height: int) -> (bool, bool, bool, bool) {
    left_ok := column > 0 && slice.contains(allows_left, grid[row][column - 1])
    right_ok := column < width-1 && slice.contains(allows_right, grid[row][column + 1])
    up_ok := row > 0  && slice.contains(allows_up, grid[row - 1][column])
    down_ok := row < height-1 && slice.contains(allows_down, grid[row + 1][column])

    return left_ok, right_ok, up_ok, down_ok
}

can_be_dash ::proc(grid: [][]u8, row, column, width, height: int) -> bool {
    up_c := row > 0 ? grid[row - 1][column] : '#'
    down_c := row < height-1 ? grid[row + 1][column] : '#'

    left_ok, right_ok, up_ok, down_ok := common_rules(grid, row, column, width, height)

    return left_ok && right_ok && !(up_ok && up_c != '.') && !(down_ok && down_c != '.')
}

can_be_pipe ::proc(grid: [][]u8, row, column, width, height: int) -> bool {
    left_c := column > 0 ? grid[row][column - 1] : '#'
    right_c := column < width-1 ? grid[row][column + 1] : '#'

    left_ok, right_ok, up_ok, down_ok := common_rules(grid, row, column, width, height)

    return up_ok && down_ok && !(left_ok && left_c != '.') && !(right_ok && right_c != '.')
}


can_be_7 ::proc(grid: [][]u8, row, column, width, height: int) -> bool {
    right_c := column < width-1 ? grid[row][column + 1] : '#'
    up_c := row > 0 ? grid[row - 1][column] : '#'

    left_ok, right_ok, up_ok, down_ok := common_rules(grid, row, column, width, height)

    return left_ok && down_ok && !(right_ok && right_c != '.') && !(up_ok && up_c != '.')
}

can_be_f ::proc(grid: [][]u8, row, column, width, height: int) -> bool {
    left_c := column > 0 ? grid[row][column - 1] : '#'
    up_c := row > 0 ? grid[row - 1][column] : '#'

    left_ok, right_ok, up_ok, down_ok := common_rules(grid, row, column, width, height)

    return right_ok && down_ok && !(left_ok && left_c != '.') && !(up_ok && up_c != '.')
}

can_be_l ::proc(grid: [][]u8, row, column, width, height: int) -> bool {
    left_c := column > 0 ? grid[row][column - 1] : '#'
    down_c := row < height-1 ? grid[row + 1][column] : '#'

    left_ok, right_ok, up_ok, down_ok := common_rules(grid, row, column, width, height)

    return right_ok && up_ok && !(left_ok && left_c != '.') && !(down_ok && down_c != '.')
}

can_be_j ::proc(grid: [][]u8, row, column, width, height: int) -> bool {
    right_c := column < width-1 ? grid[row][column + 1] : '#'
    down_c := row < height-1 ? grid[row + 1][column] : '#'

    left_ok, right_ok, up_ok, down_ok := common_rules(grid, row, column, width, height)

    return left_ok && up_ok && !(right_ok && right_c != '.') && !(down_ok && down_c != '.')
}

pass :: proc(grid: ^[][]u8, start_row := 0, start_column := 0) {
    // puzzle.grid[0][0] = 'F'
    // puzzle.grid[0][len(puzzle.grid[0])- 1] = '7'
    // puzzle.grid[len(puzzle.grid)- 1][0] = 'L'
    // puzzle.grid[len(puzzle.grid)- 1][len(puzzle.grid[0])- 1] = 'J'

    width := len(grid[0])
    height := len(grid)

    // Resume scanning from `start_row`/`start_column` instead of the top-left.
    // After a cell is forced, only its immediate neighbours (one row up and
    // the current row left of it) can have become forced, so restart there.
    row := start_row
    column := start_column

    outer: for {
        for i:=row; i<height; i+= 1 {
            first := 0
            if i == row {
                first = column
            }
            for j:=first; j<width; j+= 1 {

                if grid[i][j] != '.' {
                    continue
                }

                count_directions := 0
                last_direction: u8 = '.'

                if can_be_pipe(grid^, i, j, width, height) {
                    count_directions += 1
                    last_direction = '|'
                }
                
                if can_be_dash(grid^, i, j, width, height) {
                    count_directions += 1
                    last_direction = '-'
                }
                
                if can_be_7(grid^, i, j, width, height) {
                    count_directions += 1
                    last_direction = '7'
                }
                
                if can_be_j(grid^, i, j, width, height) {
                    count_directions += 1
                    last_direction = 'J'
                }
                
                if can_be_f(grid^, i, j, width, height) {
                    count_directions += 1
                    last_direction = 'F'
                }
                
                if can_be_l(grid^, i, j, width, height) {
                    count_directions += 1
                    last_direction = 'L'
                }

                if count_directions == 1 {
                    grid[i][j] = last_direction
                    // A change can force the cell directly above and cells to
                    // the left on this row, so resume one row up from column 0.
                    row = i > 0 ? i - 1 : 0
                    column = 0
                    continue outer
                }
            }
        }
        break 
    }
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

copy :: proc(grid: [][]u8) -> [][]u8 {
    g : [dynamic][]u8

    for row in grid {
        n_row,_ := slice.clone(row)
        append(&g, n_row)
    }

    return g[:]
}

free_grid :: proc(grid: [][]u8) {
    for row in grid {
        delete(row)
    }
    delete(grid)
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

Node :: struct {
    grid: [][]u8,
    row, column: int,
}

test_and_try :: proc(grid: [][]u8) -> [][]u8 {
    blocked := count_blocked(grid)

    stack : [dynamic]Node
    append(&stack, Node{copy(grid), 0, 0})

    width := len(grid[0])
    height := len(grid)

    outer: for {
        // try to optimize 
        node := pop(&stack)
        item := node.grid

        pass(&item, node.row, node.column)

        // check if finished if so return  
        if walk(item, blocked) {
            return item
        }

        // if not find the first we can guess and put it modified in the stack
        for i:=0; i<height; i+= 1 {
            for j:=0; j<width; j+= 1 {
                c := item[i][j]
                if c == '.' {
                    // The next pass only has to start one row above the guess.
                    next_row := i > 0 ? i - 1 : 0

                    if can_be_dash(item, i, j, width, height) {
                        n_item := copy(item)
                        n_item[i][j] = '-'
                        append(&stack, Node{n_item, next_row, 0})
                    }

                    if can_be_pipe(item, i, j, width, height) {
                        n_item := copy(item)
                        n_item[i][j] = '|'
                        append(&stack, Node{n_item, next_row, 0})
                    }

                    if can_be_f(item, i, j, width, height) {
                        n_item := copy(item)
                        n_item[i][j] = 'F'
                        append(&stack, Node{n_item, next_row, 0})
                    }

                    if can_be_7(item, i, j, width, height) {
                        n_item := copy(item)
                        n_item[i][j] = '7'
                        append(&stack, Node{n_item, next_row, 0})
                    }

                    if can_be_l(item, i, j, width, height) {
                        n_item := copy(item)
                        n_item[i][j] = 'L'
                        append(&stack, Node{n_item, next_row, 0})
                    }

                    if can_be_j(item, i, j, width, height) {
                        n_item := copy(item)
                        n_item[i][j] = 'J'
                        append(&stack, Node{n_item, next_row, 0})
                    }

                    free_grid(item)
                    continue outer
                }
            }
        }

        free_grid(item)
    }

    return grid
}

run :: proc(input: string) {
    puzzle := read_input(input)
    pass(&puzzle.grid)

    fmt.println("Part 1:", print_time(puzzle.grid))
    fmt.println("Part 2:", print_time(test_and_try(puzzle.grid)))
}
