#!/bin/bash
# CorpLinkSwitcher 脚本
# 用法:
#   ./corplink-toggle.sh enable
#   ./corplink-toggle.sh disable

set -euo pipefail

ACTION="${1:-}"

DAEMONS=(
  "/Library/LaunchDaemons/com.volcengine.corplink.service.plist"
  "/Library/LaunchDaemons/com.volcengine.corplink.systemextension.plist"
  "/Library/LaunchDaemons/com.corplink.mdm.policy.plist"
)
AGENT="/Library/LaunchAgents/com.volcengine.corplink.agent.plist"

CURRENT_USER="$(stat -f%Su /dev/console 2>/dev/null || true)"
if [[ -z "${CURRENT_USER}" || "${CURRENT_USER}" == "root" ]]; then
  CURRENT_USER="${SUDO_USER:-${USER}}"
fi
CURRENT_UID="$(id -u "${CURRENT_USER}")"
CURRENT_HOME="$(dscl . -read "/Users/${CURRENT_USER}" NFSHomeDirectory 2>/dev/null | awk '{print $2}')"
if [[ -z "${CURRENT_HOME}" ]]; then
  CURRENT_HOME="/Users/${CURRENT_USER}"
fi
USER_AGENT="${CURRENT_HOME}/Library/LaunchAgents/CorpLink.plist"

run_root() {
  if [[ "$(id -u)" -eq 0 ]]; then
    "$@"
  else
    sudo "$@"
  fi
}

run_user() {
  if [[ "$(id -u)" -eq 0 ]]; then
    sudo -u "${CURRENT_USER}" "$@"
  else
    "$@"
  fi
}

open_corplink_app() {
  local app_path="/Applications/CorpLink.app"
  if [[ ! -d "${app_path}" ]]; then
    return 1
  fi

  # 常规方式优先；失败后再用 asuser 方式兜底（sudo 场景更稳定）。
  if run_user open -a "${app_path}" >/dev/null 2>&1; then
    return 0
  fi

  if [[ "$(id -u)" -eq 0 ]]; then
    launchctl asuser "${CURRENT_UID}" sudo -u "${CURRENT_USER}" open -a "${app_path}" >/dev/null 2>&1 && return 0
    launchctl asuser "${CURRENT_UID}" open -a "${app_path}" >/dev/null 2>&1 && return 0
  fi

  return 1
}

move_disable() {
  local file="$1"
  if [[ -f "${file}" ]]; then
    if [[ "${file}" == /Library/* ]]; then
      run_root mv "${file}" "${file}.disabled"
    else
      mv "${file}" "${file}.disabled"
    fi
  fi
}

move_enable() {
  local file="$1"
  if [[ -f "${file}.disabled" ]]; then
    if [[ "${file}" == /Library/* ]]; then
      run_root mv "${file}.disabled" "${file}"
    else
      mv "${file}.disabled" "${file}"
    fi
  fi
}

force_stop_corplink() {
  # 先尝试由 launchd 退出，再兜底强制杀进程，避免残留。
  run_root launchctl bootout system/com.volcengine.corplink.service 2>/dev/null || true
  run_root launchctl bootout system/com.volcengine.corplink.systemextension 2>/dev/null || true
  run_root launchctl bootout system/com.corplink.mdm.policy 2>/dev/null || true
  run_root launchctl bootout system/com.volcengine.corplink.agent 2>/dev/null || true
  launchctl bootout "gui/${CURRENT_UID}/com.volcengine.corplink.agent" 2>/dev/null || true
  launchctl bootout "gui/${CURRENT_UID}/CorpLink" 2>/dev/null || true

  run_root pkill -f "/usr/local/corplink/corplink-service" 2>/dev/null || true
  run_root pkill -f "CorpLink System Extension.app/Contents/MacOS/CorpLinkExtension" 2>/dev/null || true
  run_root pkill -f "CorplinkNe.app/Contents/MacOS/CorplinkNe" 2>/dev/null || true
  run_user pkill -f "/Applications/CorpLink.app/Contents/MacOS/CorpLink" 2>/dev/null || true
  run_user pkill -f "/Applications/CorpLink.app/Contents/Frameworks/CorpLink Helper" 2>/dev/null || true
  run_user pkill -f "CorplinkNe.app/Contents/MacOS/CorplinkNe" 2>/dev/null || true
}

disable_autostart() {
  force_stop_corplink
  local file
  for file in "${DAEMONS[@]}" "${AGENT}" "${USER_AGENT}"; do
    move_disable "${file}"
  done
}

enable_autostart() {
  force_stop_corplink
  local file
  for file in "${DAEMONS[@]}" "${AGENT}" "${USER_AGENT}"; do
    move_enable "${file}"
  done

  for file in "${DAEMONS[@]}"; do
    if [[ -f "${file}" ]]; then
      run_root launchctl bootstrap system "${file}" 2>/dev/null || true
    fi
  done

  if [[ -f "${AGENT}" ]]; then
    launchctl bootstrap "gui/${CURRENT_UID}" "${AGENT}" 2>/dev/null || run_root launchctl bootstrap "gui/${CURRENT_UID}" "${AGENT}" 2>/dev/null || true
  fi
  if [[ -f "${USER_AGENT}" ]]; then
    launchctl bootstrap "gui/${CURRENT_UID}" "${USER_AGENT}" 2>/dev/null || true
  fi

  # 等 launchd 完成加载后，再拉起可见 App。
  sleep 1
  if ! open_corplink_app; then
    echo "开启飞连失败"
    exit 1
  fi
}

case "${ACTION}" in
  enable)
    enable_autostart
    echo "开启飞连成功"
    ;;
  disable)
    disable_autostart
    echo "关闭飞连成功"
    ;;
  *)
    echo "参数错误: ${ACTION:-<空>}"
    echo "用法: $0 {enable|disable}"
    exit 1
    ;;
esac
