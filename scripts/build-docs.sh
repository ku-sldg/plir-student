#!/usr/bin/env bash
# Build the standalone, student-facing coqdoc site into ./site
#
#   - includes shared / lecture / exercises / summary for every chapter
#   - OMITS solutions and instructor guides
#   - orders chapters by the dependency chain (AE -> ... -> RSEMon)
#   - themes coqdoc's output and writes a custom landing page
#
# Requires a built development (.glob files): run `make` first.
# (Future: an Alectryon pass over the *lecture* files would slot in here,
#  once a Rocq-9.x-compatible engine is available.)

set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

SRC=docs-src
OUT=site

# chapter table: dir | stem | group | title | one-line description
#                (kept in dependency order)
read -r -d '' TABLE <<'EOF' || true
AE|ae|Expressions & binding|Arithmetic Expressions|The AE language and its evaluator — the starting point.
ABE|abe|Expressions & binding|Adding Booleans|Booleans, a conditional, and a first type checker.
IDs|ids|Expressions & binding|Adding Identifiers|Immutable bindings and substitution.
Env|env|Expressions & binding|Adding Environments|Deferred substitution via environments.
Func|func|Functions & recursion|Adding Functions|Closures, scoping, strict vs lazy, and elaboration.
Rec|rec|Functions & recursion|Untyped Recursion|Recursion with no new construct: the Y and Z combinators.
TFun|tfun|Types|Typed Functions|A typed language with its type checker.
TRec|trec|Types|Typed Recursion|A typed fix: type safety with recursion restored.
DS|ds|Types|Data Structures|Products, sums, and lists as first-class types with a type checker and evaluator.
RMon|rmon|Monadic type checkers|Reader Monad|Refactoring the checker with a Reader monad (agreement theorem).
EMon|emon|Monadic type checkers|Reader + Either|Descriptive error messages and a refinement theorem.
State|state|Mutable state|Mutable State|Reference cells and an explicitly threaded store.
SMon|smon|Mutable state|State Monad|Hiding the store threading behind a State monad.
RSMon|rsmon|Combining effects|Reader + State|One monad hiding both the environment and the store.
RSEMon|rsemon|Combining effects|Reader + State + Either|The capstone: three effects in one monad.
EOF

# --- guard: coqdoc needs globalization info from a build ---
if ! ls AE/*.glob >/dev/null 2>&1; then
  echo "error: no .glob files found — run 'make' first." >&2
  exit 1
fi

rm -rf "$OUT"; mkdir -p "$OUT"

# --- assemble coqdoc args in dependency order (student-facing files only) ---
QARGS=(); FILES=()
while IFS='|' read -r dir stem group title desc; do
  [ -z "${dir:-}" ] && continue
  QARGS+=(-Q "$dir" "")
  FILES+=("$dir/plir_rocq_${stem}_shared.v"
          "$dir/plir_${stem}_lecture.v"
          "$dir/plir_${stem}_exercises.v")
  # the AI-assisted Exercises are optional (not every chapter has one yet)
  [ -f "$dir/plir_${stem}_ai_exercises.v" ] && \
    FILES+=("$dir/plir_${stem}_ai_exercises.v")
  FILES+=("$dir/plir_${stem}_summary.v")
done <<< "$TABLE"
# appendix: tactics quick reference.  Its Javadoc-style " * " comments need
# cleaning for coqdoc, so render a cleaned temporary copy (source untouched).
CS_TMP="$(mktemp -d)"
cp TACTICS_CHEATSHEET.v "$CS_TMP/"
perl scripts/clean-doc-comments.pl "$CS_TMP/TACTICS_CHEATSHEET.v"
FILES+=("$CS_TMP/TACTICS_CHEATSHEET.v")

echo "coqdoc: rendering ${#FILES[@]} student-facing files -> $OUT/"
rocq doc --html --toc --no-index --utf8 --interpolate --parse-comments --no-externals --no-lib-name \
  --with-header "$SRC/header.html" --with-footer "$SRC/footer.html" \
  -d "$OUT" "${QARGS[@]}" "${FILES[@]}"

rm -rf "$CS_TMP"
# keep the cheat sheet's hand-indented examples readable
perl -0pi -e 's|</head>|<style>.doc{white-space:pre-wrap}</style>\n</head>|' "$OUT/TACTICS_CHEATSHEET.html"

# --- layer the theme on top of coqdoc's default stylesheet ---
# Drop coqdoc's stock `#header {...}` rules: our nav is `#topnav`, so those
# selectors are dead here and their bare border-style trips CSS linters.
perl -0pi -e 's/#header[^{}]*\{[^{}]*\}\s*//g' "$OUT/coqdoc.css"
cat "$SRC/theme.css" >> "$OUT/coqdoc.css"

# --- landing page (index.html) ---
{
  cat "$SRC/index-head.html"
  prev_group=""
  while IFS='|' read -r dir stem group title desc; do
    [ -z "${dir:-}" ] && continue
    if [ "$group" != "$prev_group" ]; then
      printf '  <div class="grp">%s</div>\n' "$group"
      prev_group="$group"
    fi
    printf '  <a class="item" href="plir_%s_lecture.html"><span class="tag">%s</span><span class="desc"><b>%s</b> — %s</span></a>\n' \
      "$stem" "$dir" "$title" "$desc"
    printf '  <a class="aiset" href="plir_%s_exercises.html">Exercises &#8594;</a>\n' \
      "$stem"
    if [ -f "$dir/plir_${stem}_ai_exercises.v" ]; then
      printf '  <a class="aiset" href="plir_%s_ai_exercises.html">AI&#8209;assisted Exercises &#8594;</a>\n' \
        "$stem"
    fi
  done <<< "$TABLE"
  printf '  <div class="grp">Appendix</div>\n'
  # Skill Units: one downloadable tarball of the student skill units (AE, ABE, IDs,
  # Env, Func, Rec). It holds each unit's student folder, the two shared scripts and their
  # README, and the chapter files the scripts load, laid out as in the repository
  # so `skill_unit/run_agent.sh` works from the unpacked folder. Only these named
  # paths go in, so the instructor folders and ROADMAP.md can never reach it.
  if [ -d skill_unit/AE/student ]; then
    tmp="$(mktemp -d)"; pkg="plir_skill_units"
    mkdir -p "$tmp/$pkg/skill_unit"
    for f in run_agent.sh check.sh README.md; do
      cp "skill_unit/$f" "$tmp/$pkg/skill_unit/$f"
    done
    for u in AE ABE IDs Env Func Rec; do
      [ -d "skill_unit/$u/student" ] || continue
      mkdir -p "$tmp/$pkg/skill_unit/$u" "$tmp/$pkg/$u"
      cp -R "skill_unit/$u/student" "$tmp/$pkg/skill_unit/$u/student"
      rm -rf "$tmp/$pkg/skill_unit/$u/student/runs"
      stem=$(echo "$u" | tr 'A-Z' 'a-z')
      for f in "plir_rocq_${stem}_shared.v" "plir_${stem}_lecture.v" "plir_${stem}_ai_exercises.v"; do
        [ -f "$u/$f" ] && cp "$u/$f" "$tmp/$pkg/$u/$f"
      done
    done
    COPYFILE_DISABLE=1 tar -czf "$OUT/$pkg.tar.gz" -C "$tmp" "$pkg"
    rm -rf "$tmp"
    printf '  <a class="item" href="%s.tar.gz" download><span class="tag">Skills</span><span class="desc"><b>Skill Units</b> &mdash; Handouts, practice requests, scripts and chapter files for the AI-assisted skill units in AE, ABE, IDs, Env, Func and Rec (download).</span></a>\n' "$pkg"
  fi
  printf '  <a class="item" href="TACTICS_CHEATSHEET.html"><span class="tag">Tactics</span><span class="desc"><b>Tactics Cheat Sheet</b> — Quick reference for the Rocq tactics used across all chapters.</span></a>\n'
  cat "$SRC/index-foot.html"
} > "$OUT/index.html"

echo "done -> $OUT/index.html"
