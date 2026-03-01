#!/bin/bash
# 恢复 CorpLink（飞连）系统级开机自启动（取消之前 disable 脚本的效果）
# 运行后会提示输入密码（sudo）

set -e

echo "正在恢复开机自启动配置..."
sudo mv /Library/LaunchDaemons/com.volcengine.corplink.service.plist.disabled /Library/LaunchDaemons/com.volcengine.corplink.service.plist 2>/dev/null || true
sudo mv /Library/LaunchDaemons/com.volcengine.corplink.systemextension.plist.disabled /Library/LaunchDaemons/com.volcengine.corplink.systemextension.plist 2>/dev/null || true
sudo mv /Library/LaunchDaemons/com.corplink.mdm.policy.plist.disabled /Library/LaunchDaemons/com.corplink.mdm.policy.plist 2>/dev/null || true
sudo mv /Library/LaunchAgents/com.volcengine.corplink.agent.plist.disabled /Library/LaunchAgents/com.volcengine.corplink.agent.plist 2>/dev/null || true

echo "正在加载并启动 CorpLink 系统服务..."
sudo launchctl bootstrap system /Library/LaunchDaemons/com.volcengine.corplink.service.plist 2>/dev/null || true
sudo launchctl bootstrap system /Library/LaunchDaemons/com.volcengine.corplink.systemextension.plist 2>/dev/null || true
sudo launchctl bootstrap system /Library/LaunchDaemons/com.corplink.mdm.policy.plist 2>/dev/null || true
sudo launchctl bootstrap system /Library/LaunchAgents/com.volcengine.corplink.agent.plist 2>/dev/null || true

echo "完成。CorpLink 已恢复开机自启动。"
echo "若当前未生效，可重启电脑后确认。"
