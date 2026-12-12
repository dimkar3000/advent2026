package computer

import "core:strings"

Computer :: struct {
    number: int,
    characters: strings.Builder,
}

AppendAction :: struct {
    c: rune,
}

MulAction :: struct {
    c: rune,
}

DivAction :: struct {
    c: rune,
}

ReplaceAction :: struct {
    a: rune,
    b: rune,
}

OctAction :: struct {}
BackAction :: struct {}

Action :: union {
    AppendAction,
    MulAction,
    DivAction,
    ReplaceAction,
    OctAction,
    BackAction,
}
