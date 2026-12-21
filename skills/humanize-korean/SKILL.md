---
name: humanize-korean
description: 쓴 한국어 글의 AI 티(번역투 · 관용구 · 상투 구조)를 줄인 뒤 humanize 실행 파일로 검사한다. PES 문체 스킬이 켜진 프로젝트의 글을 제출하기 전에 쓴다.
---

# humanize-korean — 쓴 글을 고치고 검사하기

원본: im-not-ai(epoko77-ai, MIT). 결정적 검사만 `humanize` 실행 파일(파이썬 없음)로 한다. 다시 쓰는 일은 start_round 의 instructions 에 실린 「문체 스킬」 규칙대로 네가 한다.

## 언제
- 긴 줄글 항목(서술 · 해설 · 요약)을 merge_items 로 넣기 직전에, 항목마다 한 번.
- 표 · 숫자 목록 · 법령 조문 · 인용문뿐인 항목은 건너뛴다.

## 순서 (Bash 로 `humanize …` 한 명령씩. 파이프 · && · ; 없이)
1. 고치기 전 글을 저장한다. 글은 표준 입력(작은따옴표 heredoc)으로:
   `humanize save before-<항목번호> <<'EOF'` … 글 … `EOF` → 저장 경로가 나온다.
2. 「문체 스킬」 규칙대로 글을 고친다. 사실 · 숫자 · 날짜 · 고유명사 · 인용문 · 법령명 · 출처는 한 글자도 바꾸지 않는다. 문장을 새로 지어 넣지 않는다.
3. 고친 글을 같은 방법으로 `humanize save after-<항목번호>` 로 저장한다.
4. 변경률: `humanize change-rate --before <before 경로> --after <after 경로>`
   - 출력 마지막 줄 `gate:` 와 종료 코드를 따른다(기준 퍼센트는 글 길이에 따라 출력에 함께 찍힌다).
   - 종료 0(수렴): 통과.
   - 종료 1(경고): 너무 많이 고쳤다. 의미를 바꾼 곳이 없는지 보고, 줄일 수 있으면 줄인다.
   - 종료 2(중단): 이 고친 글을 쓰지 않는다. 더 가볍게 다시 고친다.
5. 구조 게이트: `humanize gates --before <before 경로> --after <after 경로> --genre report`
   - 숫자 · 인용 · 서법(해야 한다 · ~로 보인다 같은 당위 · 완곡)이 사라졌다고 나오면 그 문장만 원문 쪽으로 되돌린다.
6. 통과한 after 글을 merge_items 로 넣는다(중간 파일 내용은 항목에 넣지 않는다). 경로는 `~/.pes/docs/humanize/`.

## 원본 규칙집 (필요할 때 읽는다 — im-not-ai v2.5.4, MIT)
같은 폴더 `references/` 에 원본 전체가 있다. 고칠 때 유형 판단이 어려우면 해당 파일만 Read 로 읽는다(한꺼번에 다 읽지 않는다).
- `quick-rules.md` — 슬림 룰북(핵심 유형 한 줄씩). 처음 한 번은 읽는다.
- `ai-tell-taxonomy.md` — 86개 유형 전체 정의 · 처방 · 예문(크다 — 필요한 유형만 찾아 읽는다).
- `rewriting-playbook.md` — 다시 쓰는 방법 · `diagnosis-rules.md` — 진단 기준.
- `original-SKILL.md` — 원본 스킬 전문(파이썬 스크립트 부분은 `humanize` 실행 파일로 바꿔 읽는다: verify_gates.py → humanize gates, verify_change_rate.py → humanize change-rate …).

## 하지 않는다
- 검사를 통과시키려고 숫자 · 근거를 지우거나 문장을 줄이지 않는다.
- 고치기 전 글이 이미 자연스러우면 그대로 두고(변경률 0) 넘어간다.
- humanize 가 없거나 오류(종료 3)면 이 단계를 건너뛰고 문체 규칙만 지킨 글로 넣는다. 사람에게 묻지 않는다.
