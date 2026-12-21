*This activity has been created as part of the 42 curriculum by mkohoute, jenofoma.*

# push_swap

## Table of Contents

1. [Description](#description)
2. [Instructions](#instructions)
   - [Compilation](#compilation)
   - [Usage](#usage)
   - [Optional Flags](#optional-flags)
   - [Checking the Result](#checking-the-result)
   - [Errors](#errors)
   - [Bonus: checker](#bonus-checker)
3. [Project Structure](#-project-structure)
   - [Directory Layout](#directory-layout)
   - [Source Files](#source-files)
   - [Core Data Structures](#core-data-structures)
   - [Main Flow](#main-flow)
   - [Sorting Strategy](#sorting-strategy)
   - [Adaptive Strategy Selection](#adaptive-strategy-selection)
   - [Operation Handling](#operation-handling)
4. [Sorting Algorithms](#sorting-algorithms)
   - [Small Sort](#small-sort)
     - [Two Elements](#two-elements)
     - [Three Elements](#three-elements)
     - [Four or Five Elements](#four-or-five-elements)
     - [Algorithm Flow](#algorithm-flow)
   - [Simple Strategy – LIS with Greedy Insertion](#simple-strategy--lis-with-greedy-insertion)
     - [LIS Algorithm](#lis-algorithm)
     - [LIS Flowchart](#lis-flowchart)
     - [Greedy Insertion](#greedy-insertion)
     - [Greedy Flowchart](#greedy-flowchart)
     - [Rotation Cost Calculation](#rotation-cost-calculation)
   - [Medium Strategy – Chunk Sort with Sliding Window](#medium-strategy--chunk-sort-with-sliding-window)
     - [Chunk Distribution – Sliding Window](#chunk-distribution--sliding-window)
     - [Maximum Extraction](#maximum-extraction)
     - [Chunk Sort Flowchart](#chunk-sort-flowchart)
   - [Complex Strategy – Binary LSD Radix Sort](#complex-strategy--binary-lsd-radix-sort)
     - [Bit Calculation](#bit-calculation)
     - [Radix Sorting](#radix-sorting)
     - [Radix Sort Flowchart](#radix-sort-flowchart)
5. [Complexity](#complexity)
   - [Simple Sort – LIS + Greedy Insertion](#simple-sort--lis--greedy-insertion)
   - [Medium Sort – Chunk Sort with Sliding Window](#medium-sort--chunk-sort-with-sliding-window)
   - [Complex Sort – Binary LSD Radix Sort](#complex-sort--binary-lsd-radix-sort)
   - [Space Complexity](#space-complexity)
6. [Resources & Further Reading](#resources--further-reading)
7. [AI Usage](#ai-usage)
8. [Collaboration & Attribution](#collaboration--attribution)

## Description

`push_swap` sorts a list of integers using two stacks (`a` and `b`) and a fixed set of eleven operations (`sa`, `sb`, `ss`, `pa`, `pb`, `ra`, `rb`, `rr`, `rra`, `rrb`, `rrr`).

At startup, stack `a` contains the input values in their original order, with the first command-line argument at the top, while stack `b` is empty.

The program reads integers from command-line arguments, computes a sequence of stack operations and prints it to `stdout`, one operation per line. The goal is to sort stack `a` in ascending order (smallest on top), leaving stack `b` empty, while minimizing the number of operations.

The project implements three sorting strategies and an adaptive mode that selects a strategy based on the input disorder. Very small inputs (up to 5 elements) are handled by dedicated sorting algorithms.

All complexity classes in this document refer to the **number of push_swap operations produced**, not CPU execution time.

| Strategy | Flag | Algorithm | Complexity (operations) |
|---|---|---|---|
| Simple | `--simple` | LIS + Greedy Insertion | O(n²) |
| Medium | `--medium` | Chunk Sort with Sliding Window | O(n√n) |
| Complex | `--complex` | Binary LSD Radix Sort | O(n log n) |
| Adaptive | `--adaptive` (default) | Selects a strategy based on input disorder | Depends on selected strategy |

Before sorting, the program measures the input disorder, defined as the fraction of element pairs that are in the wrong relative order. The adaptive strategy uses this value to select one of the three main algorithms.

The benchmark mode (`--bench`) reports the disorder, selected strategy, complexity class and operation breakdown to `stderr`.

The bonus `checker` reads operations from `stdin`, executes them and prints `OK` if stack `a` is sorted in ascending order and stack `b` is empty, or `KO` otherwise.

## Instructions

### Compilation

```bash
    make [all]      # builds the push_swap binary
    make bonus      # builds the checker binary
    make clean      # removes object files
    make fclean     # removes object files and the binary
    make re         # fclean + all
    make debug      # Rebuild push_swap with ASan + UBSan
    make cdebug     # Rebuild checker with ASan + UBSan
    make help       # display help
```

The `Makefile` compiles the project using `cc` with
`-Wall -Wextra -Werror` and links the object files into a single
`push_swap` executable.

### Usage

    ./push_swap [FLAGS] [ARGUMENTS]

`ARGUMENTS` can be given either as several separate arguments or as a single
quoted string of space-separated integers:

```bash
./push_swap 2 1 3 6 5 8          # numbers as separate arguments
./push_swap "2 1 3 6 5 8"        # or as one string
./push_swap "2 1 3" 6 5 8        # or combination
./push_swap                      # no argument: prints nothing
./push_swap 1 2 3                # already sorted: prints nothing
```

With no arguments, the program does nothing and exits with status `0`.
On any invalid input (non-integer token, duplicate value, integer overflow),
the program prints `Error\n` on `stderr` and exits with status `1`.

### Optional Flags

| Flag | Effect |
|---|---|
| `--simple` | Force the simple strategy. |
| `--medium` | Force the chunk-based strategy. |
| `--complex` | Force the radix-based strategy. |
| `--adaptive` | Use the adaptive strategy based on input disorder. |
| `--bench` | Print a benchmark summary to `stderr`. |

The strategy flags are mutually exclusive. The `--bench` flag can be
combined with any strategy selection. Without an explicit strategy flag,
the program uses the adaptive strategy.

The program always prints standard push_swap instructions to `stdout`.
Benchmark information is printed to `stderr` only when `--bench` is enabled.

### Checking the result

The result can be verified with the standard 42 `checker_linux` program or with any community checker/visualizer, by piping the operations produced on `stdout`.

For example:

    ./push_swap 2 1 3 6 5 8 | ./checker 2 1 3 6 5 8

### Errors

`Error` followed by a newline is printed on the standard error when an argument
is not an integer, is outside the `int` range, or appears twice:

```bash
./push_swap 3 2 one 0       # Error
./push_swap 1 2 2           # Error
./push_swap "3 1 3"         # Error
./push_swap 2147483648      # Error
./push_swap ""              # Error
```

### Bonus: checker

`checker` takes the same arguments as `push_swap`, reads operations from the
standard input (one per line, each followed by `\n`), executes them, and
prints `OK` if stack `a` is sorted and stack `b` is empty, `KO` otherwise. It
prints `Error` on the standard error if an argument is invalid or if an
instruction does not exist or is badly formatted.

```bash
ARG="3 2 1 0"
./push_swap $ARG | ./checker $ARG          # OK
printf "sa\nrra\npb\n" | ./checker $ARG    # KO
```

## 📁 Project Structure

The codebase is organized into modular functional components, separating
shared core functionality, sorting algorithms, and the optional checker
implementation.

### Directory Layout

``` text
push_swap/
├── Makefile                 Build configuration
├── README.md                Project documentation
├── config/                  Makefile configuration files
├── include/                 Headers, data types and structures
├── tests/                   Custom shell scripts for testing
└── src/                     Mandatory and shared source files
    └── bonus/               Bonus checker source files
```

### Source Files

#### ⚙️ Core Files

Shared by the Mandatory and Bonus parts.

| **File** | Description |
|------|---------|
| `benchmark.c` | Benchmark reporting |
| `context.c` | Context initialization and cleanup |
| `core.c` | Input utilities, disorder calculation and duplicate detection |
| `memory.c` | Memory utilities |
| `normalize.c` | Input normalization |
| `operations.c` | Stack operation execution and tracking |
| `output.c` | Operation and benchmark output |
| `parser.c` | Input parsing and validation |
| `stack_ops.c` | Stack operations |
| `stack.c` | Stack management and utilities |
| `utils.c` | General utility functions |

#### 📦 Mandatory Files

Used by the Mandatory part.


| **File** | Description |
|------|-----|
| `complex.c` | Binary LSD Radix Sort |
| `dispatch.c` | Strategy selection and dispatch |
| `insert_rot.c` | Simple strategy: rotation helpers |
| `insert.c` | Simple strategy: insertion helpers |
| `main.c` | Program entry point and sorting orchestration |
| `medium.c` | Medium strategy: Chunk Sort with Sliding Window |
| `simple.c` | Simple strategy: LIS with Greedy Insertion |
| `small.c` | Sorting small inputs (2–5 elements) |

#### 🎁 Bonus Files

Used by the Bonus part.

| **File** | Description |
|-----|-----|
| `checker_bonus.c` | Checker implementation |
| `checker_read_bonus.c` | Checker input handling |

### Core Data Structures

The project uses array-based stacks and a shared runtime context to keep
stack state, configuration, and operation tracking together.

```mermaid
classDiagram
    class t_context {
        +t_stack a
        +t_stack b
        +t_config config
        +t_opcount opcount
        +t_operation* ops
        +size_t ops_size
        +size_t ops_cap
        +int ops_error
        +double disorder
        +int record_ops
        +t_strategy used_strategy
        +const char* method
    }

    class t_stack {
        +int* arr
        +size_t size
        +size_t cap
    }

    class t_config {
        +int is_bench
        +int is_strategy_set
        +t_strategy parsed_strategy
    }

    class t_opcount {
        +size_t sa
        +size_t sb
        +size_t ss
        +size_t pa
        +size_t pb
        +size_t ra
        +size_t rb
        +size_t rr
        +size_t rra
        +size_t rrb
        +size_t rrr
    }

    class t_strategy {
        <<enumeration>>
        S_ADAPTIVE
        S_SIMPLE
        S_MEDIUM
        S_COMPLEX
    }

    class t_operation {
        <<enumeration>>
        OP_SA
        OP_SB
        OP_SS
        OP_PA
        OP_PB
        OP_RA
        OP_RB
        OP_RR
        OP_RRA
        OP_RRB
        OP_RRR
        OP_COUNT
    }

    t_context *-- t_stack : Stack a and b
    t_context *-- t_config : Configuration
    t_context *-- t_opcount : Operation statistics
    t_context --> t_operation : Recorded operations
    t_config --> t_strategy : Requested strategy
    t_context --> t_strategy : Selected strategy
```

- **`t_stack`:** Array-based stack representation. Stores integer values, the current number of elements, and allocated capacity.
- **`t_config`:** Stores command-line configuration, including benchmark mode and the requested sorting strategy.
- **`t_opcount`:** Tracks the number of executions of each of the eleven stack operations.
- **`t_context`:** Central runtime structure containing both stacks, configuration, operation statistics, recorded operations, disorder metric, and information about the selected sorting method.

### Main Flow

```mermaid
flowchart TD
    A["main.c<br/>argc, argv"] --> B{"argc == 1?"}
    B -- "yes" --> Z["exit 0"]
    B -- "no" --> C["parse_args<br/>flags + integers + duplicates"]

    C -- "failed" --> E["Print Error → stderr<br/>exit 1"]
    C -- "success" --> D{"args.size == 0?"}
    D -- "yes" --> F["free(args.array)<br/>exit 0"]
    D -- "no" --> G["run(args)"]

    G --> H["init_context<br/>initialize context and stacks"]
    H -- "failed" --> I["free(args.array)<br/>Print Error → stderr<br/>exit 1"]
    H -- "success" --> J["free(args.array)"]

    J --> K["calculate_disorder"]
    K --> L["run_sort"]
    L --> M["Sorting algorithms<br/>execute operations via exec()"]
    M --> N{"ctx.ops_error?"}

    N -- "yes" --> O["Print Error → stderr<br/>free_context<br/>exit 1"]
    N -- "no" --> P["print_operations<br/>stdout"]

    P --> Q{"--bench enabled?"}
    Q -- "yes" --> R["print_bench<br/>stderr"]
    Q -- "no" --> S["free_context<br/>exit 0"]
    R --> S
```

### Sorting Strategy

The sorting strategy is selected in `run_sort()` based on the configured strategy.

- **Adaptive mode:** selects a strategy based on the input disorder.
- **Explicit mode:** uses the strategy specified by the user.

```mermaid
flowchart TD
    A["run_sort(ctx)"] --> C["used_strategy = parsed_strategy"]

    C --> D{"Adaptive mode?"}
    D -- "yes" --> E["choose_strategy(ctx)<br/>based on disorder"]
    D -- "no" --> F["Keep explicit strategy"]

    E --> B{"size < 2<br/>or already sorted?"}
    F --> B
    B -- "yes" --> Z["return"]
    B -- "no" --> G{"Selected strategy"}

    G -- "Simple" --> H["sort_simple(ctx)"]
    G -- "Medium" --> I["sort_medium(ctx)"]
    G -- "Complex" --> J["sort_complex(ctx)"]

    H --> K{"size <= SORT_SMALL_MAX?"}
    I --> K
    J --> K

    K -- "yes" --> L["sort_small(ctx)"]
    K -- "no" --> M{"Selected strategy"}

    M -- "Simple" --> N["LIS + Greedy Insertion"]
    M -- "Medium" --> O["Chunk Sort"]
    M -- "Complex" --> P["Binary LSD Radix Sort"]

    L --> Q["return"]
    N --> Q
    O --> Q
    P --> Q
```

#### Adaptive Strategy Selection

The adaptive strategy is selected according to the input disorder:

| Disorder | Strategy |
|----------|----------|
| `< 0.2` | Simple |
| `< 0.5` | Medium |
| `>= 0.5` | Complex |

The thresholds `0.2` and `0.5` are the regime limits set by the subject. Each strategy suits its range:

- **Low disorder (`< 0.2`) – Simple:** nearly sorted input usually has a long increasing subsequence. Those elements stay in A and cost one `ra` each, so only a few elements have to be pushed to B and inserted back.
- **Medium disorder (`0.2` to `< 0.5`) – Medium:** more elements are out of place, so inserting them one by one risks the O(n²) worst case. Chunk Sort limits the rotations and guarantees O(n√n).
- **High disorder (`>= 0.5`) – Complex:** there is little existing order to use. For a given size, Radix Sort performs the same number of operations whatever the order of an unsorted input, which guarantees O(n log n).

### Operation Handling

Stack operations are executed through a centralized `exec(ctx, OP_*)` interface. It performs the requested operation, updates operation statistics, and records the operation when recording is enabled. This keeps stack manipulation, benchmarking, and operation tracking consistent across all sorting strategies.

```mermaid
flowchart TD
    A["exec(ctx, OP)"] --> B["op_record(ctx, OP)"]
    B --> C{"Recording error?"}
    C -- "yes" --> D["Set ops_error<br/>Skip stack operation"]
    C -- "no" --> E["Apply operation to stacks"]
    E --> F["Return"]
    D --> F
```

The `op_record()` function:
- Checks whether operation recording is enabled.
- Validates the operation.
- Grows the operation array when necessary.
- Stores the operation in `ctx->ops`.
- Updates the corresponding operation counter.

If recording fails, `ctx->ops_error` is set and `exec()` skips the stack operation. The error is then handled by `main()` after `run_sort()` returns.

The operation log is printed to stdout only after sorting completes successfully. Benchmark statistics, when enabled, are printed separately to stderr.

## Sorting Algorithms

For inputs up to `SORT_SMALL_MAX` elements, all three strategies delegate sorting to the shared `sort_small()` implementation.


### Small Sort

The maximum number of elements handled by the small sort routine is defined by `SORT_SMALL_MAX` in `push_swap.h`:

```c
# define SORT_SMALL_MAX 5
```

`sort_small()` is a shared sorting routine used by all three strategies for inputs containing up to `SORT_SMALL_MAX` elements.

It uses specialized sorting logic depending on the number of elements:

#### Two Elements

- Compares the top two elements.
- Executes `sa` only if they are in the wrong order.

#### Three Elements

Uses a dedicated `sort_three()` function that handles all possible unsorted permutations with a combination of `sa`, `ra`, and `rra`.

#### Four or Five Elements

Uses a minimum extraction approach:

1. Finds the index of the smallest element in stack A.
2. Moves it to the top using `rotate_to_top()`, which selects the shorter rotation direction.
3. Pushes the minimum to stack B using `pb`.
4. Repeats until only three elements remain in A.
5. Sorts the remaining elements using `sort_three()`.
6. Pushes all elements back from B to A using `pa`.

Since stack B follows the LIFO principle, the extracted minimum elements are pushed back to A in reverse order, placing them correctly above the sorted remaining elements.

#### Algorithm Flow

```mermaid
flowchart TD
    A["sort_small(ctx)"] --> B{"A.size < 2?"}
    B -- "yes" --> Z["return"]
    B -- "no" --> C{"A.size == 2?"}

    C -- "yes" --> D{"A[0] > A[1]?"}
    D -- "yes" --> E["sa"]
    D -- "no" --> Z
    E --> Z

    C -- "no" --> F{"A.size > 3?"}
    F -- "yes" --> G["Find minimum in A"]
    G --> H["rotate_to_top(min_index)"]
    H --> I["pb"]
    I --> F

    F -- "no" --> J["sort_three()"]
    J --> K{"B is not empty?"}
    K -- "yes" --> L["pa"]
    L --> K
    K -- "no" --> Z
```

### Simple Strategy – LIS with Greedy Insertion

The Simple strategy uses the **Longest Increasing Subsequence (LIS)** algorithm combined with a Greedy insertion phase.

The LIS phase identifies the longest increasing subsequence whose elements can remain in stack A while all other elements are moved to stack B.

#### LIS Algorithm

The implementation uses dynamic programming with a time complexity of O(n²).

1. **`lis_lengths()`** – calculates the length of the longest increasing subsequence starting at each element. The calculation proceeds from right to left.
2. **`mark_keep()`** – selects and marks the LIS elements. It uses `find_best()` to find the starting element with the greatest subsequence length, then reconstructs the subsequence by selecting greater elements whose lengths decrease by exactly one.
3. **`strip_to_lis()`** – processes the original elements in their initial order:
   - Elements belonging to the LIS are rotated to the bottom of A using `ra`.
   - All other elements are pushed to B using `pb`.

After this phase, stack A contains the selected increasing subsequence, while stack B contains the remaining elements.

#### LIS Flowchart

```mermaid
flowchart TD
    A["sort_simple(ctx)"] --> B{"Early return?<br/>ops_error, size < 2<br/>or already sorted"}
    B -- "yes" --> Z["return"]
    B -- "no" --> C{"size <= SORT_SMALL_MAX?"}
    C -- "yes" --> D["sort_small(ctx)"]
    D --> Z
    C -- "no" --> E["Allocate len[] and keep[]"]
    E --> F{"Allocation successful?"}
    F -- "no" --> G["Free allocated memory<br/>Set ops_error"]
    G --> Z
    F -- "yes" --> H["lis_lengths()<br/>Calculate LIS lengths"]
    H --> I["mark_keep()<br/>Uses find_best() to select LIS"]
    I --> J["strip_to_lis()"]
    J --> K{"Element belongs to LIS?"}
    K -- "yes" --> L["ra"]
    K -- "no" --> M["pb"]
    L --> N{"All original elements processed?"}
    M --> N
    N -- "no" --> K
    N -- "yes" --> O["Free len[] and keep[]"]
    O --> P{"ops_error?"}
    P -- "yes" --> Z
    P -- "no" --> Q["insert_all(ctx)"]
    Q --> Z
```

#### Greedy Insertion

After the LIS phase, the remaining elements are inserted from stack B back into stack A using a Greedy algorithm.

At each iteration, the algorithm evaluates every element in B and selects the one with the lowest estimated rotation cost.

1. **`target_pos()`** – finds the target position in A for a given value from B. It searches for two consecutive elements satisfying `prev < value < current`. If no such interval exists, the target is the position of the minimum element in A. This preserves the circular ascending order of A.
2. **`rot_steps()`** – calculates the shortest rotation direction for each stack:
   - Positive value: forward rotation (`ra` / `rb`).
   - Negative value: reverse rotation (`rra` / `rrb`).
3. **`combo_cost()`** – calculates the combined rotation cost:
   - Rotations in the same direction can be combined using `rr` or `rrr`. The cost is the maximum of the two rotation distances.
   - Rotations in opposite directions must be performed separately, so their costs are added.
4. **`best_index()`** – evaluates every element in B and selects the one with the lowest combined rotation cost.
5. **`apply_both()`** – performs shared rotations using `rr` or `rrr` whenever both stacks need to rotate in the same direction.
6. **`apply_rest()`** – performs any remaining rotations on A and B independently.
7. **`pa`** – pushes the selected element from B to the top of A.

This process repeats until stack B is empty. Finally, `rotate_to_top()` moves the minimum element to the top of A, completing the sort.

#### Greedy Flowchart

```mermaid id="g5r8x2"
flowchart TD
    A["insert_all(ctx)"] --> B{"B is not empty<br/>and no error?"}
    B -- "yes" --> C["best_index()"]
    C --> D["Evaluate every element in B"]
    D --> E["target_pos()"]
    E --> F["rot_steps() for A and B"]
    F --> G["combo_cost()"]
    G --> H["Select element with lowest cost"]
    H --> I["apply_both()"]
    I --> J["rr / rrr"]
    J --> K["apply_rest()"]
    K --> L["ra / rra / rb / rrb"]
    L --> M["pa"]
    M --> B

    B -- "no" --> N{"ops_error?"}
    N -- "no" --> O["rotate_to_top()<br/>Move minimum to top of A"]
    N -- "yes" --> P["return"]
    O --> P
```

#### Rotation Cost Calculation

The combined rotation cost depends on whether both stacks rotate in the same direction.

| Rotation directions | Operations | Cost |
|---------------------|------------|------|
| Both forward | `rr` + remaining rotations | `max(abs(ta), abs(tb))` |
| Both reverse | `rrr` + remaining rotations | `max(abs(ta), abs(tb))` |
| Opposite directions | Independent rotations | `abs(ta) + abs(tb)` |

The Greedy algorithm minimizes the immediate insertion cost at each iteration. It does not guarantee a globally minimal number of operations for the entire sorting process.

### Medium Strategy – Chunk Sort with Sliding Window

The Medium strategy uses a **Chunk Sort with Sliding Window** algorithm.

Instead of dividing the input into fixed chunks based on its original order, the algorithm maintains a moving rank interval. Elements are progressively distributed from stack A to stack B, then pushed back in descending order.

#### Chunk Distribution – Sliding Window

The chunk size is calculated using the integer square root of the input size:

```c
chunk_size = 3 * isqrt(n) / 2;
```

The result is at least 1.

The distribution phase uses a `pushed` counter to track the number of elements already transferred to B.

For each element at the top of A:

1. If its rank is below `pushed + chunk_size`, it belongs to the current window:
   - `pb` pushes the element to B.
   - If its rank is also below `pushed`, `rb` rotates it towards the bottom of B.
   - The `pushed` counter is incremented.
2. Otherwise, `ra` rotates the element to the bottom of A, allowing the algorithm to examine the next element.

As `pushed` increases, the rank interval moves forward, progressively accepting higher-ranked elements.

Rotating smaller elements towards the bottom of B helps keep larger elements closer to its top, making the extraction phase more efficient.

#### Maximum Extraction

Once A is empty, all elements are stored in B.

The algorithm repeatedly:

1. **`find_max_pos()`** – finds the position of the maximum element in B.
2. **`rotate_b_to_top()`** – moves the maximum to the top of B using the shorter rotation direction:
   - `rb` if the element is closer to the top.
   - `rrb` if it is closer to the bottom.
3. **`pa`** – pushes the maximum from B to the top of A.

Since elements are extracted from B in descending order, stack A becomes sorted in ascending order.

#### Chunk Sort Flowchart

```mermaid id="medchunk"
flowchart TD
    A["sort_medium(ctx)"] --> B{"Early return?<br/>ops_error, size < 2<br/>or already sorted"}
    B -- "yes" --> Z["return"]
    B -- "no" --> C{"size <= SORT_SMALL_MAX?"}
    C -- "yes" --> D["sort_small(ctx)"]
    D --> Z
    C -- "no" --> E["Calculate chunk_size<br/>3 * isqrt(n) / 2"]
    E --> F["pushed = 0"]
    F --> G{"A is not empty<br/>and no error?"}

    G -- "yes" --> H{"rank < pushed + chunk_size?"}
    H -- "yes" --> I["pb"]
    I --> J{"rank < pushed?"}
    J -- "yes" --> K["rb"]
    J -- "no" --> L["pushed++"]
    K --> L
    L --> G
    H -- "no" --> M["ra"]
    M --> G

    G -- "no" --> N{"B is not empty<br/>and no error?"}
    N -- "yes" --> O["find_max_pos()"]
    O --> P["rotate_b_to_top()"]
    P --> Q{"ops_error?"}
    Q -- "yes" --> Z
    Q -- "no" --> R["pa"]
    R --> N

    N -- "no" --> Z
```

### Complex Strategy – Binary LSD Radix Sort

The Complex strategy uses a **Binary Least Significant Digit (LSD) Radix Sort** algorithm.

All input values are normalized to ranks from `0` to `n - 1`. This allows the algorithm to sort the elements by processing their binary representation, one bit at a time.

#### Bit Calculation

**`get_max_bits()`** determines the number of bits required to represent the highest rank (`n - 1`).

The algorithm processes these bits from the least significant bit (LSB) to the most significant bit (MSB).

#### Radix Sorting

**`radix_sort()`** processes the entire stack once for each bit position.

For every bit, the algorithm examines exactly `total` elements:

1. **`radix_check()`** – checks the current bit of the top element in A:
   - If the bit is `1`, `ra` rotates the element to the bottom of A.
   - If the bit is `0`, `pb` pushes the element to B.
2. After all elements have been processed, every element in B is pushed back to A using `pa`.
3. The algorithm moves to the next bit position and repeats the process.

After processing all bits, stack A is sorted in ascending order.

#### Radix Sort Flowchart

```mermaid
flowchart TD
    A["sort_complex(ctx)"] --> B{"Early return?<br/>ops_error, size < 2<br/>or already sorted"}
    B -- "yes" --> Z["return"]
    B -- "no" --> C{"size <= SORT_SMALL_MAX?"}
    C -- "yes" --> D["sort_small(ctx)"]
    D --> Z
    C -- "no" --> E["total = A.size"]
    E --> F["bits = get_max_bits(size)"]
    F --> G["radix_sort(ctx, total, bits)"]

    G --> H["i = 0"]
    H --> I{"i < bits<br/>and no error?"}
    I -- "no" --> Z
    I -- "yes" --> J["j = 0"]
    J --> K{"j < total<br/>and no error?"}
    K -- "yes" --> L["radix_check(ctx, i)"]
    L --> M["j++"]
    M --> K
    K -- "no" --> N{"B not empty<br/>and no error?"}
    N -- "yes" --> O["pa"]
    O --> N
    N -- "no" --> P["i++"]
    P --> I
```
## Complexity

### Simple Sort – LIS + Greedy Insertion

The Simple strategy combines Longest Increasing Subsequence (LIS) with Greedy Insertion. Its PS operation complexity is O(n²) in the worst case.

| Function | PS Complexity | Description |
|----------|--------------|---------|
| `strip_to_lis()` | O(n) | processes each element once, generating one `ra` or `pb` operation per element. | 
| `insert_all()` | O(n²) worst case | inserts all remaining elements from B into A. Each insertion may require up to O(n) rotations, resulting in O(n²) operations overall. |
| `apply_both()` | O(n) | combines rotations of both stacks into `rr` or `rrr`, reducing the number of operations. |
| `apply_rest()` | O(n) | performs the remaining rotations independently on each stack. |
| `sort_simple()` | O(n²) | is dominated by the Greedy Insertion phase, giving it O(n²) worst-case PS operation complexity.

The LIS calculation functions (`lis_lengths()`, `find_best()` and `mark_keep()`) do not generate stack operations and are therefore excluded.

### Medium Sort – Chunk Sort with Sliding Window

The Medium strategy uses a sliding rank window to distribute elements from A to B, then restores them to A by repeatedly extracting the maximum element.

| Function | PS Complexity | Description |
|----------|--------------|---------|
| `push_chunks()` | O(n√n) | distributes elements using `pb`, `ra` and `rb`. Each full pass over A pushes at least `chunk_size` elements (or all that remain), because the window always contains that many elements not pushed yet. With `chunk_size` proportional to √n, there are O(√n) passes of at most n operations each, plus at most one `rb` per element. |
| `rotate_b_to_top()` | O(√n) per call |  moves the maximum element to the top of B using the shorter rotation direction (`rb` or `rrb`). The chunk distribution keeps the maximum within O(√n) positions of either end of B. |
| Maximum extraction phase | O(n√n) | The maximum extraction phase repeatedly finds the maximum, rotates it to the top and pushes it to A using `pa`. Each extraction requires at most O(√n) rotations, resulting in O(n√n) operations overall. |
| `sort_medium()` | O(n√n) | is therefore O(n√n) in terms of PS operations. |

The `find_max_pos()` function performs a linear search but does not generate any stack operations, so its comparisons are not included in this complexity analysis.

### Complex Sort – Binary LSD Radix Sort

The Complex strategy uses Binary Least Significant Digit (LSD) Radix Sort. It processes the normalized ranks one bit at a time, starting with the least significant bit.

| Function | PS Complexity | Description |
|----------|--------------|----------|
| `radix_check()` | O(1) | examines one bit and performs exactly one stack operation: `ra` or `pb`. |
| `radix_sort()` | O(n log n) | processes all `n` elements for each bit. The number of passes is determined by the number of bits required to represent the highest rank, which is O(log n). Each pass also pushes the elements from B back to A. |
| `sort_complex()` | O(n log n) | delegates small inputs to `sort_small()`. For larger inputs, its operation complexity is determined by `radix_sort()`.

The resulting worst-case PS operation complexity is **O(n log n)**.

### Space Complexity

In the push_swap model, all strategies use only stacks A and B, which together always hold exactly `n` elements: **O(n)** space.

The program itself also allocates:

| Memory | Size | Used by |
|--------|------|---------|
| Arrays of A and B | O(n) | all strategies |
| Temporary copy for normalization | O(n) | all strategies, freed before sorting |
| `len[]` and `keep[]` | O(n) | Simple only, freed before the insertion phase |
| Recorded operations (`ctx->ops`) | O(number of operations) | all strategies |

The recorded operations are kept so that nothing is printed if an error occurs. This list grows with the output: O(n²) for Simple, O(n√n) for Medium and O(n log n) for Complex in the worst case.

## Resources & Further Reading

The following resources were used as references for understanding sorting algorithms, algorithm complexity, and development tools:

* Sedgewick, R., *Algorithms in C*, Parts 1–4, 4th edition.

* Knuth, D. E., *The Art of Computer Programming*, Vol. 3: Sorting and Searching.

* Wikipedia:
  * [Selection Sort](https://en.wikipedia.org/wiki/Selection_sort)
  * [Radix Sort](https://en.wikipedia.org/wiki/Radix_sort)
  * [Inversion (discrete mathematics)](https://en.wikipedia.org/wiki/Inversion_(discrete_mathematics))
  * [Big O notation](https://en.wikipedia.org/wiki/Big_O_notation)

* [Valgrind Documentation](https://valgrind.org/docs/manual/manual.html)
* [GNU Make Manual](https://www.gnu.org/software/make/manual/make.html)

## AI Usage

AI tools were used as supplementary learning and development aids throughout the project.

They helped with:
* Understanding sorting algorithms and comparing different approaches.
* Discussing algorithm design, complexity, and optimization strategies.
* Reviewing code, identifying potential edge cases, and investigating bugs.
* Designing test cases and validating expected behavior across different input scenarios.
* Improving project documentation and explaining technical concepts.

All implementation decisions, code modifications, testing, and final verification were performed and reviewed by the project authors.

## Collaboration & Attribution

This engine was architected, implemented, and benchmarked collaboratively by **jenofoma** and **mkohoute**.

| Functional Area | jenofoma | mkohoute |
| :--- | :---: | :---: |
| Architecture & Build System Design | | ✔ |
| Stack Operations | ✔  | ✔ |
| Input Parsing & Syntax Validation | | ✔ |
| Error Lifecycle & Memory Management | ✔ | ✔ |
| Core Functions (Normalization, Disorder) | ✔ | ✔ |
| Benchmark Mode | ✔ | ✔ |
| Small Sort | ✔ | ✔ |
| Simple Sort | ✔ |  |
| Chunk Sort  | | ✔ |
| Binary Radix Sort | ✔ | ✔ |
| Documentation | ✔ | ✔ |
| Checker Bonus | ✔ | ✔ |
| Tests | ✔ | ✔ |
