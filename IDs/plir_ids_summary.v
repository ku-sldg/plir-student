(**
PLIH in Rocq: IDs (Adding Identifiers) Module
Complete Summary and Organization

Documentation only - no Rocq code, so this file compiles trivially.

FILES (in IDs/):
#<ol>#
#<li>#plir_rocq_ids_shared.v      -- shared infrastructure (re-exports AE)#</li>#
#<li>#plir_ids_lecture.v          -- lecture with worked examples#</li>#
#<li>#plir_ids_exercises.v        -- student problem set (Admitted stubs)#</li>#
#<li>#plir_ids_summary.v          -- this file#</li>#
#</ol>#

Source chapter (PLIH, Haskell):
  https://ku-sldg.github.io/plih//ids/1-Adding-IDs.html
 *)

(** * QUICK START *)

(**
FOR STUDENTS:
#<ol>#
#<li>#Read plir_ids_lecture.v for concepts and worked examples.#</li>#
#<li>#Work through plir_ids_exercises.v, replacing each [Admitted] with a real proof ending in [Qed].#</li>#
#<li>#Build with [make] at the repo root to confirm everything compiles.#</li>#
#</ol>#
 *)

(** * SUGGESTED LECTURE SCHEDULE (75-MINUTE TUE/THU) *)

(**
Three meetings (one and a half weeks of Tue/Thu).

Week 1, Tue: Sections 1-3 (the BAE language, free identifiers, closed
  terms, substitution).  Trace substitution by hand on capture-free
  examples.  Assign exercise Parts 1-2.
Week 1, Thu: Sections 4-5 (size, the fuel-driven substitution
  interpreter).  Explain why the naive [Fixpoint] is rejected and how
  fuel monotonicity repairs it.  Assign Part 3.
Week 2, Tue: Sections 6-10 (testing, properties of substitution and
  evaluation, equivalence, concrete syntax).  Workshop on Parts 4-6;
  challenges are optional.
 *)

(** * WHAT IS NEW RELATIVE TO AE / ABE *)

(**
BAE = AE + identifiers.  Two new constructors:
  - [Id x]       : a use of an identifier.
  - [Bind x v b] : bind [x] to the value of [v] in the body [b].

The meaning of a binding is given by _substitution_:
  [bind x = v in b] evaluates [v] to a number, then replaces every
  free [x] in [b] with that number.

Two ideas dominate this chapter:
#<ol>#
#<li># _Binding structure_ - free vs bound instances, scope, shadowing, and closed terms.#</li>#
#<li># _A Rocq-specific surprise_ - a substitution interpreter is not structurally recursive (substitution builds a _new_ term), so the naive [Fixpoint] is rejected.  We drive evaluation with a [size]-bounded fuel and recover clean equations via a fuel monotonicity lemma.  This friction is precisely what the next chapter (Environments) removes.#</li>#
#</ol>#
 *)

(** * MODULE STRUCTURE *)

(**
LAYER 1: Foundations (plir_rocq_ids_shared.v)
  - re-exports the AE shared library (option monad, Env, lookup)
  - [string_eqb_refl], [string_eqb_sym] for name comparison

LAYER 2: Lecture (plir_ids_lecture.v)
  Section 1: Syntax (Inductive BAE) and binding terminology
  Section 2: Free identifiers ([free_in]) and closed terms
  Section 3: Substitution ([subst])
  Section 4: [size] and the invariant [size (subst i (Num n) e) = size e]
  Section 5: The fuel interpreter ([evalF], [eval]), monotonicity,
             and the clean equations [eval_Num]/[eval_Plus]/...
  Section 6: Testing
  Section 7: Substitution properties ([subst_not_free],
             [free_in_subst_num], [closed_after_subst])
  Section 8: Evaluation properties ([bind_num_subst], [bind_unused])
  Section 9: Expression equivalence ([bae_equiv])
  Section 10: Concrete syntax - a notation-based parser where numerals
    coerce to [Num], strings to [Id], and [bind ID = e1 in e2] is
    [Bind], so [<{ bind "x" = 5 + 2 in "x" + "x" - 4 }>] elaborates to
    the abstract tree (after Software Foundations' Imp)

LAYER 3: Exercises (plir_ids_exercises.v)
  24 exercises + 2 challenges (fuel independence; _progress_ for
  closed programs) + 4 concrete-syntax exercises, graduated in
  difficulty, each an [Admitted] stub.
 *)

(** * KEY CONCEPTS TESTED BY EXERCISES *)

(**
Exercises 1-5   (warm-up):    running [eval]; proof by reflexivity.
Exercises 6-9   (subst):      computing and reasoning about subst.
Exercises 10-14 (free/closed):[free_in], [closed], shadowing.
Exercises 15-19 (eval eqns):  using the lecture's equation lemmas.
Exercises 20-22 (equiv):      [bae_equiv]; renaming; closed subst.
Exercises 23-24 (subst/free): [free_in_subst_num] consequences.
Challenges:                   fuel independence; progress theorem.
 *)

(** * TRANSITION TO NEXT SECTION *)

(**
The next chapter, "Adding Environments" (Env/), keeps the _same_ BAE
language but replaces eager substitution with a deferred
_environment_ of identifier/value bindings.  Highlights:
  - [evalE : Env nat -> BAE -> option nat] is a clean structural
    [Fixpoint] (no fuel needed).
  - We _prove_ the two interpreters always agree:
      [forall e, evalE [] e = eval e].
  This makes precise the chapter's claim that environments do not
  change _what_ eval does - only _how_ efficiently it does it.
 *)
