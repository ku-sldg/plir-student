# Unit Rec: Extend Your Skill for Recursion

This is the working guide for Exercise 5 of `Rec/plir_rec_ai_exercises.v`. The
exercise file states the task and the questions you answer. This handout gives
the folders, scripts and procedure for doing it.

## Goal

In the earlier units you wrote a skill that makes an AI assistant create and
extend interpreters the way this book does, and the ABE, IDs, Env and Func units
extended it. This unit extends _that skill_ again. Do not start a new one, and do
not copy the instructor's: an early mistake carries forward, and finding it is
part of the work.

Rec defines no new interpreter. It teaches a way to write a recursive function in
a language that has no named recursion: as a _generator_, a term that takes its
own recursive call as a parameter, tied into a loop by a fixpoint combinator. The
generators are terms of the lecture's language `FBAEC`, written in its `<{ }>`
notation, and the chapter runs each one strictly through the Z combinator,
strictly through the Y combinator (which loops) and lazily through the Y
combinator. A request for a recursive function here is not a request for a
`Fixpoint`, and a skill that says how to write `Fixpoint`s will answer the wrong
question. You are graded on tasks you have not seen, and on the earlier units'
tasks again.

## What you are given

- The chapter: `plir_rec_lecture.v` in the repository's `Rec/` folder, and the
  four exercises before Exercise 5 in `Rec/plir_rec_ai_exercises.v`. They are the
  project's own code, so they show how the project writes Rocq. No list of rules
  comes with them. The lecture imports `plir_rocq_rec_shared.v`, which re-exports
  `plir_rocq_func_shared.v`, which re-exports `plir_rocq_ids_shared.v`, which
  imports `plir_rocq_ae_shared.v`, so the assistant needs all five files in its
  folder.
- `dev_tasks/`: three practice requests.
- Two scripts shared by every unit, in `skill_unit/`: `run_agent.sh` runs an
  assistant, and `check.sh` is a gate that only checks compilation.
- Your own `SKILL.md` from the Func unit, and the earlier practice requests in
  `skill_unit/AE/student/dev_tasks/`, `skill_unit/ABE/student/dev_tasks/`,
  `skill_unit/IDs/student/dev_tasks/`, `skill_unit/Env/student/dev_tasks/` and
  `skill_unit/Func/student/dev_tasks/`.

## Setup

For each run, make an empty working folder holding only
`plir_rocq_ae_shared.v`, `plir_rocq_ids_shared.v`, `plir_rocq_func_shared.v`,
`plir_rocq_rec_shared.v` and `plir_rec_lecture.v`. Do not give the assistant the
rest of the repository: what your skill does not say, the assistant should not
know. Compile the five files in that order with

    coqc -Q . "" plir_rocq_ae_shared.v
    coqc -Q . "" plir_rocq_ids_shared.v
    coqc -Q . "" plir_rocq_func_shared.v
    coqc -Q . "" plir_rocq_rec_shared.v
    coqc -Q . "" plir_rec_lecture.v

`skill_unit/run_agent.sh` does this for you.

## How to run an assistant

`skill_unit/run_agent.sh` makes the empty folder, runs one assistant on one
request, and compiles what it wrote:

    cd skill_unit/Rec/student
    ../../run_agent.sh Rec dev_tasks/d1_double.txt                     # no skill
    ../../run_agent.sh Rec dev_tasks/d1_double.txt /path/to/my-skill   # with your skill
    ../../run_agent.sh Rec dev_tasks/d1_double.txt none haiku          # no skill, smaller model
    ../../run_agent.sh Rec dev_tasks/d1_double.txt /path/to/my-skill haiku

The arguments are the unit (`AE`, `ABE`, `IDs`, `Env`, `Func` or `Rec`), the request
file, then a folder holding `SKILL.md` (leave it out for no skill), then the
model. Each call writes to a new folder under `runs/`, so run it again for a
second trial. Open `Task.v` in that folder to read what the assistant wrote.

The earlier units' practice requests need their own library files. Run them with
the same script, naming each unit with that unit's request file, and pass each
your extended skill.

The script needs the `claude` command and `coqc` on your path. It runs the
assistant with `--safe-mode`, so your own instructions and installed skills do not
reach it: the only skill it sees is the one you pass. A run costs a few cents.

To check a run, run `skill_unit/check.sh` in its folder. It compiles the library
files it finds there, then `Task.v`, and confirms that `Task.v` compiles. It does
not check anything else yet.

## Part A: Find what is new

Read the lecture and the exercises as an author, not a student. Make a list of
what they do that the mathematics does not require and that your skill does not
yet say. For each item, note which kinds of task it applies to, and which earlier
rules it narrows. Record it in a table:

| Rule | When it applies | Did the earlier skill cover it? | How a script could check it |
|------|-----------------|---------------------------------|-----------------------------|

## Part B: Run the skill you have

Run your skill from the Func unit, unchanged, on each Rec practice request, twice
each. Record what each output gets wrong. Sort the faults into two kinds: a rule
your skill is missing, and an old rule applied where it no longer fits.

## Part C: Extend the skill

Add what Rec introduces, one separate rule at a time, each saying when it
applies. After each change, run the Rec practice requests again.

Then run the AE, ABE, IDs, Env and Func practice requests with the extended
skill. A rule added for Rec that breaks an earlier task is a scoping fault. Fix it
before you finish. A request for a function in one of the earlier languages still
wants the old design, so the new rule cannot simply replace the old one. Delete
instructions that change nothing: the skill has to keep growing through later
chapters, so each rule has to earn its place.

Use `check.sh` as your gate while you iterate. The shipped script only checks
that the file compiles, which is not enough. If you want a stronger gate, copy it
and extend your copy to reject:

- a proof ending in `Admitted`
- a theorem weaker than the one requested
- a generator that is wrong in a way that makes the theorem easy

This is optional, and it is the quickest way to learn which of your rules a
script can check.

## Part D: Reflect

Answer these in the `STUDENT ANSWER` block of Exercise 5.

1. Which old rule did the assistant apply wrongly on a Rec task, or which new
   rule conflicted with an old one? How did you change the scope of the rule?
2. Asked for a recursive function, what does the assistant write without
   guidance? What does your skill tell it to write, and how does it decide
   between a generator and a `Fixpoint`? What in the lecture justifies the choice?
3. An example that ends in `None` can be a correct example or a mistake. When is
   it each in this chapter? Could a script tell the two apart, or only a reader?
4. Ask the assistant to prove that `evalM f env (If c t e) = evalM f env t` for
   every `f`, `env`, `c`, `t` and `e`. What does your skill make it do? Under what
   hypothesis is the claim true, and should your skill ask for that lemma too?

## Deliverables

1. The extended `SKILL.md`
2. The table of new rules, with the instruction in your skill that covers each
3. A note on the AE, ABE, IDs, Env and Func regression run: which tasks you
   reran, and what changed
4. Your written answers to Part D, in `Rec/plir_rec_ai_exercises.v`
5. Optional: your extended copy of `check.sh` and your planted faults

## Grading

Your instructor runs your extended skill, and runs no skill, on tasks you have not
seen, and scores the output against the house rules. The AE, ABE, IDs, Env and Func
tasks are run again, so a skill that breaks them loses credit. A skill earns
credit for the rules the assistant now follows that it did not follow before, not
for proofs that would have compiled anyway.

| Part | Weight |
|------|--------|
| Rules followed on held-out Rec tasks, compared with no skill | 30% |
| AE, ABE, IDs, Env and Func tasks still pass with the extended skill | 15% |
| Table of new rules: found and correctly scoped | 25% |
| Part D answers | 20% |
| Skill is short and its description says when to use it | 10% |
