#!/usr/bin/env python3
# 2026 Day 7: Lava Flows

from collections import namedtuple
from z3 import *

Instruction = namedtuple('Instruction', ['location', 'type', 'coord', 'from_loc', 'between'])

def process_input(filename):
    """Acquire input data"""
    with open(filename) as file:
        input = file.read().splitlines()

    instructions = []
    locations = set()

    for line in input:
        token = line.replace(',', ' ').split()
        location = token[0]
        locations.add(location)

        if token[2] == 'at':
            coord = (int(token[3]), int(token[4]))
            instruction = Instruction(location, 'at', coord, None, None)
        elif token[4] == 'from':
            coord = (int(token[2]), int(token[3]))
            from_loc = token[5]
            instruction = Instruction(location, 'from', coord, from_loc, None)
            locations.add(from_loc)
        elif token[2] == 'between':
            between = (token[3], token[5])
            instruction = Instruction(location, 'between', None, None, between)
            locations.add(token[3])
            locations.add(token[5])
        else:
            print('Invalid instruction: ', line)
            exit(1)

        instructions.append(instruction)
    return instructions, locations


def solve_instructions(target):
    # Create a tuple of two Z3 variables for each location name
    # The model doesn't solve with Int variables because there are some instructions that do not anchor to
    # any known point, and they mess up the "between" constraint, which only works for even numbers.
    Location = namedtuple('Location', 'x y')
    location_var = {name: Location(Real(f"{name}_x"), Real(f"{name}_y")) for name in locations}

    s = Solver()

    # All variables must be positive
    for l in location_var.values():
        s.add(l.x >= 0, l.y >= 0)

    # Add the equations for the instructions
    for instruction in instructions:
        match instruction.type:
            case 'at':
                s.add(location_var[instruction.location].x == instruction.coord[0])
                s.add(location_var[instruction.location].y == instruction.coord[1])
            case 'from':
                s.add(location_var[instruction.location].x == location_var[instruction.from_loc].x + instruction.coord[0])
                s.add(location_var[instruction.location].y == location_var[instruction.from_loc].y + instruction.coord[1])
            case 'between':
                s.add(2 * location_var[instruction.location].x == \
                      location_var[instruction.between[0]].x + location_var[instruction.between[1]].x)
                s.add(2 * location_var[instruction.location].y == \
                      location_var[instruction.between[0]].y + location_var[instruction.between[1]].y)

    if s.check() != sat:
        print('No solution found.')
        exit(1)

    # Read out the answer
    m = s.model()
    x = m.eval(location_var[target].x).as_long()
    y = m.eval(location_var[target].y).as_long()
    coord = f'{x},{y}'
    return coord


#-----------------------------------------------------------------------------------------

filename = 'input.txt'
target = 'X'

instructions, locations = process_input(filename)

coord = solve_instructions(target)
print(target,'is at', coord)