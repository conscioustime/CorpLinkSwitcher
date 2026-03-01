#!/bin/bash
# 禁用 CorpLink（飞连）系统级开机自启动
# 运行后会提示输入密码（sudo）

set -e

echo "正在停止 CorpLink 系统服务..."
sudo launchctl bootout system/com.volcengine.corplink.service 2>/dev/null || true
sudo launchctl bootout system/com.volcengine.corplink.systemextension 2>/dev/null || true
sudo launchctl bootout system/com.corplink.mdm.policy 2>/dev/null || true
sudo launchctl bootout system/com.volcengine.corplink.agent 2>/dev/null || true

echo "正在结束 CorplinkNe 进程..."
sudo killall CorplinkNe 2>/dev/null || true

echo "正在禁用开机自启动配置..."
sudo mv /Library/LaunchDaemons/com.volcengine.corplink.service.plist /Library/LaunchDaemons/com.volcengine.corplink.service.plist.disabled 2>/dev/null || true
sudo mv /Library/LaunchDaemons/com.volcengine.corplink.systemextension.plist /Library/LaunchDaemons/com.volcengine.corplink.systemextension.plist.disabled 2>/dev/null || true
sudo mv /Library/LaunchDaemons/com.corplink.mdm.policy.plist /Library/LaunchDaemons/com.corplink.mdm.policy.plist.disabled 2>/dev/null || true
sudo mv /Library/LaunchAgents/com.volcengine.corplink.agent.plist /Library/LaunchAgents/com.volcengine.corplink.agent.plist.disabled 2>/dev/null || true

echo "完成。CorpLink 已不再开机自启，手动打开飞连仍可正常使用。"
echo "建议重启一次电脑使设置完全生效。"
