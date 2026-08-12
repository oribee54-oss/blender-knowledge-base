' Blender Knowledge Base - launcher
' Nhấp đúp file này: server chạy ngầm (không hiện cửa sổ) và tự mở trình duyệt.
' Muốn tắt server: bấm nút "Tắt" trên trang web.
Dim shell, fso, scriptDir
Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
scriptDir = fso.GetParentFolderName(WScript.ScriptFullName)
shell.CurrentDirectory = scriptDir
' 0 = ẩn cửa sổ, False = không chờ
shell.Run "pythonw.exe ""server.py"" --open", 0, False
