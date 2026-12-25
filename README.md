# plir: Programming Languages in Rocq (student materials)

Interpreters, type checkers and proofs about them, built up one language
feature at a time in the Rocq Prover. Each chapter has a lecture file with
worked examples, an exercise file with `Admitted` stubs for you to complete,
an AI-assisted exercise file (where one exists), and a summary.

Read the chapters online: <https://ku-sldg.github.io/plir-student/>

## Chapters

AE, ABE, IDs, Env, Func, Rec, TFun, TRec, DS, RMon, EMon, State, SMon,
RSMon, RSEMon, in that order. Each chapter lives in a folder of the same
name. Later chapters build on earlier ones.

## Building

You need Rocq 9.1 and `make`.

    make          # compile every chapter
    make docs     # build the HTML site into ./site (after `make`)
    make clean

To work on one chapter, open its exercise file, for example
`AE/plir_ae_exercises.v`, and replace each `Admitted` with a proof.
Solutions are not part of this repository: ask your instructor.

## Skill unit

Each `skill_unit/<chapter>/student/HANDOUT.md` is the working guide for
Exercise 5 of that chapter's `*_ai_exercises.v`, which teaches an AI assistant
to write interpreters in this book's style. Start with `skill_unit/AE/`.
`skill_unit/run_agent.sh` runs an assistant and `skill_unit/check.sh` checks a run;
each serves every unit. `skill_unit/README.md` explains how to use them.

## License

BSD 3-Clause. See `LICENSE`.
