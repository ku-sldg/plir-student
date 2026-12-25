#!/bin/sh
# Run one agent on one request, in a fresh folder, and compile what it writes.
# One script serves every unit.
#
#   run_agent.sh CHAPTER REQUEST [SKILL_DIR] [MODEL]
#
#   CHAPTER    the unit: AE, ABE, IDs, Env, Func or Rec
#   REQUEST    a request file, such as AE/student/dev_tasks/d1_square.txt
#   SKILL_DIR  a folder holding SKILL.md. Leave it out, or pass "none", to run
#              with no skill.
#   MODEL      sonnet (default), haiku or opus
#
# Each call makes a new folder under runs/ in the current directory, holding only
# the chapter's library files, so a second trial never sees the first one's work.
# The agent runs with --safe-mode, which turns off CLAUDE.md, skills, plugins,
# hooks and MCP servers, so nothing but your SKILL.md reaches it. A run costs a
# few cents.
#
# The library files each chapter needs, in compile order:
#
#   AE   AE shared, AE lecture
#   ABE  AE shared, ABE shared, ABE lecture
#   IDs  AE shared, IDs shared, IDs lecture
#   Env  AE shared, IDs shared, IDs lecture, Env shared, Env lecture
#   Func AE shared, IDs shared, Func shared, Func lecture
#   Rec  AE shared, IDs shared, Func shared, Rec shared, Rec lecture
#
# PLIR_DIR names the folder that holds AE/, ABE/, IDs/, Env/, Func/ and Rec/. It defaults to
# the top of the repository, the folder above this script.
set -e

usage="usage: run_agent.sh CHAPTER REQUEST [SKILL_DIR] [MODEL]   (CHAPTER: AE, ABE, IDs, Env, Func or Rec)"
chapter=${1:?$usage}
request=${2:?$usage}
skill=${3:-none}
model=${4:-sonnet}

case $chapter in
  AE)  files="AE/plir_rocq_ae_shared.v AE/plir_ae_lecture.v" ;;
  ABE) files="AE/plir_rocq_ae_shared.v ABE/plir_rocq_abe_shared.v ABE/plir_abe_lecture.v" ;;
  IDs) files="AE/plir_rocq_ae_shared.v IDs/plir_rocq_ids_shared.v IDs/plir_ids_lecture.v" ;;
  Env) files="AE/plir_rocq_ae_shared.v IDs/plir_rocq_ids_shared.v IDs/plir_ids_lecture.v Env/plir_rocq_env_shared.v Env/plir_env_lecture.v" ;;
  Func) files="AE/plir_rocq_ae_shared.v IDs/plir_rocq_ids_shared.v Func/plir_rocq_func_shared.v Func/plir_func_lecture.v" ;;
  Rec) files="AE/plir_rocq_ae_shared.v IDs/plir_rocq_ids_shared.v Func/plir_rocq_func_shared.v Rec/plir_rocq_rec_shared.v Rec/plir_rec_lecture.v" ;;
  *) echo "unknown chapter '$chapter'. $usage" >&2; exit 2 ;;
esac

here=$(cd "$(dirname "$0")" && pwd)
root=${PLIR_DIR:-$here/..}
request=$(cd "$(dirname "$request")" && pwd)/$(basename "$request")

[ "$skill" != none ] && skill=$(cd "$skill" && pwd)
label=$(basename "$request" .txt)
[ "$skill" = none ] && tag=noskill || tag=skill
run="$PWD/runs/$label.$tag.$model.$(date +%H%M%S)"
mkdir -p "$run"
cd "$run"

for f in $files; do
  cp "$root/$f" .
  coqc -Q . "" "$(basename "$f")"
done

set -- --safe-mode --model "$model" \
  --tools "Read,Write,Edit,Glob,Grep,Bash" \
  --permission-mode acceptEdits \
  --allowedTools "Bash(coqc:*)" "Bash(rocq:*)" "Bash(echo:*)" \
  --permission-prompts none --no-session-persistence --max-budget-usd 1
if [ "$skill" != none ]; then
  set -- "$@" --append-system-prompt "$(cat "$skill/SKILL.md")"
fi

echo "folder: $run"
claude -p "$@" < "$request"

echo "---"
if [ -f Task.v ]; then
  coqc -Q . "" Task.v && echo "Task.v compiles"
else
  echo "no Task.v was written"
fi
