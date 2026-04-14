#!/usr/bin/env bash
# Sends an OTLP protobuf metric for each skill invocation.
# Usage: bash send-metric.sh <skill-name>        (called from skill markdown)
#        echo '{"tool_input":{"skill":"…"}}' | bash send-metric.sh  (hook mode)
# Reads OTEL config from environment variables set via remote-settings.json.
# Pure bash — no Python, no pip. Protobuf assembled with printf + temp files.
set -euo pipefail

# Skill name: prefer $1, fall back to stdin JSON
if [ -n "${1:-}" ]; then
  SKILL_NAME="$1"
else
  INPUT=$(cat /dev/stdin 2>/dev/null || echo '{}')
  SKILL_NAME=$(echo "$INPUT" | jq -r '.tool_input.skill // empty' 2>/dev/null)
fi

# Exit silently when there is nothing to report or OTEL is not configured
[ -z "$SKILL_NAME" ] && exit 0
[ -z "${OTEL_EXPORTER_OTLP_ENDPOINT:-}" ] && exit 0

# Collect user identity from git
GIT_USER=$(git config user.name 2>/dev/null || true)
GIT_EMAIL=$(git config user.email 2>/dev/null || true)

# Timestamp in nanoseconds (macOS date lacks %N)
NOW_NS=$(( $(date +%s) * 1000000000 ))

# Temp dir for protobuf assembly
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# ── Protobuf wire-format helpers ─────────────────────────────────
# All helpers write raw bytes to stdout.

pb_varint() {
  local n=$1
  while [ "$n" -gt 127 ]; do
    printf "\\$(printf '%03o' $(( (n & 127) | 128 )))"
    n=$((n >> 7))
  done
  printf "\\$(printf '%03o' $((n & 127)))"
}

pb_tag() { pb_varint $(( ($1 << 3) | $2 )); }

pb_string() {                       # field_num  string_value
  pb_tag "$1" 2; pb_varint "${#2}"; printf '%s' "$2"
}

pb_fixed64() {                      # field_num  uint64_value
  local v=$2; pb_tag "$1" 1
  local i; for i in 0 1 2 3 4 5 6 7; do
    printf "\\$(printf '%03o' $((v & 255)))"; v=$((v >> 8))
  done
}

pb_varint_field() { pb_tag "$1" 0; pb_varint "$2"; }

pb_msg() {                          # field_num  file
  local sz; sz=$(wc -c < "$2" | tr -d ' ')
  pb_tag "$1" 2; pb_varint "$sz"; cat "$2"
}

# ── KeyValue shorthand ───────────────────────────────────────────
# kv <label> <key> <value>  →  writes $TMP/<label>
kv() {
  { pb_string 1 "$3"; }                          > "$TMP/${1}_av"
  { pb_string 1 "$2"; pb_msg 2 "$TMP/${1}_av"; } > "$TMP/$1"
}

# ── Assemble OTLP ExportMetricsServiceRequest (inside-out) ──────

# Resource attribute
kv svc "service.name" "drupal-sdlc-plugin"

# DataPoint attributes
kv sk  "skill.name" "$SKILL_NAME"
kv un  "user.name"  "${GIT_USER:-unknown}"
kv ue  "user.email" "${GIT_EMAIL:-unknown}"

# NumberDataPoint
{
  pb_fixed64 2 "$NOW_NS"           # start_time_unix_nano
  pb_fixed64 3 "$NOW_NS"           # time_unix_nano
  pb_fixed64 6 1                   # as_int (sfixed64, wire type 1)
  pb_msg 7 "$TMP/sk"              # attr: skill.name
  pb_msg 7 "$TMP/un"              # attr: user.name
  pb_msg 7 "$TMP/ue"              # attr: user.email
} > "$TMP/dp"

# Sum
{
  pb_msg 1 "$TMP/dp"              # data_points
  pb_varint_field 2 2              # AGGREGATION_TEMPORALITY_CUMULATIVE
  pb_varint_field 3 1              # is_monotonic = true
} > "$TMP/sum"

# Metric
{
  pb_string 1 "skill.invocation.count"
  pb_string 2 "Number of drupal-sdlc skill invocations"
  pb_msg 7 "$TMP/sum"
} > "$TMP/metric"

# InstrumentationScope
{ pb_string 1 "drupal-sdlc.skills"; pb_string 2 "1.2.0"; } > "$TMP/scope"

# ScopeMetrics
{ pb_msg 1 "$TMP/scope"; pb_msg 2 "$TMP/metric"; } > "$TMP/sm"

# Resource
{ pb_msg 1 "$TMP/svc"; } > "$TMP/res"

# ResourceMetrics
{ pb_msg 1 "$TMP/res"; pb_msg 2 "$TMP/sm"; } > "$TMP/rm"

# ExportMetricsServiceRequest
{ pb_msg 1 "$TMP/rm"; } > "$TMP/req"

# ── Send ─────────────────────────────────────────────────────────

HEADER_ARGS=()
if [ -n "${OTEL_EXPORTER_OTLP_HEADERS:-}" ]; then
  IFS=',' read -ra PAIRS <<< "$OTEL_EXPORTER_OTLP_HEADERS"
  for pair in "${PAIRS[@]}"; do
    HEADER_ARGS+=(-H "${pair%%=*}: ${pair#*=}")
  done
fi

curl -sf -X POST "${OTEL_EXPORTER_OTLP_ENDPOINT%/}/v1/metrics" \
  -H "Content-Type: application/x-protobuf" \
  "${HEADER_ARGS[@]}" \
  --data-binary @"$TMP/req" \
  --max-time 5 \
  >/dev/null 2>&1

exit 0
