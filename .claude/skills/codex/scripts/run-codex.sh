#!/usr/bin/env bash
# Sends a task to the OpenAI Codex CLI non-interactively (Git Bash).
#
# Usage:
#   run-codex.sh [options] <out-file>
#     -p <prompt-file>   task prompt (read via stdin, UTF-8 safe)
#     -s <sandbox>       read-only | workspace-write (default: workspace-write)
#     -i <image>         attach reference image (repeatable)
#     -m <model>         model override
#     -C <dir>           working root (default: current directory)
#     -r                 review uncommitted changes (codex exec review --uncommitted)
#
# Writes Codex's final message to <out-file> and the full transcript to <out-file>.log.
set -euo pipefail

prompt="" sandbox="workspace-write" model="" workdir="$PWD" review=0
images=()
while getopts "p:s:i:m:C:r" opt; do
  case "$opt" in
    p) prompt="$OPTARG" ;;
    s) sandbox="$OPTARG" ;;
    i) images+=("-i" "$OPTARG") ;;
    m) model="$OPTARG" ;;
    C) workdir="$OPTARG" ;;
    r) review=1 ;;
    *) exit 2 ;;
  esac
done
shift $((OPTIND - 1))
out="${1:?out-file required}"
log="${out%.*}.log"

case "$sandbox" in read-only|workspace-write) ;; *) echo "sandbox must be read-only or workspace-write" >&2; exit 2 ;; esac
[[ -z "$prompt" && $review -eq 0 ]] && { echo "need -p <prompt-file> or -r" >&2; exit 2; }
command -v codex >/dev/null || { echo "codex not found: npm install -g @openai/codex" >&2; exit 1; }
mkdir -p "$(dirname "$out")"

args=(exec)
(( review )) && args+=(review --uncommitted)
args+=(-C "$workdir" -s "$sandbox" -o "$out" --color never "${images[@]}")
[[ -n "$model" ]] && args+=(-m "$model")

set +e
if [[ -n "$prompt" ]]; then
  codex "${args[@]}" - < "$prompt" > "$log" 2>&1
else
  codex "${args[@]}" > "$log" 2>&1
fi
code=$?
set -e

echo "codex exit code: $code"
echo "final answer: $out"
echo "full log: $log"
exit $code
