---
name: youtube-comments
description: "YouTube 댓글 수집 → 감성 분류 → 브랜드 톤 답글 초안 생성. /youtube-comments 또는 /ytc로 실행."
user_invocable: true
---

# YouTube 댓글 분석 & 답글

YouTube 영상의 댓글을 수집하고, 감성 분류 후, 브랜드 톤에 맞는 답글 초안을 생성합니다.

## Phase 0: 입력 수집

사용자에게 질문:
```
💬 YouTube 댓글 분석을 시작할게요.

1. 분석할 영상 URL 또는 video_id를 알려주세요.
   (예: https://youtube.com/watch?v=xxxxx 또는 video_id)

2. 수집할 댓글 수는? → 기본값: 100

3. 정렬 방식은?
   a) relevance (관련순, 인기 댓글 우선) ← 기본값
   b) time (최신순)
```

URL에서 video_id를 추출합니다 (watch?v= 뒤의 값).

## Step 1: 댓글 수집

**MCP 호출:**
1. `get_video_details(video_id)` — 영상 제목, 조회수 확인
2. `get_video_comments(video_id, sort_by="relevance", max_results=100)` — 댓글 수집
3. 답글 3개 이상인 인기 댓글에 대해 `get_comment_replies(comment_id)` — 대댓글 수집

데이터 정규화:
```json
{
  "id": "댓글ID",
  "author": "작성자",
  "text": "댓글 내용",
  "likes": 15,
  "reply_count": 3,
  "published_at": "2026-03-28T...",
  "is_reply": false,
  "parent_id": null
}
```

중복 제거 (comment_id 기준) → `output/{YYYYMMDD}_comments_raw.json` 저장

수집 결과 보고:
```
📥 댓글 수집 완료

영상: "{영상 제목}"
조회수: {N}회 | 댓글 총 {N}개 수집 (대댓글 {N}개 포함)
```

## Step 2: 감성 분류

수집된 댓글을 5카테고리로 분류합니다.

### 분류 카테고리

| 카테고리 | 기준 | 예시 |
|----------|------|------|
| POSITIVE | 칭찬, 감사, 만족 | "도움이 많이 됐어요" |
| NEGATIVE | 불만, 비판, 개선 요청 | "너무 길어요" |
| QUESTION | 질문, 정보 요청 | "어떻게 하나요?" |
| SUGGESTION | 아이디어, 주제 추천 | "다음에 피그마 다뤄주세요" |
| NEUTRAL | 단순 반응, 이모지, 태그 | "ㅋㅋㅋ", "👍" |

### 분류 규칙
- **맥락 우선** (키워드가 아닌 문맥으로 판단) — "좋은데 길어요" → NEGATIVE
- **반어법 탐지** — "네 잘하셨어요~" → confidence 0.5~0.7, 플래그 표시
- **숨은 니즈 추출** — "다른 도구는 이게 되던데" → 암묵적 기능 요청
- **영향력 점수** = likes + (reply_count × 3)
- **우선순위**: URGENT (고노출 부정) → HIGH (미답변 질문) → MEDIUM (참여 높은 제안) → LOW (긍정) → SKIP (중립)

10개씩 배치로 분류 → 결과를 사용자에게 표시:

```
📊 감성 분류 결과

총 {N}개 댓글:
  🟢 긍정 {N}개 ({N}%)
  🔴 부정 {N}개 ({N}%)
  🔵 질문 {N}개 ({N}%)
  🟡 제안 {N}개 ({N}%)
  ⚪ 중립 {N}개 ({N}%)

감성 점수: +{N} (긍정% - 부정%)

⚠️ URGENT 댓글 {N}개 — 즉시 대응 필요
```

분류 결과 → `output/{YYYYMMDD}_analysis_report.md` 저장

## Step 3: 답글 초안 생성

URGENT → HIGH → MEDIUM → LOW 순서로 답글 초안을 생성합니다.

### 답글 생성 규칙
- 각 댓글에 **3가지 옵션** (추천 / 캐주얼 / 공식적)
- 브랜드 톤 반영 (친근 + 전문적)
- 감사 인사로 시작, 구체적 포인트 언급, 다음 콘텐츠 예고
- 경쟁사 언급/정치/종교/개인정보 요청 금지

### 카테고리별 답글 패턴

| 카테고리 | 오프너 | 패턴 |
|----------|--------|------|
| POSITIVE | "감사합니다!" | 감사 + 구체적 언급 + 다음 콘텐츠 예고 |
| NEGATIVE | "소중한 피드백 감사합니다" | 공감 + 인정 + 개선 계획 |
| QUESTION | "좋은 질문이에요!" | 직접 답변 + 추가 리소스 안내 |
| SUGGESTION | "좋은 아이디어네요!" | 검토 약속 + 타임라인 |

출력 형식 (각 댓글에 대해):
```
━━━━━━━━━━━━━━━━━━━━━━━━━━
💬 @작성자: "댓글 내용..."
🏷️ QUESTION | 우선순위: HIGH | 좋아요: 15

[옵션 A — 추천]
좋은 질문이에요! {구체적 답변}...

[옵션 B — 캐주얼]
{캐주얼 버전}...

[옵션 C — 공식적]
{공식적 버전}...
━━━━━━━━━━━━━━━━━━━━━━━━━━
```

⚠️ **답글은 절대 자동 게시하지 않습니다.** 사용자가 확인 후 게시 여부를 결정합니다.

답글 초안 → `output/{YYYYMMDD}_responses_draft.md` 저장

## 최종: 결과 요약

```
📋 댓글 분석 완료

수집: {N}개 댓글 | 분류: 5카테고리 | 답글 초안: {N}개

저장된 파일:
→ output/{YYYYMMDD}_comments_raw.json
→ output/{YYYYMMDD}_analysis_report.md
→ output/{YYYYMMDD}_responses_draft.md

다음 단계:
• 답글을 검토하고 게시하려면 답글 초안 파일을 확인하세요
• 심층 인사이트와 채널 전략이 필요하면 /yti를 실행하세요
```
