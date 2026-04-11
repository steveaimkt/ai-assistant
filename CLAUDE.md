# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 프로젝트 개요

Claude Code의 디스코드 플러그인(`discord@claude-plugins-official`)을 활용한 디스코드 봇 프로젝트. 커스텀 `server.ts`로 환영 메시지, 질문 모더레이션, 관리자 전용 응답 기능을 추가했다.

## 핵심 명령어

```bash
# 봇 실행 (--channels 필수! 없으면 봇이 온라인이지만 메시지 수신/발신 불가)
claude --dangerously-skip-permissions --channels 'plugin:discord@claude-plugins-official'

# 플러그인 설치
claude plugin install discord@claude-plugins-official

# 맥미니 배포 (install.sh를 맥미니로 복사 후)
bash install.sh
```

## 아키텍처

**런타임 구조:**
```
터미널에서 Claude Code 실행
  → discord 플러그인이 MCP 서버로 자동 시작 (bun으로 server.ts 실행)
  → Discord Gateway에 연결 (봇 온라인)
  → 메시지 수신 → gate() 접근 제어 → MCP notification → Claude 처리 → reply/send_draft 도구로 응답
```

**설정 파일 (런타임에 읽는 파일들):**
- `~/.claude/channels/discord/.env` — `DISCORD_BOT_TOKEN` 저장. `chmod 600` 필수
- `~/.claude/channels/discord/access.json` — 채널 등록, DM 정책, 모더레이션 설정, 환영 메시지 설정. 봇 실행 중에도 재로드됨 (static 모드 제외)

**커스텀 server.ts 수정 사항 (원본 플러그인 대비):**
- `GuildMembers` intent 추가 — 멤버 입장 감지용
- `guildMemberAdd` 이벤트 핸들러 — `access.json`의 `welcomeChannels` 설정 기반 환영 메시지
- `send_draft` MCP 도구 — 질문을 관리자 DM으로 초안 전송, 승인/거절 버튼 포함
- `draft:approve/reject` 버튼 핸들러 — 승인 시 원래 채널에 답변 게시
- MCP instructions에 모더레이션 규칙 — admin user_id 판별하여 관리자는 직접 답변, 일반 사용자는 send_draft 흐름

**플러그인 코드 위치 (두 곳 모두 동기화 필요):**
- `~/.claude/plugins/cache/claude-plugins-official/discord/0.0.4/server.ts` — 실제 실행 파일
- `~/.claude/plugins/marketplaces/claude-plugins-official/external_plugins/discord/server.ts` — 마켓플레이스 원본
- `macmini-deploy/server.ts` — 배포용 복사본

## access.json 구조

```jsonc
{
  "dmPolicy": "allowlist",           // DM 정책: allowlist|pairing|disabled
  "allowFrom": ["유저ID"],           // DM 허용 사용자 (= 관리자)
  "groups": {                        // 채널별 정책 (키 = 채널 ID, 서버 ID 아님!)
    "채널ID": { "requireMention": false, "allowFrom": [] }
  },
  "moderationConfig": {              // 커스텀: 질문 모더레이션
    "adminUserId": "유저ID",
    "channels": ["채널ID"]
  },
  "welcomeChannels": {               // 커스텀: 환영 메시지
    "ALL": { "channelIds": ["채널ID"], "message": "👋 {user}님, 환영합니다!" }
  }
}
```

## 주의사항

- **채널 ID vs 서버 ID**: `groups`에는 반드시 채널 ID를 사용. 서버 ID 사용 시 `Unknown Channel` 에러
- **`--channels` 플래그**: 없으면 MCP 채널 알림이 비활성화되어 메시지 브릿지 작동 안 함
- **플러그인 업데이트 시**: `claude plugin update`하면 커스텀 server.ts가 덮어씌워짐. 업데이트 후 반드시 `macmini-deploy/server.ts`를 다시 복사해야 함

## 통합 운영 두뇌

### 마케팅트루먼쇼 에이전트/ — 통합 운영 두뇌 (두 봇 공유)

ClaudeAssistant 봇(내부)과 마케팅트루먼쇼 봇(외부)이 **공유하는 단일 두뇌**.
업무 자동화 + 지식 베이스 + YouTube 분석 + 디스코드 운영을 한 곳에서 처리.

- **MCP 연동**: Gmail, Google Calendar, Slack, Notion, NotebookLM, YouTube, Discord
- **업무 스킬**: `/morning`, `/report`, `/cs`, `/schedule`, `/tasks`
- **지식베이스 스킬**: `/ask`, `/upload`, `/sync`, `/notify`
- **YouTube 스킬**: `/youtube-analytics`, `/youtube-comments`, `/youtube-insight`
- **실행**: `bash dual-bot-launch.sh` — 두 봇 모두 이 디렉토리에서 시작 (토큰만 다름)

봇 간 행동 차이는 채널 ID 기반:
- 내부 채널 → `reply`로 직접 답변
- 외부 채널 → `send_draft`로 관리자 승인 후 게시

설정은 [마케팅트루먼쇼 에이전트/config/](마케팅트루먼쇼 에이전트/config/)의 `bots.json`, `channel-map.json`, `knowledge-sources.json` 참조.

## 스킬

- `/start` — 디스코드 봇 설치를 8단계로 안내 (사전 준비 → 봇 생성 → 기능 선택 → 설정 → 플러그인 → 코드 적용 → 실행 → 사용 가이드)
- `/guide` — 교육용 전체 가이드. 봇 아키텍처(Part A) → 사용법(Part B) → 확장 가능성(Part C) 총 10단계를 하나씩 보여줌
