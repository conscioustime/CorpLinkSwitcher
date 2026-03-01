set appBundlePath to POSIX path of (path to me)
set scriptPath to appBundlePath & "Contents/Resources/corplink-toggle.sh"
set titleText to "CorpLinkSwitcher"

set optionsList to {"开启飞连", "关闭飞连"}
set picked to choose from list optionsList with prompt "请选择操作：" with title titleText default items {"开启飞连"} OK button name "执行" cancel button name "取消"

if picked is false then
	return
end if

set actionText to item 1 of picked
set actionArg to "enable"
if actionText is "关闭飞连" then
	set actionArg to "disable"
end if

set cmd to quoted form of scriptPath & " " & actionArg

try
	do shell script "test -x " & quoted form of scriptPath
	set outputText to do shell script cmd with administrator privileges
	display dialog outputText with title titleText buttons {"好"} default button "好"
on error errMsg number errNum
	display dialog "操作失败，请重试。(" & errNum & ")" with title titleText buttons {"好"} default button "好" with icon stop
end try
