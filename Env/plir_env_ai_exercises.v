(** * Programming Languages in Rocq - Env AI-Assisted Exercises *)

(**
This file contains five AI-assisted exercises for the Env chapter.
Each exercise pairs a Rocq proof task with a structured dialogue you will hold
with Claude (or another AI assistant).  The goals are:

#<ol>#
#<li>#Understand [lookup]/[extend] properties from first principles.#</li>#
#<li>#Understand how irrelevant environment bindings can be discarded.#</li>#
#<li>#Understand the inductive structure of the agreement theorem through
     two representative cases.#</li>#
#<li>#Understand (through dialogue) the structural differences between the
     substitution and environment interpreter designs.#</li>#
#<li>#Extend the skill you wrote in the AE, ABE and IDs units so that an AI assistant writes environment interpreters the way this book does, and knows when the substitution design still applies.#</li>#
#</ol>#

HOW TO USE THIS FILE
--------------------
Read the "Ask Claude:" prompts before opening Rocq.  Hold the dialogue first,
then attempt the Rocq tasks.  Each lemma ends in [Admitted]; students who
complete the proof replace [Admitted] with a complete proof.  The file
compiles as given.

Difficulty: ★★ = one or two lemma citations, ★★★ = short proof with a
key lemma.
 *)

From Stdlib Require Import String.
From Stdlib Require Import List.
From Stdlib Require Import Arith.
From Stdlib Require Import Lia.
From Stdlib Require Import Bool.
Require Import plir_rocq_env_shared.
Require Import plir_env_lecture.

Local Open Scope string_scope.
Import ListNotations.

(** * EXERCISE 1 (★★): Lookup properties from first principles *)

(**
The shared library already provides [lookup_extend_eq] and
[lookup_extend_ne].  This exercise asks you to prove those same facts
_without_ citing those library lemmas - only by unfolding [extend] and
[lookup] directly.

Ask Claude:
#<ol>#
#<li>#"Here are the definitions of [extend] and [lookup] from the shared library:
     [extend x v env := (x, v) :: env] and
     [lookup x env] scans the list for the first pair whose key equals [x].
     Please prove [ai1a_lookup_same] and [ai1b_lookup_other] using only
     [unfold], [simpl], [destruct], [rewrite], [apply], [reflexivity],
     [subst], and [contradiction].  Do not use [lookup_extend_eq] or
     [lookup_extend_ne]."#</li>#
#<li>#After Claude gives you the proofs, ask: "The library [plir_rocq_ae_shared]
     already contains [lookup_extend_eq] and [lookup_extend_ne].  Why are those
     lemmas placed in the _shared_ library rather than in the Env chapter itself?"#</li>#
#</ol>#

Reflect: These lemmas feel trivially obvious.  Why does Rocq need them proved
at all?  What does it mean that Rocq treats them as non-trivial proof
obligations even though they follow directly from the definition by a single
[unfold]?
 *)

(* Prove without using [lookup_extend_eq] or [lookup_extend_ne]. *)
Lemma ai1a_lookup_same : forall (env : Env nat) x n,
  lookup x (extend x n env) = Some n.
Proof. Admitted.

Lemma ai1b_lookup_other : forall (env : Env nat) x y n,
  x <> y ->
  lookup y (extend x n env) = lookup y env.
Proof. Admitted.

(** * EXERCISE 2 (★★★): The environment interpreter ignores irrelevant bindings *)

(**
If [x] is not free in [e], then extending the environment with a binding for
[x] makes no difference to [evalE].  This is sometimes called the
_irrelevance lemma_.

Ask Claude:
#<ol>#
#<li>#"Please prove [ai2_evalE_irrelevant_binding].  The key lemmas available
     are [evalE_extend_subst] and [subst_not_free]."#</li>#
#<li>#After Claude gives you a proof, ask it to explain the proof in plain
     English: why does extending the environment with [(x, n)] have the same
     effect as substituting [Num n] for [x], and why does [subst_not_free]
     then finish the job?#</li>#
#</ol>#

Reflect: This lemma is sometimes called "the irrelevance lemma."  Ask Claude:
what does it say about compiler optimisation?  Could a compiler use this
result to safely discard dead bindings without changing the observable
behaviour of a program?
 *)

Lemma ai2_evalE_irrelevant_binding : forall e env x n,
  free_in x e = false ->
  evalE (extend x n env) e = evalE env e.
Proof. Admitted.

(** * EXERCISE 3 (★★): Agreement for specific expression forms *)

(**
The full agreement theorem ([evalEnv e = eval e] for all [e]) is proved as
[evalEnv_agrees_eval] in the lecture.  This exercise asks you to prove the
[Num] and [Plus] cases as _standalone_ lemmas, with the IHs supplied as
hypotheses, so you can see the inductive structure without the overhead of
setting up the full induction.

Ask Claude:
#<ol>#
#<li>#"Please prove [ai3a_agree_num] and [ai3b_agree_plus].  Available lemmas:
     [evalE_num], [eval_Num], [eval_Plus].  For [ai3b], the induction
     hypotheses are supplied as [H] and [H0]."#</li>#
#<li>#After Claude proves these two cases, ask: "If I proved agreement
     separately for [Num], [Plus], [Minus], [Id], and [Bind], would those five
     proofs together constitute a proof of [forall e, evalEnv e = eval e]?
     What Rocq tactic packages these cases into a single inductive proof?"
     (Expected answer: [induction e].)#</li>#
#</ol>#

Reflect: Ask Claude why the [Bind] case of the full agreement theorem is much
harder than [Num] and [Plus].  Which lemma in the lecture bridges the gap
between the environment and the substitution?  (Hint: look at
[evalE_extend_subst].)
 *)

Lemma ai3a_agree_num : forall n,
  evalEnv (Num n) = eval (Num n).
Proof. Admitted.

Lemma ai3b_agree_plus : forall l r,
  evalEnv l = eval l ->
  evalEnv r = eval r ->
  evalEnv (Plus l r) = eval (Plus l r).
Proof. Admitted.

(** * EXERCISE 4 (Written): Comparing the two interpreter designs *)

(**
This exercise has no Rocq proof task.  Hold a dialogue with Claude and write a
short reflection (a paragraph or two, in comments below) covering all four
questions.

Ask Claude:
#<ol>#
#<li>#"What is the structural difference between the substitution interpreter
     ([eval], fuel-based) and the environment interpreter ([evalE],
     structurally recursive)?  Why does one need fuel and the other does not?"#</li>#
#<li>#"Which design is easier to reason about in Rocq?  Why?"#</li>#
#<li>#"In a real programming language implementation, which design would you
     choose for an interpreter?  Which for a compiler?"#</li>#
#<li>#"The agreement theorem says both interpreters compute the same answers.
     Does that mean they are equally _correct_ designs?  What is the value of
     having two distinct designs that agree?"#</li>#
#</ol>#

Write your reflection as a comment below, in your own words.
 *)

(*
  STUDENT REFLECTION (replace this comment with your answer after the dialogue):

  [Your reflection here.]
*)

(** * EXERCISE 5 (★★★★, Written): Extend Your Skill for Environments *)

(**
In the AE unit you wrote a _skill_ that makes an AI assistant create and
extend interpreters the way this book does, and the ABE and IDs units extended
it.  Do not start a new one.  Extend the skill you already have.

Env keeps the language of the IDs chapter and changes how it is evaluated.  The
interpreter no longer substitutes: it carries an environment, a list of
bindings, as an extra parameter, extends it at a binder and looks identifiers
up in it.  That makes it an ordinary structural recursion, so the fuel your
skill learned for IDs is not needed here, and a skill that still says "use fuel
and substitution" is now wrong for these requests.  It is not wrong for every
request: the IDs lecture and its substitution interpreter are still in the
project.  Your skill has to say when each design applies.  The assistant can
only learn this from the project's own files, as in the earlier units.

The shared library offers more than the lecture uses.  Which of it the chapter
actually relies on is part of what you have to find out.

The working guide, practice requests and scripts are in
[skill_unit/Env/student/].  This file gives the shape of the work and the
questions you answer.

_Part A: Find what is new_.  Read [plir_env_lecture.v] and Exercises 1 to 4
above as an author, not a student.  List what the files do that the
mathematics does not require and that your skill does not yet say, and which
earlier rules they replace.  For each item, note which kinds of task it applies
to.

_Part B: Run the skill you have_.  Run your skill from the IDs unit,
unchanged, on the three Env practice requests.  Record what each output gets
wrong, and which of those faults are missing rules and which are old rules
applied where they no longer fit.

_Part C: Extend the skill_.  Add what Env introduces, one separate rule at a
time, each saying when it applies.  After each change, run the Env practice
requests again.  Then run the AE, ABE and IDs practice requests with the
extended skill.  A rule added for Env that breaks an earlier task is a scoping
fault, and you should fix it before you finish.  Delete instructions that
change nothing, since the skill has to keep growing through later chapters.

_Part D: Reflect_.

#<ol>#
#<li>#Which old rule did the assistant apply wrongly on an Env task, or which new rule conflicted with an old one?  How did you change the scope of the rule?#</li>#
#<li>#[plir_ids_lecture.v] still defines [subst] and a fuel-driven [eval].  Asked for an interpreter, what does the assistant do without guidance?  What does your skill tell it to do, how does it decide between the two designs, and what in the lecture justifies that choice?#</li>#
#<li>#A theorem that compiles can still be weaker than the one you wanted.  For the lemma that an irrelevant binding does not change the result of [evalE], give a weaker statement that also compiles, and say whether a script could catch it or only a reader.#</li>#
#<li>#Ask the assistant to prove that looking up [y] after extending with [x] gives the same answer as looking up [y] in the original environment, for every [x] and [y]: [lookup y (extend x n env) = lookup y env].  What does your skill make it do?  Under what hypothesis on [x] and [y] is the claim true, and should your skill ask for that lemma too?#</li>#
#</ol>#

_Deliverables_: the extended [SKILL.md]; a table of the new rules, each
with when it applies, whether your earlier skill already got it right, and how
a script could check it; a note on the AE, ABE and IDs regression run; and your
written answers below.

_Grading_: your instructor runs your extended skill, and runs no skill, on
tasks you have not seen, and scores the output against the house rules.
The AE, ABE and IDs tasks are run again, so a skill that breaks them loses
credit.  A skill earns credit for the rules the assistant now follows that it
did not follow before, not for proofs that would have compiled anyway.
 *)

(**
STUDENT ANSWER (replace this text with your rule table and prose):

New rules (rule / when it applies / did the earlier skill already cover it? /
how a script could check it):

AE, ABE and IDs regression run: ...

Part D (1) An old rule applied wrongly: ...

Part D (2) The assistant chooses between substitution and environment by ...
and my skill says ...

Part D (3) A weaker statement that also compiles: ...

Part D (4) For [lookup y (extend x n env)], my skill makes the assistant ...
 *)
