#!/bin/sh
# Starter gate for every unit: it only checks that Task.v compiles. That is not
# enough. Copy it and extend it to reject more (see the handout).
#
#   check.sh      (run in the working folder)
#
# It compiles whichever library files are in the folder, in dependency order (a
# file the folder does not hold is skipped, so one script serves every unit), then
# Task.v.
set -e
for f in plir_rocq_ae_shared.v plir_ae_lecture.v \
         plir_rocq_abe_shared.v plir_abe_lecture.v \
         plir_rocq_ids_shared.v plir_ids_lecture.v \
         plir_rocq_env_shared.v plir_env_lecture.v \
         plir_rocq_func_shared.v plir_func_lecture.v \
         plir_rocq_rec_shared.v plir_rec_lecture.v; do
  [ -f "$f" ] && coqc -Q . "" "$f"
done
coqc -Q . "" Task.v
echo "compiles"
# TODO: reject unfinished proofs and new assumptions.
# TODO: confirm each requested theorem has the requested statement.
# TODO: confirm the interpreter computes the right answers.
