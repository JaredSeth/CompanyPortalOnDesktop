powershell -ExecutionPolicy ByPass -File .\shortcutmaker.ps1 -argsXML .\appstore.xml -Action Uninstall
powershell -ExecutionPolicy ByPass -File .\shortcutmaker.ps1 -argsXML .\appstore.xml -Action Install
powershell -ExecutionPolicy ByPass -File .\refreshicons.ps1
