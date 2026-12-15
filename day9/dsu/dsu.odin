package dsu

Change :: struct {
    child: i32,
    parent: i32,
    old_size: i32,
}

DSU :: struct {
    parent: []int,
    size: []int,
    history: [dynamic]Change,
}

init :: proc(d: ^DSU, count: int) {
    d.parent = make([]int, count)
    d.size = make([]int, count)
    d.history = make([dynamic]Change, 0, count * 2)
    for i in 0..<count {
        d.parent[i] = i
        d.size[i] = 1
    }
}

destroy :: proc(d: ^DSU) {
    delete(d.parent)
    delete(d.size)
    delete(d.history)
}

find :: proc(d: ^DSU, x: int) -> int {
    root := x
    for d.parent[root] != root {
        root = d.parent[root]
    }
    return root
}

merge :: proc(d: ^DSU, a, b: int) -> bool {
    root_a := find(d, a)
    root_b := find(d, b)
    if root_a == root_b {
        return false
    }
    if d.size[root_a] < d.size[root_b] {
        root_a, root_b = root_b, root_a
    }
    append(&d.history, Change{i32(root_b), i32(root_a), i32(d.size[root_a])})
    d.parent[root_b] = root_a
    d.size[root_a] += d.size[root_b]
    return true
}

mark :: proc(d: ^DSU) -> int {
    return len(d.history)
}

undo :: proc(d: ^DSU, mark: int) {
    for len(d.history) > mark {
        change := pop(&d.history)
        d.parent[int(change.child)] = int(change.child)
        d.size[int(change.parent)] = int(change.old_size)
    }
}
