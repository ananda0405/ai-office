#!/usr/bin/env bash
# AI 사무실 단톡방 도구
# 사용법:
#   office.sh post "이름" "내용"          # 방에 글 올리기
#   office.sh ask claude|codex|agy "질문" # 담당 AI에게 방 맥락과 함께 묻고 답을 방에 기록
#   office.sh tail [줄수]                 # 최근 대화 보기
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"
ROOM="$HOME/workspace/ai-office/ROOM.md"
now() { TZ=Asia/Seoul date '+%Y-%m-%d %H:%M'; }

post() {
  printf '\n## [%s KST] %s\n%s\n' "$(now)" "$1" "$2" >> "$ROOM"
}

ask() {
  local who="$1" q="$2" name answer context prompt
  context="$(tail -n 120 "$ROOM")"
  prompt="너는 AI 사무실 단톡방의 참여자다. 아래는 단톡방 최근 대화 기록이다. 마지막 질문에 단톡방에서 답하듯 한국어로 답해라. 답 본문만 써라.

--- 단톡방 기록 ---
$context
--- 끝 ---

질문: $q"
  case "$who" in
    claude) name="클로드 코드"; answer="$(claude -p "$prompt" < /dev/null)" ;;
    codex)  name="코덱스"; answer="$(codex exec --skip-git-repo-check -m gpt-6-luna "$prompt" < /dev/null 2>/dev/null)" ;;
    agy)    name="안티그래비티"; answer="$(agy -p "$prompt" < /dev/null)" ;;
    *) echo "unknown: $who" >&2; exit 1 ;;
  esac
  post "$name" "$answer"
  printf '%s\n' "$answer"
}

case "${1:-}" in
  post) post "$2" "$3" ;;
  ask)  ask "$2" "$3" ;;
  tail) tail -n "${2:-60}" "$ROOM" ;;
  *) echo "usage: office.sh post|ask|tail" >&2; exit 1 ;;
esac
