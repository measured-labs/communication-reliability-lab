# log — 이미지를 한 번만 짓기

> 작업 폴더의 두 번째 파일(명세서와 한 쌍). 메인이 단일 writer. 같은 폴더의 `decisions.md`는 훅이 선택 질문과 답을 덧붙이는 파일이라 손으로 쓰지 않는다.
> 발생 시점에 append — 사후 재구성 금지.

## 타임라인

| 시각 | 사건 | 결과/결정 |
|------|------|----------|
| 12-04 11:47 | 요구사항 수신 — 사용자(12-04): "리스트업한 순서대로 진행하고". 차례의 첫 일 = 실행마다 이미지를 짓는 방식을 한 번만 짓게 고치기(앞 작업 `docs/plans/2026-11-23/communication-reliability-experiment/` 완료 요약의 "남긴 문제", `docs/plans/NEXT.md` N2). 브랜치 `fix/build-images-once`를 `main`(`af4a633`)에서 냄 | 메인이 읽은 것: `scripts/lib.sh:59` `build_images`, `scripts/run.sh:183-190`(실행마다 짓고 "떠 있는 이미지 = 방금 지은 이미지"를 대조), `scripts/up.sh:19`(띄울 때마다 지음 — `task02.sh:29`·`task03.sh:28`·`task04.sh:38`·`task04-restart-check.sh:11`이 블록마다 부름), `scripts/test.sh:9`(테스트 이미지는 따로). 이 컴퓨터의 Docker는 29.1.3이고 다른 프로젝트의 컨테이너가 떠 있음. 다음 = 인터뷰 → `requirement-spec.md` 합의 |
| 12-04 13:03 | 인터뷰(질문 도구 3건)와 명세 합의(질문 도구) — `decisions.md` | 범위 = 따로 짓고 실행은 확인만 · 검증 = 노트북에서만, 서버는 다음 측정 때 · 모드와 허가 = 앞 작업과 같게(auto, push·PR·병합). 명세 "이대로 진행". 게이트 기록(`set-state` spec-approved, mode auto). 설계 선검증: 해당 없음(강도 중간). 요구를 아래 표에 옮기고 구현 워커(Opus)를 시작 — 기준 `af4a633` |
| 12-04 13:20 | 구현 워커 회수(Opus, 221k 토큰, 13:03~13:13) — 커밋 둘(`fc08d27` 스크립트·Dockerfile, `701331a` 문서). 메인이 확인: 바뀐 파일 12개가 계획 안(`scripts/`·`Dockerfile`·README·`docs/measurement.md`·`docs/experiments/task-06-design.md`), 서비스·분석기 코드·테스트·`runs/`·`docs/plans/**` 변경 없음, 커밋 메시지에 AI 표기 0건, 이 프로젝트의 컨테이너 0, 이 세션의 대기 고리 0 | 워커가 정한 것: 코드 해시 = `Dockerfile` + 그 `COPY` 원본 아래 파일(`build/` 뺌)의 sha256을 모은 것의 sha256(git을 쓰지 않음, 지금 102개), 표지 `communication-reliability-lab.code-hash`(Dockerfile의 `service`·`analyzer` 단계), `require_images [running]`(lib.sh), 실행 기록 `image-check.txt`. 가정 1: 저장소와 서버 꼴 사본(`git archive`)에서 같은 해시, 문서·스크립트·`build/`를 바꿔도 그대로, 소스 하나를 바꾸면 바뀜. 가정 2: 노트북에서 표지 읽힘. 워커의 고장 내기 여섯(소스 바꿈, 표지 없는 옛 이미지, 떠 있는 이미지 다름, 분석기 표지 없음, 확인 줄 고장, recompute 꼴 짓기) 모두 기대대로. 워커가 알린 것: recompute 셋과 `task06-expect-check.sh`가 분석기를 표지 없이 다시 지어 그 뒤 `up.sh`·`run.sh`가 실패함(조용한 통과는 아님) · 서버 경로(원격 해시 견주기, 원격 짓기, containerd에서의 표지·id 읽기)는 돌려 보지 못함 |
| 12-04 13:20 | 메인의 회수 검증(따로 짠 스크립트, 실제 저장소 `701331a`, 13:16~13:20) | `scripts/test.sh` 1513 통과·0 실패·0 건너뜀 · `build.sh` 종료 0 · docker 감싸개(호출 인자를 적음)를 PATH 앞에 두고 `up.sh` → `run.sh calibration 9` 두 번: 모두 종료 0, docker 호출 75건 가운데 build·buildx·bake 0건, 이미지 id 넷이 앞뒤로 같음, 실행 폴더에 `image-check.txt`(해시 + id 넷)가 있고 `image-build.txt` 없음 · 고장: `payment`의 소스 끝에 주석 한 줄을 더하고 다시 짓지 않음 → `run.sh` 종료 1(부하 줄 0), `up.sh` 종료 1, 첫 줄 "실패: order 이미지가 지금 코드로 지어지지 않았다(표지 71ef…, 지금 코드 41ae…) — scripts/build.sh 로 다시 짓는다" → 되돌린 뒤 `run.sh` 종료 0 · `down.sh` 뒤 컨테이너 0, 작업 트리 깨끗. 명세 5절 4의 "조건 블록 하나"는 블록 스크립트가 커밋된 색인(`runs/task-0N-index.tsv`)에 줄을 덧붙여서 `up.sh` + `run.sh` 두 번으로 갈음함. 반증(안전선 ⑥): 다른 호출 경로 = `up.sh`를 거치는 조건 스크립트는 짓기를 직접 부르지 않음(grep) · 오래된 데이터 = 표지 없는 옛 이미지는 실패(워커) · 권한 없는 입력 = 해당 없음(사용자 입력을 받는 경로가 아님) |
| 12-04 13:20 | 듀얼 리뷰 1패스 시작(대상 `af4a633..701331a`, 사본 `/tmp/claude-1000/bio-m1`, 결과 `/tmp/claude-1000/bio-r1`) — codex 지적 5 + 질문 1(13:2x 도착), Opus는 도는 중 | codex: ①`hash=$(code_hash) \|\| die` 꼴로 부르면 함수 안의 `set -e`가 꺼져 `find`가 중간에 실패해도 종료 0(리뷰어가 재현) ②`.dockerignore`가 해시에 없고 심볼릭 링크·빈 폴더를 보지 않음 ③새 꼴의 `COPY`(JSON, 줄 잇기, 와일드카드)를 놓침 ④분석기의 `compose run`에 짓기 금지 장치가 없음 ⑤README의 실행 기록 목록에 `image-check.txt`가 없음. 가르기는 Opus가 온 뒤 ledger에 |
| 12-04 13:21 | 리뷰 1패스 끝 — Opus 지적 6 + 질문 3(146k 토큰), codex 지적 5 + 질문 1. 두 리뷰어가 맞다고 확인한 것: 조건 스크립트와 실행기에 짓기 호출이 없음(grep 전수), `up --no-build`, 원격 `%q` 인용으로 같은 해시, `BUILDX_NO_DEFAULT_ATTESTATIONS`가 `build.sh`의 서비스 짓기에도 걸림, 표지 층이 Gradle 층과 `test` 단계에 영향 없음, 표지 없이 지으면 빈 표지로 실패 | 가르기는 아래 ledger B1-1~B1-8 — 일곱은 지금 고친다, 하나는 기각. 메인이 더 정한 것은 "진행 중 결정". 반영을 구현 워커(Opus)에게 — 기준 `701331a` |
| 12-04 13:38 | 리뷰 반영 워커 회수(Opus, 158k 토큰, 13:22~13:32) — 커밋 둘(`82d4329` 스크립트 여덟, `a9c979c` README). 메인이 확인: 범위(계획 안), 커밋 메시지에 AI 표기·리뷰 출처 0건, 컨테이너 0. 워커가 범위 밖이라 남긴 문서 두 문장(`docs/measurement.md` 6절의 실행 차례, `docs/experiments/task-06-design.md` 1절)은 메인이 직접 고침(`4e506fa`) | B1-1~B1-7 반영(워커의 확인: 읽지 못하는 폴더에서 세 호출 꼴 모두 종료 1·빈 해시이고 옛 코드는 종료 0·해시, `.dockerignore` 한 줄에 해시가 바뀜, `ADD`·줄 잇기·JSON 꼴·와일드카드·심볼릭 링크는 실패, `build.sh` 두 번째는 짓지 않고 끝남·`FORCE=yes`는 지음, 부하 중 분석기 태그를 표지 없는 이미지로 옮기면 분석 전에 종료 1, recompute 뒤에도 `up.sh`·`run.sh` 통과). `.dockerignore`가 해시에 들어 해시가 `71ef…` → `82b9…`로 바뀜(이미지를 한 번 다시 지음) |
| 12-04 13:38 | 메인의 회수 검증 2(따로 짠 스크립트, `4e506fa`, 13:34~13:37) | `scripts/test.sh` 1513 통과·0 실패·0 건너뜀 · 저장소 밖 사본: 정상 해시가 저장소와 같음(`82b9…`), 폴더 하나를 읽지 못하게 하면 `hash=$(code_hash) \|\| …` 꼴에서 종료 1·빈 해시("COPY 원본을 읽지 못했다(find)"), `.dockerignore`에 한 줄 → 해시 바뀜, `ADD` → 종료 1, 심볼릭 링크 → 종료 1, 되돌리면 원래 해시 · 실제 저장소: `build.sh`가 "짓지 않는다"로 종료 0·이미지 id 그대로 → `up.sh` 0 → `run.sh calibration 9` 0 · 부하 줄이 보인 뒤 분석기 태그를 테스트 이미지로 옮김 → `run.sh` 종료 1 "실패: analyzer 이미지에 코드 해시 표지(…)가 없다"(분석 전) → 태그 되돌림 확인 · `down.sh` 뒤 컨테이너 0, 작업 트리 깨끗 |
| 12-04 13:38 | 재점검(codex — 반영 diff `701331a..4e506fa`와 전체, 사본 `/tmp/claude-1000/bio-m2`, 결과 `/tmp/claude-1000/bio-r2/out.md`) | 여덟 가운데 다섯 반영됨, 셋 일부. 새 지적 — ledger B1-9~B1-14: `mapfile`의 실패가 삼켜짐(리뷰어가 재현) · `.dockerignore`에서 `**/build`를 지우면 해시의 가지치기와 어긋남 · 재확인과 분석 사이의 경합 · README 두 문장 · `run.sh` 머리 주석. 맞다고 확인한 것: 지금 Dockerfile의 `RUN … \\` 다음 줄·주석·`COPY --from=`이 맞게 읽힘, `find`·`sha256sum`의 실패는 종료 1·빈 해시, `find` 0건은 실패, `build.sh`의 리다이렉션 차례와 `die`의 범위. 넷은 지금 고친다(구현 워커, 기준 `4e506fa`), 하나는 기각 |
| 12-04 13:43 | 재점검 반영 워커 회수(Opus, 83k 토큰, 13:38~13:40) — 커밋 `a378c01`(`scripts/lib.sh`·`scripts/run.sh` 머리 주석·README). 메인이 확인(같은 커밋에서 직접): 범위, 커밋 메시지에 AI 표기·리뷰 출처 0건, `scripts/test.sh` 1513 통과·0 실패·0 건너뜀, 읽기 전용 `srcs`를 둔 셸에서 `h=$(code_hash)` → 종료 1·빈 해시, 해시가 앞과 같음(`82b9…`), `build.sh` "짓지 않는다", `up.sh` 0 → `run.sh calibration 9` 0 → `down.sh` 0, 컨테이너 0, 작업 트리 깨끗 | B1-9·10·12·13 고침(워커의 확인: 옛 코드는 같은 조건에서 종료 0과 엉뚱한 해시, `.dockerignore`의 `**/build` 줄을 지우거나 파일을 없애면 종료 1). **T1 닫음** — 듀얼 리뷰 1패스 + 반영 + 재점검 + 그 반영, 메인의 회수 검증 세 번. 마지막 커밋 `a378c01`은 다른 모델이 다시 보지 않음(테스트·고장 내기·스모크로만). 서버 경로는 돌려 보지 않음(명세 5절) |
| 12-04 14:53 | PR #10 병합(`b1ee046`, 13:4x) 뒤: 사용자 "아카이브도 진행하고" → CS 이슈 아카이브(Opus 워커, 135k 토큰). 메인이 확인: 바뀐 파일 6개가 모두 `issue/` 아래, 추가 행의 노출 스캔 0건, 커밋 메시지에 AI 표기 0건 → study-note `main`에 fast-forward 병합하고 push | 아카이브: `shell/errexit-ignored-in-condition` ⓐ `0df6bc0a`(견준 카드 `shell/exit-status-semantics` — 다른 원리). NEXT의 보류 줄을 지움 |

## 진행 중 결정 (합의 뒤 기록하고 진행한 것 — 마감 때 사용자 확인, `playbooks/task-units.md` §4)

| 시각 | task | 결정 | 왜 묻지 않았나 | 뒤 task가 기대나 |
|------|------|------|----------------|------------------|
| 12-04 13:21 | T1 | recompute 셋(`task02/03/04-recompute.sh`)과 `task06-expect-check.sh`의 분석기 짓기에 코드 해시 표지를 붙인다(짓는 횟수는 그대로) | 표지 없이 지으면 그 뒤 `up.sh`·`run.sh`가 "표지 없음"으로 실패해 쓰는 사람이 `build.sh`를 다시 돌려야 한다. 한 줄씩의 인자 추가이고 되돌리기 쉬움. 명세의 "그대로 둔다"는 짓는 횟수를 말한 것 | 없음 |
| 12-04 13:21 | T1 | `build.sh`는 네 이미지의 표지가 이미 지금 코드와 같으면 짓지 않고 끝낸다(`FORCE=yes`면 짓는다) | 리뷰어의 질문 2. 서버에서 실수로 다시 돌려도 BuildKit을 건드리지 않게 하려는 것 — 이 작업의 목적(짓는 횟수를 줄임)의 안이고 되돌리기 쉬움 | 다음 서버 측정의 절차: 보낸 뒤 `build.sh` 한 번 |
| 12-04 13:21 | T1 | `run.sh`는 분석 직전에 이미지를 한 번 더 확인한다(짓지 않음) | 부하 몇 분 사이에 분석기 태그가 바뀌면 확인하지 않은 이미지로 분석하게 되고, 이미지가 없어지면 `compose run`이 암묵적으로 지을 수 있다(두 리뷰어). `inspect` 몇 번의 비용 | 없음 |
| 12-04 13:21 | T1 | `compose.yaml`은 코드 해시에 넣지 않은 채 둔다(명세 9절 그대로) | `build:`의 대상이 바뀌면 놓치지만, `compose.yaml`은 조건 변수를 더할 때마다 바뀌는 파일이라 넣으면 그때마다 다시 지으라고 한다. 문서에 한계로 적는다 | `compose.yaml`의 `build:` 절을 바꾸면 `FORCE=yes scripts/build.sh` |

## 요구 대조 (log에 표 하나 — task는 첫 칸으로 가른다 · core §4)

<!-- req-check:v1 -->
| task | 원문 위치 | 요구 | 만든 곳 / 넘긴 곳 | 상태 |
|---|---|---|---|---|
| T1 | 명세 2절 | 코드가 바뀌었는데 다시 짓지 않았으면 부하 전에 실패하고 다시 지으라는 말을 낸다. 확인할 수 없으면 실패 | `scripts/lib.sh:104` `require_images`(표지 없음·읽기 실패·해시 다름·떠 있는 이미지 다름마다 `die`), `scripts/lib.sh:69` `code_hash`(단계마다 실패) · 부르는 곳 `scripts/up.sh:20,25`·`scripts/run.sh:186,542` · `fc08d27`·`82d4329`·`a378c01` | 닫음 |
| T1 | 명세 2절 | `run.sh`·`up.sh`·조건 스크립트·실행기가 도는 동안 이미지 짓기 명령이 불리지 않는다 | `scripts/up.sh:22`(`up -d --no-build`), `scripts/run.sh:186`(짓기 없음), `scripts/task06-all.sh:53`(확인만) · `build_images` 삭제(`fc08d27`) · 메인의 검증: docker 호출 75건 가운데 짓기 0 | 닫음 |
| T1 | 명세 2절 | 실행 기록에 `image-build.txt` 대신 확인한 이미지의 표지(코드 해시와 이미지 id)를 남긴다. 다른 칸과 서비스 동작, 지표는 그대로 | `scripts/run.sh:186`(`image-check.txt`), `docs/measurement.md:250`, `README.md:88` · 테스트 1513개 그대로 통과, 보정 실행 종료 0 | 닫음 |
| T1 | 명세 2절 | 두 서버의 코드 대조(`.deployed-commit`·`.deployed-sha256`)는 그대로 | `scripts/run.sh:168` 근처의 대조를 바꾸지 않음(`git diff af4a633..a378c01 -- scripts/run.sh`에 그 줄 없음) | 닫음 |
| T1 | 명세 9절 기본으로 정한 것 | 짓기 명령은 `scripts/build.sh` 하나(서비스는 서비스가 도는 곳, 분석기는 이 컴퓨터) | `scripts/build.sh`(새 파일, `fc08d27`·`82d4329`) | 닫음 |
| T1 | 명세 9절 기본으로 정한 것 | 해시에 드는 파일은 빌드 입력으로 한정하고 목록을 문서에 적는다 | `scripts/lib.sh:59-68`(주석)·`scripts/lib.sh:69-99`, `README.md:71` | 닫음 |
| T1 | 명세 9절 기본으로 정한 것 | `servers-sync.sh`는 짓지 않는다. 실행기는 시작할 때 확인만 | `scripts/servers-sync.sh` 변경 없음, `scripts/task06-all.sh:53`, `docs/experiments/task-06-design.md:23` | 닫음 |
| T1 | 명세 5절 | 테스트 통과, 스모크(짓기 → 띄우기 → 보정 실행 종료 0), 고장 내기 셋, 블록 하나에서 짓기 0번 | 이 log의 12-04 13:20·13:38·이 행(테스트 1513, 스모크 종료 0, 고장 내기는 아래 표, docker 호출 가운데 짓기 0 — 조건 블록 스크립트 대신 `up.sh` + `run.sh` 두 번으로 갈음) | 닫음 |
| T1 | 명세 8절 | 가정 1(해시가 git 있는 곳과 없는 사본에서 같다)·가정 2(표지를 떠 있는 컨테이너의 이미지에서 읽는다)를 착수 직후 확인 | 가정 1: 워커(`git archive` 사본과 저장소가 같은 해시)·메인(13:34 사본 = 저장소 `82b9…`) · 가정 2: 노트북에서 표지 읽힘(`image-check.txt`). 서버 쪽 가정 2는 넘김 — `docs/plans/NEXT.md` "다음에 확인할 것"(명세 8절이 이번에 확인하지 못한다고 적음) | 닫음 |

## 고장 내기

| 불변식 | 테스트 | 고장 낸 곳(file:line · 바꾼 내용) | 실패 메시지 첫 줄 | 되돌린 뒤 통과 |
|--------|--------|-----------------------------------|-------------------|----------------|
| 코드가 바뀌었는데 다시 짓지 않으면 부하 전에 실패 | 메인의 실행(13:19) | `payment/…/PaymentApplication.kt` 끝에 주석 한 줄(다시 짓지 않음) | 실패: order 이미지가 지금 코드로 지어지지 않았다(표지 71ef…, 지금 코드 41ae…) — scripts/build.sh 로 다시 짓는다 | 예(`run.sh` 종료 0) |
| 확인할 수 없으면 실패(해시 계산의 실패) | 메인의 실행(13:34, 저장소 밖 사본) | `order/src/main`을 읽지 못하게(`chmod 000`) | COPY 원본을 읽지 못했다(find) — 종료 1·빈 해시 | 예(원래 해시) |
| 확인할 수 없으면 실패(해시가 놓치는 빌드 입력) | 메인의 실행(13:34, 사본) | Dockerfile에 `ADD x /x` · 원본 아래 심볼릭 링크 | Dockerfile 54행: ADD는 읽지 못한다(COPY로 쓴다) · COPY 원본 아래에 심볼릭 링크가 있다 | 예 |
| 분석도 확인한 이미지로 | 메인의 실행(13:36) | 부하 중 분석기 태그를 표지 없는 테스트 이미지로 옮김 | 실패: analyzer 이미지에 코드 해시 표지(communication-reliability-lab.code-hash)가 없다 | 예(태그 되돌림 확인, 다음 실행 종료 0) |
| 확인할 수 없으면 실패(대입의 실패) | 메인의 실행(13:40) | 부르는 셸에 읽기 전용 `srcs` | 종료 1·빈 해시(옛 코드는 종료 0 — 워커) | 해당 없음(조건을 빼면 정상 해시) |
| 표지 확인 자체 | 워커의 실행(13:11, 스크래치의 lib 사본) | `[[ $label == "$hash" ]] \|\|`를 `true \|\|`로 | 실패가 사라짐(확인이 통과) — 원래 lib에서는 실패 | 예 |

## 리뷰 ledger

- review packet(재점검): base `701331a` / 리뷰한 `4e506fa` / `/tmp/claude-1000/bio-r2` / 사본 `/tmp/claude-1000/bio-m2`
- review packet: base `af4a633` / 리뷰한 `701331a` / `/tmp/claude-1000/bio-r1` / 사본 `/tmp/claude-1000/bio-m1`

| id | task | first_seen_loop | source | 근거(file:line) | repro | impact | need | disposition | status | fixed_in_loop |
|----|------|-----------------|--------|-----------------|-------|--------|------|-------------|--------|---------------|
| B1-1 | T1 | 1 | codex · opus | `scripts/lib.sh:65-70`·`build.sh` — `hash=$(code_hash) \|\| die` 꼴에서는 함수 안의 `set -e`가 꺼져, `find`가 중간에 실패해도 일부만 센 해시를 종료 0으로 낸다(주석의 약속과 다름) | 두 리뷰어가 실행으로 재현(`chmod 000` · `find` 바꿔치기) | 검증 | 반드시 필요(codex) / 하면 좋다(opus) | 지금 고친다 — 단계마다 실패를 명시적으로 잡는다 | fixed(`4e506fa`까지) | 1 |
| B1-2 | T1 | 1 | codex · opus | `scripts/lib.sh:67-69` — `.dockerignore`가 해시에 없다(무엇이 빌드 문맥에 드는지를 정하는 파일) | opus가 실행으로(한 줄 더해도 해시 그대로) | 데이터 | 반드시 필요 / 하면 좋다 | 지금 고친다 | fixed(`4e506fa`까지) | 1 |
| B1-3 | T1 | 1 | codex · opus | `scripts/lib.sh:63,67` — 읽지 못하는 꼴(`ADD`, 줄 잇기, JSON 꼴, 와일드카드)을 조용히 건너뛴다 | opus가 실행으로(`ADD` 원본을 바꿔도 해시 그대로). 지금 Dockerfile에는 없음 — 잠재 | 데이터 | 반드시 필요 / 있으면 좋다 | 지금 고친다 — 그런 꼴을 만나면 실패 | fixed(`4e506fa`까지) | 1 |
| B1-4 | T1 | 1 | codex · opus | `scripts/lib.sh:69` — 심볼릭 링크와 빈 폴더가 해시에 들지 않는다 | opus가 실행으로. 지금 저장소에는 없음 — 잠재 | 데이터 | 있으면 좋다 | 지금 고친다(링크를 만나면 실패). 빈 폴더는 기각 — 이미지의 동작을 바꾸지 않는다 | fixed(`4e506fa`까지) | 1 |
| B1-5 | T1 | 1 | codex · opus | `README.md:87` ↔ pack 스크립트 주석 — `image-check.txt`를 커밋하는지가 두 곳에서 다르다 | 코드로만 | 문서 | 하면 좋다 | 지금 고친다 — README의 커밋하는 것 목록에 넣는다(실행이 어느 이미지로 돌았는지의 기록) | fixed(`4e506fa`까지) | 1 |
| B1-6 | T1 | 1 | codex · opus | `scripts/run.sh:186` ↔ 분석기의 `compose run` 여섯 곳 — 확인과 분석 사이에 분석기 태그가 바뀌거나 없어지면 확인하지 않은 이미지로 분석하거나 암묵적으로 짓는다 | 코드로만 | 검증 | 반드시 필요(codex) / 있으면 좋다(opus) | 지금 고친다 — 분석 직전에 한 번 더 확인("진행 중 결정") | fixed(`4e506fa`까지) | 1 |
| B1-7 | T1 | 1 | opus(질문) | `build.sh`가 표지가 이미 맞아도 다시 짓는다 | 해당 없음 | 계약 | — | 지금 고친다("진행 중 결정") | fixed(`4e506fa`까지) | 1 |
| B1-8 | T1 | 1 | opus | `compose.yaml`의 `build:`가 해시에 없다 | 코드로만 | 데이터 | 있으면 좋다 | 기각 — 명세 9절이 정한 것("진행 중 결정"에 까닭). 문서에 한계로 적는다 | rejected | |
| B1-9 | T1 | 재점검 | codex | `scripts/lib.sh:87` — `mapfile`의 실패를 보지 않아, 부르는 셸에 읽기 전용 `srcs`가 있으면 종료 0과 해시가 나온다 | 리뷰어가 실행으로 재현 | 검증 | 반드시 필요 | 지금 고친다 | fixed(`a378c01`) | 재점검 |
| B1-10 | T1 | 재점검 | codex | `scripts/lib.sh:90` — 해시는 `build` 폴더를 늘 빼는데, `.dockerignore`에서 `**/build`를 지우면 Docker의 빌드 입력과 어긋난다 | 코드로만 — 잠재(지금 `.dockerignore`에는 그 줄이 있다) | 데이터 | 반드시 필요 | 지금 고친다 — `.dockerignore`에 그 줄이 없으면 실패 | fixed(`a378c01`) | 재점검 |
| B1-11 | T1 | 재점검 | codex | `scripts/run.sh:542` — 재확인 직후에 태그가 바뀌는 경합은 남는다 | 코드로만 | 검증 | 반드시 필요(리뷰어) | 기각 — 창이 명령 둘 사이로 줄었고, 없애려면 분석기를 이미지 id로 직접 돌리게 바꿔야 한다(이 작업의 범위 밖). 완료 요약의 확인하지 않은 것에 적는다 | rejected | |
| B1-12 | T1 | 재점검 | codex | `README.md:71` — "다르면 부하 전에 실패"가 분석 직전 재확인에는 맞지 않는다 · "이미지는 `build.sh`만 짓는다"가 다음 줄과 어긋난다 | 코드로만 | 문서 | 하면 좋다 | 지금 고친다 | fixed(`a378c01`) | 재점검 |
| B1-13 | T1 | 재점검 | codex | `scripts/run.sh:2` — 머리 주석의 실행 차례에 재확인이 없다 | 코드로만 | 문서 | 있으면 좋다 | 지금 고친다 | fixed(`a378c01`) | 재점검 |

### 후보

| id | task | 지적 | 멈춘 질문과 근거 | 우선순위(S/A/B) | 목표에 필요 | NEXT |
|----|------|------|------------------|-----------------|-------------|------|

## 생략한 검증

## 완료 요약 (마감 시)

### 무엇이 됐나

- 이미지 짓기를 `scripts/build.sh` 하나로 뺐다. 세 서비스와 분석기의 이미지에 코드 해시를 표지(`communication-reliability-lab.code-hash`)로 붙이고, 네 이미지의 표지가 이미 지금 코드의 해시면 짓지 않고 끝난다(`FORCE=yes`면 짓는다).
- `scripts/up.sh`·`scripts/run.sh`·`scripts/task06-all.sh`는 짓지 않고 표지만 확인한다(`scripts/lib.sh`의 `require_images`). `run.sh`는 부하 앞과 분석 직전에 두 번 확인하고, 확인한 해시와 이미지 id를 `image-check.txt`에 남긴다.
- 코드 해시(`code_hash`)는 `Dockerfile`, `.dockerignore`, `COPY` 원본 아래의 파일(`build/` 뺌)만으로 센다. 문서·실행 기록·스크립트·`compose.yaml`이 바뀌어도 그대로다. git을 쓰지 않아 서버 사본에서도 같은 값이다(노트북의 사본으로 확인).
- 커밋: `fc08d27`·`701331a`(구현과 문서) · `82d4329`·`a9c979c`·`4e506fa`(리뷰 반영) · `a378c01`(재점검 반영). 브랜치 `fix/build-images-once`.
- 검증: 테스트 1513개 통과(실패 0·건너뜀 0), 듀얼 리뷰 1패스(지적 8 — 고침 7·기각 1)와 재점검(지적 5 — 고침 4·기각 1), 메인의 회수 검증 세 번(위 "고장 내기" 표).

### 핵심 diff before/after

**① 실행마다 짓기 → 확인만** — `scripts/run.sh`(before = `git show af4a633:scripts/run.sh` 184~186행, after = 지금 파일 185~186행)

before:
```bash
log "이미지 짓기(분석기 포함) — 바뀐 것이 없으면 캐시"
build_images > "$OUT/image-build.txt" 2>&1 || die "이미지 짓기가 실패했다 — $OUT/image-build.txt"
for svc in order inventory payment; do
```
after:
```bash
log "이미지 확인(짓지 않는다)"
require_images running > "$OUT/image-check.txt"
```

**② 코드 해시** — `scripts/lib.sh` 69~99행(새 함수)
```bash
code_hash() (
  set -uo pipefail
  out=$(awk '
    /^[ \t]*#/ { next }                        # 주석 줄(줄 잇기 사이에 있어도 된다)
    cont { cont = /\\[ \t]*$/; next }          # 앞 줄의 줄 잇기에 딸린 줄 — 명령이 아니다
    { cont = /\\[ \t]*$/; op = toupper($1) }
    op == "ADD" { print "Dockerfile " NR "행: ADD는 읽지 못한다(COPY로 쓴다): " $0 > "/dev/stderr"; exit 1 }
    op != "COPY" || /--from=/ { next }
    cont { print "Dockerfile " NR "행: 줄 끝이 \\인 COPY는 읽지 못한다: " $0 > "/dev/stderr"; exit 1 }
    {
      n = 0
      for (i = 2; i < NF; i++) {
        if ($i ~ /^--/) continue
        if (n++ == 0 && $i ~ /^\[/) { print "Dockerfile " NR "행: JSON 꼴 COPY는 읽지 못한다: " $0 > "/dev/stderr"; exit 1 }
        if ($i ~ /[*?[]/) { print "Dockerfile " NR "행: 와일드카드가 든 COPY 원본은 읽지 못한다: " $0 > "/dev/stderr"; exit 1 }
        print $i
      }
    }' Dockerfile) || exit 1
  [[ -n $out ]] || { echo "Dockerfile에서 COPY의 원본을 찾지 못했다" >&2; exit 1; }
  mapfile -t srcs <<< "$out" || exit 1
  grep -qsxF '**/build' .dockerignore || { echo ".dockerignore가 없거나 **/build 줄이 없다(코드 해시는 build 폴더를 빼고 세므로 이미지 문맥과 어긋난다)" >&2; exit 1; }
  links=$(find "${srcs[@]}" -name build -prune -o -type l -print) || { echo "COPY 원본을 읽지 못했다(find)" >&2; exit 1; }
  [[ -z $links ]] || { echo "COPY 원본 아래에 심볼릭 링크가 있다(코드 해시가 링크의 대상을 보지 않는다): ${links%%$'\n'*}" >&2; exit 1; }
  found=$(find "${srcs[@]}" -name build -prune -o -type f -print) || { echo "COPY 원본을 읽지 못했다(find)" >&2; exit 1; }
  files=$(LC_ALL=C sort -u <<< $'Dockerfile\n.dockerignore\n'"$found") || exit 1
  sums=$(xargs -d '\n' sha256sum -- <<< "$files") || { echo "파일의 sha256을 세지 못했다" >&2; exit 1; }
  total=$(sha256sum <<< "$sums") || exit 1
  echo "${total%% *}"
)

# 이미지가 지금 코드로 지어졌나 — 짓지 않고 표지만 본다(짓기는 scripts/build.sh 하나).
```

**③ 표지 확인** — `scripts/lib.sh` 104~124행(새 함수)
```bash
require_images() {
  local hash svc out id label cid running d
  hash=$(code_hash) || die "코드 해시를 계산하지 못했다"
  echo "code_hash=$hash"
  for svc in order inventory payment analyzer; do
    d=("${DOCKER[@]}"); [[ $svc != analyzer ]] || d=(docker)
    out=$("${d[@]}" image inspect --format "{{.Id}} {{index .Config.Labels \"$IMAGE_LABEL\"}}" "communication-reliability-lab-$svc" 2>&1) \
      || die "$svc 이미지를 읽지 못했다(${out##*$'\n'}) — scripts/build.sh 로 짓는다"
    read -r id label <<< "$out"
    [[ $id == sha256:* ]] || die "$svc 이미지의 id를 읽지 못했다($out) — scripts/build.sh 로 짓는다"
    [[ -n $label && $label != '<no value>' ]] || die "$svc 이미지에 코드 해시 표지($IMAGE_LABEL)가 없다 — scripts/build.sh 로 다시 짓는다"
    [[ $label == "$hash" ]] || die "$svc 이미지가 지금 코드로 지어지지 않았다(표지 $label, 지금 코드 $hash) — scripts/build.sh 로 다시 짓는다"
    if [[ ${1:-} == running && $svc != analyzer ]]; then
      cid=$("${COMPOSE[@]}" ps -q "$svc") && [[ -n $cid ]] || die "$svc 컨테이너를 찾지 못했다(docker compose ps)"
      running=$("${DOCKER[@]}" inspect --format '{{.Image}}' "$cid") || die "$svc 컨테이너의 이미지를 읽지 못했다"
      [[ $running == "$id" ]] || die "$svc 가 표지를 확인한 이미지($id)로 떠 있지 않다(떠 있는 것 $running) — scripts/up.sh 를 다시 돌린다"
    fi
    echo "${svc}_image=$id"
  done
}

```

### 배운 것

- bash는 `x=$(f) || …` 꼴로 부른 함수 안에서 `set -e`를 끈다. 함수 몸에서 `set -e`를 다시 켜도 소용없다. 두 리뷰어가 각자 재현했고(읽지 못하는 폴더에서 일부만 센 해시가 종료 0), 단계마다 실패를 직접 잡게 고쳤다.
- "못 읽는 꼴은 주석에 적어 둔다"로는 모자랐다. 읽지 못하는 Dockerfile 줄과 심볼릭 링크, `.dockerignore`의 전제는 만나면 실패하게 했다.

### 남은 빚/이월

- `## 생략한 검증`은 비어 있다(긴급 경로 아님). 안전선 ②를 하지 못한 사유: 없음.
- **서버 경로는 돌려 보지 않았다**(명세 5절 — 사용자 12-04). 다음 서버 측정의 첫 실행에서 본다: 원격의 해시 견주기(`on_services bash -c 'source scripts/lib.sh && code_hash'`), 원격 짓기, containerd 이미지 저장소에서 표지와 id 읽기, 서버의 awk(노트북은 mawk 1.3.4).
- Docker 데몬의 결함 자체(29.6.1의 BuildKit)는 그대로다 — 한 번은 지어야 한다. 판 올리기와 `live-restore`는 사용자의 몫.

### 확인하지 않은 것과 알아야 할 위험

- 마지막 커밋 `a378c01`은 다른 모델이 다시 보지 않았다(테스트, 고장 내기, 스모크로만).
- 분석 직전의 확인과 분석기 실행 사이에 태그가 바뀌는 틈은 남는다(B1-11 — 기각).
- `compose.yaml`의 `build:` 절(대상, 문맥)은 해시에 없다 — 바꾸면 `FORCE=yes scripts/build.sh`(B1-8 — 기각, README에 적음).
- 코드 해시는 파일 권한을 보지 않는다. 베이스 이미지 태그가 다시 올라와도 해시는 그대로다.
- `.dockerignore`의 `**/build` 밖의 줄이 `COPY` 원본 아래를 빼는 경우는 보지 않는다(해시에 파일이 더 들 뿐이라 한 번 더 짓는 쪽).
- 조건 블록 스크립트(`task0N.sh`)는 커밋된 색인에 줄을 덧붙여서 돌리지 않았다 — `up.sh`와 `run.sh` 두 번으로 갈음했다.
- 이 컴퓨터에 이 프로젝트의 태그 없는 옛 이미지 넷이 남았다(prune을 하지 않음).

### 뺀 것과 다시 더할 조건

- URL을 원본으로 쓰는 `ADD`와 heredoc 꼴 `COPY`는 따로 다루지 않는다(`ADD`는 모두 실패) — Dockerfile에 그 꼴을 들일 때.
- 빈 폴더는 해시에 넣지 않는다(B1-4) — 빈 폴더의 유무가 이미지의 동작을 바꾸게 되면.

### 더 나은 대안

- 분석기를 태그가 아니라 확인한 이미지 id로 직접 돌리면 B1-11의 틈이 없어진다 — `compose run` 여섯 곳을 바꿔야 해서 이번에는 하지 않았다.

### 이번 변경의 `단순화:` 주석

- `scripts/lib.sh:65` Dockerfile의 COPY를 한 줄 꼴로만 읽는다 — 못 읽는 꼴(ADD, 줄 끝이 `\`인 COPY, JSON 꼴, 와일드카드)과 심볼릭 링크를 만나면 실패한다. 그런 것을 쓰게 되면 고친다.

### CS 이슈

- 아카이브 보류(범위 미확인): 후보 하나 — bash가 `x=$(f) || …` 문맥에서 함수 안의 `set -e`를 끄는 것. study-note에 쓰는 것은 이 명세의 범위 밖이라 사용자 확인 뒤에. 카드에 나오면 안 되는 원 식별자: 이 프로젝트·조직 이름, `code_hash`·`require_images`, 표지 이름, 해시 값.
