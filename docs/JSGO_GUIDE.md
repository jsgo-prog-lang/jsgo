# JSGo: A Beginner-Friendly Guide

This guide teaches you the JSGo programming language from the ground up.
JSGo looks like JavaScript but is **statically typed**, **compiled to native
code**, and treats **errors as values** (`Result<T, E>` instead of
exceptions). By the end you will be able to write, build, and run real
programs.

---

## 1. Your first program

Create a file `hello.jsgo`:

```jsgo
function main() {
    println("Hello, JSGo!");
}
```

Run it:

```bash
jsgo run hello.jsgo
```

Output:

```
Hello, JSGo!
```

`function main()` is the program entry point. `println` prints a value
followed by a newline. Every statement ends with `;`.

---

## 2. Variables and constants

```jsgo
function main() {
    let x: int32 = 10;          // mutable variable with type annotation
    let y = 20;                 // type inferred (int32)
    const pi: float64 = 3.14;   // immutable constant

    x = x + 5;                 // reassignment OK
    // pi = 3.0;               // ERROR: cannot assign to a const

    println(x);                // 15
    println(pi);               // 3.14
}
```

- `let` declares a mutable variable; `const` declares an immutable one.
- Types can be inferred, but annotations are allowed and often clearer.
- There are **no top-level variables** — all state lives inside functions.

---

## 3. Primitive types

| Type | Meaning | Example |
|------|---------|---------|
| `bool` | true/false | `true`, `false` |
| `int8/16/32/64` | signed integers | `42`, `-7` |
| `uint8/16/32/64` | unsigned integers | `255` |
| `float32/64` | floating point | `3.14`, `1.0` |
| `string` | immutable text | `"hi"` |
| `void` | no value | (functions with no return) |

JSGo has **no implicit conversions**. Convert explicitly:

```jsgo
let n: int32 = int32(3.14);      // float -> int (truncates)
let s: string = string(42);      // int -> string
let b: bool = true;
let t: string = string(b);       // bool -> string ("true")
```

---

## 4. Strings and template literals

Regular strings use double quotes with escapes `\n \t \r \0 \" \\`.

**Template literals** use backticks and `${...}` interpolation:

```jsgo
function main() {
    let name = "world";
    let n = 42;
    println(`hello ${name}, n=${n}`);       // hello world, n=42
    println(`sum = ${1 + 2}`);              // sum = 3

    // Multi-line templates are allowed
    let msg = `line1
line2 ${"x"}`;
    println(msg);
}
```

Each interpolated expression is converted to a string automatically.
Nested templates work too: `` `outer ${`inner ${1}`}` ``.

---

## 5. Operators

```jsgo
let a = 10 + 3;   // 13
let b = 10 - 3;   // 7
let c = 10 * 3;   // 30
let d = 10 / 3;   // 3 (integer division)
let e = 10 % 3;   // 1

let eq = (a == 13);   // true
let ne = (a != 13);   // false
let lt = (a < 20);    // true

let and = true && false;   // false
let or  = true || false;   // true
let not = !true;           // false

let s = "hi " + "there";  // string concatenation
```

No truthy/falsy coercion: conditions must be `bool`.

---

## 6. Control flow

### if / else

```jsgo
if (x > 0) {
    println("positive");
} else if (x < 0) {
    println("negative");
} else {
    println("zero");
}
```

### while

```jsgo
let i: int32 = 0;
while (i < 5) {
    println(i);
    i = i + 1;
}
```

### for (C-style)

```jsgo
for (let i: int32 = 0; i < 5; i++) {
    println(i);
}
// Parentheses are optional:
for let i: int32 = 0; i < 5; i++ { println(i); }
```

### for … in (arrays only)

```jsgo
let nums = [10, 20, 30];
for (n in nums) {
    println(n);
}
```

### switch

```jsgo
switch (x) {
    case 1, 2:
        println("one or two");
    case 3:
        println("three");
    default:
        println("other");
}
```

No fallthrough — each arm jumps past the switch. Cases must be
constant literals.

### break / continue / return

```jsgo
for (let i = 0; i < 10; i++) {
    if (i == 3) { continue; }
    if (i == 7) { break; }
    println(i);
}
```

---

## 7. Functions

```jsgo
function add(a: int32, b: int32): int32 {
    return a + b;
}

function greet(name: string): void {
    println("Hello, " + name);
}

function main() {
    println(add(2, 3));   // 5
    greet("JSGo");
}
```

- Parameters and return types are explicit.
- A function with no return type returns `void`.
- Functions may return multiple values: `function f(): (int32, string)`.

### Arrow functions

```jsgo
let double = (x: int32): int32 => x * 2;
println(double(5));   // 10

// Block body
let clamp = (v: int32, lo: int32, hi: int32): int32 => {
    if (v < lo) { return lo; }
    if (v > hi) { return hi; }
    return v;
};
```

---

## 8. Arrays and maps

### Arrays

```jsgo
let a = [1, 2, 3];          // []int32
println(a.length);           // 3
println(a[0]);               // 1
a[1] = 99;                  // write
a.push(4);                  // append

let b: []int32 = [];        // empty array
```

### Maps

```jsgo
let m = {"a": 1, "b": 2};   // map[string]int32
println(m["a"]);             // 1
m["c"] = 3;                  // write
println(m.has("c"));         // true
m.delete("a");
println(m.length);           // 2
```

Map keys must be scalars. Reading a missing key is a runtime error —
check with `.has()` first.

---

## 9. Structs and methods

```jsgo
struct Point {
    x: float64;
    y: float64;
}

// Method with value receiver
function (p: Point) distance(): float64 {
    return Math.sqrt(p.x * p.x + p.y * p.y);
}

function main() {
    let p = Point(3.0, 4.0);   // positional constructor
    println(p.x);               // 3
    println(p.distance());      // 5
    p.x = 10.0;                 // field write
}
```

Structs are **value types** (copied on assignment). Methods with value
receivers operate on a copy.

---

## 10. Classes and inheritance

```jsgo
class Animal {
    name: string;
    constructor(name: string) {
        this.name = name;
    }
    speak(): string {
        return this.name + " makes a sound";
    }
}

class Dog extends Animal {
    constructor(name: string) {
        super(name);
    }
    speak(): string {
        return this.name + " barks";
    }
}

function main() {
    let d = new Dog("Rex");
    println(d.speak());   // Rex barks
    let a: Animal = d;    // upcast
    println(a.speak());   // Rex barks (virtual dispatch)
}
```

- Single inheritance, all non-constructor methods virtual.
- Access modifiers: `public` (default), `private`, `protected`.
- `static` fields/methods belong to the class: `ClassName.field`.

---

## 11. Interfaces

```jsgo
interface Greeter {
    name: string;
    greet(): string;
}

class Person implements Greeter {
    name: string;
    constructor(name: string) { this.name = name; }
    greet(): string { return "Hi, " + this.name; }
}

function main() {
    let g: Greeter = new Person("Ada");
    println(g.greet());   // Hi, Ada
    println(g.name);      // Ada
}
```

Satisfaction is **structural**: any class with the right members satisfies
the interface, even without `implements`.

---

## 12. Enums and match

### Unit enums (integers)

```jsgo
enum Color { Red; Green; Blue; }

function main() {
    let c = Color.Red;          // 0
    println(c);                 // 0
    if (c == Color.Red) { println("red"); }
}
```

### Data enums (tagged structs)

```jsgo
enum Shape { Circle(float64); Rect(float64, float64); Point; }

function describe(s: Shape): string {
    match (s) {
        case Shape.Circle(r):
            return `circle r=${r}`;
        case Shape.Rect(w, h):
            return `rect area=${w * h}`;
        case Shape.Point:
            return "point";
    }
    return "?";
}

function main() {
    println(describe(Shape.Circle(1.5)));   // circle r=1.5
    println(describe(Shape.Rect(2.0, 3.0)));// rect area=6
    println(describe(Shape.Point));          // point
}
```

### match (contextual keyword)

`match` is **not a reserved keyword** — you can name a method or
variable `match`. It only acts as a statement when followed by
`(...) {`.

```jsgo
match (value) {
    case 1:   println("one");
    case 2:   println("two");
    default:  println("other");
}
```

- Value patterns: `case 1:`, `case Color.Red:`.
- Variant patterns: `case Shape.Circle(r):` (binds payload).
- When all arms are variant patterns of one enum, the match must be
  **exhaustive** or have a `default:` (otherwise `E0224`).
- No fallthrough.

---

## 13. Error handling with Result

```jsgo
function divide(a: float64, b: float64): Result<float64, string> {
    if (b == 0.0) {
        return Error("division by zero");
    }
    return Ok(a / b);
}

function main() {
    let r = divide(10.0, 2.0);
    if (r.isOk()) {
        println(r.value());   // 5
    } else {
        println(r.error());
    }
}
```

### The `?` operator

Inside a function returning `Result<T, E>`, `expr?` propagates a
failure by returning `Error(err)` early:

```jsgo
function parseOrZero(s: string): Result<int32, string> {
    let n = strconv.parseInt(s)?;   // returns early on failure
    return Ok(n + 1);
}
```

---

## 14. Pointers and nil

```jsgo
function main() {
    let x: int32 = 5;
    let p: *int32 = &x;     // address-of
    *p = 10;                // dereference write
    println(x);             // 10
    println(*p);            // 10

    let q: *int32 = nil;
    if (q == nil) { println("null"); }
}
```

`nil` only exists for pointer types. Dereferencing `nil` is a runtime
error.

---

## 15. Generics

```jsgo
function identity<T>(x: T): T {
    return x;
}

struct Box<T> {
    value: T;
}

function main() {
    println(identity<int32>(42));   // explicit type arg
    println(identity("hi"));        // inferred: T = string

    let b = Box<int32>(7);
    println(b.value);              // 7
}
```

Generics are unconstrained (`<T>`) and monomorphized at compile time.

---

## 16. Concurrency

### async / await

```jsgo
import "time";

async function fetch(): int32 {
    time.sleep(100);
    return 42;
}

async function run(): void {
    let t = fetch();       // spawns a Task<int32>
    let v = await t;       // 42
    println(v);
}

function main() {
    // main is synchronous; spawn the async work.
    go run();
    time.sleep(200);
}
```

### go (spawn)

```jsgo
function worker(n: int32): void {
    println("worker " + string(n));
}

function main() {
    go worker(1);
    go worker(2);
    time.sleep(50);
}
```

### Channels

```jsgo
let ch = Channel<int32>(2);   // buffered, capacity 2
ch.send(10);
let v = ch.recv();            // 10
println(v);
```

### select

```jsgo
select {
    case let v = ch.recv():
        println(v);
    case ch.send(5):
        println("sent");
    default:
        println("nothing ready");
}
```

---

## 17. Defer

```jsgo
function main() {
    defer println("cleanup");   // runs at function exit
    println("work");
}
// Output: work / cleanup
```

`defer` must be a direct statement of a function body (not inside
`if`/loops). Arguments are evaluated eagerly at the `defer` statement.

---

## 18. Imports and packages

```jsgo
import "strings";
import "strconv";
import { greet } from "./greet.jsgo";      // ES6 file import
import * as ns from "github.com/owner/repo"; // package import (full path)
import "JSGoFrame";                          // short package name (after jsgo get)
```

Standard modules: `strings`, `strconv`, `math`, `errors`, `os`,
`filesystem`, `path`, `time`, `encoding`, `crypto`, `logging`, `sync`,
`json`, `net`/`http`, `database`, `testing`.

---

## 19. Putting it together: a small HTTP server

```jsgo
import "http";
import "strings";

function handler(req: Request): Response {
    if (req.method == "GET" && req.path == "/") {
        return Response(200, {}, "Hello, JSGo!");
    }
    return Response(404, {}, "not found");
}

function main() {
    let r = http.serve(":8080", handler);
    println(r);
}
```

---

## 20. Building and running

```bash
jsgo check main.jsgo       # type-check only
jsgo build main.jsgo       # compile to native binary
jsgo run main.jsgo         # compile and run
jsgo test                  # run Test* functions
jsgo fmt                   # format source
jsgo lint --strict         # soundness lints
```

---

## Further reading

- `SYNTAX.md` — full grammar
- `LANGUAGE_SPEC.md` — language specification
- `TYPE_SYSTEM.md` — type system details
- `MEMORY_MODEL.md` — memory and GC
- `CONCURRENCY_MODEL.md` — concurrency model
- `STANDARD_LIBRARY.md` — standard library reference
- `PACKAGE_MANAGER.md` — package management

Happy coding with JSGo! 🚀
EOF
echo "written"