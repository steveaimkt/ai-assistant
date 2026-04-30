#!/bin/bash
# 2개 디스코드 봇 동시 실행 스크립트 (맥미니용)
# - ClaudeAssistant (봇 1)
# - 마케팅트루먼쇼 봇 (봇 2)
#
# 사용법: bash dual-bot-launch.sh

set -u

# Homebrew 경로 (Apple Silicon / Intel 모두 커버)
export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.bun/bin:$HOME/.local/bin:$PATH"

# tmux 자동 탐색
TMUX="$(command -v tmux || true)"
if [ -z "$TMUX" ]; then
  echo "❌ tmux가 설치되어 있지 않습니다."
  echo "   설치: brew install tmux"
  exit 1
fi

ENV_DIR="$HOME/.claude/channels/discord"

# AGENT_DIR 자동 탐색 — 환경변수 우선, 그 다음 기본 후보들
if [ -n "${AGENT_DIR:-}" ] && [ -d "$AGENT_DIR" ]; then
  :
elif [ -d "$HOME/Desktop/클로드 채널/마케팅트루먼쇼 에이전트" ]; then
  AGENT_DIR="$HOME/Desktop/클로드 채널/마케팅트루먼쇼 에이전트"
elif [ -d "$HOME/Desktop/WMBB 4.0/클로드 채널/마케팅트루먼쇼 에이전트" ]; then
  AGENT_DIR="$HOME/Desktop/WMBB 4.0/클로드 채널/마케팅트루먼쇼 에이전트"
else
  AGENT_DIR="$HOME"
  echo "⚠️  마케팅트루먼쇼 에이전트 디렉토리를 찾지 못했습니다. 봇이 \$HOME에서 실행됩니다."
fi

SESSION1="claude-assistant"
SESSION2="claude-marketing"

# 토큰 읽기 (macOS 호환 grep)
if [ ! -f "$ENV_DIR/.env.claudeassistant" ] || [ ! -f "$ENV_DIR/.env.marketing" ]; then
  echo "❌ 토큰 파일을 찾을 수 없습니다."
  echo "   필요한 파일:"
  echo "   - $ENV_DIR/.env.claudeassistant"
  echo "   - $ENV_DIR/.env.marketing"
  echo "   먼저 install.sh를 실행하세요."
  exit 1
fi

TOKEN1=$(grep 'DISCORD_BOT_TOKEN=' "$ENV_DIR/.env.claudeassistant" | cut -d= -f2 | tr -d '\n ')
TOKEN2=$(grep 'DISCORD_BOT_TOKEN=' "$ENV_DIR/.env.marketing" | cut -d= -f2 | tr -d '\n ')

if [ -z "$TOKEN1" ] || [ -z "$TOKEN2" ]; then
  echo "❌ 토큰 파일은 있으나 DISCORD_BOT_TOKEN 값이 비어있습니다."
  exit 1
fi

echo "=== 디스코드 봇 동시 실행 ==="
echo "AGENT_DIR: $AGENT_DIR"
echo ""

# --- Bot 1: ClaudeAssistant ---
echo "[1/2] ClaudeAssistant 시작..."
if "$TMUX" has-session -t "$SESSION1" 2>/dev/null; then
  echo "  기존 세션 종료 중..."
  "$TMUX" kill-session -t "$SESSION1"
fi
"$TMUX" new-session -d -s "$SESSION1" -c "$AGENT_DIR"
"$TMUX" send-keys -t "$SESSION1" "cd \"$AGENT_DIR\" && DISCORD_BOT_TOKEN=$TOKEN1 claude --dangerously-skip-permissions --channels 'plugin:discord@claude-plugins-official'" Enter
echo "  tmux 세션 '$SESSION1' 시작됨"

echo "  플러그인 로드 대기 중 (20초)..."
sleep 20

# --- Bot 2: 마케팅트루먼쇼 봇 ---
echo "[2/2] 마케팅트루먼쇼 봇 시작..."
if "$TMUX" has-session -t "$SESSION2" 2>/dev/null; then
  echo "  기존 세션 종료 중..."
  "$TMUX" kill-session -t "$SESSION2"
fi
"$TMUX" new-session -d -s "$SESSION2" -c "$AGENT_DIR"
"$TMUX" send-keys -t "$SESSION2" "cd \"$AGENT_DIR\" && DISCORD_BOT_TOKEN=$TOKEN2 claude --dangerously-skip-permissions --channels 'plugin:discord@claude-plugins-official'" Enter
echo "  tmux 세션 '$SESSION2' 시작됨"

echo ""
echo "=== 완료 ==="
echo ""
echo "세션 확인:"
echo "  tmux attach -t claude-assistant    # ClaudeAssistant"
echo "  tmux attach -t claude-marketing    # 마케팅트루먼쇼 봇"
echo ""
echo "세션에서 나가기: Ctrl+B → D"
echo ""
echo "전체 종료:"
echo "  tmux kill-session -t claude-assistant"
echo "  tmux kill-session -t claude-marketing"
