#!/bin/bash
# ============================================
# Claude Discord Bot — 맥미니 설치 스크립트 (2봇 동시 운영)
# ============================================
# 사용법: bash install.sh
#
# 사전 요구사항:
#   - Node.js 22+   : nvm install 22
#   - Bun           : curl -fsSL https://bun.sh/install | bash
#   - Claude Code   : npm install -g @anthropic-ai/claude-code
#   - tmux          : brew install tmux
#
# 토큰/접근설정 파일 (이 install.sh를 실행하기 전에 macmini-deploy/ 안에 있어야 함):
#   - macmini-deploy/.env.claudeassistant
#   - macmini-deploy/.env.marketing
#   - macmini-deploy/access.json
#
# 위 3개 파일은 .gitignore에 의해 git에서 제외됩니다.
# 맥북에서 scp로 따로 보내주세요:
#   scp ~/.claude/channels/discord/.env.claudeassistant <user>@<macmini>:~/ai-assistant/macmini-deploy/
#   scp ~/.claude/channels/discord/.env.marketing       <user>@<macmini>:~/ai-assistant/macmini-deploy/
#   scp ~/.claude/channels/discord/access.json          <user>@<macmini>:~/ai-assistant/macmini-deploy/

set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CHANNEL_DIR="$HOME/.claude/channels/discord"

echo "🤖 Claude Discord Bot 설치 시작 (맥미니 / 2봇 운영)"
echo ""

# 0. 필수 도구 확인
echo "🔍 [0/5] 필수 도구 점검..."
MISSING=()
command -v node >/dev/null 2>&1 || MISSING+=("node (Node.js 22+)")
command -v bun  >/dev/null 2>&1 || MISSING+=("bun")
command -v claude >/dev/null 2>&1 || MISSING+=("claude (Claude Code CLI)")
command -v tmux >/dev/null 2>&1 || MISSING+=("tmux")
if [ ${#MISSING[@]} -gt 0 ]; then
  echo "❌ 다음 도구가 설치되어 있지 않습니다:"
  for t in "${MISSING[@]}"; do echo "   - $t"; done
  echo ""
  echo "설치 명령어:"
  echo "  Node.js 22+ : nvm install 22 && nvm use 22"
  echo "  Bun         : curl -fsSL https://bun.sh/install | bash"
  echo "  Claude Code : npm install -g @anthropic-ai/claude-code"
  echo "  tmux        : brew install tmux"
  exit 1
fi
echo "   ✓ node $(node --version)"
echo "   ✓ bun $(bun --version)"
echo "   ✓ claude $(claude --version 2>&1 | head -1)"
echo "   ✓ tmux $(tmux -V)"
echo ""

# 1. 토큰/접근설정 파일 존재 확인
echo "🔑 [1/5] 토큰/접근설정 파일 확인..."
REQUIRED_FILES=(".env.claudeassistant" ".env.marketing" "access.json")
MISSING_FILES=()
for f in "${REQUIRED_FILES[@]}"; do
  if [ ! -f "$SCRIPT_DIR/$f" ]; then
    MISSING_FILES+=("$f")
  fi
done
if [ ${#MISSING_FILES[@]} -gt 0 ]; then
  echo "❌ 다음 파일이 macmini-deploy/ 디렉토리에 없습니다:"
  for f in "${MISSING_FILES[@]}"; do echo "   - $f"; done
  echo ""
  echo "맥북에서 scp로 보내주세요:"
  for f in "${MISSING_FILES[@]}"; do
    echo "   scp ~/.claude/channels/discord/$f <user>@<macmini>:$SCRIPT_DIR/"
  done
  exit 1
fi
echo "   ✓ 토큰 2개 + access.json 확인됨"
echo ""

# 2. 디렉토리 생성 + 파일 복사
echo "📁 [2/5] ~/.claude/channels/discord/ 구성..."
mkdir -p "$CHANNEL_DIR"
cp "$SCRIPT_DIR/.env.claudeassistant" "$CHANNEL_DIR/.env.claudeassistant"
cp "$SCRIPT_DIR/.env.marketing"       "$CHANNEL_DIR/.env.marketing"
cp "$SCRIPT_DIR/access.json"          "$CHANNEL_DIR/access.json"
chmod 600 "$CHANNEL_DIR/.env.claudeassistant" "$CHANNEL_DIR/.env.marketing"
echo "   ✓ 토큰 파일 (chmod 600)"
echo "   ✓ access.json"
echo ""

# 3. 디스코드 플러그인 설치 (이미 설치된 경우 무시)
echo "🔌 [3/5] 디스코드 플러그인 설치..."
claude plugin install discord@claude-plugins-official 2>/dev/null || echo "   (이미 설치됨)"
echo ""

# 4. 커스텀 server.ts 적용 (환영 메시지 + 모더레이션 기능)
echo "📦 [4/5] 커스텀 server.ts 적용..."
PLUGIN_DIR="$HOME/.claude/plugins/cache/claude-plugins-official/discord/0.0.4"
MARKET_DIR="$HOME/.claude/plugins/marketplaces/claude-plugins-official/external_plugins/discord"
if [ -d "$PLUGIN_DIR" ]; then
  cp "$SCRIPT_DIR/server.ts" "$PLUGIN_DIR/server.ts"
  echo "   ✓ 플러그인 캐시: $PLUGIN_DIR"
else
  echo "   ⚠️  플러그인 캐시 디렉토리를 찾지 못했습니다: $PLUGIN_DIR"
fi
if [ -d "$MARKET_DIR" ]; then
  cp "$SCRIPT_DIR/server.ts" "$MARKET_DIR/server.ts"
  echo "   ✓ 마켓플레이스: $MARKET_DIR"
fi
echo ""

# 5. dual-bot-launch.sh 권한 부여
echo "🚀 [5/5] dual-bot-launch.sh 권한..."
chmod +x "$SCRIPT_DIR/dual-bot-launch.sh"
echo "   ✓ $SCRIPT_DIR/dual-bot-launch.sh"
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  ✅ 설치 완료!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  봇 실행:"
echo "    bash \"$SCRIPT_DIR/dual-bot-launch.sh\""
echo ""
echo "  세션 확인:"
echo "    tmux attach -t claude-assistant"
echo "    tmux attach -t claude-marketing"
echo ""
echo "  세션에서 나가기: Ctrl+B → D"
echo ""
echo "  📌 등록된 채널 수:"
python3 -c "import json; d=json.load(open('$CHANNEL_DIR/access.json')); print('     • access.json:', len(d['groups']), '개 그룹')" 2>/dev/null || true
echo ""
