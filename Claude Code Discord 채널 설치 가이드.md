# Claude Code x Discord 채널 설치 가이드

Claude Code를 디스코드 봇으로 연결하여, 디스코드에서 직접 AI 비서를 사용하는 방법.

> **권장:** 터미널에서 직접 명령어를 입력하기보다 **VSCode + Claude Code** 환경에서 진행하는 것을 추천합니다. 파일 생성/편집, 설정, 오류 진단까지 대화로 요청하면 자동 처리되어 훨씬 빠르고 실수가 적습니다. VSCode에서 Claude Code를 열고 "디스코드 채널 설치해줘"라고 요청하면 아래 과정을 알아서 진행합니다.

---

## 사전 준비

| 항목 | 설치 명령 |
|------|-----------|
| Claude Code CLI | `npm install -g @anthropic-ai/claude-code` |
| Bun (런타임) | `brew install bun` |
| tmux | `brew install tmux` |
| Node.js 22+ | `nvm install 22` |

---

## Step 1: Discord 봇 생성

1. [Discord Developer Portal](https://discord.com/developers/applications) 접속
2. **New Application** → 이름 입력 (예: ClaudeAssistant)
3. **Bot** 탭 → **Reset Token** → 토큰 복사 (한 번만 표시됨!)
4. **Privileged Gateway Intents** 3개 모두 활성화:
   - Presence Intent
   - Server Members Intent
   - **Message Content Intent** (필수)
5. **OAuth2 → URL Generator**:
   - Scopes: `bot`
   - Bot Permissions: `Send Messages`, `Read Message History`, `View Channels`
   - 생성된 URL로 서버에 봇 초대

---

## Step 2: 플러그인 설치

터미널에서 Claude Code 실행 후:

```
/plugin install discord@claude-plugins-official
```

설치 확인:
```
/plugins
```

---

## Step 3: 봇 토큰 설정

```bash
# 디렉토리 생성
mkdir -p ~/.claude/channels/discord

# 토큰 저장
echo "DISCORD_BOT_TOKEN=여기에_복사한_토큰_붙여넣기" > ~/.claude/channels/discord/.env
```

---

## Step 4: 접근 제어 설정

`~/.claude/channels/discord/access.json` 파일 생성:

```json
{
  "dmPolicy": "allowlist",
  "allowFrom": [
    "본인_디스코드_유저_ID"
  ],
  "groups": {
    "채널_ID": {
      "requireMention": true,
      "allowFrom": []
    }
  },
  "pending": {}
}
```

**디스코드 ID 확인법:**
1. 디스코드 설정 → 고급 → **개발자 모드** 활성화
2. 본인 프로필 우클릭 → **사용자 ID 복사**
3. 채널 우클릭 → **채널 ID 복사**

**설정 설명:**
- `dmPolicy: "allowlist"` → DM은 allowFrom에 있는 사용자만 허용
- `requireMention: true` → 서버 채널에서 @봇이름 멘션해야 응답
- `allowFrom: []` → 해당 채널에서는 누구나 멘션으로 사용 가능

---

## Step 5: Claude Code 설정

`~/.claude/settings.json`에 플러그인 활성화:

```json
{
  "permissions": {
    "allow": ["Edit", "Write", "Bash(*)"]
  },
  "enabledPlugins": {
    "discord@claude-plugins-official": true
  },
  "skipDangerousModePermissionPrompt": true
}
```

---

## Step 6: 수동 실행 테스트

```bash
claude --dangerously-skip-permissions --channels 'plugin:discord@claude-plugins-official'
```

실행 후 디스코드에서 봇이 **온라인(초록색)**으로 바뀌는지 확인.
채널에서 `@ClaudeAssistant 안녕` 입력하여 응답 테스트.

---

## Step 7: 자동 시작 설정 (macOS)

### 7-1. tmux 런처 스크립트 생성

`~/claude-discord-tmux.sh`:

```bash
#!/bin/bash
# Claude Code Discord Bot - tmux launcher
# LaunchAgent에서 호출됨. 맥 재시작 시 자동 실행.

export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"

SESSION="claude-discord"
TMUX="/opt/homebrew/bin/tmux"

# 네트워크 준비될 때까지 대기 (최대 60초)
for i in $(seq 1 12); do
  if /sbin/ping -c1 -W2 discord.com &>/dev/null; then
    break
  fi
  sleep 5
done

# 이미 실행 중이면 종료
if $TMUX has-session -t "$SESSION" 2>/dev/null; then
  $TMUX kill-session -t "$SESSION"
fi

# tmux 세션 생성
$TMUX new-session -d -s "$SESSION"

# Claude Code channels 실행
$TMUX send-keys -t "$SESSION" \
  "claude --dangerously-skip-permissions --channels 'plugin:discord@claude-plugins-official'" Enter

# 프롬프트 대기 후 자동 승인
sleep 8
$TMUX send-keys -t "$SESSION" Enter
sleep 3
$TMUX send-keys -t "$SESSION" Down
sleep 1
$TMUX send-keys -t "$SESSION" Enter

# 플러그인 리로드 (MCP 서버 활성화)
sleep 15
$TMUX send-keys -t "$SESSION" "/reload-plugins" Enter
```

```bash
chmod +x ~/claude-discord-tmux.sh
```

### 7-2. LaunchAgent 등록

`~/Library/LaunchAgents/com.claude-discord.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.claude-discord</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/bash</string>
    <string>/Users/본인유저명/claude-discord-tmux.sh</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <false/>
  <key>StandardOutPath</key>
  <string>/Users/본인유저명/claude-discord-launcher.log</string>
  <key>StandardErrorPath</key>
  <string>/Users/본인유저명/claude-discord-launcher.log</string>
</dict>
</plist>
```

```bash
launchctl load ~/Library/LaunchAgents/com.claude-discord.plist
```

---

## 운영 명령어

| 용도 | 명령 |
|------|------|
| 봇 상태 확인 | `tmux attach -t claude-discord` |
| 화면에서 빠져나오기 | `Ctrl+B` → `D` |
| 봇 수동 재시작 | `tmux kill-session -t claude-discord && bash ~/claude-discord-tmux.sh` |
| 프로세스 확인 | `pgrep -la bun` |
| 로그 확인 | `cat ~/claude-discord-launcher.log` |

---

## 문제 해결

### 봇이 오프라인일 때
1. `tmux attach -t claude-discord`로 상태 확인
2. bun 프로세스 확인: `pgrep -la bun`
3. 없으면 tmux 세션에서 `/reload-plugins` 입력

### bun을 찾을 수 없을 때
```bash
which bun  # 경로 확인
# tmux 스크립트의 PATH에 해당 경로 추가
```

### 플러그인이 로드되지 않을 때
tmux 세션에서:
```
/plugin install discord@claude-plugins-official
/reload-plugins
```

---

## 구조 요약

```
~/.claude/
├── channels/discord/
│   ├── .env                  # DISCORD_BOT_TOKEN
│   └── access.json           # 접근 제어 (DM/채널 정책)
├── plugins/
│   ├── installed_plugins.json
│   └── cache/claude-plugins-official/discord/0.0.1/
│       ├── server.ts         # MCP 서버 (Discord 게이트웨이)
│       ├── .mcp.json         # MCP 설정
│       └── package.json
└── settings.json             # 플러그인 활성화, 권한 설정

~/claude-discord-tmux.sh      # tmux 런처 스크립트
~/Library/LaunchAgents/com.claude-discord.plist  # 자동 시작
```

**동작 흐름:**
```
맥 부팅 → LaunchAgent → tmux 스크립트 → Claude Code 실행
→ 플러그인 로드 → bun MCP 서버 시작 → Discord 게이트웨이 연결 → 봇 온라인
```
