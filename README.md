# Advent of Code 2026
Yet another year, yet another language. This year its Odin.

# Links:

- Site: https://odin-lang.org/
- Odin by example: https://odinbyexample.com/
- Docs: https://odin-lang.org/docs/

```sh
odin run . -vet -vet-style -o:speed
```

## Summary

Every year I tend to solve advent with a different language trying to keep my coding skills in a good state. In the area of AI I believe this exercise is mandatory if you don't want to outsource your thinking to the machines. However I did use AI for certain days specifically for problem that had very tedious input reading and/or the solution was simple enough to undestand but hard to write in by hand. This happens every year, certain problems are just not fun enough to spend the time. Before AI I would either stop there or skip those days, this year I just guided the machine through having a good enough solution for me. This is a skill I am also trying to cultivate. 

I also believe the language of choice makes a difference here. Odin IMO is bad language for generic programming. I even came across what I believe are compiler bugs during this year which I didn't expect. The language fails to give the users the tools to solve common problem easily, maybe in a few years the community could right those tools but they are not there at the time. That been said this is a language design for game/graphics programming so I didn't make use of the it's features that are designed around that. I found the decision around function argument semantics been by the compliler very annoying. The compiler decides if something is going to be pass by value or by reference based on the size of the argument which is crazy to me. Also the syntax arround pointers feel akward, why do I have to use a pointer symbol to the right of the expression to dereference it some times? The language seam capable of derencing pointers automatically in other places so this decision felt also akward. 

## TLDR 
I believe odin as a language is not 1.0 yet unless the target was to have a C level language with some awkard syntax and some nicities for graphics programming. Zig, which I also didn't like much, felt way more polished. I wont revisit it for a few years, they need to do a lot more work on it to be useful for generic coding, otherwise it is going to be a domain specific language that a few small stupios are going to use.