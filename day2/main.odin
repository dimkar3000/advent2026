#+feature dynamic-literals

package main

import "core:fmt"
import "core:os"
import "core:strings"

// roygbv
Pair :: struct {
    from: int,
    to: int,
    value: int,
}

FILENAME :: "input.txt" 

r_characters :: "oygbvr"
o_characters :: "ygbvro"
y_characters :: "gbvroy"
g_characters :: "bvroyg"
b_characters :: "vroygb"
v_characters :: "roygbv"

find_length :: proc(current, next: rune) -> int {
    next_i: int 

    switch current {
        case 'r':
            next_i = strings.index_rune(r_characters, next)
        case 'o':
            next_i = strings.index_rune(o_characters, next)
        case 'y':
            next_i = strings.index_rune(y_characters, next)
        case 'g':
            next_i = strings.index_rune(g_characters, next)
        case 'b':
            next_i = strings.index_rune(b_characters, next)
        case 'v':
            next_i = strings.index_rune(v_characters, next)
        case:
            next_i = -1 // Fallback to make sure it fails

    }
    assert(next_i>= 0)
    

    return next_i + 1;
}

solve_p1 :: proc(program: string) -> int {
    sum := 0
    current := 'r'

    for i in program {
        sum += find_length(current, i)

        current = i
    }

    return sum;
}

longest_path ::proc(data: ^map[rune]int, from:rune) -> rune {

    max := 0
    max_rune := 'r'
    for i in "roygbv" {
        if data[i] == 0 {
            continue
        }

        l := find_length(from, i)
        if l > max {
            max = l 
            max_rune = i
        }
    }

    return max_rune
}

solve_p2 :: proc(program: string) -> int {
    data: map[rune]int

    for i in program {
        _, ok := data[i]
        if(ok) {
            data[i] += 1
        } else {
            data[i] = 1
        }
    }

    current := 'r'
    sum := 0

    for {
        sum += data[current] * 6 // 6 letters allowed so total rotation means 6 times
        data[current] = 0

        next := longest_path(&data, current)
        jump := find_length(current, next)
        // fmt.println("Current:", current, "Next:", next, "Jump:", jump)
        
        if data[next] == 0 {
            break
        }

        sum += jump
        current = next
        data[current] -= 1 // it costs 1 action to change letter
    }

    return sum
}

main :: proc() {

    input, _ := os.read_entire_file(FILENAME, context.allocator)
    s1 := solve_p1(string(input))
    s2 := solve_p2(string(input))
    
    fmt.println("Part 1:",s1)
    fmt.println("Part 2:",s2)
}