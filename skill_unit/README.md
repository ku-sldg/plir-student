# The skill-unit scripts

Two scripts in this folder serve every unit (AE, ABE, IDs, Env, Func and Rec):

- `run_agent.sh` runs an AI assistant on one request, in a fresh folder, and
  compiles what it wrote.
- `check.sh` checks one of those runs.

Each unit's `student/HANDOUT.md` says when to use them. This file says how.

## Before you start

- `claude` (Claude Code) and `coqc` (Rocq) must be on your path.
- A run of `run_agent.sh` costs a few cents.
- Run the scripts from the repository checkout, or from the unpacked
  `plir_skill_units.tar.gz` download from the course site. `run_agent.sh` reads the
  library files from the chapter folders (`AE/`, `ABE/`, `IDs/`, `Env/`, `Func/`, `Rec/`) next to
  this folder.

## `run_agent.sh`

    run_agent.sh CHAPTER REQUEST [SKILL_DIR] [MODEL]

| Argument | Meaning |
|----------|---------|
| `CHAPTER` | The unit: `AE`, `ABE`, `IDs`, `Env`, `Func` or `Rec`. It decides which library files the assistant gets. |
| `REQUEST` | A request file, such as `dev_tasks/d1_times_bind.txt`. |
| `SKILL_DIR` | A folder holding `SKILL.md`. Leave it out, or pass `none`, to run with no skill. |
| `MODEL` | `sonnet` (the default), `haiku` or `opus`. |

Run it from a unit's `student/` folder:

    cd skill_unit/IDs/student
    ../../run_agent.sh IDs dev_tasks/d1_times_bind.txt                    # no skill
    ../../run_agent.sh IDs dev_tasks/d1_times_bind.txt /path/to/my-skill  # with your skill
    ../../run_agent.sh IDs dev_tasks/d1_times_bind.txt none haiku         # no skill, smaller model
    ../../run_agent.sh IDs dev_tasks/d1_times_bind.txt /path/to/my-skill haiku

In the AE unit the starter skill is `starter`:

    cd skill_unit/AE/student
    ../../run_agent.sh AE dev_tasks/d1_square.txt starter

To run an earlier unit's practice request with your extended skill, name that
unit and point at its request file:

    cd skill_unit/IDs/student
    ../../run_agent.sh AE ../../AE/student/dev_tasks/d1_square.txt /path/to/my-skill

### What it does

1. Makes a new folder `runs/<request>.<skill|noskill>.<model>.<time>/` under the
   current directory. Each call gets its own folder, so a second trial never sees
   the first one's work.
2. Copies the chapter's library files into it and compiles them, in dependency
   order.
3. Runs the assistant in that folder with `--safe-mode`, which turns off
   `CLAUDE.md`, skills, plugins, hooks and MCP servers. The only instructions the
   assistant sees are the request and the `SKILL.md` you pass.
4. Compiles the `Task.v` the assistant wrote, and prints `Task.v compiles` or
   `no Task.v was written`.

Open `Task.v` in the run folder to read what the assistant wrote.

### Which library files each chapter loads

A `case` statement near the top of the script lists them, in compile order:

| Chapter | Files |
|---------|-------|
| AE | AE shared, AE lecture |
| ABE | AE shared, ABE shared, ABE lecture |
| IDs | AE shared, IDs shared, IDs lecture |
| Env | AE shared, IDs shared, IDs lecture, Env shared, Env lecture |
| Func | AE shared, IDs shared, Func shared, Func lecture |
| Rec | AE shared, IDs shared, Func shared, Rec shared, Rec lecture |

The paths are relative to a root folder. It defaults to the top of the
repository, the folder above `skill_unit/`. Set `PLIR_DIR` to a folder holding
`AE/`, `ABE/`, `IDs/`, `Env/`, `Func/` and `Rec/` to use another copy:

    PLIR_DIR=/path/to/plir ../../run_agent.sh IDs dev_tasks/d1_times_bind.txt

An unknown chapter exits with a usage message. To add a unit, add one line to the
`case` statement, listing the files that unit's lecture imports in order.

## `check.sh`

    check.sh

Run it in a run folder, with no arguments:

    cd skill_unit/IDs/student/runs/d1_times_bind.skill.sonnet.101530
    ../../../../check.sh

It compiles whichever library files are in the folder, in dependency order (AE,
ABE, IDs, Env, Func, Rec), skipping any the folder does not hold, and then compiles
`Task.v`. It prints `compiles` on success and exits non-zero on the first error.

It only checks that `Task.v` compiles. The `TODO` comments at the end of the
script mark what it does not check: unfinished proofs and new assumptions,
whether each theorem has the requested statement, and whether the interpreter
computes the right answers. To write a stronger gate, copy `check.sh`, keep the
library loop, and extend your copy. Do not edit the shared one.

## Common problems

- `unknown chapter`: the first argument must be exactly `AE`, `ABE`, `IDs`,
  `Env`, `Func` or `Rec`.
- `No such file or directory` for the request: the request path is relative to
  your current directory, not to the script.
- `command not found: claude` or `coqc`: install it, or add it to your path.
- A library file fails to compile: the chapter folders must be intact and
  buildable; run `make` in the repository first.
