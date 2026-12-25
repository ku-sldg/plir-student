# Unit AE: Teach Your Assistant to Write Interpreters

This is the working guide for Exercise 5 of `AE/plir_ae_ai_exercises.v`. The
exercise file states the task and the questions you answer. This handout gives
the folders, scripts and procedure for doing it.

## Goal

An AI assistant already knows Rocq. It can add a constructor to a language and
prove a lemma about it. What it cannot know is how _this_ project wants that
done: how a file is laid out, named and documented. Write a _skill_ that tells
it, so that it creates and extends interpreters the way this book does. You are
graded on tasks you have not seen.

A skill is a file named `SKILL.md`: a name, a description that says when to use
it, and instructions. It is a specification, and you find out whether it is
right by testing it.

This is the first of a series. The skill you write here is your own, and the
AI-assisted exercises of each later chapter extend it with what that chapter
adds. Write it so it can grow: keep it short, and keep each rule separate from
the others.

## What you are given

- The chapter: `plir_ae_lecture.v` in the repository's `AE/` folder, and the
  four exercises before Exercise 5 in `AE/plir_ae_ai_exercises.v`. They are the
  project's own code, so they show how the project writes Rocq. No list of rules
  comes with them. The lecture imports `plir_rocq_ae_shared.v`, which the
  assistant needs in its folder, but the lecture does not teach anything from
  it.
- `dev_tasks/`: three practice requests.
- `starter/`: a thin `SKILL.md`. Two scripts shared by every unit sit in
  `skill_unit/`: `run_agent.sh` runs an assistant, and `check.sh` is a gate that
  only checks compilation.

## Setup

For each run, make an empty working folder holding only
`plir_rocq_ae_shared.v` and `plir_ae_lecture.v`. Do not give the assistant the
rest of the repository: what your skill does not say, the assistant should not
know. Compile the two files with

    coqc -Q . "" plir_rocq_ae_shared.v
    coqc -Q . "" plir_ae_lecture.v

`skill_unit/run_agent.sh` does this for you.

## How to run an assistant

`skill_unit/run_agent.sh` makes the empty folder, runs one assistant on one
request, and compiles what it wrote:

    cd skill_unit/AE/student
    ../../run_agent.sh AE dev_tasks/d1_square.txt                  # no skill
    ../../run_agent.sh AE dev_tasks/d1_square.txt starter          # with starter/SKILL.md
    ../../run_agent.sh AE dev_tasks/d1_square.txt none haiku       # no skill, smaller model
    ../../run_agent.sh AE dev_tasks/d1_square.txt starter haiku    # skill, smaller model

The arguments are the unit (`AE`, `ABE`, `IDs`, `Env`, `Func` or `Rec`), the request file, then a
folder holding `SKILL.md` (leave it out for no skill), then the model. Each call writes to a new folder under
`runs/`, so run it again for a second trial. Open `Task.v` in that folder to read
what the assistant wrote.

The script needs the `claude` command and `coqc` on your path. It runs the
assistant with `--safe-mode`, so your own instructions and installed skills do
not reach it: the only skill it sees is the one you pass. A run costs a few
cents.

To check a run, run `skill_unit/check.sh` in its folder. It compiles the library
files it finds there, then `Task.v`, and confirms that `Task.v` compiles. It does not check anything else yet.

## Part A: Find the rules

Read the lecture and the four exercises as an author, not a student. Make a list
of the rules they follow that the mathematics does not require, such as how a
file is laid out, named or documented. For each rule, note which kinds of task it
applies to.

Then run an assistant with no skill on each practice request, twice each, and
compare its files with your list. Record the result in a table:

| Rule | When it applies | Followed without a skill? | How a script could check it |
|------|-----------------|---------------------------|-----------------------------|

## Part B: Write version 0 of the skill

Edit `starter/SKILL.md`. It needs three parts:

1. _Create_: given a grammar, produce the `Inductive` type, an interpreter and
   the notation.
2. _Extend_: given an existing language and a new construct, change the type,
   the interpreter and the proofs without breaking the lemmas already there.
3. _Verify_: compile the file, confirm no `Admitted` remains, and confirm the
   `Example`s compute.

Spend your words on what the assistant gets wrong. Say _when_ each rule applies,
because a rule applied to the wrong task is also a fault.

## Part C: Iterate on failures

Run the skill, unchanged, on the practice requests. Record what each output gets
wrong. Edit the skill to fix one failure, then run again. Writing the skill once
does not count: the work is in the loop. Delete instructions that change nothing.

Use `check.sh` as your gate while you iterate. The shipped script only checks that
the file compiles, which is not enough. If you want a stronger gate, copy it and
extend your copy to reject:

- a proof ending in `Admitted`
- a theorem weaker than the one requested
- an interpreter that is wrong in a way that makes the theorem easy

Plant a file that breaks each rule and confirm the gate rejects it. This is
optional, and it is the quickest way to learn which of your rules a script can
check. Part D asks you.

## Part D: Reflect

Answer these in the `STUDENT ANSWER` block of Exercise 5.

1. Which rule did the assistant miss without being told? Could it have seen that
   rule in the chapter? What would it have had to notice?
2. A proof that compiles can still come from a wrong interpreter or a weaker
   theorem than the one you asked for. Give one example for each, and say which
   of your rules a script can check and which need a reader.
3. When your skill calls a rule optional, what does the assistant do with it?
   Test this and report what you saw.
4. Ask the assistant to prove a claim that is false in `nat`, like Exercise 3's
   third claim. What should your skill say it does instead of forcing a proof?

## Deliverables

1. `SKILL.md`
2. The rule table, with the instruction in your skill that covers each rule
3. Your written answers to Part D, in `AE/plir_ae_ai_exercises.v`
4. Optional: your extended copy of `check.sh` and your planted faults

## Grading

Your instructor runs your skill, and runs no skill, on tasks you have not seen,
and scores the output against the house rules. A skill earns credit for the
rules the assistant now follows that it did not follow before, not for proofs that
would have compiled anyway.

| Part | Weight |
|------|--------|
| Rules followed on held-out tasks, compared with no skill | 40% |
| Rule table: rules found and correctly scoped | 25% |
| Part D answers | 25% |
| Skill is short and its description says when to use it | 10% |
