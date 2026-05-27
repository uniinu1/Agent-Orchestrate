# Claude Code Orchestrate Skills

Claude Code용 **멀티 에이전트 오케스트레이션 skills 커맨드** 모음입니다. 기획·개발·QA를 서브 에이전트로 분리해 순차/병렬로 진행하고, 각 단계 산출물을 `orchestrate_md/` 폴더에 자동 저장합니다.

## 포함된 커맨드

| 커맨드 | 흐름 | 용도 |
|---|---|---|
| `/orchestrate_plan` | **기획 → 개발 → QA** | 신규 기능이나 비자명한 변경. 방안 비교부터 기획서 작성, 사용자 컨펌 후 구현·QA까지 풀 사이클. |
| `/orchestrate_fix` | **개발 → QA** | 명확한 버그 수정·소규모 변경. systematic-debugging 스킬로 원인 분석 후 수정, QA로 검증. |
| `/orchestrate_qa` | **QA 단독** | 이미 구현된 코드/PR/특정 파일을 QA만 수행. 우선순위별 FAIL 분류 + 후속 fix 안내. |

## 특징

- **단계별 서브 에이전트 분리**: 각 단계가 독립된 컨텍스트에서 실행되어 메인 대화의 컨텍스트가 오염되지 않습니다.
- **사용자 컨펌 게이트** (`/orchestrate_plan`): 기획 완료 후 사용자 승인 없이는 개발로 넘어가지 않습니다.
- **산출물 자동 저장**: 각 단계 결과를 프로젝트 루트의 `orchestrate_md/{type}_{날짜}.md`에 일관된 포맷으로 저장합니다.
- **Superpowers 스킬 연동**: `superpowers:brainstorming`, `superpowers:writing-plans`, `superpowers:systematic-debugging`, `superpowers:requesting-code-review`를 단계별로 자동 활용합니다.

## 설치

### 방법 1 — 수동 복사 (가장 간단)

```bash
git clone https://github.com/uniinu1/claude-code-orchestrate-skills.git
cp claude-code-orchestrate-skills/commands/*.md ~/.claude/commands/
```

### 방법 2 — 심볼릭 링크 (업데이트 따라가기 편함)

```bash
git clone https://github.com/uniinu1/claude-code-orchestrate-skills.git ~/claude-code-orchestrate-skills
ln -s ~/claude-code-orchestrate-skills/commands/orchestrate_plan.md ~/.claude/commands/orchestrate_plan.md
ln -s ~/claude-code-orchestrate-skills/commands/orchestrate_fix.md  ~/.claude/commands/orchestrate_fix.md
ln -s ~/claude-code-orchestrate-skills/commands/orchestrate_qa.md   ~/.claude/commands/orchestrate_qa.md
```

### 방법 3 — install.sh

```bash
git clone https://github.com/uniinu1/claude-code-orchestrate-skills.git
cd claude-code-orchestrate-skills
./install.sh
```

설치 후 Claude Code를 재시작하면 슬래시 커맨드 목록에 `/orchestrate_plan`, `/orchestrate_fix`, `/orchestrate_qa`가 나타납니다.

## 사용 예시

### `/orchestrate_plan` — 신규 기능 풀 사이클

```
/orchestrate_plan 외부채널 CS 통합관리에 채널번호 컬럼을 추가하고 엑셀 양식도 채널번호 기반으로 변경
```

1. **Plan 에이전트** — 코드 탐색 → 3가지 방안 비교 → 최적안 선택 → 기획서 `orchestrate_md/plan_2026-05-27.md` 저장
2. **메인 에이전트가 사용자에게 컨펌 요청** ⛔
3. (컨펌 후) **개발자 에이전트** — 코드 구현 + 자체 코드 리뷰
4. **QA 에이전트** — 요구사항/엣지케이스/보안/회귀 검토 → `orchestrate_md/plan_result_2026-05-27.md` 저장
5. FAIL 있으면 개발자 재호출 → QA 재실행

### `/orchestrate_fix` — 명확한 버그 수정

```
/orchestrate_fix linkfe ExternalCsIntegration.js의 mutationCreate.onSuccess에서 invalidateQueries가 동작 안 함 - refetch 직접 호출로 변경
```

1. **개발자 에이전트** — systematic-debugging으로 원인 검증 → 한 줄 수정 → 자체 코드 리뷰
2. **QA 에이전트** — 정적 검증 + e2e → `orchestrate_md/fix_2026-05-27.md` 저장
3. FAIL 있으면 개발자 재호출

### `/orchestrate_qa` — 이미 구현된 코드 검토만

```
/orchestrate_qa repos/linkbe/src/main/java/com/fimasia/linkbe/biz/channel/controller/ExternalChannelController.java
```

1. 파일이 명시되지 않으면 Explore 에이전트로 관련 파일 자동 탐색
2. **QA 에이전트** — 로직/보안/회귀/오류처리/품질 5개 카테고리 검토
3. FAIL 항목 우선순위 분류 → `orchestrate_md/qa_2026-05-27.md` 저장 여부 물어봄
4. 후속 수정이 필요하면 `/orchestrate_fix`로 이어서 작업

## 산출물 구조

각 커맨드는 작업하는 프로젝트의 루트에 다음과 같이 저장합니다:

```
your-project/
└── orchestrate_md/
    ├── plan_2026-05-27.md           # /orchestrate_plan 기획서
    ├── plan_result_2026-05-27.md    # /orchestrate_plan 개발 + QA 결과
    ├── fix_2026-05-27.md            # /orchestrate_fix 결과
    └── qa_2026-05-27.md             # /orchestrate_qa 결과
```

같은 날 여러 번 실행되면 기본적으로 같은 파일을 업데이트하며, `/orchestrate_qa`는 새 파일로 분기할지 묻습니다.

## 동작 원리

각 커맨드는 **메인 Claude 세션에서 Agent 도구로 서브 에이전트를 순차 호출**하는 패턴입니다. 핵심:

- **컨텍스트 분리**: 서브 에이전트는 이전 단계의 산출물을 프롬프트로 받기 때문에, 거대한 코드 탐색·QA 출력이 메인 세션의 컨텍스트를 잡아먹지 않습니다.
- **Plan 단계는 `Plan` 에이전트 타입 사용**: 사고 시간을 더 들이는 설계용 에이전트.
- **개발/QA 단계는 `general-purpose`**: 코드 수정 권한 보유.
- **`Explore` 에이전트 (QA의 Step 1)**: 읽기 전용 빠른 탐색용.

## 요구사항

- Claude Code v0.x 이상
- 다음 스킬이 등록된 환경 (대부분 Superpowers 기본 패키지에 포함):
  - `superpowers:brainstorming`
  - `superpowers:writing-plans`
  - `superpowers:systematic-debugging`
  - `superpowers:requesting-code-review`

## 커스터마이즈

각 `.md` 파일은 일반 마크다운 + `$ARGUMENTS` 치환만 사용하는 단순 구조입니다. 자유롭게 수정해서 자기 워크플로에 맞추세요. 예시:

- **저장 경로 변경**: `orchestrate_md/` → 원하는 경로
- **사용자 컨펌 게이트 제거/추가**: `⛔ Step 1 완료 후 반드시 멈추고` 블록 편집
- **QA 검토 항목 추가**: 도메인별 체크리스트 (예: 정산 도메인이면 "금액 정합성 검증" 추가)

## 기여

이슈/PR 환영합니다.

## 라이선스

MIT
