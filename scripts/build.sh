#!/usr/bin/env bash
# 이미지를 짓는다 — 이 프로젝트에서 이미지를 짓는 명령은 이것 하나다(scripts/test.sh의 테스트 이미지, recompute와 task06-expect-check의 분석기 밖).
# 코드(빌드 입력 — scripts/lib.sh의 code_hash)가 바뀐 뒤에 한 번 돌린다. 실행(run.sh)과 띄우기(up.sh)는 짓지 않고
# 이미지의 코드 해시 표지가 지금 코드의 해시와 같은지만 본다(다르면 실패하며 이 스크립트를 돌리라고 한다).
#   scripts/build.sh             네 이미지(세 서비스 + 분석기)의 표지가 이미 지금 코드의 해시면 짓지 않고 끝낸다
#   FORCE=yes scripts/build.sh   표지와 상관없이 짓는다(코드 해시에 들지 않는 것 — compose.yaml의 build: 절 등 — 을 바꿨을 때)
# 세 서비스는 서비스가 도는 곳에서, 분석기는 이 컴퓨터에서 짓는다. 같은 곳이면(노트북) 한 번에.
# (task 06) SERVICES_SSH를 주면(부하 서버에서 돌린다 — scripts/servers-sync.sh로 두 서버에 코드를 보낸 뒤) 서비스 서버의 코드 해시를
#   그 서버에서 세어 이 컴퓨터의 것과 견주고(다르면 짓지 않고 실패), 표지를 본 뒤 필요하면 세 서비스를 그 서버에서 짓는다.
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh

FORCE=${FORCE:-no}
[[ $FORCE == yes || $FORCE == no ]] || die "FORCE '$FORCE' 는 yes|no"
hash=$(code_hash) || die "코드 해시를 계산하지 못했다"
if [[ -n $SERVICES_SSH ]]; then
  services_hash=$(on_services bash -c 'source scripts/lib.sh && code_hash') || die "서비스 서버의 코드 해시를 계산하지 못했다"
  [[ $services_hash == "$hash" ]] || die "두 서버의 코드가 다르다(코드 해시: 이 컴퓨터 $hash, 서비스 서버 $services_hash) — scripts/servers-sync.sh로 다시 보낸다"
fi
if [[ $FORCE == no ]]; then
  # 표지 확인의 실패 문장(표준 오류)만 받는다 — 확인이 통과하면 짓지 않는다.
  if why=$(require_images 2>&1 > /dev/null); then
    log "네 이미지의 표지가 이미 지금 코드의 해시($hash)다 — 짓지 않는다(그래도 지으려면 FORCE=yes)"
    exit 0
  fi
  log "짓는다 — 표지 확인: ${why##*$'\n'}"
fi
if [[ -z $SERVICES_SSH ]]; then
  log "이미지 짓기(세 서비스 + 분석기) — 코드 해시 $hash"
  "${COMPOSE[@]}" --profile tools build --build-arg CODE_HASH="$hash"
else
  log "이미지 짓기: 세 서비스는 서비스 서버에서, 분석기는 이 컴퓨터에서 — 코드 해시 $hash"
  "${COMPOSE[@]}" build --build-arg CODE_HASH="$hash" order inventory payment
  "${COMPOSE_LOCAL[@]}" --profile tools build --build-arg CODE_HASH="$hash" analyzer
fi
require_images >&2
log "지음 — 표지 확인됨"
