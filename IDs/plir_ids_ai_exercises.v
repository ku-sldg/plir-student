(** * Programming Languages in Rocq - IDs AI-Assisted Exercises *)

(**
This file contains five AI-assisted exercises for the IDs chapter.
Each exercise pairs a Rocq proof task with a structured dialogue you will hold
with Claude (or another AI assistant).  The goals are:

#<ol>#
#<li>#Understand how [free_in] and a counting variant relate to each other.#</li>#
#<li>#Understand why substitution of a non-free variable does not change evaluation.#</li>#
#<li>#Understand alpha-renaming as a derived form built on [subst].#</li>#
#<li>#Understand (through dialogue) why the substitution interpreter needs fuel.#</li>#
#<li>#Extend the skill you wrote in the AE and ABE units so that an AI assistant handles identifiers, binders and substitution the way this book does.#</li>#
#</ol>#

HOW TO USE THIS FILE
--------------------
Read the "Ask Claude:" prompts before opening Rocq.  Hold the dialogue first,
then attempt the Rocq tasks.  Each lemma ends in [Admitted]; students who
complete the proof replace [Admitted] with a complete proof.  The file
compiles as given.

Difficulty: ★★ = one or two lemma citations, ★★★ = induction or case analysis.
 *)

From Stdlib Require Import String.
From Stdlib Require Import List.
From Stdlib Require Import Arith.
From Stdlib Require Import Lia.
From Stdlib Require Import Bool.
Require Import plir_rocq_ids_shared.
Require Import plir_ids_lecture.

Local Open Scope string_scope.

(** * EXERCISE 1 (★★★): Counting free occurrences *)

(**
The lecture's [free_in x e] is a yes/no test.  This exercise introduces
[count_free x e], which counts _how many_ free occurrences of [x] appear in
[e].  The two functions carry the same information, and this exercise asks you
to prove that they agree.

The definition is provided for you.  Read it carefully and compare it with the
[free_in] definition in the lecture before asking Claude anything.
*)

Fixpoint count_free (x : string) (e : BAE) : nat :=
  match e with
  | Num _      => 0
  | Id y       => if String.eqb x y then 1 else 0
  | Plus  l r  => count_free x l + count_free x r
  | Minus l r  => count_free x l + count_free x r
  | Bind y v b =>
      count_free x v +
      (if String.eqb x y then 0 else count_free x b)
  end.

(**
Ask Claude:
#<ol>#
#<li>#"Please prove [ai1a_count_zero_not_free] and [ai1b_not_free_count_zero]
     by induction on [e].  Use only tactics from the IDs lecture: [induction],
     [simpl], [destruct], [apply], [rewrite], [reflexivity], [assumption],
     [lia].  Do not use [omega] or [tauto]."#</li>#
#<li>#After Claude gives you a proof, check it in Rocq.  If the proof is
     wrong, paste the error message back to Claude and ask it to fix the
     proof.#</li>#
#<li>#"Why is the [Bind] case the hardest?  Walk me through exactly which
     sub-goals arise and how they are closed."#</li>#
#</ol>#

Verify that Claude uses [induction e] (not [induction x]) for both lemmas.
In the [Plus] and [Minus] cases the key library lemmas are
[orb_false_iff] (for [ai1a]) and [Nat.add_eq_0_iff] (for [ai1a]).
In the [Bind] case the [String.eqb x y] branch must be handled separately.

Reflect: [count_free] and [free_in] carry the same information - they agree
on whether a variable occurs free.  What does each representation offer that
the other does not?  When would you prefer [count_free] over [free_in] in a
program analysis or an optimisation pass?
 *)

(* If [x] has no free occurrences, [free_in] reports false. *)
Lemma ai1a_count_zero_not_free : forall e x,
  count_free x e = 0 -> free_in x e = false.
Proof. Admitted.

(* If [free_in] reports false, [x] has no free occurrences. *)
Lemma ai1b_not_free_count_zero : forall e x,
  free_in x e = false -> count_free x e = 0.
Proof. Admitted.

(** * EXERCISE 2 (★★): Substitution of a non-free variable does not change evaluation *)

(**
If [x] is not free in [e], then substituting any term [v] for [x] does
nothing to [e], and therefore evaluation is unaffected.

Ask Claude:
#<ol>#
#<li>#"Please prove [ai2_eval_subst_not_free] without any hints."#</li>#
#<li>#After you have Claude's proof, ask: "Is this result _obvious_ from the
     definition of [eval]?  Why does it require [subst_not_free] as a separate
     lemma rather than following directly from unfolding [eval]?"#</li>#
#</ol>#

Hint for checking the proof: the key step is [rewrite subst_not_free by exact H],
which collapses [subst x v e] to [e] and makes both sides identical.

Reflect: What would change if [x] _does_ appear free in [e]?  Would the
lemma still hold?  Give a concrete counterexample using [BAE] terms, for
instance with [e = Id "x"] and [v = Num 99].
 *)

Lemma ai2_eval_subst_not_free : forall e x v,
  free_in x e = false ->
  eval e = eval (subst x v e).
Proof. Admitted.

(** * EXERCISE 3 (★★★): Renaming a bound variable *)

(**
_Alpha-renaming_ replaces every free occurrence of identifier [x] in an
expression with identifier [y].  Built on [subst], it is a single definition:
*)

(* [rename x y e]: replace every free occurrence of [Id x] with [Id y]. *)
Definition rename (x y : string) (e : BAE) : BAE :=
  subst x (Id y) e.

(**
Ask Claude:
#<ol>#
#<li>#"Please prove [ai3a_rename_same] and [ai3b_rename_size] by induction on
     [e].  In [ai3a], handle the [Id] case with
     [destruct (String.eqb x y) eqn:E] and use [String.eqb_eq] to convert
     the boolean equation to an equality.  In the [Bind] case, consider what
     happens when the binder variable equals [x] (the shadow case)."#</li>#
#<li>#After Claude produces a proof, ask: "In the shadow case of the [Bind]
     case for [ai3a], why is the body left unchanged?  Is that the correct
     behaviour?"#</li>#
#</ol>#

Verify that Claude's proof of [ai3a] correctly handles the [Bind] shadow
case: when the binder variable equals [x], the body must _not_ be renamed
(the binder introduces a new [x] that shadows the outer [x]).

Reflect: [rename x y e] replaces free [x]s with [Id y].  This is called
_alpha-renaming_.  Ask Claude: when is alpha-renaming _safe_?  What property
must [y] satisfy relative to [e] so that

[[
  Bind x v e   and   Bind y v (rename x y e)
]]

are semantically equivalent?  (Hint: think about whether [y] might already
occur free in [e].)
 *)

(* Renaming to the same name is the identity. *)
Lemma ai3a_rename_same : forall x e,
  rename x x e = e.
Proof. Admitted.

(* Renaming preserves the size of an expression. *)
Lemma ai3b_rename_size : forall x y e,
  size (rename x y e) = size e.
Proof. Admitted.

(** * EXERCISE 4 (Written): Why does the substitution interpreter need fuel? *)

(**
This exercise has no Rocq proof task.  Hold a dialogue with Claude and write a
short reflection (a paragraph or two, in comments below) covering all four
questions.

Ask Claude:
#<ol>#
#<li>#"Explain in plain English why a simple
     [Fixpoint eval (e : BAE) : option nat] fails Rocq's termination checker
     for the [Bind] case."#</li>#
#<li>#"Show me what the rejected definition would look like - just the
     definition, not a proof that it is rejected."#</li>#
#<li>#"Explain why [evalF] with a fuel parameter solves the problem."#</li>#
#<li>#"Would the fuel approach still work if [subst] could _increase_ the
     size of a term?  Why or why not?"#</li>#
#</ol>#

Write your reflection as a comment below, in your own words.  You do not need
to reproduce Claude's answers verbatim; synthesise them into a short explanation
that you could give to a classmate.
 *)

(*
  STUDENT REFLECTION (replace this comment with your answer after the dialogue):

  [Your reflection here.]
*)

(** * EXERCISE 5 (★★★★, Written): Extend Your Skill for Identifiers and Substitution *)

(**
In the AE unit you wrote a _skill_ that makes an AI assistant create and
extend interpreters the way this book does, and the ABE unit extended it.
Do not start a new one.  Extend the skill you already have.

IDs changes what a language looks like.  Terms now contain names, and one
form binds a name for the rest of the term, so the chapter defines which
occurrences of a name are free, a substitution that stops at a binder with
the same name, and a size.  A free identifier has no value.  Substituting
produces a new term, so the interpreter is not structurally recursive and the
chapter evaluates with fuel instead.  Your skill says nothing about any of
this, and the assistant can only learn it from the project's own files, as in
AE and ABE.

The shared library offers more than the lecture uses.  Which of it the
chapter actually relies on is part of what you have to find out.

The working guide, practice requests and scripts are in
[skill_unit/IDs/student/].  This file gives the shape of the work and the
questions you answer.

_Part A: Find what is new_.  Read [plir_ids_lecture.v] and Exercises 1 to 4
above as an author, not a student.  List what the files do that the
mathematics does not require and that your skill does not yet say.  For each
item, note which kinds of task it applies to.

_Part B: Run the skill you have_.  Run your skill from the ABE unit,
unchanged, on the three IDs practice requests.  Record what each output gets
wrong, and which of those faults are missing rules and which are old rules
applied where they no longer fit.

_Part C: Extend the skill_.  Add what IDs introduces, one separate rule at a
time, each saying when it applies.  After each change, run the IDs practice
requests again.  Then run the AE and ABE practice requests with the extended
skill.  A rule added for IDs that breaks an earlier task is a scoping fault,
and you should fix it before you finish.  Delete instructions that change
nothing, since the skill has to keep growing through later chapters.

_Part D: Reflect_.

#<ol>#
#<li>#Which old rule did the assistant apply wrongly on an IDs task, or which new rule conflicted with an old one?  How did you change the scope of the rule?#</li>#
#<li>#[plir_rocq_ae_shared.v] defines an environment ([Env], [lookup], [extend]) that the lecture never uses, because it evaluates by substitution.  Asked for an interpreter for a language with binders, what does the assistant do without guidance?  What does your skill tell it to do instead, and what in the lecture justifies that choice?#</li>#
#<li>#A theorem that compiles can still be weaker than the one you wanted.  For the lemma that substituting for an identifier that is not free changes nothing, give a weaker statement that also compiles, and say whether a script could catch it or only a reader.#</li>#
#<li>#Ask the assistant to prove that substituting twice is the same as substituting once: [subst x v (subst x v e) = subst x v e] for every [e], [x] and [v].  What does your skill make it do?  Under what hypothesis on [v] is the claim true, and should your skill ask for that lemma too?#</li>#
#</ol>#

_Deliverables_: the extended [SKILL.md]; a table of the new rules, each
with when it applies, whether your earlier skill already got it right, and how
a script could check it; a note on the AE and ABE regression run; and your
written answers below.

_Grading_: your instructor runs your extended skill, and runs no skill, on
tasks you have not seen, and scores the output against the house rules.
The AE and ABE tasks are run again, so a skill that breaks them loses credit.
A skill earns credit for the rules the assistant now follows that it did not
follow before, not for proofs that would have compiled anyway.
 *)

(**
STUDENT ANSWER (replace this text with your rule table and prose):

New rules (rule / when it applies / did the earlier skill already cover it? /
how a script could check it):

AE and ABE regression run: ...

Part D (1) An old rule applied wrongly: ...

Part D (2) The assistant uses the environment ... and my skill says ...

Part D (3) A weaker statement that also compiles: ...

Part D (4) For substituting twice, my skill makes the assistant ...
 *)
