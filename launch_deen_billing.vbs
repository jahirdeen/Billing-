Set fso = CreateObject("Scripting.FileSystemObject")
Set shell = CreateObject("WScript.Shell")

projectDir = fso.GetParentFolderName(WScript.ScriptFullName)
backendDir = projectDir & "\backend"

shell.CurrentDirectory = backendDir

' Check if port 5000 is listening
Set execNet = shell.Exec("cmd.exe /c netstat -ano | findstr :5000 | findstr LISTENING")
netOutput = ""
Do While Not execNet.StdOut.AtEndOfStream
    netOutput = netOutput & execNet.StdOut.ReadLine()
Loop

' Start backend server silently in background if not already listening
If InStr(netOutput, "LISTENING") = 0 Then
    shell.Run "node src/server.js", 0, False
    WScript.Sleep 2500
End If

' Launch MS Edge in dedicated native App Mode (or default browser)
edge1 = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
edge2 = "C:\Program Files\Microsoft\Edge\Application\msedge.exe"

If fso.FileExists(edge1) Then
    shell.Run Chr(34) & edge1 & Chr(34) & " --app=http://localhost:5000", 1, False
ElseIf fso.FileExists(edge2) Then
    shell.Run Chr(34) & edge2 & Chr(34) & " --app=http://localhost:5000", 1, False
Else
    shell.Run "cmd.exe /c start http://localhost:5000", 0, False
End If

Set shell = Nothing
Set fso = Nothing
