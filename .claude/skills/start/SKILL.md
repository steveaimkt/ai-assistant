---
name: start
description: "Claude Discord 봇 설치 가이드. 단계별로 안내하여 누구나 따라할 수 있게 도와줍니다. /start로 실행."
user_invocable: true
---

# Claude Discord 봇 설치 가이드

사용자가 `/start`를 실행하면 아래 단계를 **하나씩 순서대로** 안내합니다.
각 단계가 완료되었는지 확인한 후 다음 단계로 넘어갑니다.
사용자가 막히면 도와주고, 스크린샷을 요청하여 상태를 확인합니다.

---

## Step 1: 사전 준비 확인

사용자에게 아래 도구가 설치되어 있는지 확인합니다:

```
필수 설치 항목:
1. Claude Code CLI → npm install -g @anthropic-ai/claude-code
2. Bun (런타임)   → curl -fsSL https://bun.sh/install | bash
3. Node.js 22+    → nvm install 22
```

각각 설치 여부를 `claude --version`, `bun --version`, `node --version`으로 확인합니다.
설치 안 된 것이 있으면 설치 명령어를 안내합니다.

완료되면 "Step 1 완료 ✅ → Step 2로 이동합니다." 출력 후 다음 단계로.

---

## Step 2: Discord 봇 생성

사용자에게 아래를 안내합니다:

```
1. https://discord.com/developers/applications 접속
2. New Application 클릭 → 봇 이름 입력 (예: 내봇이름)
3. Bot 탭 → Reset Token → 토큰 복사 (한 번만 표시됨!)
4. Privileged Gateway Intents 3개 모두 ON:
   ✅ Presence Intent
   ✅ Server Members Intent (환영 메시지용, 필수!)
   ✅ Message Content Intent (메시지 읽기용, 필수!)
5. OAuth2 → URL Generator:
   - Scopes: bot 체크
   - Bot Permissions: Send Messages, Read Message History, View Channels, Add Reactions 체크
   - 생성된 URL로 서버에 봇 초대
```

사용자에게 **봇 토큰**을 입력받습니다.
사용자에게 **본인 디스코드 유저 ID**를 입력받습니다. (개발자 모드 ON → 프로필 우클릭 → 사용자 ID 복사)
사용자에게 봇이 활동할 **채널 ID**를 입력받습니다. (채널 우클릭 → 채널 ID 복사)

⚠️ 주의: 서버 ID가 아닌 **채널 ID**를 받아야 합니다. 서버 ID를 주면 "Unknown Channel" 에러 발생.

완료되면 "Step 2 완료 ✅ → Step 3으로 이동합니다." 출력 후 다음 단계로.

---

## Step 3: 기능 선택

설치할 기능을 사용자에게 안내하고 선택받습니다:

```
📦 설치 가능한 기능:

┌─────────────────────────────────────────────────────────────────┐
│ 기능                 │ 설명                        │ 기본 │
├─────────────────────────────────────────────────────────────────┤
│ 1. 기본 대화         │ @봇멘션 시 AI가 직접 응답     │  ✅  │
│ 2. 환영 메시지       │ 새 멤버 입장 시 자동 인사     │  ✅  │
│ 3. 질문 모더레이션   │ 질문 취합 → 관리자 승인 후    │  선택 │
│                      │ 답변 게시 (초안 DM 전달)      │      │
│ 4. 관리자 전용 응답  │ 관리자만 직접 답변,           │  선택 │
│                      │ 다른 사람은 모더레이션 흐름    │      │
└─────────────────────────────────────────────────────────────────┘

• 기능 1~2: 기본 포함 (모든 설치에 적용)
• 기능 3~4: 선택 가능 (커뮤니티 운영 시 추천)
```

사용자에게 "기능 3, 4도 설치하시겠어요?" 라고 물어봅니다.

**선택에 따라 access.json 구성이 달라집니다:**

- 기능 1~2만 선택 → `requireMention: true`, moderationConfig 없음
- 기능 3~4 포함 → `requireMention: false`, moderationConfig 추가, MCP instructions에 모더레이션 규칙 적용

완료되면 "Step 3 완료 ✅ → Step 4로 이동합니다." 출력 후 다음 단계로.

---

## Step 4: 봇 설정 파일 생성

수집한 정보로 설정 파일을 자동 생성합니다:

### 4-1. 토큰 저장
```bash
mkdir -p ~/.claude/channels/discord
```

`~/.claude/channels/discord/.env` 파일 생성:
```
DISCORD_BOT_TOKEN=<사용자가 입력한 토큰>
```
권한 설정: `chmod 600 ~/.claude/channels/discord/.env`

### 4-2. 접근 제어 파일 생성

`~/.claude/channels/discord/access.json` 파일 생성:
```json
{
  "dmPolicy": "allowlist",
  "allowFrom": ["<사용자 디스코드 ID>"],
  "groups": {
    "<채널ID>": {
      "requireMention": false,
      "allowFrom": []
    }
  },
  "pending": {},
  "moderationConfig": {
    "adminUserId": "<사용자 디스코드 ID>",
    "channels": ["<채널ID>"]
  },
  "welcomeChannels": {
    "ALL": {
      "channelIds": ["<채널ID>"],
      "message": "👋 {user}님, 환영합니다! 궁금한 점이 있으면 언제든 질문해주세요."
    }
  }
}
```

채널이 여러 개면 모두 groups와 moderationConfig.channels에 추가합니다.

완료되면 "Step 4 완료 ✅ → Step 5로 이동합니다." 출력 후 다음 단계로.

---

## Step 5: 디스코드 플러그인 설치

터미널에서 실행:
```bash
claude plugin install discord@claude-plugins-official
```

설치 확인:
```bash
claude plugin list
```

discord @ claude-plugins-official이 enabled 상태인지 확인합니다.

완료되면 "Step 5 완료 ✅ → Step 6으로 이동합니다." 출력 후 다음 단계로.

---

## Step 6: 커스텀 서버 코드 적용

프로젝트 폴더의 `macmini-deploy/server.ts`를 플러그인 디렉토리에 복사합니다:

```bash
cp "<프로젝트경로>/macmini-deploy/server.ts" ~/.claude/plugins/cache/claude-plugins-official/discord/0.0.4/server.ts
```

이 커스텀 코드에는 다음 기능이 포함되어 있습니다:
- 환영 메시지 (guildMemberAdd)
- 질문 모더레이션 (send_draft + 승인/거절 버튼)
- 관리자 직접 답변 / 일반 사용자 모더레이션 분리
- GuildMembers intent 추가

Step 3에서 기능 3~4를 선택한 경우에만 커스텀 server.ts를 적용합니다.
기능 1~2만 선택했으면 이 단계를 건너뜁니다.

완료되면 "Step 6 완료 ✅ → Step 7로 이동합니다." 출력 후 다음 단계로.

---

## Step 7: 봇 실행

⚠️ **중요: 반드시 새 터미널에서 실행해야 합니다.** Claude Code 세션 안에서는 실행 불가.

```bash
claude --dangerously-skip-permissions --channels 'plugin:discord@claude-plugins-official'
```

⚠️ **주의사항:**
- `--channels 'plugin:discord@claude-plugins-official'` 플래그가 **반드시** 필요합니다
- 이 플래그 없이 실행하면 봇이 온라인으로 보이지만 메시지 수신/발신이 안 됩니다!

실행 후 확인사항:
1. 디스코드에서 봇이 **온라인(초록색)**으로 바뀌는지 확인
2. 채널에서 `@봇이름 안녕` 입력하여 응답 테스트
3. 터미널에 메시지 수신이 표시되는지 확인

완료되면 "Step 7 완료 ✅ → 설치 완료!" 출력 후 사용 가이드를 안내합니다.

---

## Step 8: 사용 가이드 안내

설치 완료 후 사용자에게 아래 사용 가이드를 안내합니다:

```
🎉 디스코드 봇 설치가 완료되었습니다!
```

### 📖 사용 가이드

#### 기본 사용법
```
• 채널에서 @봇이름 질문하기  → AI가 바로 답변
• 봇에게 DM 보내기           → 1:1 대화 가능 (관리자만)
```

#### 관리자 기능
```
• 채널에서 @봇이름으로 질문  → 봇이 바로 답변 (관리자 전용)
• 다른 사람이 질문하면       → 관리자 DM으로 초안이 옴
• DM에서 ✅승인 버튼 클릭    → 채널에 답변 게시
• DM에서 ❌거절 버튼 클릭    → 답변 미게시
```

#### 환영 메시지
```
• 새 멤버가 서버에 입장하면 자동으로 환영 메시지 전송
• 메시지 내용은 access.json의 welcomeChannels에서 수정 가능
• 사용 가능한 변수: {user} = 멘션, {username} = 이름, {server} = 서버명
```

#### 채널 추가/삭제
```
• access.json의 groups에 채널 ID 추가/삭제
• 모더레이션 대상은 moderationConfig.channels에도 추가
• 변경 후 봇 재시작 필요
```

#### 봇 운영 명령어

**기본 실행 (포그라운드)**
```bash
# 봇 실행
claude --dangerously-skip-permissions --channels 'plugin:discord@claude-plugins-official'

# 봇 종료
Ctrl+C

# 봇 재시작 (종료 후 다시 실행)
claude --dangerously-skip-permissions --channels 'plugin:discord@claude-plugins-official'
```

**백그라운드 실행 (터미널 닫아도 유지)**
```bash
# screen으로 백그라운드 실행
screen -dmS claude-discord bash -c 'claude --dangerously-skip-permissions --channels "plugin:discord@claude-plugins-official"'

# tmux로 백그라운드 실행 (tmux 설치 필요: brew install tmux)
tmux new-session -d -s claude-discord 'claude --dangerously-skip-permissions --channels "plugin:discord@claude-plugins-official"'

# 백그라운드 세션 확인
screen -ls              # screen 사용 시
tmux list-sessions      # tmux 사용 시

# 백그라운드 세션 접속 (로그 확인)
screen -r claude-discord    # screen
tmux attach -t claude-discord  # tmux

# 세션에서 나가기 (봇은 계속 실행)
Ctrl+A → D              # screen
Ctrl+B → D              # tmux

# 백그라운드 봇 종료
screen -X -S claude-discord quit   # screen
tmux kill-session -t claude-discord  # tmux

# 백그라운드 봇 재시작
tmux kill-session -t claude-discord && tmux new-session -d -s claude-discord 'claude --dangerously-skip-permissions --channels "plugin:discord@claude-plugins-official"'
```

**상태 확인**
```bash
pgrep -la bun           # bun 프로세스 확인 (봇 MCP 서버)
pgrep -la claude         # claude 프로세스 확인
```

### ⚠️ 트러블슈팅 (실제 설치 시 겪은 문제들)

**문제 0: 플러그인 재시작 후 연결이 복구되지 않음**
- 원인 1: 플러그인 재시작 시 세션이 끊김 — 재시작 명령 후 새 Claude Code 세션을 다시 시작하지 않으면 Discord 채널 연결이 복구되지 않음
- 원인 2: `--channels` 플래그 없이 재시작 — 플러그인 채널 옵션 없이 Claude를 다시 실행하면 Discord 연결이 빠짐
- 해결: `--channels 'plugin:discord@claude-plugins-official'` 옵션으로 새로 시작하면 정상 작동. 재시작할 때 이 옵션을 꼭 포함해야 함

**문제 1: 봇 온라인인데 메시지 수신/발신 안됨**
- 원인: `--channels` 플래그 누락. 이 플래그 없이 실행하면 봇이 디스코드 게이트웨이에 연결되어 온라인으로 표시되지만, Claude Code가 MCP 채널 알림을 활성화하지 않아 메시지 브릿지가 작동하지 않음
- 디버그 로그: `Channel notifications skipped: server plugin:discord:discord not in --channels list for this session`
- 해결: 반드시 `--channels 'plugin:discord@claude-plugins-official'` 플래그 포함하여 실행

**문제 2: Unknown Channel 에러**
- 원인: 채널 ID 자리에 서버(guild) ID를 입력함. 디스코드에서 "서버 ID 복사"와 "채널 ID 복사"를 혼동
- 해결: 디스코드에서 **채널** 우클릭 → "채널 ID 복사" 사용. 서버 아이콘 우클릭의 "서버 ID 복사"가 아님

**문제 3: Claude Code 세션 안에서 봇 실행 불가**
- 원인: Claude Code 안에서 `claude --dangerously-skip-permissions`를 입력하면 "That's a CLI flag used when launching Claude Code — it can't be activated mid-conversation" 에러 발생
- 해결: 반드시 **새 터미널**에서 쉘 프롬프트(`$` 또는 `%`)가 보이는 상태에서 실행

**문제 4: `--channels` 형식 에러**
- 원인: `--channels 'plugin:discord:discord'`처럼 잘못된 형식 사용
- 에러 메시지: `--channels entries must be tagged: plugin:<name>@<marketplace>`
- 해결: 올바른 형식은 `--channels 'plugin:discord@claude-plugins-official'`

**문제 5: 플러그인 미설치 상태에서 실행**
- 원인: 디스코드 플러그인이 설치되지 않은 상태에서 봇 실행 시도
- 해결: `claude plugin install discord@claude-plugins-official` 실행 후 봇 시작

**문제 6: DM 응답 안됨**
- 원인: 봇이 완전히 연결되기 전에 보낸 메시지는 수신되지 않음. 또는 access.json의 allowFrom에 관리자 ID가 없음
- 해결: 봇 재시작 후 **새 메시지** 전송. allowFrom에 본인 디스코드 유저 ID 확인

**문제 7: 봇이 서버에 초대되지 않음**
- 원인: OAuth2 URL로 봇을 초대하지 않은 서버의 채널에 접근 시도
- 해결: 봇 초대 URL로 해당 서버에 봇 초대 후 재시작

### 🔧 설정 파일 위치

```
~/.claude/channels/discord/.env         → 봇 토큰
~/.claude/channels/discord/access.json  → 채널 등록, 환영 메시지, 모더레이션 설정
```

사용 가이드 안내까지 완료되면 최종 완료 메시지를 출력합니다:

```
✅ 모든 설정이 완료되었습니다! 봇이 정상 작동 중입니다.
궁금한 점이 있으면 언제든 물어보세요.
```
