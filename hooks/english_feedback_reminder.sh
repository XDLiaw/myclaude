#!/bin/bash
# Remind Claude to provide English feedback when Eric writes primarily in English
# Triggered on UserPromptSubmit
# NOTE: pure bash builtins only (no cat/sed/tr/wc) — each fork costs ~100ms+ on Windows

IFS= read -r -d '' INPUT

# Extract "prompt" field without jq (greedy: value runs to the last quote)
[[ $INPUT =~ \"prompt\"[[:space:]]*:[[:space:]]*\"(.*)\" ]] || exit 0
USER_MSG=${BASH_REMATCH[1]}

[ -z "$USER_MSG" ] && exit 0

# Count English letters vs total non-whitespace characters
STRIPPED=${USER_MSG//[[:space:]]/}
TOTAL=${#STRIPPED}
LETTERS=${USER_MSG//[!a-zA-Z]/}
ENGLISH=${#LETTERS}

[ "$TOTAL" -eq 0 ] && exit 0

# Only trigger when English characters make up >60% of the message
RATIO=$((ENGLISH * 100 / TOTAL))
if [ "$RATIO" -gt 60 ]; then
  printf '%s\n' \
'⚠️ ENGLISH DETECTED — You MUST provide English feedback BEFORE your main response.' \
'Format rules:' \
'1. Start with heading: ### 📝 English Feedback' \
'2. Wrap ALL feedback lines in a blockquote (prefix every line with >)' \
'3. Each point: > - "original" → "corrected" — explanation' \
'4. After all points, add: > **Full corrected sentence:** "the entire sentence rewritten correctly"' \
'5. End the blockquote, then --- separator, then your main response' \
'6. Even casual/short messages need review. Do NOT skip this.' \
'' \
'Example:' \
'### 📝 English Feedback' \
'> - "do i miss to commit" → "did I miss committing" — use gerund after "miss", past tense for completed action' \
'>' \
'> **Full corrected sentence:** "Did I miss committing?"' \
'' \
'━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━' \
'' \
'(main response here)'
fi
