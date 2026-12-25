(**
PLIH in Rocq: RMon (Reader Monad) Module
Complete Summary and Organization

Documentation only - no Rocq code, so this file compiles trivially.

FILES (in RMon/):
#<ol>#
#<li>#plir_rocq_rmon_shared.v      -- shared infra (re-exports TRec)#</li>#
#<li>#plir_rmon_lecture.v          -- lecture: Reader monad type checker#</li>#
#<li>#plir_rmon_exercises.v        -- student problem set (Admitted stubs)#</li>#
#<li>#plir_rmon_summary.v          -- this file#</li>#
#</ol>#

Source chapter (PLIH, Haskell):
  https://ku-sldg.github.io/plih//types/5-More-Reader-Monad.html
 *)

(** * QUICK START *)

(**
FOR STUDENTS:
#<ol>#
#<li>#Finish TFun/TRec first - this chapter refactors their type checker.#</li>#
#<li>#Read plir_rmon_lecture.v.#</li>#
#<li>#Work plir_rmon_exercises.v ([Admitted] -> [Qed]).#</li>#
#</ol>#
 *)

(** * SUGGESTED LECTURE SCHEDULE (75-MINUTE TUE/THU) *)

(**
Two meetings (one week of Tue/Thu).

Tue: Sections 1-3 (the typed language, the Reader monad, the monadic
  type checker).  Assign exercise Part 1.
Thu: Sections 4-6 (the agreement theorem, the checker in action,
  concrete syntax).  Work the agreement proof live.  Assign Parts 2-4.
 *)

(** * THE BIG IDEA *)

(**
The type checker of TFun/TRec threads a type _context_ through every case
by hand.  A _Reader monad_ - a computation "with access to a fixed
environment", [Reader E A = E -> option A] - makes that threading
implicit:
  - [askR]        reads the context (used by [Id]);
  - [localR g m]  runs [m] under a modified context (used by
                  [Bind]/[Lambda] to add a binding);
  - [bindR]/[;;]  carries the context from one step to the next;
  - [retR]/[failR] succeed/fail without touching it.

The monadic checker [typeofR] has _no_ [ctx] parameter, yet computes
exactly what the explicit [typeof] does:

    typeofR e ctx = typeof ctx e          ([typeofR_agrees])

The Reader monad is a change of _style_, proven not to change _meaning_.
(This is a technique chapter: the language is TRec's and the evaluator
is unchanged; only the _checker_ is restructured.)
 *)

(** * KEY DEFINITIONS AND RESULTS *)

(**
  [typeof]/[typecheck]     -- the direct, explicit-context checker
  [Reader], [retR], [bindR], [askR], [localR], [failR], [runR], [;;]
  [typeofR]/[typecheckR]   -- the monadic checker
  [typeofR_agrees]         -- typeofR e ctx = typeof ctx e  (headline)
  [typecheckR_agrees]      -- typecheckR e = typecheck e
  concrete syntax          -- TRec's type grammar [<[ Nat -> Bool ]>] and
    term grammar [<{ ... }>] (ascribed lambda + prefix [fix]), read via
    [typecheckR] (Section 6, exercises 9-11)
 *)

(** * WHERE THIS GOES NEXT *)

(**
The Reader monad still reports failure as a bare [None] - "ill-typed",
with no reason.  The next chapter (Reader-and-Either) upgrades failure
to an informative error _message_ while keeping the Reader threading, so a
rejected program can say _why_ it was rejected.
 *)
