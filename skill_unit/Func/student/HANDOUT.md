# Unit Func: Extend Your Skill for Functions

This is the working guide for Exercise 5 of `Func/plir_func_ai_exercises.v`. The
exercise file states the task and the questions you answer. This handout gives
the folders, scripts and procedure for doing it.

## Goal

In the earlier units you wrote a skill that makes an AI assistant create and
extend interpreters the way this book does, and the ABE, IDs and Env units
extended it. This unit extends _that skill_ again. Do not start a new one, and do
not copy the instructor's: an early mistake carries forward, and finding it is
part of the work.

Func adds functions. A function value must remember the bindings that were in
force where it was written, so a value is now a _closure_, and a call runs the
closure's body in the closure's own bindings. That body is not a subterm of the
call, so the interpreter is not structural any more: it takes a _fuel_ again,
which the Env unit had taught the assistant to leave out. A skill that still says
"no fuel" will now be wrong for a language with functions, and a skill that
always says "use fuel" will be wrong for the Env tasks. Your skill has to say
when each design applies. You are graded on tasks you have not seen, and on the
earlier units' tasks again.

## What you are given

- The chapter: `plir_func_lecture.v` in the repository's `Func/` folder, and the
  four exercises before Exercise 5 in `Func/plir_func_ai_exercises.v`.
  They are the project's own code, so they show how the project writes Rocq. No
  list of rules comes with them. The lecture imports `plir_rocq_func_shared.v`,
  which re-exports `plir_rocq_ids_shared.v`, which imports
  `plir_rocq_ae_shared.v`, so the assistant needs all four files in its folder.
  The chapter has several interpreters, not one: a substitution interpreter, a
  closure interpreter, a dynamically scoped one and a lazy one.
- `dev_tasks/`: three practice requests.
- Two scripts shared by every unit, in `skill_unit/`: `run_agent.sh` runs an
  assistant, and `check.sh` is a gate that only checks compilation.
- Your own `SKILL.md` from the Env unit, and the earlier practice requests in
  `skill_unit/AE/student/dev_tasks/`, `skill_unit/ABE/student/dev_tasks/`,
  `skill_unit/IDs/student/dev_tasks/` and `skill_unit/Env/student/dev_tasks/`.

## Setup

For each run, make an empty working folder holding only
`plir_rocq_ae_shared.v`, `plir_rocq_ids_shared.v`, `plir_rocq_func_shared.v` and
`plir_func_lecture.v`. Do not give the assistant the rest of the repository: what
your skill does not say, the assistant should not know. Compile the four files in
that order with

    coqc -Q . "" plir_rocq_ae_shared.v
    coqc -Q . "" plir_rocq_ids_shared.v
    coqc -Q . "" plir_rocq_func_shared.v
    coqc -Q . "" plir_func_lecture.v

`skill_unit/run_agent.sh` does this for you.

## How to run an assistant

`skill_unit/run_agent.sh` makes the empty folder, runs one assistant on one
request, and compiles what it wrote:

    cd skill_unit/Func/student
    ../../run_agent.sh Func dev_tasks/d1_times_clo.txt                     # no skill
    ../../run_agent.sh Func dev_tasks/d1_times_clo.txt /path/to/my-skill   # with your skill
    ../../run_agent.sh Func dev_tasks/d1_times_clo.txt none haiku          # no skill, smaller model
    ../../run_agent.sh Func dev_tasks/d1_times_clo.txt /path/to/my-skill haiku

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
rules it replaces or narrows. Record it in a table:

| Rule | When it applies | Did the earlier skill cover it? | How a script could check it |
|------|-----------------|---------------------------------|-----------------------------|

## Part B: Run the skill you have

Run your skill from the Env unit, unchanged, on each Func practice request, twice
each. Record what each output gets wrong. Sort the faults into two kinds: a rule
your skill is missing, and an old rule applied where it no longer fits.

## Part C: Extend the skill

Add what Func introduces, one separate rule at a time, each saying when it
applies. After each change, run the Func practice requests again.

Then run the AE, ABE, IDs and Env practice requests with the extended skill. A
rule added for Func that breaks an earlier task is a scoping fault. Fix it before
you finish. An Env task still needs an interpreter with no fuel, so the new rule
cannot simply replace the old one. Delete instructions that change nothing: the
skill has to keep growing through later chapters, so each rule has to earn its
place.

Use `check.sh` as your gate while you iterate. The shipped script only checks
that the file compiles, which is not enough. If you want a stronger gate, copy it
and extend your copy to reject:

- a proof ending in `Admitted`
- a theorem weaker than the one requested
- an interpreter that is wrong in a way that makes the theorem easy

This is optional, and it is the quickest way to learn which of your rules a
script can check.

## Part D: Reflect

Answer these in the `STUDENT ANSWER` block of Exercise 5.

1. Which old rule did the assistant apply wrongly on a Func task, or which new
   rule conflicted with an old one? How did you change the scope of the rule?
2. A function body can run in the closure's bindings or in the caller's. Asked for
   an interpreter with functions, what does the assistant do without guidance?
   What does your skill tell it to do, and what in the lecture justifies that
   choice? Which example would catch the wrong choice?
3. A theorem that compiles can still be weaker than the one you wanted. For fuel
   monotonicity of an interpreter you asked for, give a weaker statement that also
   compiles, and say whether a script could catch it or only a reader.
4. Ask the assistant to prove that one more unit of fuel never changes the answer,
   for every fuel, environment and term: `evalM (S f) env e = evalM f env e`. What
   does your skill make it do? Under what hypothesis is the claim true, and should
   your skill ask for that lemma too?

## Deliverables

1. The extended `SKILL.md`
2. The table of new rules, with the instruction in your skill that covers each
3. A note on the AE, ABE, IDs and Env regression run: which tasks you reran, and
   what changed
4. Your written answers to Part D, in `Func/plir_func_ai_exercises.v`
5. Optional: your extended copy of `check.sh` and your planted faults

## Grading

Your instructor runs your extended skill, and runs no skill, on tasks you have not
seen, and scores the output against the house rules. The AE, ABE, IDs and Env
tasks are run again, so a skill that breaks them loses credit. A skill earns
credit for the rules the assistant now follows that it did not follow before, not
for proofs that would have compiled anyway.

| Part | Weight |
|------|--------|
| Rules followed on held-out Func tasks, compared with no skill | 30% |
| AE, ABE, IDs and Env tasks still pass with the extended skill | 15% |
| Table of new rules: found and correctly scoped | 25% |
| Part D answers | 20% |
| Skill is short and its description says when to use it | 10% |
