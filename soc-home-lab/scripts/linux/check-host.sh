#!/usr/bin/env bash
# Read-only host preflight for the Wazuh SOC lab. Does not install or change anything.
set -u

pass() { printf '[PASS] %s\n' "$1"; }
warn() { printf '[CHECK] %s\n' "$1"; }
fail() { printf '[FAIL] %s\n' "$1"; }

if command -v nproc >/dev/null 2>&1; then
  cpus=$(nproc)
  if [ "$cpus" -ge 4 ]; then pass "CPU cores: $cpus"; else warn "CPU cores: $cpus (Wazuh single-node minimum is 4)"; fi
else
  warn 'Unable to determine CPU core count (nproc missing)'
fi

if [ -r /proc/meminfo ]; then
  mem_kb=$(awk '/MemTotal/ {print $2}' /proc/meminfo)
  mem_gb=$(awk -v kb="$mem_kb" 'BEGIN {printf "%.1f", kb/1024/1024}')
  if [ "$mem_kb" -ge 8388608 ]; then pass "RAM: ${mem_gb} GiB"; else warn "RAM: ${mem_gb} GiB (Wazuh single-node minimum is 8 GB)"; fi
else
  warn 'Unable to read /proc/meminfo'
fi

if command -v df >/dev/null 2>&1; then
  free_kb=$(df -Pk . | awk 'NR==2 {print $4}')
  free_gb=$(awk -v kb="$free_kb" 'BEGIN {printf "%.1f", kb/1024/1024}')
  if [ "$free_kb" -ge 52428800 ]; then pass "Available disk in current filesystem: ${free_gb} GiB"; else warn "Available disk: ${free_gb} GiB (allow at least 50 GB for the stack and data)"; fi
fi

if command -v docker >/dev/null 2>&1; then
  pass "Docker found: $(docker --version)"
else
  fail 'Docker Engine not found'
fi

if docker compose version >/dev/null 2>&1; then
  pass "Docker Compose found: $(docker compose version --short 2>/dev/null || docker compose version)"
else
  fail 'Docker Compose plugin not found (expected: docker compose)'
fi

if command -v git >/dev/null 2>&1; then pass "Git found: $(git --version)"; else fail 'Git not found'; fi

if command -v sysctl >/dev/null 2>&1; then
  map_count=$(sysctl -n vm.max_map_count 2>/dev/null || echo unknown)
  if [[ "$map_count" =~ ^[0-9]+$ ]] && [ "$map_count" -ge 262144 ]; then
    pass "vm.max_map_count=$map_count"
  else
    warn "vm.max_map_count=$map_count (Wazuh indexer requires at least 262144)"
  fi
fi

printf '\nPreflight complete. Review every [CHECK] item before deployment.\n'
