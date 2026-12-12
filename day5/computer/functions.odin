package computer

import "core:fmt"
import "core:strings"
import "core:os"
import "core:strconv"

@(private)
// Doen't care if you have '0' in the characters list. It shouldn't happen
computer_append :: proc(computer: ^Computer, c: rune) {
    strings.write_rune(&computer.characters, c)


    n, ok := strconv.parse_int(strings.to_string(computer.characters))
    assert(ok)
    computer.number = n
}

@(private)
computer_backspace :: proc(computer: ^Computer) {
    _,w := strings.pop_rune(&computer.characters)
    
    // no characters left
    if w == 0 {
        computer.number = 0
        return
    }

    n, _ := strconv.parse_int(strings.to_string(computer.characters))
    computer.number = n
}

@(private)
computer_octal :: proc(computer: ^Computer) {
    if computer.number == 0 {
        return
    }

    s := fmt.aprintf("%o", computer.number)

    strings.builder_reset(&computer.characters)
    strings.write_string(&computer.characters, s)
    n, ok := strconv.parse_int(s)
    assert(ok)
    computer.number = n
}

@(private)
computer_multiply :: proc(computer: ^Computer, c: rune) {
    n, ok := strconv.digit_to_int(c)
    computer.number *= n 

    strings.write_rune(&computer.characters, c)
    strings.builder_reset(&computer.characters)
    s := fmt.tprintf("%d", computer.number)
    strings.write_string(&computer.characters, s)
}

@(private)
computer_divide :: proc(computer: ^Computer, c: rune) {
    n, ok := strconv.digit_to_int(c)
    assert(ok)
    assert(n>0)
    computer.number /= n 

    strings.write_rune(&computer.characters, c)
    strings.builder_reset(&computer.characters)
    s := fmt.tprintf("%d", computer.number)
    strings.write_string(&computer.characters, s)
}

@(private)
computer_replace :: proc(computer: ^Computer,  a, b: rune) {
    sa := fmt.tprintf("%c", a)
    sb := fmt.tprintf("%c", b)
    strings.builder_replace_all(&computer.characters, sa, sb)
    n, ok := strconv.parse_int(strings.to_string(computer.characters))
    assert(ok)
    computer.number = n
}

computer_set :: proc(computer: ^Computer, n: int) {
    computer.number = n
    strings.builder_reset(&computer.characters)
    s := fmt.tprintf("%d", computer.number)
    strings.write_string(&computer.characters, s)
}

computer_action :: proc(computer: ^Computer, action: Action) {
    switch a in action {
        case AppendAction:
            computer_append(computer, a.c)
        case MulAction:
            computer_multiply(computer, a.c)
        case DivAction:
            computer_divide(computer, a.c)
        case ReplaceAction:
            computer_replace(computer, a.a, a.b)
        case OctAction:
            computer_octal(computer)
        case BackAction:
            computer_backspace(computer)
    }
}