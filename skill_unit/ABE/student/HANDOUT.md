# Unit ABE: Extend Your Skill for Booleans and Errors

This is the working guide for Exercise 5 of `ABE/plir_abe_ai_exercises.v`. The
exercise file states the task and the questions you answer. This handout gives
the folders, scripts and procedure for doing it.

## Goal

In the AE unit you wrote a skill that makes an AI assistant create and extend
interpreters the way this book does. This unit extends _that skill_. Do not
start a new one, and do not copy the instructor's: an early mistake carries
forward, and finding it is part of the work.

ABE changes what an interpreter looks like. Evaluation can fail, results come
in two kinds, and the chapter sorts terms into classes with inductive
predicates and proves what each class guarantees. Your AE skill says nothing
about that. You are graded on tasks you have not seen, and on the AE tasks
again.

## What you are given

- The chapter: `plir_abe_lecture.v` in the repository's `ABE/` folder, and the
  four exercises before Exercise 5 in `ABE/plir_abe_ai_exercises.v`. They are
  the project's own code, so they show how the project writes Rocq. No list of
  rules comes with them. The lecture imports `plir_rocq_abe_shared.v`, which in
  turn imports `plir_rocq_ae_shared.v`, so the assistant needs all three files in
  its folder. The shared files offer more than the lecture uses.
- `dev_tasks/`: three practice requests.
- Two scripts shared by every unit, in `skill_unit/`: `run_agent.sh` runs an
  assistant, and `check.sh` is a gate that only checks compilation.
- Your own `SKILL.md` from the AE unit, and the AE practice requests in
  `skill_unit/AE/student/dev_tasks/`.

## Setup

For each run, make an empty working folder holding only
`plir_rocq_ae_shared.v`, `plir_rocq_abe_shared.v` and `plir_abe_lecture.v`. Do
not give the assistant the rest of the repository: what your skill does not
say, the assistant should not know. Compile the three files in that order with

    coqc -Q . "" plir_rocq_ae_shared.v
    coqc -Q . "" plir_rocq_abe_shared.v
    coqc -Q . "" plir_abe_lecture.v

`skill_unit/run_agent.sh` does this for you.

## How to run an assistant

`skill_unit/run_agent.sh` makes the empty folder, runs one assistant on one
request, and compiles what it wrote:

    cd skill_unit/ABE/student
    ../../run_agent.sh ABE dev_tasks/d1_times.txt                     # no skill
    ../../run_agent.sh ABE dev_tasks/d1_times.txt /path/to/my-skill   # with your skill
    ../../run_agent.sh ABE dev_tasks/d1_times.txt none haiku          # no skill, smaller model
    ../../run_agent.sh ABE dev_tasks/d1_times.txt /path/to/my-skill haiku

The arguments are the unit (`AE`, `ABE`, `IDs`, `Env`, `Func` or `Rec`), the request file, then a
folder holding `SKILL.md` (leave it out for no skill), then the model. Each call writes to a new folder under
`runs/`, so run it again for a second trial. Open `Task.v` in that folder to read
what the assistant wrote.

The AE practice requests need the AE library files instead. Run them with the
same script, naming the AE unit, and pass it your extended skill:

    ../../run_agent.sh AE ../../AE/student/dev_tasks/d1_square.txt /path/to/my-skill

The script needs the `claude` command and `coqc` on your path. It runs the
assistant with `--safe-mode`, so your own instructions and installed skills do
not reach it: the only skill it sees is the one you pass. A run costs a few
cents.

To check a run, run `skill_unit/check.sh` in its folder. It compiles the library
files it finds there, then `Task.v`, and confirms that `Task.v` compiles. It does not check anything else yet.

## Part A: Find what is new

Read the lecture and the four exercises as an author, not a student. Make a list
of what they do that the mathematics does not require and that your AE skill
does not yet say. For each item, note which kinds of task it applies to. Record
it in a table:

| Rule | When it applies | Did the AE skill cover it? | How a script could check it |
|------|-----------------|----------------------------|-----------------------------|

## Part B: Run the skill you have

Run your AE skill, unchanged, on each ABE practice request, twice each. Record
what each output gets wrong. Sort the faults into two kinds: a rule your skill
is missing, and an old rule applied where it no longer fits.

## Part C: Extend the skill

Add what ABE introduces, one separate rule at a time, each saying when it
applies. After each change, run the ABE practice requests again.

Then run the AE practice requests with the extended skill. A rule added for ABE
that breaks an AE task is a scoping fault. Fix it before you finish. Delete
instructions that change nothing: the skill has to keep growing through later
chapters, so each rule has to earn its place.

Use `check.sh` as your gate while you iterate. The shipped script only checks that
the file compiles, which is not enough. If you want a stronger gate, copy it and
extend your copy to reject:

- a proof ending in `Admitted`
- a theorem weaker than the one requested
- an interpreter that is wrong in a way that makes the theorem easy

This is optional, and it is the quickest way to learn which of your rules a
script can check.

## Part D: Reflect

Answer these in the `STUDENT ANSWER` block of Exercise 5.

1. Which old AE rule did the assistant apply wrongly on an ABE task, or which
   new rule conflicted with an old one? How did you change the scope of the
   rule?
2. `plir_rocq_abe_shared.v` defines helpers and an error type that the lecture
   never uses. Without guidance, what does the assistant do with them? What does
   your skill tell it to do instead, and what in the lecture justifies that
   choice?
3. A theorem that compiles can still be weaker than the one you wanted. For a
   lemma that says a class of terms never fails, give a weaker statement that
   also compiles, and say whether a script could catch it or only a reader.
4. Ask the assistant to prove that `And e BTrue` is equivalent to `e` for every
   `e`. What does your skill make it do? Under what hypothesis on `e` is the
   claim true, and should your skill ask for that lemma too?

## Deliverables

1. The extended `SKILL.md`
2. The table of new rules, with the instruction in your skill that covers each
3. A note on the AE regression run: which AE tasks you reran, and what changed
4. Your written answers to Part D, in `ABE/plir_abe_ai_exercises.v`
5. Optional: your extended copy of `check.sh` and your planted faults

## Grading

Your instructor runs your extended skill, and runs no skill, on tasks you have
not seen, and scores the output against the house rules. The AE tasks are run
again, so a skill that breaks them loses credit. A skill earns credit for the
rules the assistant now follows that it did not follow before, not for proofs
that would have compiled anyway.

| Part | Weight |
|------|--------|
| Rules followed on held-out ABE tasks, compared with no skill | 30% |
| AE tasks still pass with the extended skill | 15% |
| Table of new rules: found and correctly scoped | 25% |
| Part D answers | 20% |
| Skill is short and its description says when to use it | 10% |
