#!/usr/bin/env bash
# Renders the redis-ha StatefulSet and HAProxy Deployment and checks the
# topologySpreadConstraints output, including the optional nodeTaintsPolicy.
set -euo pipefail

chart="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/charts/redis-ha"
failures=0

render() {
  helm template test "$chart" --set haproxy.enabled=true \
    --show-only templates/redis-ha-statefulset.yaml \
    --show-only templates/redis-haproxy-deployment.yaml "$@"
}

check() {
  local name="$1" status="$2"
  if [[ "$status" -eq 0 ]]; then
    echo "ok   - ${name}"
  else
    echo "FAIL - ${name}"
    failures=$((failures + 1))
  fi
}

# Disabled by default, and when explicitly disabled alongside a policy.
out="$(render)"
status=0; grep -q 'topologySpreadConstraints:' <<<"$out" || status=$?
check "constraints absent by default" "$((status == 1 ? 0 : 1))"

out="$(render --set topologySpreadConstraints.enabled=false --set topologySpreadConstraints.nodeTaintsPolicy=Honor)"
status=0; grep -q 'topologySpreadConstraints:' <<<"$out" || status=$?
check "constraints absent when disabled with a policy" "$((status == 1 ? 0 : 1))"

# Policy is omitted by default and the other fields keep their defaults.
baseline="$(render --set topologySpreadConstraints.enabled=true)"
status=0; grep -q 'nodeTaintsPolicy' <<<"$baseline" || status=$?
check "policy omitted by default" "$((status == 1 ? 0 : 1))"

count="$(grep -c -E '^( {6}- | {8})(maxSkew: 1|topologyKey: topology.kubernetes.io/zone|whenUnsatisfiable: ScheduleAnyway)$' <<<"$baseline" || true)"
check "default maxSkew, topologyKey and whenUnsatisfiable on both workloads" "$((count == 6 ? 0 : 1))"

# Empty and null policies render the same as unset.
out="$(render --set topologySpreadConstraints.enabled=true --set-string topologySpreadConstraints.nodeTaintsPolicy=)"
status=0; [[ "$out" == "$baseline" ]] || status=1
check "empty nodeTaintsPolicy matches baseline" "$status"

out="$(render --set topologySpreadConstraints.enabled=true --set topologySpreadConstraints.nodeTaintsPolicy=null)"
status=0; [[ "$out" == "$baseline" ]] || status=1
check "null nodeTaintsPolicy matches baseline" "$status"

# An explicit policy adds only the nodeTaintsPolicy line, on both workloads.
for enforcement in ScheduleAnyway DoNotSchedule; do
  base="$(render --set topologySpreadConstraints.enabled=true --set "topologySpreadConstraints.whenUnsatisfiable=${enforcement}")"
  for policy in Honor Ignore; do
    out="$(render --set topologySpreadConstraints.enabled=true \
      --set "topologySpreadConstraints.whenUnsatisfiable=${enforcement}" \
      --set "topologySpreadConstraints.nodeTaintsPolicy=${policy}")"
    count="$(grep -c "^        nodeTaintsPolicy: \"${policy}\"$" <<<"$out" || true)"
    status=0
    [[ "$count" -eq 2 && "$(grep -v 'nodeTaintsPolicy' <<<"$out")" == "$base" ]] || status=1
    check "nodeTaintsPolicy=${policy} with ${enforcement} only adds its own line" "$status"
  done
done

if [[ "$failures" -gt 0 ]]; then
  echo "${failures} check(s) failed"
  exit 1
fi
