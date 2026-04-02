#!/bin/bash
# ============================================
# 마케팅트루먼쇼 봇 - 맥미니 설치 스크립트
# ============================================
# 사용법: bash install.sh
#
# 사전 요구사항:
#   - Node.js 22+  : nvm install 22
#   - Bun          : curl -fsSL https://bun.sh/install | bash
#   - Claude Code  : npm install -g @anthropic-ai/claude-code

set -e

echo "🤖 마케팅트루먼쇼 봇 설치 시작..."

# 1. 디렉토리 생성
echo "📁 설정 디렉토리 생성..."
mkdir -p ~/.claude/channels/discord

# 2. 설정 파일 복사
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "🔑 봇 토큰 설정..."
cp "$SCRIPT_DIR/.env" ~/.claude/channels/discord/.env
chmod 600 ~/.claude/channels/discord/.env

echo "⚙️  접근 제어 설정..."
cp "$SCRIPT_DIR/access.json" ~/.claude/channels/discord/access.json

# 3. 커스텀 server.ts 복사 (환영 메시지 + 모더레이션 기능 포함)
echo "📦 커스텀 서버 코드 복사..."
PLUGIN_DIR="$HOME/.claude/plugins/cache/claude-plugins-official/discord/0.0.4"
if [ -d "$PLUGIN_DIR" ]; then
  cp "$SCRIPT_DIR/server.ts" "$PLUGIN_DIR/server.ts"
  echo "   → 기존 플러그인 디렉토리에 복사 완료"
else
  echo "   ⚠️  플러그인이 아직 설치되지 않았습니다."
  echo "   → claude plugin install discord@claude-plugins-official 실행 후 다시 시도"
fi

# 4. 디스코드 플러그인 설치
echo "🔌 디스코드 플러그인 설치..."
claude plugin install discord@claude-plugins-official 2>/dev/null || echo "   (이미 설치됨)"

# 5. 커스텀 server.ts 재복사 (플러그인 설치로 덮어씌워졌을 수 있음)
PLUGIN_DIR="$HOME/.claude/plugins/cache/claude-plugins-official/discord/0.0.4"
if [ -d "$PLUGIN_DIR" ]; then
  cp "$SCRIPT_DIR/server.ts" "$PLUGIN_DIR/server.ts"
fi
# marketplaces 경로에도 복사
MARKET_DIR="$HOME/.claude/plugins/marketplaces/claude-plugins-official/external_plugins/discord"
if [ -d "$MARKET_DIR" ]; then
  cp "$SCRIPT_DIR/server.ts" "$MARKET_DIR/server.ts"
fi

echo ""
echo "✅ 설치 완료!"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  봇 실행 방법:"
echo "  claude --dangerously-skip-permissions --channels 'plugin:discord@claude-plugins-official'"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📌 등록된 채널:"
echo "   • access.json에 등록된 채널 목록 참조"
echo ""
echo "📌 봇 기능:"
echo "   • 환영 메시지 (새 멤버 입장 시 자동 전송)"
echo "   • 질문 모더레이션 (초안 → 관리자 승인 → 답변 게시)"
