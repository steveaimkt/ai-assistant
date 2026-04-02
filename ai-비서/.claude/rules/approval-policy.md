---
paths:
  - "**/*"
---

# 자동 실행 vs 승인 필요 정책

## 자동 실행 (사용자 확인 없이 바로 실행)

### 읽기 전용 MCP 호출
- gmail_search_messages, gmail_read_message, gmail_read_thread, gmail_get_profile
- gcal_list_events, gcal_list_calendars, gcal_get_event, gcal_find_my_free_time, gcal_find_meeting_times
- slack_read_channel, slack_read_thread, slack_search_channels, slack_search_public, slack_search_users
- notion-search, notion-fetch
- YouTube: get_video_comments, get_comment_replies, get_video_details, get_channel_info, search_videos

### 로컬 파일 작업
- output/ 폴더에 브리핑/보고서/리뷰 파일 저장
- 브리핑/보고서 생성 (화면 표시)

## 승인 필요 (반드시 사용자 확인 후 실행)

### 쓰기 MCP 호출
- gmail_create_draft — 이메일 초안 생성 전 내용 확인
- gcal_create_event — 일정 생성 전 상세 정보 확인
- gcal_update_event — 일정 수정 전 변경 사항 확인
- notion-create-pages — Notion 페이지 생성 전 확인
- notion-update-page — Notion 페이지 수정 전 확인
- YouTube 답글 게시 — 답글 초안 표시 후 사용자 승인 (자동 게시 절대 금지)

### 외부 전송
- Discord reply — 채널에 메시지 게시 전 확인
- Discord send_draft — 관리자 승인 요청 (비관리자 응답 시)
- slack_send_message_draft — 슬랙 메시지 전송 전 확인

## 구현 방식
- 각 SKILL.md의 해당 Step에서 사용자에게 내용을 표시하고 "확인" 또는 "Y/N" 응답 대기
- 디스코드 경유 시: send_draft의 승인/거절 버튼이 확인 역할 대체
