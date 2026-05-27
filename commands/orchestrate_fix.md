다음 수정 건을 개발자 → QA 순서로 처리해줘.

**태스크:** $ARGUMENTS

---

## Step 1 — 개발자 (general-purpose 에이전트)

`general-purpose` 서브 에이전트를 호출해 구현해줘.

프롬프트에 포함할 내용:
- 위 태스크 전체 내용
- 관련 파일을 먼저 읽어서 컨텍스트로 포함
- 준수 사항: 수정하기 전에 `superpowers:systematic-debugging` 스킬로 원인 분석 먼저 수행, 수정 방향/수정 사항 컨펌받기, 요청된 것만 수정, 기존 스타일 유지, 새 파일보다 기존 파일 수정 우선
- 요청 결과물: 변경된 파일 목록과 변경 요약

구현 완료 후 `superpowers:requesting-code-review` 스킬로 코드 품질을 검토해줘.

## Step 2 — QA (general-purpose 에이전트)

Step 1 결과를 컨텍스트로 포함해 `general-purpose` 서브 에이전트를 호출해 검토해줘.

프롬프트에 포함할 내용:
- 원래 태스크 요구사항
- Step 1의 변경 파일 목록 + 요약
- 검토 항목: 요구사항 충족 여부, 엣지 케이스, 보안, regression, 오류 처리
- 요청 결과물: PASS/FAIL 체크리스트, FAIL은 `파일:라인 / 문제 / 수정 제안`, README.md 수정사항에 맞게 수정

출력물 : 
1. 현재 바라보고 있는 프로젝트 중 하나의 경로에 'orchestrate_md/fix_{현재일자}.md' 생성. 이미 해당 일자에 md 파일 존재하면 해당 파일 수정.
2. README.md가 있다면 수정사항에 맞게 수정

## Step 3 — FAIL 처리

FAIL 항목이 있으면 개발자 에이전트를 다시 호출해 수정 후 QA 재실행.
FAIL 없으면 최종 결과 요약해서 전달.
