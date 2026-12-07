# criar_tarefa_uac.ps1 - Playback OLGA: cria (ou com -Remover apaga) a tarefa OLGA_PlaybackUAC.
# Roda pelo instalador (ja como administrador). Durante o modo sessao do Playback, o pedido de administrador (UAC)
# aparece como janela comum, sem escurecer as telas (a area de trabalho segura congelava o video no projetor):
# o Playback grava Sessao_UACPedido = sessao|normal em HKCU\Software\OLGA\Playback e roda a tarefa, que muda
# PromptOnSecureDesktop no HKLM (guarda o valor antigo em Sessao_UACAnterior e devolve no 'normal').
# O script da tarefa vai codificado dentro dela (igual ao OLGA_SessaoUAC do ModoSessao) e so aceita esses valores.
# Arquivo em ASCII puro.
param([switch]$Remover)
$TAREFA = 'OLGA_PlaybackUAC'
if ($Remover) { Unregister-ScheduledTask -TaskName $TAREFA -Confirm:$false -ErrorAction SilentlyContinue; exit 0 }

$SCRIPT = @'
$r = 'HKCU:\Software\OLGA\Playback'
$p = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
$q = (Get-ItemProperty $r -Name Sessao_UACPedido -ErrorAction SilentlyContinue).Sessao_UACPedido
$atual = (Get-ItemProperty $p -Name PromptOnSecureDesktop -ErrorAction SilentlyContinue).PromptOnSecureDesktop
if ($null -eq $atual) { $atual = 1 }
if ($q -eq 'sessao') {
    if ($atual -ne 0) {
        Set-ItemProperty $r -Name Sessao_UACAnterior -Value ([string][int]$atual)
        Set-ItemProperty $p -Name PromptOnSecureDesktop -Value 0 -Type DWord
    }
} elseif ($q -eq 'normal') {
    $a = (Get-ItemProperty $r -Name Sessao_UACAnterior -ErrorAction SilentlyContinue).Sessao_UACAnterior
    if ($a -eq '0' -or $a -eq '1') { Set-ItemProperty $p -Name PromptOnSecureDesktop -Value ([int]$a) -Type DWord }
    Remove-ItemProperty $r -Name Sessao_UACAnterior -ErrorAction SilentlyContinue
} else { exit 1 }
Set-ItemProperty $r -Name Sessao_UACFeito -Value $q
'@
$enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($SCRIPT))
$usuario = "$env:USERDOMAIN\$env:USERNAME"
$a = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -NonInteractive -ExecutionPolicy Bypass -EncodedCommand $enc"
$pr = New-ScheduledTaskPrincipal -UserId $usuario -LogonType S4U -RunLevel Highest
$st = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 1) -MultipleInstances Queue
Register-ScheduledTask -TaskName $TAREFA -Action $a -Principal $pr -Settings $st -Force | Out-Null
