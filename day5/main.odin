package main

import "core:fmt"
import "core:strings"
import "core:os"
import "core:strconv"
import "core:unicode/utf8"
import "computer"


FILENAME :: "input.txt"

Puzzle :: struct {
    actions: [dynamic]computer.Action
}

read_input :: proc(filepath: string) -> Puzzle {
    input, _ := os.read_entire_file(filepath, context.allocator)
    puzzle := Puzzle{}
    
    chars := utf8.string_to_runes(string(input))
    for i:=0; i<len(chars); i+=1 {
        c := chars[i]
        if c == ']' || c == ' ' {
            continue
        }

        next := chars[i + 1]

        // mul
        if next == '*' {
            cc := chars[i + 2]
            append(&puzzle.actions, computer.MulAction{cc})
            i += 3
            continue
        }
        else if next == '/' {
            cc := chars[i + 2]
            append(&puzzle.actions, computer.DivAction{cc})
            i += 3
            continue
        }
        else if next == 'o' {
            append(&puzzle.actions, computer.OctAction{})
            i += 4
            continue
        }
        else if next == 'b' {
            append(&puzzle.actions, computer.BackAction{})
            i += 5
            continue
        }
        else if next >= '0' && next <= '9' {
            cc := chars[i + 2]
            // replace
            if cc == '-' {
                next2 := chars[i+4]
                append(&puzzle.actions, computer.ReplaceAction{next, next2})
                i += 5
            } else if cc == ']' {
                append(&puzzle.actions, computer.AppendAction{next})
                i += 2
            } else {
                assert(false)// WHAT?
            }
        }
        else {
            fmt.eprintln("i:", i, "next:", next)
            assert(false)
        }
    }

    return puzzle
}

solve_p1 :: proc(puzzle: Puzzle) -> int {
    c := computer.Computer{}

    states := make([dynamic]int, len(puzzle.actions))
    met_num := make(map[int]int)
    sum := 0

    for i:= 0; i<3; i+=1 {
        n_states : [dynamic]int

        for len(states) > 0 {
            item, _ := pop_safe(&states)

            // Set the computer and start calculations
            for action in puzzle.actions {
                computer.computer_set(&c, item)
                computer.computer_action(&c, action)

                met_state, ok := met_num[c.number]
                if !ok {
                    met_num[c.number] = 1
                    sum += c.number
                } else {
                    met_num[c.number] = met_state + 1
                }

                append(&n_states, c.number)
            }
        }

        delete(states)
        states = n_states 
    }
    
    delete(states)
    return sum
}

solve_p2 :: proc(puzzle: Puzzle) -> i64 {
    c := computer.Computer{}

    states := make([dynamic]int, len(puzzle.actions))

    met_num := make(map[int]int)
    sum := i64(0)
    
    finished := false

    for !finished {
        n_states : [dynamic]int

        finished = true

        for len(states) > 0 {
            item, _ := pop_safe(&states)

            // Set the computer and start calculations
            for action in puzzle.actions {
                computer.computer_set(&c, item)
                computer.computer_action(&c, action)
                
                if c.number > 9999 {
                    continue
                }

                met_state, ok := met_num[c.number]
                if !ok {
                    met_num[c.number] = 1

                    sum += i64(c.number)
                    finished = false
                    append(&n_states, c.number)
                } else {
                    met_num[c.number] = met_state + 1
                }
            }
        }

        // fmt.println("Current sum:", sum)
        // fmt.println("Current states:", len(n_states))
    
        delete(states)
        states = n_states 
    }
    
    delete(states)
    return sum
}

main ::proc() {
    puzzle := read_input(FILENAME)

    solution_p1 := solve_p1(puzzle)
    fmt.println("Part 1:",solution_p1)

    solution_p2 := solve_p2(puzzle)
    fmt.println("Part 2:",solution_p2)
}