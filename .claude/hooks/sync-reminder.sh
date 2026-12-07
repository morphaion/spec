#!/usr/bin/env bash
# PostToolUse: when a source-of-truth document changes, remind Claude which
# documents must change with it (CLAUDE.md: "update both in the same change").
set -euo pipefail

file=$(jq -r '.tool_input.file_path // empty')
rel="${file#"$CLAUDE_PROJECT_DIR"/}"

case "$rel" in
  docs/model.md)
    msg="docs/model.md changed. In the same change: update docs/whitepaper.md (and Appendix A if an axiom changed), record any settled decision in docs/roadmap.md, and check ../core for code that depends on the changed concept." ;;
  docs/whitepaper.md)
    msg="docs/whitepaper.md changed. Make sure docs/model.md still holds the definition (one source of truth per fact) and that the Claude Doc version of the white paper is in step." ;;
  docs/grammar.ebnf)
    msg="docs/grammar.ebnf changed. Update docs/language.md in the same change and check the parser in ../core/morph." ;;
  docs/language.md)
    msg="docs/language.md changed. Check that docs/grammar.ebnf still matches it." ;;
  *) exit 0 ;;
esac

jq -n --arg m "$msg" '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $m}}'
