package main 

import "core:fmt"
import "core:strings"
import "core:slice"
import "core:os"
import "core:bytes"
import "core:bufio"
import "core:strconv"

import "core:container/queue"

Puzzle :: struct {
    edges: map[int]([dynamic]int)
}

Point :: struct {x, y: int}

TARGET_1 :: Point{47, 30}
TARGET_2 :: Point{29, 59}
TARGET_3 :: Point{56, 35}

FILENAME :: "input.txt"

update_edges :: proc(edges:^map[int]([dynamic]int), left, right: int) {
    kp, vp, _, _ := map_entry(edges, left)
    append(vp, right)

    kp, vp, _, _ = map_entry(edges, right)
    append(vp, left)
}

read_input :: proc(filepath: string) -> Puzzle {
    puzzle := Puzzle{}
    sep := []byte{','}
    
    file, f_err := os.open(filepath)
    assert(f_err == nil)
    defer os.close(file)

    reader: bufio.Reader
    bufio.reader_init(&reader, os.to_stream(file))
    defer bufio.reader_destroy(&reader)
    

    for {
        data, err := bufio.reader_read_slice (&reader, '\n')
        if err != nil {
            break
        }

        del,ok := slice.linear_search(data, '-')
        assert(ok)

        left, left_ok := strconv.parse_int(string(data[:del]))
        assert(left_ok)

        rest := data[del+1:]
        for len(rest)>0 {
            part,ok := bytes.split_iterator(&rest, sep)
            part = bytes.trim_space(part)
            // fmt.printf("\tpart:'%s'\n", part)
            if len(part) <= 0 {
                continue
            }

            right, right_ok := strconv.parse_int(string(part))
            assert(right_ok)

            update_edges(&puzzle.edges, left, right)
            // fmt.println("\tleft:", left, "right:", right)
        }
    }

    return puzzle
}

distances_bfs :: proc(edges: map[int]([dynamic]int), start: int) -> map[int]int {
    result := make(map[int]int)

    result[start] = 0

    q : queue.Queue(int)
    queue.init(&q)
    queue.push_back(&q, start)

    for queue.len(q) > 0 {
        current := queue.pop_front(&q)
        current_distance := result[current]

        for v in edges[current] {
            // fmt.println("Edge:", v)
            if v in result {
                continue // skip we have a shorter path here
            }

            result[v] = current_distance + 1
            queue.push_back(&q, v)
        }
    }

    return result 
}

eccentricity :: proc(node:int, distances: [dynamic]map[int]int) -> int {
    ecc := 0

    for d in distances {
        if d[node] > ecc {
            ecc = d[node]
        }
    }

    return ecc
}

solve_p1 :: proc(puzzle: Puzzle) -> int {
    corners : [dynamic](map[int]int) 
    for key, value in puzzle.edges {
        if len(value) == 2 {
            // fmt.println("corner:", key)
            distances := distances_bfs(puzzle.edges, key)
            // fmt.println("key:", key, "distances:", distances)
            append(&corners, distances)
        }
    }

    best := int(0xffffffff)
    centers : [dynamic]int

    for node, _ in puzzle.edges {
        ecc := eccentricity(node, corners)
        if ecc < best {
            best = ecc
            clear(&centers)
            append(&centers, node)
        } else if ecc == best {
            append(&centers, node)
        }
    }

    return centers[0]
}

build_coord :: proc(puzzle: Puzzle) -> map[int]Point {
    corner := -1
    distances : map[int]int

    for key, value in puzzle.edges {
        if len(value) == 2 {
            corner = key
            distances = distances_bfs(puzzle.edges, key)
            break
        }
    }

    // fmt.println("Corner", corner)
    // for key, value in distances {
    //     fmt.println("To:", key, "Distance:", value)
    // }

    a := puzzle.edges[corner][0]
    b := puzzle.edges[corner][1]

    coords: map[int]Point
    coords[corner] = {0,0}
    coords[a] = {1,0}
    coords[b] = {0,1}
    // fmt.println("coords:", coords)

    keys,_ := slice.map_keys(puzzle.edges)
    // fmt.println("keys:", keys)

    remaining : [dynamic]int
    for key in keys {
        if key == corner || key == a || key == b {
            continue
        }
        append(&remaining, key)
    }

    // Sort the remaining keys by distance to corner
    slice.sort_by_with_data(
        remaining[:], 
        proc(i,j:int, user_data: rawptr)-> bool {
            dist := cast(^map[int]int)user_data
            return dist[i] < dist[j]
        }, 
        &distances)
    // fmt.println("remaining:", remaining)

    for w in remaining {
        parents := parents_of(puzzle.edges,distances, w)
        // fmt.println("parents of:", w, "values:", parents)
        pos : Point
        if len(parents) == 1 {
            pos = place_on_edge(puzzle.edges, distances, &coords, parents[0])
        } else {
            pos = place_in_square(puzzle.edges, distances, &coords, w, parents[0],parents[1])
        }

        coords[w] = pos
    }
    
    return coords
}

place_on_edge :: proc(edges: map[int]([dynamic]int), dist: map[int]int, coords: ^map[int]Point, u: int) -> Point {
    for edge in edges[u] {
        if dist[edge] == dist[u] - 1 {
            u := coords[u]
            p := coords[edge]
            return Point{2 * u.x - p.x, 2 * u.y - p.y};
        }
    }
    assert(false)
    return Point{0,0};
}

place_in_square :: proc(edges: map[int]([dynamic]int), dist: map[int]int, coords: ^map[int]Point, u,v1,v2: int) -> Point {
    m:= -1
    for x in edges[v1] {
        if slice.contains(edges[v2][:], x) && dist[x] == dist[u] -2 {
            m = x
            break
        }
    }
    assert(m>=0)

    v1p := coords[v1]
    v2p := coords[v2]
    mp := coords[m]

    return Point{v1p.x + v2p.x - mp.x, v1p.y + v2p.y - mp.y}
}


parents_of :: proc(nodes: map[int]([dynamic]int), dist: map[int]int, w: int) -> [dynamic]int {
    result : [dynamic]int
    // fmt.println("nodes:", nodes[w], "dist:", dist[w], "w:", w)
    for i in nodes[w] {
        // fmt.println("\ti:",i, "dist:", dist[i], "dist[w] - 1:", dist[w] - 1)
        if dist[i] == dist[w] - 1 {
            append(&result, i)
        }
    }

    return result
}

find_orientation :: proc(coords: map[int]Point) -> (int, Point) {
    for t:=0; t<8; t+=1 {
        p1 := transform(t, coords[1]);
        delta := Point {TARGET_1.x - p1.x, TARGET_1.y - p1.y}

        tmp1 := shift(transform(t, coords[2]), delta)
        tmp2 := shift(transform(t, coords[3]), delta)

        if tmp1.x == TARGET_2.x && tmp1.y == TARGET_2.y && tmp2.x == TARGET_3.x && tmp2.y == TARGET_3.y {
            return t, delta
        }
    }

    assert(false)
    return 0, {}
}

shift :: proc(p: Point, delta: Point) -> Point {
    return {p.x + delta.x, p.y + delta.y}
}

transform :: proc(t: int, p: Point) -> Point {
    switch t {
    case 0:
        return Point{p.x, p.y}
    case 1:
        return Point{-p.x, p.y}
    case 2:
        return Point{p.x, -p.y}
    case 3:
        return Point{-p.x, -p.y}
    case 4:
        return Point{p.y, p.x}
    case 5:
        return Point{-p.y, p.x}
    case 6:
        return Point{p.y, -p.x}
    case:
        return Point{-p.y, -p.x}
    }
}


solve_p2 :: proc(puzzle: Puzzle) -> Point {
    coords := build_coord(puzzle)
    t, delta := find_orientation(coords)
    return shift(transform(t, coords[2026]), delta)
}

main :: proc() {
    puzzle := read_input(FILENAME)

    solution_p1 := solve_p1(puzzle)
    fmt.println("Part 1:", solution_p1)
    solution_p2 := solve_p2(puzzle)
    fmt.println("Part 2:", solution_p2)

}