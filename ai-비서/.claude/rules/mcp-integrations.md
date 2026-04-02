---
paths:
  - "**/*"
---

# MCP 도구 사용 규칙

## Gmail
- gmail_search_messages 호출 시 기본 maxResults: 10
- 중요 이메일 우선 (긴급 → 일반 → 참조 순)
- 이메일 본문이 길면 핵심 내용 1~2줄로 요약

## Google Calendar
- gcal_list_events 호출 시 반드시 timeMin/timeMax 지정 (무제한 조회 방지)
- 시간대: Asia/Seoul (KST)
- 일정 표시 형식: HH:MM-HH:MM | 제목 | 장소

## Slack
- slack_read_channel 호출 시 기본 최근 20개 메시지
- 나를 멘션한 메시지 우선 정리
- 채널 이름은 #채널명 형식으로 표시

## Notion
- notion-search 호출 시 구체적 키워드 사용
- 업무 DB 접근 시 가능하면 database_id 명시
- 결과가 많으면 상위 10건만 표시

## Discord
- 비관리자 응답은 send_draft 필수 (기존 모더레이션 정책 준수)
- 관리자 응답은 reply 도구로 직접 전송
- 긴 메시지는 요약 + 파일 첨부 형태로 전송

## YouTube (YouTube MCP — @dannysubsense/youtube-mcp-server)
- get_video_comments 호출 시 sort_by=relevance, max_results=100 기본
- get_comment_replies — 답글 3개 이상인 댓글만 대댓글 수집 (API 할당량 절약)
- get_video_details — video_id 필수, 영상 메타데이터 (제목, 조회수, 좋아요)
- get_channel_info — channel_id 필수, 구독자/영상수/총조회수
- search_videos — query + max_results로 채널 영상 검색
- 댓글 분류: POSITIVE / NEGATIVE / QUESTION / SUGGESTION / NEUTRAL (5카테고리)
- 답글 초안은 반드시 사용자 확인 후 게시 (자동 게시 금지)
- API 일일 할당량 10,000 유닛 — 대량 수집 시 페이지네이션 사용

## NotebookLM (지식 베이스 연동)
- ../지식베이스/config/knowledge-sources.json 참조
- 질의 시 notebook_id 필수 지정
- 답변에 소스 인용 포함 시 원본 문서명 표시
