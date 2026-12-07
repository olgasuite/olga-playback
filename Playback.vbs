' Abre o Playback OLGA (Playback.ps1 na mesma pasta) sem janela do PowerShell.
' /repouso (inicializacao do Windows): so o icone, projetor livre. Outro argumento = arquivo .olgashow: abre esse show.
Dim fso, pasta, extra
Set fso = CreateObject("Scripting.FileSystemObject")
pasta = fso.GetParentFolderName(WScript.ScriptFullName)
extra = ""
If WScript.Arguments.Count > 0 Then
    If LCase(WScript.Arguments(0)) = "/repouso" Then
        extra = " -Repouso"
    Else
        extra = " -Show """ & WScript.Arguments(0) & """"
    End If
End If
CreateObject("WScript.Shell").Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -STA -File """ & pasta & "\Playback.ps1""" & extra, 0, False
