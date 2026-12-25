# Unit Env: Extend Your Skill for Environments

This is the working guide for Exercise 5 of `Env/plir_env_ai_exercises.v`. The
exercise file states the task and the questions you answer. This handout gives
the folders, scripts and procedure for doing it.

## Goal

In the earlier units you wrote a skill that makes an AI assistant create and
extend interpreters the way this book does, and the ABE and IDs units extended
it. This unit extends _that skill_ again. Do not start a new one, and do not
copy the instructor's: an early mistake carries forward, and finding it is part
of the work.

Env keeps the language of the IDs chapter and changes how it is evaluated. The
interpreter no longer substitutes. It carries an environment, a list of
bindings, as an extra parameter and looks identifiers up in it. That makes it an
ordinary structural recursion, so the fuel that the IDs unit taught is not
needed, and a skill that still says "use fuel and substitution" will now be
wrong. Your skill has to say when each design applies. You are graded on tasks
you have not seen, and on the earlier units' tasks again.

## What you are given

- The chapter: `plir_env_lecture.v` in the repository's `Env/` folder, and the
  four exercises before Exercise 5 in `Env/plir_env_ai_exercises.v`. They are the
  project's own code, so they show how the project writes Rocq. No list of rules
  comes with them. The lecture imports `plir_rocq_env_shared.v`, which
  re-exports `plir_ids_lecture.v`, which imports `plir_rocq_ids_shared.v`, which
  imports `plir_rocq_ae_shared.v`, so the assistant needs all five files in its
  folder. The shared files offer more than the lecture uses, and the IDs
  lecture's substitution interpreter is still there beside the new one.
- `dev_tasks/`: three practice requests.
- Two scripts shared by every unit, in `skill_unit/`: `run_agent.sh` runs an
  assistant, and `check.sh` is a gate that only checks compilation.
- Your own `SKILL.md` from the IDs unit, and the earlier practice requests in
  `skill_unit/AE/student/dev_tasks/`, `skill_unit/ABE/student/dev_tasks/` and
  `skill_unit/IDs/student/dev_tasks/`.

## Setup

For each run, make an empty working folder holding only
`plir_rocq_ae_shared.v`, `plir_rocq_ids_shared.v`, `plir_ids_lecture.v`,
`plir_rocq_env_shared.v` and `plir_env_lecture.v`. Do not give the assistant the
rest of the repository: what your skill does not say, the assistant should not
know. Compile the five files in that order with

    coqc -Q . "" plir_rocq_ae_shared.v
    coqc -Q . "" plir_rocq_ids_shared.v
    coqc -Q . "" plir_ids_lecture.v
    coqc -Q . "" plir_rocq_env_shared.v
    coqc -Q . "" plir_env_lecture.v

`skill_unit/run_agent.sh` does this for you.

## How to run an assistant

`skill_unit/run_agent.sh` makes the empty folder, runs one assistant on one
request, and compiles what it wrote:

    cd skill_unit/Env/student
    ../../run_agent.sh Env dev_tasks/d1_times_env.txt                     # no skill
    ../../run_agent.sh Env dev_tasks/d1_times_env.txt /path/to/my-skill   # with your skill
    ../../run_agent.sh Env dev_tasks/d1_times_env.txt none haiku          # no skill, smaller model
    ../../run_agent.sh Env dev_tasks/d1_times_env.txt /path/to/my-skill haiku

The arguments are the unit (`AE`, `ABE`, `IDs`, `Env`, `Func` or `Rec`), the request file, then a
folder holding `SKILL.md` (leave it out for no skill), then the model. Each call writes to a new folder under
`runs/`, so run it again for a second trial. Open `Task.v` in that folder to read
what the assistant wrote.

The AE, ABE and IDs practice requests need their own library files. Run them
with the same script, naming each unit (`AE`, `ABE` or `IDs`) with that unit's
request file, and pass each your extended skill.

The script needs the `claude` command and `coqc` on your path. It runs the
assistant with `--safe-mode`, so your own instructions and installed skills do
not reach it: the only skill it sees is the one you pass. A run costs a few
cents.

To check a run, run `skill_unit/check.sh` in its folder. It compiles the library
files it finds there, then `Task.v`, and confirms that `Task.v` compiles. It does not check anything else yet.

## Part A: Find what is new

Read the lecture and the four exercises as an author, not a student. Make a list
of what they do that the mathematics does not require and that your skill does
not yet say. For each item, note which kinds of task it applies to, and which
earlier rules it replaces. Record it in a table:

| Rule | When it applies | Did the earlier skill cover it? | How a script could check it |
|------|-----------------|---------------------------------|-----------------------------|

## Part B: Run the skill you have

Run your skill from the IDs unit, unchanged, on each Env practice request, twice
each. Record what each output gets wrong. Sort the faults into two kinds: a rule
your skill is missing, and an old rule applied where it no longer fits.

## Part C: Extend the skill

Add what Env introduces, one separate rule at a time, each saying when it
applies. After each change, run the Env practice requests again.

Then run the AE, ABE and IDs practice requests with the extended skill. A rule
added for Env that breaks an earlier task is a scoping fault. Fix it before you
finish. An IDs task still needs the substitution interpreter, so the new rule
cannot simply replace the old one. Delete instructions that change nothing: the
skill has to keep growing through later chapters, so each rule has to earn its
place.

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

1. Which old rule did the assistant apply wrongly on an Env task, or which new
   rule conflicted with an old one? How did you change the scope of the rule?
2. `plir_ids_lecture.v` still defines `subst` and a fuel-driven `eval`. Asked for
   an interpreter, what does the assistant do without guidance? What does your
   skill tell it to do, how does it decide between the two designs, and what in
   the lecture justifies that choice?
3. A theorem that compiles can still be weaker than the one you wanted. For the
   lemma that an irrelevant binding does not change the result of `evalE`, give
   a weaker statement that also compiles, and say whether a script could catch
   it or only a reader.
4. Ask the assistant to prove that looking up `y` after extending with `x` gives
   the same answer as looking up `y` in the original environment, for every `x`
   and `y`: `lookup y (extend x n env) = lookup y env`. What does your skill make
   it do? Under what hypothesis on `x` and `y` is the claim true, and should your
   skill ask for that lemma too?

## Deliverables

1. The extended `SKILL.md`
2. The table of new rules, with the instruction in your skill that covers each
3. A note on the AE, ABE and IDs regression run: which tasks you reran, and what
   changed
4. Your written answers to Part D, in `Env/plir_env_ai_exercises.v`
5. Optional: your extended copy of `check.sh` and your planted faults

## Grading

Your instructor runs your extended skill, and runs no skill, on tasks you have
not seen, and scores the output against the house rules. The AE, ABE and IDs
tasks are run again, so a skill that breaks them loses credit. A skill earns
credit for the rules the assistant now follows that it did not follow before, not
for proofs that would have compiled anyway.

| Part | Weight |
|------|--------|
| Rules followed on held-out Env tasks, compared with no skill | 30% |
| AE, ABE and IDs tasks still pass with the extended skill | 15% |
| Table of new rules: found and correctly scoped | 25% |
| Part D answers | 20% |
| Skill is short and its description says when to use it | 10% |
