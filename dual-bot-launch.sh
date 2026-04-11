#!/bin/bash
# 2개 디스코드 봇 동시 실행 스크립트
# - ClaudeAssistant (봇 1)
# - 마케팅트루먼쇼 봇 (봇 2)
#
# 사용법: bash ~/Desktop/클로드\ 채널/dual-bot-launch.sh

export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"

TMUX="/opt/homebrew/bin/tmux"
ENV_DIR="$HOME/.claude/channels/discord"
AGENT_DIR="$HOME/Desktop/클로드 채널/마케팅트루먼쇼 에이전트"

SESSION1="claude-assistant"
SESSION2="claude-marketing"

# 토큰 파일에서 읽기
TOKEN1=$(grep -oP '(?<=DISCORD_BOT_TOKEN=).*' "$ENV_DIR/.env.claudeassistant" | tr -d '\n')
TOKEN2=$(grep -oP '(?<=DISCORD_BOT_TOKEN=).*' "$ENV_DIR/.env.marketing" | tr -d '\n')

if [ -z "$TOKEN1" ]; then
  # macOS grep 호환
  TOKEN1=$(grep 'DISCORD_BOT_TOKEN=' "$ENV_DIR/.env.claudeassistant" | cut -d= -f2 | tr -d '\n ')
fi
if [ -z "$TOKEN2" ]; then
  TOKEN2=$(grep 'DISCORD_BOT_TOKEN=' "$ENV_DIR/.env.marketing" | cut -d= -f2 | tr -d '\n ')
fi

if [ -z "$TOKEN1" ] || [ -z "$TOKEN2" ]; then
  echo "❌ 토큰 파일을 찾을 수 없습니다."
  echo "   필요한 파일:"
  echo "   - $ENV_DIR/.env.claudeassistant"
  echo "   - $ENV_DIR/.env.marketing"
  exit 1
fi

echo "=== 디스코드 봇 동시 실행 ==="
echo ""

# --- Bot 1: ClaudeAssistant ---
echo "[1/2] ClaudeAssistant (봇 1) 시작..."

if $TMUX has-session -t "$SESSION1" 2>/dev/null; then
  echo "  기존 세션 종료 중..."
  $TMUX kill-session -t "$SESSION1"
fi

$TMUX new-session -d -s "$SESSION1" -c "$AGENT_DIR"
$TMUX send-keys -t "$SESSION1" "cd \"$AGENT_DIR\" && DISCORD_BOT_TOKEN=$TOKEN1 claude --dangerously-skip-permissions --channels 'plugin:discord@claude-plugins-official'" Enter

echo "  tmux 세션 '$SESSION1' 시작됨"

# 첫 번째 봇이 플러그인을 로드할 시간 확보
echo "  플러그인 로드 대기 중 (20초)..."
sleep 20

# --- Bot 2: 마케팅트루먼쇼 봇 ---
echo "[2/2] 마케팅트루먼쇼 봇 (봇 2) 시작..."

if $TMUX has-session -t "$SESSION2" 2>/dev/null; then
  echo "  기존 세션 종료 중..."
  $TMUX kill-session -t "$SESSION2"
fi

$TMUX new-session -d -s "$SESSION2" -c "$AGENT_DIR"
$TMUX send-keys -t "$SESSION2" "cd \"$AGENT_DIR\" && DISCORD_BOT_TOKEN=$TOKEN2 claude --dangerously-skip-permissions --channels 'plugin:discord@claude-plugins-official'" Enter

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
