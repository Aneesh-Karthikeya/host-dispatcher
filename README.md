# HOST Dispatcher with Resource Management

Operating Systems course project (B.Tech CSE, SRM University AP, November 2026).
I built the I/O resource management module (`resources.h`, `resources.c`).

A C simulation of a four-level priority process dispatcher (HOST) with memory
and I/O resource management. It runs on Linux.

## Folder layout

```
host-dispatcher/
├── Makefile
├── README.md
├── data/
│   └── dispatchlist.txt     sample job list
├── include/                 header files (.h)
├── src/                     source files (.c)
├── tests/                   standalone test for each module
├── build/                   object files   (created by make, not submitted)
└── bin/                     executables    (created by make, not submitted)
```

## Requirements
- Linux / Ubuntu (uses POSIX signals and `fork`/`exec`)
- GCC and GNU Make

## Build and run

| Command      | What it does |
|--------------|--------------|
| `make`       | Builds `bin/host_dispatcher` and `bin/process_runner` |
| `make run`   | Runs the sample job list in real time (1 simulated second per real second) |
| `make fast`  | Same run without the 1-second delay (for quick debugging only) |
| `make test`  | Builds and runs every module test |
| `make clean` | Deletes `build/` and `bin/` |

To run with a different job list:
```bash
./bin/host_dispatcher path/to/list.txt ./bin/process_runner [--fast]
```
With no arguments it uses `data/dispatchlist.txt` and `./bin/process_runner`.

### Dispatch list format
One job per line:
```
<arrival time>, <priority>, <CPU time>, <memory MB>, <printers>, <scanners>, <modems>, <CDs>
```
Priority 0 is real-time; 1–3 are the user feedback levels.

## Modules

| Module | Files |
|--------|-------|
| Process structure, queues, dispatch-list reader | `include/process.h`, `include/queue.h`, `src/queue.c`, `data/dispatchlist.txt`, `tests/test_queue.c` |
| Memory management | `include/memory.h`, `src/memory.c`, `tests/test_memory.c` |
| I/O resource management | `include/resources.h`, `src/resources.c`, `tests/test_resources.c` |
| Scheduler and child process | `include/scheduler.h`, `src/scheduler.c`, `src/process_runner.c`, `tests/test_scheduler.c` |
| Dispatcher and integration | `include/dispatcher.h`, `src/dispatcher.c`, `src/main.c`, `Makefile` |

## Configuration
- Total memory: 1024 MB (set in `src/main.c`)
- I/O devices: 2 printers, 1 scanner, 1 modem, 2 CD drives (set in `include/resources.h`)
- Priority 0 = real-time; priorities 1–3 = three user feedback queues
- User jobs are admitted in FIFO order from the user job queue

## How it behaves
- Real-time jobs skip memory and I/O allocation, as the assignment says allocation is only for user processes.
- A user job is admitted only when both its memory and all its I/O devices are free; I/O is allocated all-or-nothing.
- Memory is tracked by the job's logical ID (`Process.id`), not its Linux PID.
- Memory and devices are released only when a user process terminates.
- The child worker (`process_runner`) waits forever; the dispatcher controls it with signals (`SIGTSTP`, `SIGCONT`, `SIGINT`).

## Known limitations
1. Device totals are hardcoded in `include/resources.h`.
2. Memory is modelled as total capacity, not contiguous blocks, so there is no fragmentation.
3. The resource module does not keep per-process ownership records; the dispatcher uses `Process.resourcesHeld` so `rsrcFree` is called once per admitted process.
4. Processes are suspended with `SIGTSTP`. If the child has not stopped after about 200 ms (this can happen in some non-interactive shells), the scheduler falls back to `SIGSTOP` so the dispatcher never hangs.
5. The exact trace depends on scheduler timing and device totals.
