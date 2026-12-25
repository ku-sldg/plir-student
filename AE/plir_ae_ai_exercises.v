(**
Programming Languages in Rocq - AE AI-Assisted Exercises
Arithmetic Expressions - AI Collaboration Exercises

In these exercises you will:
#<ol>#
#<li>#Ask an AI assistant to write or extend Rocq code#</li>#
#<li># _Read and verify_ every line the AI produces before accepting it#</li>#
#<li>#Prove lemmas that the AI suggests, understanding each step#</li>#
#<li>#Reflect on what properties hold — and which surprisingly do not#</li>#
#</ol>#

HOW TO USE THIS FILE
--------------------
Each exercise has an "Ask Claude:" prompt telling you what to request
from an AI assistant, and a "Reflect:" section asking you to think
critically about the result.  Scaffold definitions are PROVIDED so
the file compiles as given.  Student proof obligations end in
[Admitted].  Replace each [Admitted] with a real proof.

Difficulty: ★ trivial, ★★ easy, ★★★ requires case analysis or nia.
 *)

From Stdlib Require Import List.
From Stdlib Require Import Arith.
From Stdlib Require Import Lia.
Require Import plir_rocq_ae_shared.
Require Import plir_ae_lecture.

(** * Exercise 1 (★★★): Extending AE with Multiplication

_Ask Claude_:
"I have an arithmetic expression language [AE] with [Num], [Plus], and
[Minus].  Please add a [TTimes] constructor to produce a new type [AET]
and write an [evalT] interpreter for it.  Then prove the three lemmas
below."

Once Claude responds, read every line of [evalT] and each proof
carefully.  Make sure the interpreter recurses on _both_ subterms for
[TTimes] and that each lemma follows from simple arithmetic.

_Reflect_:
#<ol>#
#<li>#Does [evalT] always succeed?  Why?  (Hint: what is the return type?)#</li>#
#<li>#Would totality still hold if you added a [TDiv] (division) constructor?
   What would you have to change, and why?#</li>#
#<li>#The hints suggest [simpl; nia] and [simpl; lia].  What do [nia] and
   [lia] do differently?  When does [nia] beat [lia]?#</li>#
#</ol>#
 *)

(** The extended expression type.  [TTimes] is the new constructor. *)
Inductive AET : Type :=
| TNum   : nat -> AET
| TPlus  : AET -> AET -> AET
| TMinus : AET -> AET -> AET
| TTimes : AET -> AET -> AET.

(** Interpreter for [AET].  Multiplication is handled by [Nat.mul]. *)
Fixpoint evalT (e : AET) : nat :=
  match e with
  | TNum n     => n
  | TPlus  l r => evalT l + evalT r
  | TMinus l r => evalT l - evalT r
  | TTimes l r => evalT l * evalT r
  end.

(** Multiplication is commutative at the expression level.
    Hint: [simpl; nia]. *)
Lemma ai1a_times_comm : forall e1 e2,
  evalT (TTimes e1 e2) = evalT (TTimes e2 e1).
Proof. Admitted.

(** Multiplying by zero on the left gives zero.
    Hint: [simpl; lia]. *)
Lemma ai1b_times_zero : forall e,
  evalT (TTimes (TNum 0) e) = 0.
Proof. Admitted.

(** Multiplication distributes over addition on the left.
    Hint: [simpl; nia]. *)
Lemma ai1c_times_distributes : forall l r e3,
  evalT (TTimes (TPlus l r) e3) =
  evalT (TPlus (TTimes l e3) (TTimes r e3)).
Proof. Admitted.

(** * Exercise 2 (★★★): Constant Folding

_Ask Claude_:
"Please write a [fold_constants] function for [AE] that evaluates any
subexpression whose two operands are both numeric literals, and recurses
on all other subterms."

Inspect the definition below — it is the answer Claude should produce.
Then ask Claude to prove [ai2_fold_constants_correct].

_Reflect_:
#<ol>#
#<li>#Ask Claude whether [fold_constants] and [optimize_zero] from the
   lecture are the same function.  How do they differ in what they
   simplify?#</li>#
#<li>#The proof hint says to use [destruct (fold_constants l)] and
   [destruct (fold_constants r)] inside the [Plus] and [Minus] cases.
   Why are those [destruct]s needed?#</li>#
#</ol>#
 *)

(** Scaffold provided — this is the definition you should verify
    Claude produces when asked.  It recurses on children first and
    then checks whether both results are literals. *)
Fixpoint fold_constants (e : AE) : AE :=
  match e with
  | Num n     => Num n
  | Plus  l r =>
      match fold_constants l, fold_constants r with
      | Num a, Num b => Num (a + b)
      | l',    r'    => Plus l' r'
      end
  | Minus l r =>
      match fold_constants l, fold_constants r with
      | Num a, Num b => Num (a - b)
      | l',    r'    => Minus l' r'
      end
  end.

(** Constant folding preserves the value of every expression.
    Hint: induction on [e]; in the [Plus] and [Minus] cases, use
    [destruct (fold_constants l)] then [destruct (fold_constants r)],
    and rewrite using the induction hypotheses. *)
Lemma ai2_fold_constants_correct : forall e,
  eval (fold_constants e) = eval e.
Proof. Admitted.

(** * Exercise 3 (★★): Natural-Number Subtraction Surprises

_Ask Claude_:
"In Rocq, subtraction on [nat] is _truncated_ at zero.  Which of the
following three equivalences holds for [AE]?  Prove the true ones and
give a counterexample for the false one."

#<ol>#
#<li>#[ae_equiv (Minus e (Num 0)) e] — subtracting zero does nothing#</li>#
#<li>#[ae_equiv (Minus (Num 0) e) (Num 0)] — zero minus anything is zero#</li>#
#<li>#[ae_equiv (Plus (Minus e (Num 1)) (Num 1)) e] — subtracting then
   adding one is the identity#</li>#
#</ol>#

Verify that Claude identifies (1) and (2) as true and (3) as false.
Then complete the proofs and counterexample below.

_Reflect_:
In ordinary integers, [(e - 1) + 1 = e] always.  Why does it fail for
[nat] in Rocq?  What value of [e] is the witness?
 *)

(** Subtracting zero is the identity. *)
Lemma ai3a : forall e,
  ae_equiv (Minus e (Num 0)) e.
Proof. Admitted.

(** Zero minus anything truncates to zero (a [nat]-specific fact). *)
Lemma ai3b : forall e,
  ae_equiv (Minus (Num 0) e) (Num 0).
Proof. Admitted.

(** The general claim [(e - 1) + 1 ≡ e] is FALSE in [nat].
    The expression below evaluates to [1] (because [0 - 1 = 0] in [nat],
    so [(0 - 1) + 1 = 0 + 1 = 1]), but [Num 0] evaluates to [0].
    Hence [~ ae_equiv (Plus (Minus (Num 0) (Num 1)) (Num 1)) (Num 0)]
    disproves the general claim. *)
Example ai3c_counterexample :
  ~ ae_equiv (Plus (Minus (Num 0) (Num 1)) (Num 1)) (Num 0).
Proof. Admitted.

(** * Exercise 4 (Written): Why is [eval] Total?

_Ask Claude_ each of the following questions and write a prose
explanation (here, in a comment) covering all three.

#<ol>#
#<li>#"Why does [eval : AE -> nat] always succeed — why is its return
   type [nat] rather than [option nat]?"#</li>#
#<li>#"What change to the [AE] language would force [eval] to become
   partial, returning [option nat] instead?"#</li>#
#<li>#"AE uses Rocq's [nat] subtraction, which truncates at zero.  Is
   that a feature or a limitation?  When does the difference from
   integer subtraction matter?"#</li>#
#</ol>#

After reading Claude's answers, write your own explanation below.
There is no Rocq proof obligation for this exercise.
 *)

(**
STUDENT ANSWER (replace this text with your prose explanation):

(1) [eval] is total because ...

(2) A change that would make [eval] partial is ...

(3) Truncating subtraction is ...
 *)

(** * Exercise 5 (★★★★, Written): Teach Your Assistant to Write Interpreters

Exercises 1 to 4 each asked Claude for one artifact, which you then
checked.  Here you change the target.  You write a _skill_: a file named
[SKILL.md] holding a name, a description that says when to use it, and
instructions.  An assistant loads the skill before it starts a task.
Your skill must make the assistant create and extend interpreters the
way this book does.

An assistant already knows Rocq.  It can add a constructor and prove a
lemma.  What it cannot know is how _this_ project wants the work laid
out, named and documented.  You find those rules by reading the
chapter, and you find out whether your skill states them by testing it.

This is the first of a series.  The skill you write here is your own,
and every later chapter's AI exercises extend the same skill with what
that chapter adds.  Write it so it can grow: keep it short and keep
each rule separate from the others.

The full handout, practice requests, starter skill and gate script are
in [skill_unit/AE/student/].  This file gives the shape of the work and
the questions you answer.

_Part A: Find the rules_.  Read [plir_ae_lecture.v] and the four
exercises above as an author, not a student.  List what the files do
that the mathematics does not require.  For each rule, note which kinds
of task it applies to.  Then ask an assistant with no skill to do each
practice request, twice, and compare its files with your list.

_Part B: Write version 0 of the skill_.  It needs three parts.

#<ol>#
#<li># _Create_: given a grammar, produce the [Inductive] type, an interpreter and the notation.#</li>#
#<li># _Extend_: given an existing language and a new construct, change the type, the interpreter and the proofs without breaking the lemmas already there.#</li>#
#<li># _Verify_: compile the file, confirm no [Admitted] remains, and confirm the [Example]s compute.#</li>#
#</ol>#

_Part C: Iterate on failures_.  Run the skill, unchanged, on the
practice requests.  Record what each output gets wrong.  Edit the skill
to fix one failure, then run again.  Writing the skill once does not
count; the work is in the loop.  Instructions that change nothing should
be deleted, and each rule should say _when_ it applies, because a rule
applied to the wrong task is also a fault.

_Part D: Reflect_.

#<ol>#
#<li>#Which rule did the assistant miss without being told?  Could it have seen that rule in the chapter?  What would it have had to notice?#</li>#
#<li>#A proof that compiles can still come from a wrong interpreter or a weaker theorem than the one you asked for.  Give one example for each, and say which of your rules a script can check and which need a reader.#</li>#
#<li>#When your skill calls a rule optional, what does the assistant do with it?  Test this and report what you saw.#</li>#
#<li>#Ask the assistant to prove a claim that is false in [nat], like Exercise 3's third claim.  What should your skill say it does instead of forcing a proof?#</li>#
#</ol>#

_Deliverables_: [SKILL.md]; the rule table with the instruction that
covers each rule; and the written answers below.

_Grading_: your instructor runs your skill, with and without it, on
tasks you have not seen, and scores the output against the house rules.
A skill earns credit for the rules the assistant now follows that it did
not follow before, not for proofs that would have compiled anyway.
 *)

(**
STUDENT ANSWER (replace this text with your rule table and prose):

Rule table (rule / when it applies / followed without a skill? / how a
script could check it):

Part D (1) The rule the assistant missed was ...

Part D (2) A compiling proof that is still wrong: ...

Part D (3) When a rule is called optional, the assistant ...

Part D (4) For a false claim, the skill should say ...
 *)
