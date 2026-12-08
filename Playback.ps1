# Playback.ps1 - Playback OLGA: projecao de imagens e videos para cerimonias (abertura, premiacao), como uma mesa de corte
# PROGRAMA PROPRIO (02/12/2026): fonte em OLGA_SOFTWARE\PLAYBACK; instalador OLGA_Playback_Setup.exe (Inno Setup,
# OlgaPlayback.iss) instala em Program Files\OLGA Playback com o ffmpeg.exe junto. Abrir: Playback.vbs (na mesma pasta).
# Se a Barra OLGA estiver instalada (C:\Scripts\BarraCliente.ps1), o icone aparece nela; sem ela, funciona sozinho.
# Etapa 1 (02/12/2026): imagens. Especificacao: ESPEC_Playback_OLGA_Etapa1.md.
# Etapa 2 (02/12/2026): VIDEO e FADE (decisoes do usuario):
#   - GO num video = entra no ar tocando. Ao terminar (padrao) = GO automatico (a PROXIMA entra sozinha);
#     por item (clique direito): fica no ultimo quadro, vai para preto, repete (loop); volume por item.
#     Fim da lista com GO automatico = fica no ultimo quadro.
#   - BLACK / CORINGA com video no ar = pausa e tira o som; ao sair, o video volta PAUSADO onde parou (PLAY).
#   - Fade GLOBAL (menu Transicao: corte, 0,5 s, 1 s, 2 s; tecla F alterna fade/corte) para GO, BLACK e
#     CORINGA (inclusive o GO automatico). O som do video acompanha o fade.
#   - Um MediaPlayer por video no ar, desenhado (VideoDrawing) na saida e no monitor NO AR ao mesmo tempo
#     (iguais por construcao). O video da PROXIMA ja fica aberto e pausado no 1o quadro (GO instantaneo).
#   - Linha de video: PLAY/PAUSE (P), INICIO do video (R), barra de tempo (clique = vai para o ponto),
#     tempo decorrido / total / restante.
#   - Formatos de video: os do Windows (Media Foundation): MP4/MOV H.264/H.265, WMV, AVI, MKV/WEBM conforme os
#     codecs instalados. Se nao abrir, o item fica vermelho ("converta para MP4 H.264"). ProRes nao abre.
#   - Miniaturas de video pela miniatura do Explorador (shell).
#   - VIDEO QUE O WINDOWS NAO ABRE (ex.: ProRes): ao importar, cada video e testado; se nao abrir, o ffmpeg
#     (C:\ffmpeg\bin, o do OLGA DCP Hub ou o PATH) converte sozinho para MP4 H.264 (NVENC, ou libx264 se falhar)
#     em %LOCALAPPDATA%\OLGA\Playback\convertidos (o original nao e tocado; mesma origem = reaproveita).
#     Enquanto converte, a linha mostra a porcentagem e o item nao vai ao ar. Se nem o ffmpeg abrir, o arquivo
#     e RECUSADO (sai da lista com aviso). Video ja na lista que falhar ao abrir tambem e convertido.
# Etapa 3 (02/12/2026): ENQUADRAMENTO por item (imagem ou video): rotacao 90/180/270, ajuste (Encaixar = inteira
#   com barras / Preencher = cobre a tela e corta / Esticar = deforma), zoom e posicao.
#   - Editor (tecla E, clique direito "Enquadramento...", duplo clique no monitor PROXIMA): previa grande na
#     proporcao da saida; arrastar = posicao; rodinha = zoom; setas = empurra (Shift = mais); +/- = zoom;
#     Enter = OK, Esc = cancelar. Nada muda no projetor ate o OK (item NO AR: o OK muda na hora, com aviso).
#     Varios itens selecionados: o OK aplica o mesmo enquadramento a todos. Janela nao modal (o GO continua).
#   - Clique direito: girar 90 a direita/esquerda, ajuste, restaurar (rapidos, sem abrir o editor).
#   - A imagem e decodificada na resolucao que o enquadramento pede (zoom/Preencher nao ficam borrados).
# Etapa 4 (02/12/2026): SHOW COMO ARQUIVO (.olgashow) e RELINK; importar PASTAS inteiras.
#   - Menu: Novo show, Abrir show (Ctrl+O), Shows recentes, Salvar show (Ctrl+S), Salvar show como, Procurar
#     arquivos que faltam. Topo mostra "nao salvo" quando ha mudancas. atual.json continua sendo a sessao
#     (salva sozinha); o .olgashow so muda no Salvar. Trocar de show pergunta se salva o atual.
#   - O .olgashow guarda o caminho completo E o relativo a pasta do show (+ tamanho do arquivo): levando a
#     pasta do show para outro PC/disco, os arquivos sao achados. A copia convertida (cache) nao vai no show.
#   - Relink: ao abrir com arquivos faltando, oferece procurar numa pasta (com subpastas), pelo nome e
#     conferindo o tamanho. Clique direito num item vermelho: "Localizar arquivo..." (os outros que estavam
#     na mesma pasta antiga sao corrigidos junto).
#   - Duplo clique num .olgashow abre o Playback com ele (associacao criada pelo instalar.ps1; -Show <arquivo>).
#   - "+ Pasta" (Ctrl+Shift+I): seletor de pastas do Windows (varias de uma vez); importa tudo, com subpastas,
#     em ordem natural (os arquivos da pasta, depois cada subpasta). Arrastar pasta tambem inclui subpastas.
# 1.1.0 (02/12/2026): painel AUDIO (VU por canal, saida de audio + mudo, formato kHz/bits, tom teste por canal,
#   retorno no fone) com os motores dos Alternadores copiados em PlaybackAudio.cs (compilado junto; funciona sem
#   os Alternadores). Item JANELA: uma janela do Windows (navegador/YouTube, PowerPoint...) AO VIVO na saida,
#   pela composicao do Windows (DWM thumbnail: sem captura, sem atraso); BLACK/CORINGA/fade e Encaixar/Preencher
#   valem; Recorte (tira barra do navegador); monitores PROXIMA e NO AR tambem ao vivo; reencontrada pelo programa
#   e titulo. A janela nao pode ficar minimizada (o GO restaura); o som sai do proprio programa.
# 1.2.0 (02/12/2026): JANELA NO PROJETOR. Tela cheia de video/apresentacao ia para a tela principal e cobria o
#   Playback. Agora a janela e levada para o projetor, maximizada ATRAS da saida (no GO, opcao por item ligada
#   por padrao, ou pelo botao): a tela cheia acontece la e o publico ve pela saida, como antes. Operar: clique no
#   monitor NO AR/PROXIMA = clique na janela (no ponto correspondente); botao TECLADO -> JANELA manda teclado e
#   passador para a janela (F12 ou clique no Playback devolve). Lista das janelas levadas em
#   HKCU\Software\OLGA\JanelasNoProjetor (Lista = hwnds): o ModoSessao nao as devolve para a tela principal.
# 1.3.0 (02/12/2026): MODO SESSAO proprio. Enquanto o Playback esta ABERTO (fora do repouso): sem suspensao e
#   sem desligar o monitor, sem protecao de tela, plano Alto desempenho, Assistente de foco (Win10), sons do
#   sistema mudos (tambem numa saida trocada no meio) e mouse preso na tela principal. Recolher devolve tudo
#   (estado anterior em HKCU\Software\OLGA\Playback, valores Sessao_*; se o programa cair, devolve ao abrir de novo).
#   Motor copiado do ModoSessao (PlaybackAudio.cs, namespace Sessao). Se o ModoSessao dos Alternadores estiver
#   rodando, o Playback nao duplica: segura o mutex Local\OLGA_Playback_Ativo e o ModoSessao liga sozinho
#   (como faz com os players); a sessao propria segura Local\OLGA_Playback_SessaoPropria. Menu: liga/desliga a
#   opcao e a trava do mouse. UAC sem escurecer as telas (o pedido de administrador vira janela comum e sem som):
#   tarefa OLGA_PlaybackUAC criada pelo instalador (criar_tarefa_uac.ps1); sem ela, a sessao avisa e segue.
# 1.3.1 (02/12/2026): a janela levada para o projetor VOLTA para onde estava (posicao, tamanho, maximizada) assim que
#   deixa de estar no ar e na PROXIMA (GO em outro item, PULAR, Recolher). BLACK/CORINGA nao tiram.
# 1.3.2 (02/12/2026): no topo, botoes SESSAO (liga/desliga o modo sessao; fica gravado) e MOUSE (solta/prende o
#   cursor sem desligar o resto; temporario: prende de novo na proxima sessao). Com o ModoSessao cuidando da
#   sessao, o MOUSE muda o TravarNaSessao dele e devolve o valor original quando o Playback recolhe.
# 1.4.0 (02/12/2026): TEMAS como no OLGA Flux (para nao ter "cara de IA"): OLGA (original), Studio Light, Midnight
#   Premiere, Cinza, Terminal, Win98 (com relevo 3D), Doremi, Index of, VS Code, Zen e Zen escuro - cores, fontes e
#   cantos de cada um (paletas copiadas do index.html do Flux). Menu > Tema; gravado em Tema. A troca redesenha a
#   janela de controle na hora (o que esta no ar nao muda). Cores de operacao (NO AR, PROXIMA, GO, BLACK) e os
#   monitores/saida (pretos) nao mudam com o tema. Texto dos botoes escolhe claro/escuro pela cor do fundo.
# 1.4.1 (02/12/2026): botoes do tema Win98 com o relevo classico (duas linhas por lado: branco/cinza claro em cima e
#   a esquerda, preto/cinza escuro embaixo e a direita; afundado quando aceso), texto sem negrito, sem realce no mouse.
# 1.5.0 (02/12/2026): IMPOE TELA ESTENDIDA. Aberto (fora do repouso) e sem a saida em janela de teste: se o Windows
#   ficar com uma tela so (Duplicar, ex.: Ctrl+Alt+B), volta para Estender (SetDisplayConfig, como o AlternarTela) em
#   ate 5 s; sem segundo monitor ligado o Windows recusa e ele tenta de novo a cada 30 s. Menu Tela de saida >
#   "Impor tela estendida enquanto aberto" (ImporEstendida, padrao ligado).
# 1.6.0 (02/12/2026): COLUNAS DE DETALHES na playlist, como o "Detalhes" das pastas que o DetalhesPastas (Alternadores)
#   padronizou: Tipo, Modificacao, Criacao, Tamanho, Duracao, Resolucao (largura x altura), Taxa de bits do video e do
#   audio, Taxa de quadros - lidos das propriedades do Windows (as mesmas do Explorador). Cabecalho acima da lista; as
#   colunas aparecem conforme a largura (saem primeiro Criacao, Modificacao, Tipo...). Janela ao vivo: tamanho dela.
# 1.6.1 (02/12/2026): icone proprio (quadrado laranja com play branco; cinza em repouso), porque o antigo (monitor
#   preto) era quase igual ao do TelaPreta e ficava ao lado dele na Barra OLGA (o usuario ligou a tela preta achando que
#   era o Playback). Na Barra OLGA o Playback passa para o comeco (ordem 6, logo depois do icone da barra).
# 1.6.2 (02/12/2026): seguranca nas janelas ao vivo: o Windows reaproveita o endereco (handle) de janelas fechadas;
#   antes de restaurar/levar/devolver/dar o teclado, confere que a janela ainda e do mesmo programa e classe e esta
#   visivel; nunca mostra janela escondida e nunca mexe em janelas das ferramentas OLGA (PowerShell). (Uma tela preta
#   do TelaPreta apareceu sozinha na 2a tela; esta era uma das portas possiveis.)
# 2.0.3 (06/12/2026): COLUNAS DE DETALHES NA HORA. As propriedades (tipo, resolucao, duracao...) vinham na mesma fila
#   das miniaturas, uma por vez e na ordem da lista: com uma sessao de 7620 fotos da rede, a pasta importada depois
#   esperava 10+ min no fim da fila. Agora: fila propria para as propriedades (~13 ms cada), e as duas filas tem
#   prioridade (FilaPrio): o que acabou de ser importado/aberto e as linhas visiveis ao rolar vao para a frente.
# 2.0.2 (04/12/2026): LEGENDA .SRT: o video carrega sozinho <video>.srt (ou <video>.<idioma>.srt, pt antes) da mesma pasta;
#   codificacao detectada (UTF-8 se valido, senao Windows-1252, comum nas legendas BR). Sai na saida e no NO AR (o mpv
#   desenha junto com o video). DIAGNOSTICO: com video tocando no ar, a cada 5 s os numeros do mpv (quadros perdidos /
#   fora do tempo / atrasados, fps do video e da tela, jitter, hwdec) vao para %APPDATA%\OLGA\Playbackideo.log (2 MB).
# 2.0.1 (04/12/2026): ZOOM DIGITADO no editor de enquadramento: campo "Zoom: [ 100 ] %" (Enter ou sair do campo aplica,
#   aceita decimal 87,5; limites 10 a 400; Esc desfaz; setas cima/baixo = 1%, Shift = 10%). Com o campo em foco as
#   teclas sao dele (Enter nao fecha o editor; setas nao empurram a imagem); clicar na previa aplica e devolve as teclas.
# 2.0.0 (04/12/2026): TOCADOR DE VERDADE (libmpv). O MediaPlayer do WPF redesenhava no ritmo dele (cadencia irregular,
#   24p 'tremia'), escalava simples e podia errar a cor. Agora cada video toca num mpv (libmpv-2.dll na pasta do
#   programa) com janela propria do tamanho da saida, no projetor ATRAS da saida: cadencia casada com a tela
#   (video-sync=display-resample), escala de qualidade (profile high-quality), cor BT.709/601 e niveis certos,
#   decodificacao pela placa (d3d11va). O mpv faz rotacao/ajuste/zoom/posicao do item (mesma conta do Palco, conferida
#   por render). A saida e o NO AR mostram essa janela pela miniatura do DWM (Vitrine inteira) com opacidade = fade;
#   cada video tem a sua miniatura, entao o fade cruza dois videos. Fora do ar (repouso, sem projetor, janela de teste)
#   as janelas dos videos ficam fora de todas as telas. ProRes e outros formatos tocam direto: acabou a conversao
#   (copias convertidas antigas sao ignoradas; o original toca). O editor de enquadramento usa um quadro do video
#   tirado pelo ffmpeg. Fade das miniaturas agora por tempo, a cada quadro da tela (antes passos de 30 ms).
# 1.7.0 (03/12/2026): FUNDO PRETO NO PROJETOR. Com a sessao propria ligada, o papel de parede das telas que nao sao a
#   principal vira preto (com uma tela so, Duplicar, em todas): se o Playback fechar, o projetor nao mostra a area de
#   trabalho. Original por monitor em HKCU\Software\OLGA\Playback\Fundo, devolvido ao recolher (ou ao abrir, se caiu).
#   Menu Modo sessao > 'Fundo preto no projetor' (FundoPreto, padrao ligado). Mesma imagem do ModoSessao.
# Janela de SAIDA: sem borda, tela inteira na primeira tela que nao e a principal (ou a escolhida no menu),
# sempre na frente, fora do Alt+Tab, NUNCA recebe foco (WS_EX_NOACTIVATE), sem ponteiro. Sem segunda tela
# (projetor desligado, Duplicar): a saida some, o controle avisa "SEM SEGUNDA TELA" e o estado continua;
# a tela voltando, a saida volta com o mesmo conteudo. "Saida em janela (teste)" para ensaiar no notebook.
# Janela de CONTROLE: monitores PROXIMA (verde) e NO AR (vermelho, = o que o publico ve, desenhado pelo
# proprio programa, sem atraso), BLACK e CORINGA (liga/desliga), linha do video, VOLTAR / GO / PULAR, playlist.
# GO = a proxima vai ao ar e desliga BLACK e CORINGA. Pular/Voltar/duplo clique so mexem na PROXIMA.
# Tecla segurada nao repete GO/BLACK/CORINGA/PLAY; dois GO em menos de 300 ms contam um.
# Atalhos (janela de controle com foco): Espaco = GO; Direita/Baixo/PageDown = PULAR; Esquerda/Cima/PageUp =
# VOLTAR; B ou . = BLACK; C = CORINGA; P = PLAY/PAUSE do video; R = video do inicio; F = fade/corte;
# Home = proxima no inicio; Delete = remover (foco na lista); Ctrl+I = importar. Esc nao faz nada (de proposito).
# Palco: o mesmo componente desenha a saida e os dois monitores. Fit com correcao da orientacao EXIF (fotos
# de celular); os campos rotacao/ajuste/zoom/posicao ja sao aplicados (editor na etapa 3).
# Playlist salva sozinha em %APPDATA%\OLGA\Playback\atual.json (1 s depois da mudanca, .tmp + troca).
# Ao abrir, nada vai ao ar sozinho. Configuracoes em HKCU\Software\OLGA\Playback.
# WPF montado em codigo (sem XAML); bandeja WinForms; processo per-monitor DPI aware.
# Uma instancia so: abrir de novo so traz o controle para a frente.
# Fechar no X esconde o controle na bandeja (a saida continua).
# REPOUSO: com -Repouso (atalho de inicializacao do instalar.ps1) abre so o icone, sem saida no projetor
# (nao cobre o player). Clique no icone (bandeja ou Barra OLGA) = abre o controle e a saida. Menu
# "Recolher (libera o projetor)" volta ao repouso (apaga a saida, para o video, a playlist fica). Sem "Sair"
# (como os alternadores): remover pelos "..." da Barra OLGA.
# Arquivo em ASCII puro.
param([switch]$Repouso, [string]$Show)

# ---------- uma instancia so ----------
$mutex = New-Object System.Threading.Mutex($false, 'Local\OLGA_Playback')
try { $temMutex = $mutex.WaitOne(0) } catch [System.Threading.AbandonedMutexException] { $temMutex = $true }
if (-not $temMutex) {
    if ($Repouso) { exit }
    # duplo clique num .olgashow com o Playback ja aberto: deixa o caminho para a instancia aberta
    if ($Show) { try { New-Item -Path 'HKCU:\Software\OLGA\Playback' -Force -ErrorAction SilentlyContinue | Out-Null; Set-ItemProperty 'HKCU:\Software\OLGA\Playback' -Name AbrirShow -Value $Show } catch { } }
    # ja aberto: pede para mostrar o controle (e deixa a outra instancia vir para a frente)
    try {
        Add-Type -Namespace OlgaPbSeg -Name Fg -MemberDefinition '[DllImport("user32.dll")] public static extern bool AllowSetForegroundWindow(int pid);'
        [void][OlgaPbSeg.Fg]::AllowSetForegroundWindow(-1)
    } catch { }
    try { $ev = [System.Threading.EventWaitHandle]::OpenExisting('Local\OLGA_Playback_Mostrar'); [void]$ev.Set(); $ev.Dispose() } catch { }
    exit
}

$PASTA_DADOS = Join-Path $env:APPDATA 'OLGA\Playback'
function Write-ErroLog([string]$t) {
    try { New-Item -ItemType Directory -Force $PASTA_DADOS | Out-Null; Add-Content -Path (Join-Path $PASTA_DADOS 'erro.log') -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + ' ' + $t) } catch { }
}

$nomes = 'System.Speech', 'System.Core', 'WindowsBase', 'PresentationCore', 'PresentationFramework', 'System.Xaml', 'System.Windows.Forms', 'System.Drawing', 'System.Web.Extensions'
$refs = @()
foreach ($n in $nomes) {
    Add-Type -AssemblyName $n
    $a = [AppDomain]::CurrentDomain.GetAssemblies() | Where-Object { $_.GetName().Name -eq $n } | Select-Object -First 1
    $refs += $a.Location
}

$cs = @'
using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Media.Animation;
using System.Windows.Media.Imaging;
using System.Windows.Threading;
using Microsoft.Win32;
using WF = System.Windows.Forms;
using SD = System.Drawing;

namespace OlgaPlayback {

public class Tela { public string Dev; public bool Principal; public int X, Y, W, H, Num; }

public static class Nativo {
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct MONITORINFOEX { public int cbSize; public RECT rcMonitor; public RECT rcWork; public uint dwFlags;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string szDevice; }
    public delegate bool MonProc(IntPtr hMon, IntPtr hdc, ref RECT r, IntPtr l);
    [DllImport("user32.dll")] public static extern bool EnumDisplayMonitors(IntPtr hdc, IntPtr clip, MonProc p, IntPtr l);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern bool GetMonitorInfo(IntPtr h, ref MONITORINFOEX mi);
    [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr h, int i);
    [DllImport("user32.dll")] public static extern int SetWindowLong(IntPtr h, int i, int v);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int hh, uint f);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
    [DllImport("user32.dll")] public static extern bool DestroyIcon(IntPtr h);
    [DllImport("user32.dll")] static extern bool SetProcessDpiAwarenessContext(IntPtr v);
    [DllImport("shcore.dll")] static extern int SetProcessDpiAwareness(int v);
    [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
    [DllImport("shlwapi.dll", CharSet = CharSet.Unicode)] public static extern int StrCmpLogicalW(string a, string b);
    [DllImport("user32.dll")] static extern int SetDisplayConfig(uint numPaths, IntPtr paths, uint numModes, IntPtr modes, uint flags);
    // Estender (SDC_APPLY | SDC_TOPOLOGY_EXTEND), o mesmo do AlternarTela; 0 = deu certo
    public static int Estender() { try { return SetDisplayConfig(0, IntPtr.Zero, 0, IntPtr.Zero, 0x80 | 0x4); } catch { return -1; } }

    // per-monitor: a saida no projetor nao e esticada pelo Windows quando as escalas das telas sao diferentes
    public static void Dpi() {
        try { AppContext.SetSwitch("Switch.System.Windows.DoNotScaleForDpiChanges", false); } catch { }
        try { AppContext.SetSwitch("Switch.System.Windows.DoNotUsePresentationDpiCapabilityTier2OrGreater", false); } catch { }
        try { if (SetProcessDpiAwarenessContext(new IntPtr(-4))) return; } catch { }
        try { if (SetProcessDpiAwareness(2) == 0) return; } catch { }
        try { SetProcessDPIAware(); } catch { }
    }

    // monitores lidos AO VIVO (Screen.AllScreens fica em cache)
    public static List<Tela> Telas() {
        var res = new List<Tela>();
        EnumDisplayMonitors(IntPtr.Zero, IntPtr.Zero, delegate (IntPtr h, IntPtr dc, ref RECT rr, IntPtr l) {
            var mi = new MONITORINFOEX(); mi.cbSize = Marshal.SizeOf(mi);
            if (GetMonitorInfo(h, ref mi)) {
                var t = new Tela(); t.Dev = mi.szDevice; t.Principal = (mi.dwFlags & 1) != 0;
                t.X = mi.rcMonitor.L; t.Y = mi.rcMonitor.T; t.W = mi.rcMonitor.R - mi.rcMonitor.L; t.H = mi.rcMonitor.B - mi.rcMonitor.T;
                t.Num = res.Count + 1;
                res.Add(t);
            }
            return true;
        }, IntPtr.Zero);
        return res;
    }

    public static int Natural(string a, string b) { return StrCmpLogicalW(a ?? "", b ?? ""); }
}

// miniatura do Explorador (videos)
[StructLayout(LayoutKind.Sequential)] public struct TAMANHO { public int cx; public int cy; }
[ComImport, Guid("bcc18b79-ba16-442f-80c4-8a59c30c463b"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IShellItemImageFactory { [PreserveSig] int GetImage(TAMANHO size, int flags, out IntPtr phbm); }

public static class Shell {
    [DllImport("shell32.dll", CharSet = CharSet.Unicode, PreserveSig = false)]
    static extern void SHCreateItemFromParsingName([MarshalAs(UnmanagedType.LPWStr)] string path, IntPtr pbc,
        [MarshalAs(UnmanagedType.LPStruct)] Guid riid, [MarshalAs(UnmanagedType.Interface)] out IShellItemImageFactory ppv);
    [DllImport("gdi32.dll")] static extern bool DeleteObject(IntPtr h);
    public static void ApagarObjeto(IntPtr h) { DeleteObject(h); }
    public static BitmapSource Miniatura(string arq, int w, int h) {
        IShellItemImageFactory f = null; IntPtr hb = IntPtr.Zero;
        try {
            SHCreateItemFromParsingName(arq, IntPtr.Zero, typeof(IShellItemImageFactory).GUID, out f);
            var s = new TAMANHO(); s.cx = w; s.cy = h;
            if (f.GetImage(s, 0, out hb) != 0 || hb == IntPtr.Zero) return null;
            var bs = Imaging.CreateBitmapSourceFromHBitmap(hb, IntPtr.Zero, Int32Rect.Empty, BitmapSizeOptions.FromEmptyOptions());
            bs.Freeze();
            return bs;
        } catch { return null; }
        finally { if (hb != IntPtr.Zero) DeleteObject(hb); if (f != null) { try { Marshal.ReleaseComObject(f); } catch { } } }
    }
}

[ComImport, Guid("43826d1e-e718-42ee-bc55-a1e261c37bfe"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IShellItemPb {
    void BindToHandler(IntPtr pbc, ref Guid bhid, ref Guid riid, out IntPtr ppv);
    void GetParent(out IShellItemPb si);
    void GetDisplayName(uint sigdn, [MarshalAs(UnmanagedType.LPWStr)] out string name);
    void GetAttributes(uint m, out uint a);
    void Compare(IShellItemPb si, uint hint, out int order);
}
[ComImport, Guid("b63ea76d-1f85-456f-a19c-48159efa858b"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IShellItemArrayPb {
    void BindToHandler(IntPtr pbc, ref Guid bhid, ref Guid riid, out IntPtr ppv);
    void GetPropertyStore(int f, ref Guid riid, out IntPtr ppv);
    void GetPropertyDescriptionList(IntPtr k, ref Guid riid, out IntPtr ppv);
    void GetAttributes(int f, uint m, out uint a);
    void GetCount(out uint n);
    void GetItemAt(uint i, out IShellItemPb si);
    void EnumItems(out IntPtr e);
}
[ComImport, Guid("d57c7288-d4ad-4768-be02-9d969532d960"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IFileOpenDialogPb {
    [PreserveSig] int Show(IntPtr parent);
    void SetFileTypes(uint c, IntPtr f); void SetFileTypeIndex(uint i); void GetFileTypeIndex(out uint i);
    void Advise(IntPtr p, out uint c); void Unadvise(uint c);
    void SetOptions(uint fos); void GetOptions(out uint fos);
    void SetDefaultFolder(IShellItemPb si); void SetFolder(IShellItemPb si);
    void GetFolder(out IShellItemPb si); void GetCurrentSelection(out IShellItemPb si);
    void SetFileName([MarshalAs(UnmanagedType.LPWStr)] string n); void GetFileName(out IntPtr n);
    void SetTitle([MarshalAs(UnmanagedType.LPWStr)] string t); void SetOkButtonLabel([MarshalAs(UnmanagedType.LPWStr)] string t);
    void SetFileNameLabel([MarshalAs(UnmanagedType.LPWStr)] string t);
    void GetResult(out IShellItemPb si); void AddPlace(IShellItemPb si, int fdap);
    void SetDefaultExtension([MarshalAs(UnmanagedType.LPWStr)] string e); void Close(int hr);
    void SetClientGuid(ref Guid g); void ClearClientData(); void SetFilter(IntPtr f);
    void GetResults(out IShellItemArrayPb a); void GetSelectedItems(out IShellItemArrayPb a);
}
[ComImport, Guid("DC1C5A9C-E88A-4dde-A5A1-60F82A20AEF7")] public class FileOpenDialogPbCo { }

public static class Pastas {
    [DllImport("shell32.dll", CharSet = CharSet.Unicode, PreserveSig = false)]
    static extern void SHCreateItemFromParsingName([MarshalAs(UnmanagedType.LPWStr)] string path, IntPtr pbc,
        [MarshalAs(UnmanagedType.LPStruct)] Guid riid, [MarshalAs(UnmanagedType.Interface)] out IShellItemPb ppv);
    // seletor de pastas do Windows (o mesmo do Explorador); null = cancelou
    public static string[] Escolher(IntPtr dono, string titulo, string inicial, bool varias) {
        var dlg = (IFileOpenDialogPb)new FileOpenDialogPbCo();
        try {
            uint op; dlg.GetOptions(out op);
            op |= 0x20 | 0x40 | 0x800;          // PICKFOLDERS | FORCEFILESYSTEM | PATHMUSTEXIST
            if (varias) op |= 0x200;            // ALLOWMULTISELECT
            dlg.SetOptions(op);
            dlg.SetTitle(titulo);
            if (!string.IsNullOrEmpty(inicial) && Directory.Exists(inicial)) {
                try { IShellItemPb si; SHCreateItemFromParsingName(inicial, IntPtr.Zero, typeof(IShellItemPb).GUID, out si); dlg.SetFolder(si); } catch { }
            }
            if (dlg.Show(dono) != 0) return null;
            IShellItemArrayPb arr; dlg.GetResults(out arr);
            uint n; arr.GetCount(out n);
            var res = new List<string>();
            for (uint i = 0; i < n; i++) { IShellItemPb si; arr.GetItemAt(i, out si); string p; si.GetDisplayName(0x80058000, out p); if (!string.IsNullOrEmpty(p)) res.Add(p); }
            return res.ToArray();
        } catch { return null; }
        finally { try { Marshal.ReleaseComObject(dlg); } catch { } }
    }
}

// propriedades do arquivo pelo sistema de propriedades do Windows (as mesmas colunas do Explorador)
public class Meta {
    public string Tipo = ""; public long Tamanho = -1; public DateTime Mod = DateTime.MinValue, Cri = DateTime.MinValue;
    public TimeSpan Dur = TimeSpan.Zero; public int W, H; public double Fps; public long VBits, ABits;
}
[StructLayout(LayoutKind.Sequential)] public struct PKEYPb { public Guid fmtid; public uint pid; public PKEYPb(string g, uint p) { fmtid = new Guid(g); pid = p; } }
[StructLayout(LayoutKind.Explicit, Size = 24)] public struct PROPVARPb { [FieldOffset(0)] public ushort vt; [FieldOffset(8)] public long l; [FieldOffset(8)] public IntPtr p; }
[ComImport, Guid("886d8eeb-8cf2-4446-8d02-cdba1dbdcf99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IPropStorePb {
    [PreserveSig] int GetCount(out uint n); [PreserveSig] int GetAt(uint i, out PKEYPb k);
    [PreserveSig] int GetValue(ref PKEYPb k, out PROPVARPb v);
}
public static class Propriedades {
    [DllImport("shell32.dll", CharSet = CharSet.Unicode)]
    static extern int SHGetPropertyStoreFromParsingName(string path, IntPtr pbc, int flags, ref Guid iid, [MarshalAs(UnmanagedType.Interface)] out IPropStorePb ps);
    [DllImport("ole32.dll")] static extern int PropVariantClear(ref PROPVARPb v);
    const string BASE = "B725F130-47EF-101A-A5F1-02608C9EEBAC", MID = "64440490-4C8B-11D1-8B70-080036B11A03", VID = "64440491-4C8B-11D1-8B70-080036B11A03", IMG = "6444048F-4C8B-11D1-8B70-080036B11A03";
    static object Ler(IPropStorePb ps, string g, uint pid) {
        var k = new PKEYPb(g, pid); PROPVARPb v;
        if (ps.GetValue(ref k, out v) != 0) return null;
        try {
            switch (v.vt) {
                case 2: return (long)(short)v.l; case 3: case 22: return (long)(int)v.l; case 18: return (long)(ushort)v.l;
                case 19: case 23: return (long)(uint)v.l; case 20: case 21: return v.l;
                case 5: return BitConverter.Int64BitsToDouble(v.l);
                case 64: return DateTime.FromFileTime(v.l);
                case 31: return Marshal.PtrToStringUni(v.p);
                default: return null;
            }
        } finally { PropVariantClear(ref v); }
    }
    static long L(object o) { return o is long ? (long)o : 0; }
    public static Meta Arquivo(string arq) {
        var m = new Meta();
        try { var fi = new FileInfo(arq); m.Tamanho = fi.Length; m.Mod = fi.LastWriteTime; m.Cri = fi.CreationTime; } catch { }
        IPropStorePb ps = null;
        try {
            Guid iid = typeof(IPropStorePb).GUID;
            if (SHGetPropertyStoreFromParsingName(arq, IntPtr.Zero, 0, ref iid, out ps) != 0 || ps == null) return m;
            m.Tipo = Ler(ps, BASE, 4) as string ?? "";
            long d = L(Ler(ps, MID, 3)); if (d > 0) m.Dur = TimeSpan.FromTicks(d);
            m.W = (int)L(Ler(ps, VID, 3)); m.H = (int)L(Ler(ps, VID, 4));
            if (m.W <= 0 || m.H <= 0) { m.W = (int)L(Ler(ps, IMG, 3)); m.H = (int)L(Ler(ps, IMG, 4)); }
            long fr = L(Ler(ps, VID, 6)); if (fr > 0) m.Fps = fr / 1000.0;
            m.VBits = L(Ler(ps, VID, 8)); m.ABits = L(Ler(ps, MID, 4));
        } catch { }
        finally { if (ps != null) { try { Marshal.ReleaseComObject(ps); } catch { } } }
        return m;
    }
}

// papel de parede por monitor (IDesktopWallpaper): com a sessao propria ligada (opcao FundoPreto, padrao 1) toda
// tela que nao e a principal fica com fundo preto, para o papel de parede nao aparecer no projetor se o Playback
// fechar; com uma tela so (Duplicar) fica preto em todas. Original por monitor em HKCU\Software\OLGA\Playback\Fundo
// (nome = id do monitor). Mesma imagem preta do ModoSessao (%LOCALAPPDATA%\OLGA\fundo_preto.png).
public static class FundoPreto {
    [StructLayout(LayoutKind.Sequential)] struct RECT { public int L, T, R, B; }
    [ComImport, Guid("B92B56A9-8B55-4E14-9A89-0199BBB6F93B"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IDesktopWallpaper {
        void SetWallpaper([MarshalAs(UnmanagedType.LPWStr)] string m, [MarshalAs(UnmanagedType.LPWStr)] string w);
        [return: MarshalAs(UnmanagedType.LPWStr)] string GetWallpaper([MarshalAs(UnmanagedType.LPWStr)] string m);
        [return: MarshalAs(UnmanagedType.LPWStr)] string GetMonitorDevicePathAt(uint i);
        uint GetMonitorDevicePathCount();
        RECT GetMonitorRECT([MarshalAs(UnmanagedType.LPWStr)] string m);
    }
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    struct DISPLAY_DEVICE {
        public int cb;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string DeviceName;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string DeviceString;
        public int StateFlags;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string DeviceID;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string DeviceKey;
    }
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern bool EnumDisplayDevices(string dev, uint i, ref DISPLAY_DEVICE dd, uint flags);
    const string K = @"Software\OLGA\Playback\Fundo";
    static readonly string Preto = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), @"OLGA\fundo_preto.png");

    static IDesktopWallpaper Novo() { return (IDesktopWallpaper)Activator.CreateInstance(Type.GetTypeFromCLSID(new Guid("C2CF3110-460E-4fc1-B9D0-8A1C0C9CC4BD"))); }

    static Dictionary<string, string> NomesTelas() {
        var r = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        var a = new DISPLAY_DEVICE(); a.cb = Marshal.SizeOf(a);
        for (uint i = 0; EnumDisplayDevices(null, i, ref a, 0); i++) {
            var m = new DISPLAY_DEVICE(); m.cb = Marshal.SizeOf(m);
            for (uint j = 0; EnumDisplayDevices(a.DeviceName, j, ref m, 1); j++) {
                if (!string.IsNullOrEmpty(m.DeviceID)) r[m.DeviceID] = a.DeviceName;
                m = new DISPLAY_DEVICE(); m.cb = Marshal.SizeOf(m);
            }
            a = new DISPLAY_DEVICE(); a.cb = Marshal.SizeOf(a);
        }
        return r;
    }

    static string ImagemPreta() {
        if (!File.Exists(Preto)) {
            Directory.CreateDirectory(Path.GetDirectoryName(Preto));
            using (var b = new SD.Bitmap(3840, 2160)) {
                using (var g = SD.Graphics.FromImage(b)) g.Clear(SD.Color.Black);
                b.Save(Preto, SD.Imaging.ImageFormat.Png);
            }
        }
        return Preto;
    }

    // querer = sessao propria ligada e opcao marcada; false devolve tudo o que foi guardado
    public static void Sincronizar(bool querer) {
        try {
            var w = Novo();
            var nomes = NomesTelas();
            string principal = null; int areas = 0;
            foreach (var t in Nativo.Telas()) { areas++; if (t.Principal) principal = t.Dev; }
            var ids = new List<string>(); var pretos = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            uint n = w.GetMonitorDevicePathCount();
            for (uint i = 0; i < n; i++) {
                string id; try { id = w.GetMonitorDevicePathAt(i); } catch { continue; }
                if (string.IsNullOrEmpty(id)) continue;
                ids.Add(id);
                if (!querer) continue;
                if (areas <= 1) { pretos.Add(id); continue; }
                bool ativo; try { RECT r = w.GetMonitorRECT(id); ativo = r.R > r.L && r.B > r.T; } catch { ativo = false; }
                string dev; nomes.TryGetValue(id, out dev);
                if (ativo && dev != principal) pretos.Add(id);
            }
            using (var k = Registry.CurrentUser.CreateSubKey(K)) {
                var guard = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
                foreach (var nm in k.GetValueNames()) guard[nm] = (k.GetValue(nm) ?? "").ToString();
                foreach (var id in pretos) {
                    if (guard.ContainsKey(id)) continue;
                    string preto = ImagemPreta();
                    string atual; try { atual = w.GetWallpaper(id) ?? ""; } catch { continue; }
                    if (string.Equals(atual, preto, StringComparison.OrdinalIgnoreCase)) continue;   // ja preto (ModoSessao)
                    if (atual != "" && !File.Exists(atual)) {
                        // imagem original apagada: guarda a copia que o Windows mantem, para ter o que devolver
                        string tw = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), @"Microsoft\Windows\Themes\TranscodedWallpaper");
                        if (File.Exists(tw)) { string c = Path.Combine(Path.GetDirectoryName(Preto), "Playback_fundo_" + guard.Count + ".jpg"); File.Copy(tw, c, true); atual = c; }
                    }
                    k.SetValue(id, atual);
                    try { w.SetWallpaper(id, preto); } catch { k.DeleteValue(id, false); }
                }
                foreach (var kv in guard) {
                    if (pretos.Contains(kv.Key)) continue;
                    if (querer && !ids.Contains(kv.Key)) continue;   // projetor desconectado: devolve depois
                    try { w.SetWallpaper(kv.Key, kv.Value); } catch { }
                    k.DeleteValue(kv.Key, false);
                }
            }
        } catch { }
    }
}

public static class Reg {
    const string K = @"Software\OLGA\Playback";
    public static string S(string n, string d) {
        try { using (var k = Registry.CurrentUser.OpenSubKey(K)) { if (k == null) return d; object v = k.GetValue(n); return v == null ? d : v.ToString(); } }
        catch { return d; }
    }
    public static int I(string n, int d) { int r; string s = S(n, null); return s != null && int.TryParse(s, out r) ? r : d; }
    public static void Set(string n, string v) { try { using (var k = Registry.CurrentUser.CreateSubKey(K)) k.SetValue(n, v ?? "", RegistryValueKind.String); } catch { } }
    public static void Set(string n, int v) { try { using (var k = Registry.CurrentUser.CreateSubKey(K)) k.SetValue(n, v, RegistryValueKind.DWord); } catch { } }
}

static class J {
    public static string S(Dictionary<string, object> d, string k, string def) { object v; return d.TryGetValue(k, out v) && v != null ? v.ToString() : def; }
    public static double D(Dictionary<string, object> d, string k, double def) {
        object v; if (d.TryGetValue(k, out v) && v != null) { try { return Convert.ToDouble(v, CultureInfo.InvariantCulture); } catch { } } return def;
    }
    public static int I(Dictionary<string, object> d, string k, int def) {
        object v; if (d.TryGetValue(k, out v) && v != null) { try { return Convert.ToInt32(v, CultureInfo.InvariantCulture); } catch { } } return def;
    }
    public static bool B(Dictionary<string, object> d, string k, bool def) {
        object v; if (d.TryGetValue(k, out v) && v != null) { try { return Convert.ToBoolean(v, CultureInfo.InvariantCulture); } catch { } } return def;
    }
}

// tema da janela de controle (paletas do OLGA Flux; contraste revisto igual ao Flux em 07/12/2026)
public class Tema {
    public string Id, Nome, Bg, Barra, Painel, Btn, BtnSobre, Borda, Borda2, Lista, Acento, Texto, TextoDim, Mudo, Fonte, FonteMono;
    public double Raio; public bool Claro, Bisel;
    static Tema T(string id, string nome, string bg, string barra, string painel, string btn, string btnSobre, string borda, string borda2, string lista,
        string acento, string texto, string dim, string mudo, string fonte, string mono, double raio, bool claro, bool bisel) {
        var x = new Tema(); x.Id = id; x.Nome = nome; x.Bg = bg; x.Barra = barra; x.Painel = painel; x.Btn = btn; x.BtnSobre = btnSobre; x.Borda = borda; x.Borda2 = borda2;
        x.Lista = lista; x.Acento = acento; x.Texto = texto; x.TextoDim = dim; x.Mudo = mudo; x.Fonte = fonte; x.FonteMono = mono; x.Raio = raio; x.Claro = claro; x.Bisel = bisel;
        return x;
    }
    public static readonly Tema[] Todos = {
        T("olga", "OLGA (original)", "#1B1B1B", "#262626", "#202020", "#3A3A3A", "#4C4C4C", "#333333", "#555555", "#141414", "#4FA3FF", "#DDDDDD", "#BBBBBB", "#9A9A9A", "Segoe UI", "Consolas", 5, false, false),
        T("light", "Studio Light", "#F8FAFC", "#FFFFFF", "#F1F5F9", "#F1F5F9", "#E2E8F0", "#E2E8F0", "#CBD5E1", "#FFFFFF", "#2563EB", "#1E293B", "#334155", "#56657A", "Inter, Segoe UI", "Consolas", 6, true, false),
        T("dark", "Midnight Premiere", "#121212", "#1E1E1E", "#1E1E1E", "#2C2C2C", "#3A3A3A", "#333333", "#444444", "#161616", "#D4AF37", "#E0E0E0", "#BDBDBD", "#A0A0A0", "Inter, Segoe UI", "Consolas", 6, false, false),
        T("gray", "Cinza", "#FFFFFF", "#F4F4F4", "#E9E9E9", "#E9E9E9", "#DCDCDC", "#B8B8B8", "#8F8F8F", "#FFFFFF", "#333333", "#111111", "#444444", "#5E5E5E", "Inter, Segoe UI", "Menlo, Consolas", 4, true, false),
        T("terminal", "Terminal", "#000000", "#0C0C0C", "#0C0C0C", "#0F1F12", "#16301B", "#145C25", "#1F8A38", "#000000", "#9DFFB4", "#39FF6A", "#2FD457", "#25B347", "Courier New", "Courier New", 0, false, false),
        T("win98", "Win98", "#C0C0C0", "#D4D0C8", "#D4D0C8", "#D4D0C8", "#DFDFDF", "#808080", "#606060", "#FFFFFF", "#000080", "#000000", "#222222", "#333333", "Tahoma, MS Sans Serif", "Tahoma, MS Sans Serif", 0, true, true),
        T("doremi", "Doremi", "#1B232B", "#2A3744", "#2A3744", "#334250", "#3D4D5C", "#45535F", "#566472", "#18202A", "#6FB2E6", "#D6DDE4", "#B4BFC9", "#A3AFBA", "Tahoma, Segoe UI", "Courier New", 3, false, false),
        T("indexof", "Index of", "#FFFFFF", "#FFFFFF", "#FFFFFF", "#FFFFFF", "#F0F0F0", "#C0C0C0", "#808080", "#FFFFFF", "#0000EE", "#000000", "#222222", "#555555", "Times New Roman", "Times New Roman", 0, true, false),
        T("vscode", "VS Code", "#1E1E1E", "#323233", "#252526", "#333333", "#3C3C3C", "#3C3C3C", "#5A5A5A", "#252526", "#4DAAFC", "#D4D4D4", "#BBBBBB", "#A0A0A0", "Segoe UI", "Consolas", 2, false, false),
        T("zen", "Zen", "#F2F0E3", "#F7F5EA", "#EAE7D8", "#E3DFCD", "#D9D5C2", "#D1CFC0", "#A9A695", "#F7F5EA", "#A82C12", "#2E2E2E", "#55534A", "#625F53", "Inter, Segoe UI", "Consolas", 8, true, false),
        T("zen-dark", "Zen escuro", "#1F1F1F", "#262624", "#262624", "#343431", "#3B3B37", "#3C3B34", "#56544A", "#1B1B19", "#F76F53", "#D1CFC0", "#AAA79A", "#A6A396", "Inter, Segoe UI", "Consolas", 8, false, false)
    };
    public static Tema Achar(string id) { foreach (var x in Todos) if (x.Id == id) return x; return Todos[0]; }
}

public static class Ui {
    public static SolidColorBrush Cor(string hex) { var b = new SolidColorBrush((Color)ColorConverter.ConvertFromString(hex)); b.Freeze(); return b; }
    // cores de operacao (iguais em todos os temas; Verde/Amarelo/Azul escurecem nos temas claros para dar leitura)
    public static readonly SolidColorBrush Vermelho = Cor("#E53935");
    public static SolidColorBrush Verde = Cor("#2EB84B"), Amarelo = Cor("#FFC83D"), Azul = Cor("#4FA3FF");
    // do tema
    public static Tema T = Tema.Todos[0];
    public static SolidColorBrush Cinza = Cor("#9A9A9A"), Texto = Cor("#DDDDDD"), TextoForte = Cor("#FFFFFF"), Fundo = Cor("#1B1B1B"), Barra = Cor("#262626"),
        Painel = Cor("#202020"), Btn = Cor("#3A3A3A"), BtnSobre = Cor("#4C4C4C"), Borda = Cor("#333333"), Borda2 = Cor("#555555"), Lista = Cor("#141414"), Acento = Cor("#4FA3FF");
    public static FontFamily Fonte = new FontFamily("Segoe UI"), FonteMono = new FontFamily("Consolas");
    public static double Raio = 5; public static bool Bisel;
    public static void Aplicar(Tema t) {
        T = t;
        Fundo = Cor(t.Bg); Barra = Cor(t.Barra); Painel = Cor(t.Painel); Btn = Cor(t.Btn); BtnSobre = Cor(t.BtnSobre);
        Borda = Cor(t.Borda); Borda2 = Cor(t.Borda2); Lista = Cor(t.Lista); Acento = Cor(t.Acento);
        Texto = Cor(t.Texto); Cinza = Cor(t.Mudo); TextoForte = t.Claro ? Cor(t.Texto) : Cor(t.Id == "terminal" ? t.Texto : "#FFFFFF");   // terminal: tudo no verde do fosforo
        Fonte = new FontFamily(t.Fonte); FonteMono = new FontFamily(t.FonteMono); Raio = t.Raio; Bisel = t.Bisel;
        Verde = t.Claro ? Cor("#1B7A34") : Cor("#2EB84B");
        Amarelo = t.Claro ? Cor("#9A6200") : Cor("#FFC83D");
        Azul = t.Claro ? Cor(t.Acento) : Cor(t.Id == "olga" ? "#4FA3FF" : t.Acento);
    }
    // texto que se le sobre esse fundo (claro ou escuro)
    public static Brush TextoSobre(Brush fundo) {
        var s = fundo as SolidColorBrush; if (s == null) return TextoForte;
        Color c = s.Color; double l = (0.299 * c.R + 0.587 * c.G + 0.114 * c.B) / 255.0;
        if (c.A < 128) return T.Claro ? Cor(T.Texto) : TextoForte;
        return l > 0.6 ? Cor(T.Claro ? T.Texto : "#111111") : (l < 0.2 ? TextoForte : Brushes.White);
    }
    public static string Tempo(TimeSpan t) {
        if (t < TimeSpan.Zero) t = TimeSpan.Zero;
        return t.TotalHours >= 1 ? string.Format("{0}:{1:00}:{2:00}", (int)t.TotalHours, t.Minutes, t.Seconds) : string.Format("{0:00}:{1:00}", (int)t.TotalMinutes, t.Seconds);
    }
}

public class Item {
    public string Id = "", Arquivo = "", Tipo = "imagem", Nota = "", Ajuste = "fit";
    public int Rotacao;
    public double Zoom = 1.0, PosX, PosY;
    public object Video;                       // como veio do JSON (campos desconhecidos voltam iguais)
    public bool VidLoop; public double VidVolume = 1.0; public string VidFim = "proximo";   // proximo | parar | preto
    public TimeSpan Duracao = TimeSpan.Zero;
    public long Tamanho;                       // bytes (relink confere pelo tamanho)
    public Meta Meta;                          // colunas de detalhes (lidas em segundo plano)
    public string Convertido = "";             // copia MP4 feita pelo ffmpeg (quando o Windows nao abre o original)
    public string Estado = "";                 // "" = pronto; "verificando"; "convertendo"
    public int Progresso = -1;
    public bool Pronto { get { return Estado == ""; } }
    public string ArquivoTocar { get { return Arquivo; } }   // 2.0: o mpv abre o original (Convertido fica so por compatibilidade)
    public Dictionary<string, object> Extra;   // campos que esta versao nao conhece: voltam iguais ao salvar
    public bool Falta, ErroAbrir;
    public BitmapSource Mini; public int MiniRot;
    public Linha Linha;
    public bool Problema { get { return Falta || ErroAbrir; } }
    public bool EhVideo { get { return Tipo == "video"; } }
    public bool EhJanela { get { return Tipo == "janela"; } }
    // janela do Windows (item ao vivo): identificada pelo programa + titulo (+ classe); recorte em fracao (E, T, D, B)
    public string JanProcesso = "", JanTitulo = "", JanClasse = "";
    public double[] JanRecorte = new double[4];
    public IntPtr JanH = IntPtr.Zero;   // so em memoria
    public bool JanProjetor = true;      // no GO, leva a janela para o projetor (atras da saida)
    public bool EnquadramentoPadrao { get { return (Ajuste ?? "fit") == "fit" && Rotacao % 360 == 0 && Math.Abs(Zoom - 1) < 0.001 && Math.Abs(PosX) < 0.0001 && Math.Abs(PosY) < 0.0001; } }
    public string TextoEnquadramento() {
        if (EnquadramentoPadrao) return "";
        var p = new List<string>();
        if (Ajuste == "fill") p.Add("preencher"); else if (Ajuste == "stretch") p.Add("esticar");
        int r = ((Rotacao % 360) + 360) % 360; if (r != 0) p.Add("girado " + r + "?");
        if (Math.Abs(Zoom - 1) >= 0.001) p.Add("zoom " + (int)Math.Round(Zoom * 100) + "%");
        if (Math.Abs(PosX) >= 0.0001 || Math.Abs(PosY) >= 0.0001) p.Add("deslocado");
        return "? enquadramento: " + string.Join(", ", p.ToArray());
    }
    public void CopiarEnquadramento(Item de) { Ajuste = de.Ajuste; Rotacao = de.Rotacao; Zoom = de.Zoom; PosX = de.PosX; PosY = de.PosY; }
    public void RestaurarEnquadramento() { Ajuste = "fit"; Rotacao = 0; Zoom = 1.0; PosX = 0; PosY = 0; }
    public string TextoFim() {
        if (VidLoop) return "repete";
        if (VidFim == "parar") return "fica no \u00faltimo quadro";
        if (VidFim == "preto") return "vai para preto";
        return "GO autom\u00e1tico";
    }
}

// ================= tocador de video: libmpv (libmpv-2.dll na pasta do programa) =================
// Cada video toca num mpv com janela propria (MpvVideo.Hospede), do tamanho da saida, no projetor ATRAS da saida;
// a saida e o monitor NO AR mostram essa janela pela miniatura do DWM (Vitrine inteira), com opacidade = fade.
// O mpv faz rotacao, ajuste (encaixar/preencher/esticar), zoom e posicao do item (escala de qualidade, cor certa,
// cadencia casada com a tela). Mesmos nomes do MediaPlayer do WPF (Play, Pause, Volume, Position, Close).
public static class MpvApi {
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern IntPtr LoadLibrary(string p);
    [DllImport("libmpv-2.dll")] public static extern IntPtr mpv_create();
    [DllImport("libmpv-2.dll")] public static extern int mpv_initialize(IntPtr h);
    [DllImport("libmpv-2.dll")] public static extern void mpv_terminate_destroy(IntPtr h);
    [DllImport("libmpv-2.dll")] static extern int mpv_set_option_string(IntPtr h, byte[] n, byte[] v);
    [DllImport("libmpv-2.dll")] static extern int mpv_set_property_string(IntPtr h, byte[] n, byte[] v);
    [DllImport("libmpv-2.dll")] static extern IntPtr mpv_get_property_string(IntPtr h, byte[] n);
    [DllImport("libmpv-2.dll")] static extern void mpv_free(IntPtr p);
    [DllImport("libmpv-2.dll")] static extern int mpv_command(IntPtr h, IntPtr[] args);
    [DllImport("libmpv-2.dll")] public static extern IntPtr mpv_wait_event(IntPtr h, double timeout);
    [DllImport("libmpv-2.dll")] static extern IntPtr mpv_error_string(int e);
    public static bool Ok;
    public static string Problema = "libmpv n\u00e3o carregado";

    public static bool Carregar(string pasta) {
        if (Ok) return true;
        try {
            string dll = Path.Combine(pasta ?? "", "libmpv-2.dll");
            if (!File.Exists(dll)) { Problema = "faltou o libmpv-2.dll em " + pasta + " (reinstale o Playback)"; return false; }
            if (LoadLibrary(dll) == IntPtr.Zero) { Problema = "n\u00e3o consegui carregar o libmpv-2.dll (erro " + Marshal.GetLastWin32Error() + ")"; return false; }
            Ok = true; Problema = ""; return true;
        } catch (Exception ex) { Problema = "libmpv: " + ex.Message; return false; }
    }
    static byte[] U(string s) { return Encoding.UTF8.GetBytes((s ?? "") + "\0"); }
    static string Str(IntPtr p) {
        if (p == IntPtr.Zero) return null;
        int n = 0; while (Marshal.ReadByte(p, n) != 0) n++;
        var b = new byte[n]; Marshal.Copy(p, b, 0, n); return Encoding.UTF8.GetString(b);
    }
    public static int Opt(IntPtr h, string n, string v) { return mpv_set_option_string(h, U(n), U(v)); }
    public static int Set(IntPtr h, string n, string v) { return h == IntPtr.Zero ? -1 : mpv_set_property_string(h, U(n), U(v)); }
    public static string Get(IntPtr h, string n) {
        if (h == IntPtr.Zero) return null;
        IntPtr p = mpv_get_property_string(h, U(n)); if (p == IntPtr.Zero) return null;
        string s = Str(p); mpv_free(p); return s;
    }
    public static double GetD(IntPtr h, string n, double d) {
        double v; string s = Get(h, n);
        return s != null && double.TryParse(s, NumberStyles.Float, CultureInfo.InvariantCulture, out v) ? v : d;
    }
    public static int Cmd(IntPtr h, params string[] a) {
        if (h == IntPtr.Zero) return -1;
        var ptrs = new IntPtr[a.Length + 1];
        for (int i = 0; i < a.Length; i++) { var b = U(a[i]); ptrs[i] = Marshal.AllocHGlobal(b.Length); Marshal.Copy(b, 0, ptrs[i], b.Length); }
        try { return mpv_command(h, ptrs); } finally { for (int i = 0; i < a.Length; i++) Marshal.FreeHGlobal(ptrs[i]); }
    }
    public static string ErroTexto(int e) { try { return Str(mpv_error_string(e)) ?? ("erro " + e); } catch { return "erro " + e; } }
    public static string N(double v) { return v.ToString("0.######", CultureInfo.InvariantCulture); }
}

public class MpvVideo {
    // janela onde o mpv desenha: ferramenta (fora do Alt+Tab e do ModoSessao), nunca ativa, preta
    public class Hospede : WF.Form {
        public Hospede() {
            FormBorderStyle = WF.FormBorderStyle.None; ShowInTaskbar = false; StartPosition = WF.FormStartPosition.Manual;
            BackColor = SD.Color.Black; Text = "Playback OLGA - video";
        }
        protected override WF.CreateParams CreateParams { get { var cp = base.CreateParams; cp.ExStyle |= 0x80 | 0x08000000; return cp; } }
        protected override bool ShowWithoutActivation { get { return true; } }
    }
    [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int hh, uint f);

    Hospede host; IntPtr h = IntPtr.Zero;
    readonly Dispatcher disp;
    public string Arquivo;
    public bool Aberto, Falhou, Fechado;
    public string Erro = "";
    public TimeSpan Dur = TimeSpan.Zero;
    public double VW, VH;              // tamanho de exibicao do video (com a rotacao gravada no arquivo, sem a do item)
    public Action AoAbrir, AoTerminar;
    public Action<string> AoFalhar;
    double vol = 0; bool pausado = true, avisouFim, loop;
    Item geoIt; double geoW = 1920, geoH = 1080; bool temGeo;

    public IntPtr Janela { get { return host != null && host.IsHandleCreated ? host.Handle : IntPtr.Zero; } }
    public string Legenda = "";        // .srt carregado junto (mesmo nome do video), "" = nenhum

    // legenda: <video>.srt ou <video>.<idioma>.srt na mesma pasta. Codificacao: UTF-8 se for valido, senao Windows-1252
    // (o comum nas legendas brasileiras antigas; o mpv sozinho estragaria os acentos)
    void CarregarLegenda() {
        try {
            string dir = Path.GetDirectoryName(Arquivo), bas = Path.GetFileNameWithoutExtension(Arquivo);
            if (string.IsNullOrEmpty(dir) || !Directory.Exists(dir)) return;
            string ach = null, exata = Path.Combine(dir, bas + ".srt");
            if (File.Exists(exata)) ach = exata;
            else {
                var l = new List<string>();
                foreach (var f in Directory.GetFiles(dir, "*.srt")) { string n = Path.GetFileName(f); if (n.StartsWith(bas + ".", StringComparison.OrdinalIgnoreCase)) l.Add(f); }
                l.Sort(StringComparer.OrdinalIgnoreCase);
                foreach (var f in l) { string n = Path.GetFileName(f).ToLowerInvariant(); if (n.EndsWith(".pt.srt") || n.EndsWith(".por.srt") || n.EndsWith(".pt-br.srt") || n.EndsWith(".ptbr.srt")) { ach = f; break; } }
                if (ach == null && l.Count > 0) ach = l[0];
            }
            if (ach == null) return;
            byte[] b = File.ReadAllBytes(ach);
            bool utf8 = true;
            try { new UTF8Encoding(false, true).GetString(b); } catch { utf8 = false; }
            MpvApi.Set(h, "sub-codepage", utf8 ? "utf-8" : "cp1252");
            if (MpvApi.Cmd(h, "sub-add", ach, "select") >= 0) Legenda = ach;
        } catch { }
    }

    // numeros do mpv para o video.log (diagnostico de reproducao)
    double estDrop0 = -1, estMis0, estDel0;
    public string Estatisticas() {
        if (h == IntPtr.Zero || !Aberto) return "";
        double d = MpvApi.GetD(h, "frame-drop-count", 0), m = MpvApi.GetD(h, "mistimed-frame-count", 0), v = MpvApi.GetD(h, "vo-delayed-frame-count", 0);
        if (estDrop0 < 0) { estDrop0 = d; estMis0 = m; estDel0 = v; }
        string r = "perdidos=" + MpvApi.N(d - estDrop0) + " fora_do_tempo=" + MpvApi.N(m - estMis0) + " atrasados=" + MpvApi.N(v - estDel0)
            + " fps=" + MpvApi.Get(h, "container-fps") + " tela=" + MpvApi.Get(h, "display-fps") + " medida=" + MpvApi.Get(h, "estimated-display-fps")
            + " jitter=" + MpvApi.Get(h, "vsync-jitter") + " hwdec=" + MpvApi.Get(h, "hwdec-current") + " av=" + MpvApi.Get(h, "avsync")
            + " cache=" + MpvApi.Get(h, "demuxer-cache-duration") + " pos=" + MpvApi.Get(h, "time-pos");
        estDrop0 = d; estMis0 = m; estDel0 = v;
        return r;
    }

    // abre parado (1o quadro) e mudo; x,y,w,hh = onde fica a janela (pixels fisicos; atras da saida)
    public MpvVideo(string arquivo, int x, int y, int w, int hh) {
        disp = Dispatcher.CurrentDispatcher;
        Arquivo = arquivo;
        host = new Hospede();
        host.Bounds = new SD.Rectangle(x, y, Math.Max(16, w), Math.Max(16, hh));
        host.Show();
        Posicionar(x, y, w, hh);
        if (!MpvApi.Ok) { Falhar(MpvApi.Problema); return; }
        try {
            h = MpvApi.mpv_create();
            if (h == IntPtr.Zero) { Falhar("mpv_create falhou"); return; }
            string[,] o = {
                { "config", "no" }, { "load-scripts", "no" }, { "ytdl", "no" }, { "terminal", "no" },
                { "wid", host.Handle.ToInt64().ToString(CultureInfo.InvariantCulture) },
                { "vo", "gpu-next" }, { "gpu-api", "d3d11" }, { "hwdec", "auto-safe" }, { "profile", "high-quality" },
                { "video-sync", "display-resample" },
                { "keep-open", "yes" }, { "keep-open-pause", "yes" }, { "idle", "yes" }, { "pause", "yes" }, { "volume", "0" },
                { "osc", "no" }, { "osd-level", "0" }, { "osd-bar", "no" }, { "input-default-bindings", "no" },
                { "input-vo-keyboard", "no" }, { "input-cursor", "no" }, { "input-media-keys", "no" }, { "cursor-autohide", "always" },
                { "sub-auto", "no" }, { "sid", "no" }, { "audio-file-auto", "no" }, { "background-color", "#000000" },
                { "hr-seek", "yes" }, { "audio-fallback-to-null", "yes" }
            };
            for (int i = 0; i < o.GetLength(0); i++) MpvApi.Opt(h, o[i, 0], o[i, 1]);
            int r = MpvApi.mpv_initialize(h);
            if (r < 0) { Falhar("mpv_initialize: " + MpvApi.ErroTexto(r)); return; }
            r = MpvApi.Cmd(h, "loadfile", arquivo);
            if (r < 0) Falhar("loadfile: " + MpvApi.ErroTexto(r));
        } catch (Exception ex) { Falhar(ex.Message); }
    }

    void Falhar(string motivo) {
        if (Falhou) return;
        Falhou = true; Erro = motivo ?? "?";
        if (AoFalhar != null) { var a = AoFalhar; disp.BeginInvoke(new Action(delegate { a(Erro); })); }
    }

    // janela atras de tudo (a saida, sempre na frente, cobre); pixels fisicos
    public void Posicionar(int x, int y, int w, int hh) {
        if (host == null || !host.IsHandleCreated) return;
        SetWindowPos(host.Handle, new IntPtr(1), x, y, Math.Max(16, w), Math.Max(16, hh), 0x0010);   // HWND_BOTTOM, NOACTIVATE
    }

    // chamado a cada ~40 ms: eventos do mpv (abriu / falhou) e fim do video
    public void Poll() {
        if (h == IntPtr.Zero || Fechado) return;
        for (int n = 0; n < 50; n++) {
            IntPtr ev = MpvApi.mpv_wait_event(h, 0);
            if (ev == IntPtr.Zero) break;
            int id = Marshal.ReadInt32(ev, 0);
            if (id == 0) break;                       // MPV_EVENT_NONE
            if (id == 8 && !Aberto) {                 // MPV_EVENT_FILE_LOADED
                Aberto = true;
                double d = MpvApi.GetD(h, "duration", 0);
                if (d > 0) Dur = TimeSpan.FromSeconds(d);
                LerTamanho();
                if (temGeo) AplicarGeo();
                CarregarLegenda();
                if (AoAbrir != null) AoAbrir();
            } else if (id == 7) {                     // MPV_EVENT_END_FILE
                IntPtr data = Marshal.ReadIntPtr(ev, 16);
                if (data != IntPtr.Zero) {
                    int reason = Marshal.ReadInt32(data, 0), err = Marshal.ReadInt32(data, 4);
                    if (reason == 4) Falhar(MpvApi.ErroTexto(err));   // MPV_END_FILE_REASON_ERROR
                }
            } else if (id == 1) { break; }           // MPV_EVENT_SHUTDOWN
        }
        if (Aberto && !Falhou && (VW <= 0 || VH <= 0)) { LerTamanho(); if (VW > 0 && temGeo) AplicarGeo(); }
        if (Aberto && !pausado && !loop && !avisouFim && MpvApi.Get(h, "eof-reached") == "yes") {
            avisouFim = true; pausado = true;
            if (AoTerminar != null) AoTerminar();
        }
    }

    void LerTamanho() {
        double w = MpvApi.GetD(h, "video-params/dw", 0), hh = MpvApi.GetD(h, "video-params/dh", 0);
        double rot = MpvApi.GetD(h, "video-params/rotate", 0);
        // rotacao gravada no arquivo (celular): o mpv ja aplica; o tamanho de exibicao fica girado
        double ri = (((int)Math.Round(rot) - Rotacao() + 720) % 360);
        if (ri == 90 || ri == 270) { VW = hh; VH = w; } else { VW = w; VH = hh; }
    }
    int Rotacao() { return geoIt == null ? 0 : (((geoIt.Rotacao % 360) + 360) % 360); }

    public double Volume {
        get { return vol; }
        set {
            double v = Math.Max(0, Math.Min(1, value));
            if (Math.Abs(v - vol) < 0.0005) return;
            vol = v; MpvApi.Set(h, "volume", MpvApi.N(v * 100));
        }
    }
    public void Play() { pausado = false; avisouFim = false; MpvApi.Set(h, "pause", "no"); }
    public void Pause() { pausado = true; MpvApi.Set(h, "pause", "yes"); }
    public void Stop() { Pause(); }
    public bool Loop { get { return loop; } set { if (loop == value) return; loop = value; MpvApi.Set(h, "loop-file", value ? "inf" : "no"); } }
    public TimeSpan Position {
        get { double p = MpvApi.GetD(h, "time-pos", 0); return p > 0 ? TimeSpan.FromSeconds(p) : TimeSpan.Zero; }
        set { avisouFim = false; MpvApi.Cmd(h, "seek", MpvApi.N(Math.Max(0, value.TotalSeconds)), "absolute+exact"); }
    }

    // enquadramento do item feito pelo mpv, na janela do tamanho da saida (W x H): a mesma conta do Palco
    // (rotacao, ajuste com as dimensoes giradas, zoom, posicao em fracao da saida)
    public void Geometria(Item it, double W, double H) {
        geoIt = it; geoW = Math.Max(1, W); geoH = Math.Max(1, H); temGeo = true;
        if (Aberto) AplicarGeo();
    }
    void AplicarGeo() {
        if (h == IntPtr.Zero || geoIt == null) return;
        var it = geoIt;
        int rot = Rotacao();
        string aj = string.IsNullOrEmpty(it.Ajuste) ? "fit" : it.Ajuste;
        double zoom = it.Zoom > 0 ? it.Zoom : 1;
        MpvApi.Set(h, "video-rotate", rot.ToString(CultureInfo.InvariantCulture));
        MpvApi.Set(h, "keepaspect", aj == "stretch" ? "no" : "yes");
        MpvApi.Set(h, "panscan", aj == "fill" ? "1.0" : "0.0");
        MpvApi.Set(h, "video-zoom", MpvApi.N(Math.Log(zoom, 2)));
        // tamanho do video na tela (para a posicao): o mpv anda em fracao do video ja escalado
        double bw = geoW, bh = geoH;
        if (aj != "stretch" && VW > 0 && VH > 0) {
            bool r90 = rot == 90 || rot == 270;
            double rw = r90 ? VH : VW, rh = r90 ? VW : VH;
            double s = aj == "fill" ? Math.Max(geoW / rw, geoH / rh) : Math.Min(geoW / rw, geoH / rh);
            bw = rw * s; bh = rh * s;
        }
        bw *= zoom; bh *= zoom;
        MpvApi.Set(h, "video-pan-x", MpvApi.N(it.PosX * geoW / Math.Max(1, bw)));
        MpvApi.Set(h, "video-pan-y", MpvApi.N(it.PosY * geoH / Math.Max(1, bh)));
    }

    // fecha: o mpv para numa thread (pode levar um instante) e a janela fecha depois, na thread da interface
    public void Close() {
        if (Fechado) return;
        Fechado = true;
        IntPtr hh = h; h = IntPtr.Zero;
        var hs = host; host = null;
        if (hh != IntPtr.Zero) MpvApi.Set(hh, "pause", "yes");
        ThreadPool.QueueUserWorkItem(delegate {
            try { if (hh != IntPtr.Zero) MpvApi.mpv_terminate_destroy(hh); } catch { }
            disp.BeginInvoke(new Action(delegate { try { if (hs != null) { hs.Close(); hs.Dispose(); } } catch { } }));
        });
    }
}

// o que um palco mostra: imagem (Bmp) ou video (Player = mpv, desenhado por cima pela miniatura: Externo)
public class Carga {
    public BitmapSource Bmp; public ImageSource Src; public double PW = 1920, PH = 1080;
    public int Rot; public string Erro; public bool TemAlfa;
    public bool Video, Aberto, Tocando, Terminou;
    public bool Janela; public IntPtr Hwnd = IntPtr.Zero;   // item janela: o palco fica preto e a janela e desenhada por cima (DWM)
    public MpvVideo Player; public TimeSpan Dur = TimeSpan.Zero; public Item It;
    public bool Externo;     // video do mpv: o palco fica preto e a miniatura (VS/VN) desenha por cima
    public Vitrine VS, VN;   // miniaturas deste video na saida e no NO AR
    public bool Editor;      // previa do editor de enquadramento (fora do som / do ar)
    public Action AoAbrir;   // video: chamado quando o tamanho real fica conhecido
}

public static class Imagens {
    public static readonly string[] EXT_IMG = { ".jpg", ".jpeg", ".jfif", ".png", ".bmp", ".gif", ".tif", ".tiff", ".webp", ".heic", ".heif" };
    public static readonly string[] EXT_VID = { ".mp4", ".mov", ".m4v", ".wmv", ".avi", ".mkv", ".webm", ".mpg", ".mpeg", ".ts", ".m2ts", ".mts", ".mxf", ".3gp", ".flv" };
    static string Ext(string p) { try { return (Path.GetExtension(p) ?? "").ToLowerInvariant(); } catch { return ""; } }
    public static bool EhImagem(string p) { return Array.IndexOf(EXT_IMG, Ext(p)) >= 0; }
    public static bool EhVideo(string p) { return Array.IndexOf(EXT_VID, Ext(p)) >= 0; }

    // EXIF 274: 1 normal, 3 = 180, 6 = 90 horario, 8 = 270; espelhados viram a rotacao equivalente
    static int RotExif(int o) {
        switch (o) { case 3: case 4: return 180; case 5: case 6: return 90; case 7: case 8: return 270; default: return 0; }
    }

    static bool Alfa(PixelFormat f) {
        return f == PixelFormats.Bgra32 || f == PixelFormats.Pbgra32 || f == PixelFormats.Rgba64 || f == PixelFormats.Prgba64 ||
            f == PixelFormats.Rgba128Float || f == PixelFormats.Prgba128Float || f.ToString().StartsWith("Indexed");
    }

    public static Carga Carregar(string arq, int maxW, int maxH) { return Carregar(arq, maxW, maxH, null); }

    // decodifica no tamanho que basta para a tela maxW x maxH com o enquadramento do item (rotacao EXIF + do item,
    // ajuste e zoom); nunca acima do original; sem travar o arquivo
    public static Carga Carregar(string arq, int maxW, int maxH, Item it) {
        var c = new Carga();
        try {
            if (!File.Exists(arq)) { c.Erro = "ARQUIVO N\u00c3O ENCONTRADO"; return c; }
            byte[] dados = File.ReadAllBytes(arq);
            int pw = 0, ph = 0, ori = 1;
            using (var ms = new MemoryStream(dados)) {
                var dec = BitmapDecoder.Create(ms, BitmapCreateOptions.DelayCreation, BitmapCacheOption.None);
                var fr = dec.Frames[0];
                pw = fr.PixelWidth; ph = fr.PixelHeight;
                try {
                    var md = fr.Metadata as BitmapMetadata;
                    if (md != null) { object v = md.GetQuery("/app1/ifd/{ushort=274}"); if (v != null) ori = Convert.ToInt32(v); }
                } catch { }
            }
            c.Rot = RotExif(ori);
            var bi = new BitmapImage();
            bi.BeginInit();
            bi.CacheOption = BitmapCacheOption.OnLoad;
            bi.StreamSource = new MemoryStream(dados);
            if (maxW > 0 && maxH > 0 && pw > 0 && ph > 0) {
                int rotT = (((c.Rot + (it == null ? 0 : it.Rotacao)) % 360) + 360) % 360;
                bool r90 = rotT == 90 || rotT == 270;
                double rw = r90 ? ph : pw, rh = r90 ? pw : ph;
                string aj = it == null || string.IsNullOrEmpty(it.Ajuste) ? "fit" : it.Ajuste;
                double s = aj == "fit" ? Math.Min(maxW / rw, maxH / rh) : Math.Max(maxW / rw, maxH / rh);
                if (it != null && it.Zoom > 0) s *= it.Zoom;
                if (s < 1) {
                    if (pw >= ph) bi.DecodePixelWidth = Math.Max(1, (int)Math.Ceiling(pw * s));
                    else bi.DecodePixelHeight = Math.Max(1, (int)Math.Ceiling(ph * s));
                }
            }
            bi.EndInit();
            bi.Freeze();
            c.Bmp = bi; c.Src = bi; c.PW = bi.PixelWidth; c.PH = bi.PixelHeight; c.TemAlfa = Alfa(bi.Format);
        } catch {
            c.Bmp = null; c.Src = null; c.Erro = "N\u00c3O CONSEGUI ABRIR A IMAGEM";
        }
        return c;
    }
}

// uma camada do palco (o fade cruza duas)
public class Camada { public Image Img = new Image(); public Carga C; public Item It; }

// desenha um item numa area do tamanho da tela de saida (saida, NO AR e PROXIMA usam o mesmo)
public class Palco : Canvas {
    double W = 1920, H = 1080;
    Camada cur, ant;
    int token;
    public Palco() {
        Background = Brushes.Black; ClipToBounds = true; Width = W; Height = H;
        cur = Nova(); ant = Nova();
    }
    Camada Nova() {
        var k = new Camada();
        k.Img.Stretch = Stretch.Fill;
        RenderOptions.SetBitmapScalingMode(k.Img, BitmapScalingMode.HighQuality);
        k.Img.RenderTransformOrigin = new Point(0.5, 0.5);
        k.Img.Visibility = Visibility.Collapsed;
        Children.Add(k.Img);
        return k;
    }
    public void Tamanho(double w, double h) { W = w; H = h; Width = w; Height = h; Desenhar(cur); Desenhar(ant); }
    public void Redesenhar() { Desenhar(cur); Desenhar(ant); }
    static bool Vazio(Carga c) { return c == null || c.Src == null; }

    // troca o conteudo; com fadeMs > 0 cruza com o anterior (o novo entra por cima; preto/PNG transparente: o velho sai)
    public void Mostrar(Carga c, Item it, int fadeMs) {
        if (c == cur.C && it == cur.It) { Desenhar(cur); return; }
        bool antesVisivel = !Vazio(cur.C);
        bool antesExterno = cur.C != null && cur.C.Externo;
        var velha = cur; cur = ant; ant = velha;
        Congelar(cur); Congelar(ant);
        bool reuso = cur.C == c && cur.It == it && !Vazio(c);   // voltou ao que estava saindo (ex.: BLACK desligado no meio do fade)
        if (!reuso) { Limpar(cur); cur.C = c; cur.It = it; }
        Desenhar(cur);
        Panel.SetZIndex(cur.Img, 1); Panel.SetZIndex(ant.Img, 0);
        token++; int tk = token;
        bool novoVazio = Vazio(c);
        if (fadeMs <= 0 || (!antesVisivel && novoVazio && Vazio(ant.C))) { cur.Img.Opacity = 1; Limpar(ant); return; }
        var dur = new Duration(TimeSpan.FromMilliseconds(fadeMs));
        var velhaK = ant;
        // video (miniatura por cima) entrando: o que estava fica inteiro por baixo ate o fim do fade
        if (c != null && c.Externo) {
            if (Vazio(ant.C)) { Limpar(ant); return; }
            double op = ant.Img.Opacity;
            var seg = new DoubleAnimation(op, op, dur);
            seg.Completed += delegate { if (tk == token) Limpar(velhaK); };
            ant.Img.BeginAnimation(UIElement.OpacityProperty, seg);
            return;
        }
        // video saindo (a miniatura some por cima): o novo ja fica inteiro por baixo
        if (antesExterno && !novoVazio) { cur.Img.Opacity = 1; Limpar(ant); return; }
        bool velhoSai = novoVazio || c.TemAlfa || !antesVisivel;
        if (!novoVazio) {
            double de = reuso ? cur.Img.Opacity : 0;
            cur.Img.Opacity = de;
            var a = new DoubleAnimation(de, 1, dur);
            if (!velhoSai) a.Completed += delegate { if (tk == token) Limpar(velhaK); };
            cur.Img.BeginAnimation(UIElement.OpacityProperty, a);
        }
        if (velhoSai) {
            if (Vazio(ant.C)) { Limpar(ant); return; }
            var b = new DoubleAnimation(ant.Img.Opacity, 0, dur);
            b.Completed += delegate { if (tk == token) Limpar(velhaK); };
            ant.Img.BeginAnimation(UIElement.OpacityProperty, b);
        }
    }
    static void Congelar(Camada k) { double v = k.Img.Opacity; k.Img.BeginAnimation(UIElement.OpacityProperty, null); k.Img.Opacity = v; }
    static void Limpar(Camada k) {
        k.Img.BeginAnimation(UIElement.OpacityProperty, null);
        k.C = null; k.It = null; k.Img.Source = null; k.Img.Visibility = Visibility.Collapsed; k.Img.Opacity = 1;
    }
    // ordem: EXIF, rotacao do item, ajuste (com as dimensoes ja giradas), zoom, posicao
    void Desenhar(Camada k) {
        var c = k.C; var it = k.It;
        if (Vazio(c)) { k.Img.Source = null; k.Img.Visibility = Visibility.Collapsed; return; }
        string aj = it == null || string.IsNullOrEmpty(it.Ajuste) ? "fit" : it.Ajuste;
        int rot = (((c.Rot + (it == null ? 0 : it.Rotacao)) % 360) + 360) % 360;
        double zoom = it == null || it.Zoom <= 0 ? 1.0 : it.Zoom;
        double px = it == null ? 0 : it.PosX, py = it == null ? 0 : it.PosY;
        bool r90 = rot == 90 || rot == 270;
        double iw = Math.Max(1, c.PW), ih = Math.Max(1, c.PH);
        double rw = r90 ? ih : iw, rh = r90 ? iw : ih;
        double bw, bh;
        if (aj == "stretch") { bw = W; bh = H; }
        else { double s = aj == "fill" ? Math.Max(W / rw, H / rh) : Math.Min(W / rw, H / rh); bw = rw * s; bh = rh * s; }
        bw *= zoom; bh *= zoom;
        double ew = r90 ? bh : bw, eh = r90 ? bw : bh;
        if (k.Img.Source != c.Src) k.Img.Source = c.Src;
        k.Img.Width = ew; k.Img.Height = eh;
        double cx = W / 2 + px * W, cy = H / 2 + py * H;
        Canvas.SetLeft(k.Img, cx - ew / 2); Canvas.SetTop(k.Img, cy - eh / 2);
        k.Img.RenderTransform = rot == 0 ? Transform.Identity : new RotateTransform(rot);
        k.Img.Visibility = Visibility.Visible;
    }
}

// monitor da janela de controle: titulo, palco reduzido com moldura colorida, etiqueta por cima, nome embaixo
public class Visor : DockPanel {
    public TextBlock Titulo = new TextBlock(), Nome = new TextBlock();
    TextBlock etiqueta = new TextBlock();
    Border etqFundo = new Border();
    public Palco P = new Palco();
    public Border Moldura = new Border();
    public Visor() {
        Margin = new Thickness(6);
        Titulo.FontSize = 15; Titulo.FontWeight = FontWeights.Bold; Titulo.Foreground = Ui.TextoForte; Titulo.Margin = new Thickness(2, 0, 0, 4);
        DockPanel.SetDock(Titulo, Dock.Top); Children.Add(Titulo);
        Nome.Margin = new Thickness(2, 4, 0, 0); Nome.TextTrimming = TextTrimming.CharacterEllipsis; Nome.Foreground = Ui.Cinza;
        DockPanel.SetDock(Nome, Dock.Bottom); Children.Add(Nome);
        var g = new Grid(); g.Background = Ui.Cor("#0E0E0E");
        var vb = new Viewbox(); vb.Stretch = Stretch.Uniform; vb.Child = P; g.Children.Add(vb);
        etiqueta.FontSize = 20; etiqueta.FontWeight = FontWeights.Bold; etiqueta.TextAlignment = TextAlignment.Center; etiqueta.TextWrapping = TextWrapping.Wrap;
        etqFundo.Background = Ui.Cor("#C0000000"); etqFundo.Padding = new Thickness(12, 6, 12, 6); etqFundo.CornerRadius = new CornerRadius(4);
        etqFundo.HorizontalAlignment = HorizontalAlignment.Center; etqFundo.VerticalAlignment = VerticalAlignment.Center;
        etqFundo.Child = etiqueta; etqFundo.Visibility = Visibility.Collapsed;
        g.Children.Add(etqFundo);
        Moldura.BorderThickness = new Thickness(4); Moldura.CornerRadius = new CornerRadius(Math.Min(3, Ui.Raio)); Moldura.Child = g;
        Children.Add(Moldura);
    }
    public void Etq(string s, Brush cor) {
        if (string.IsNullOrEmpty(s)) { etqFundo.Visibility = Visibility.Collapsed; return; }
        etiqueta.Text = s; etiqueta.Foreground = cor ?? Brushes.White; etqFundo.Visibility = Visibility.Visible;
    }
}

// botao proprio (cores livres, nao pega foco: o teclado fica com a janela)
public class Botao : Border {
    TextBlock tb = new TextBlock();
    public Action Clique;
    bool aceso, ativo = true, sobre;
    public Brush CorNormal = Ui.Btn, CorSobre = Ui.BtnSobre, CorAceso = Ui.Cor("#D32F2F");
    public Botao(string txt, double fonte) {
        CornerRadius = new CornerRadius(Ui.Raio); Margin = new Thickness(4); Padding = new Thickness(10, 4, 10, 4);
        Cursor = Cursors.Hand; Focusable = false; SnapsToDevicePixels = true;
        BorderThickness = new Thickness(Ui.Bisel ? 0 : 1); BorderBrush = Ui.Borda2;
        if (Ui.Bisel) { Padding = new Thickness(6, 4, 6, 4); RenderOptions.SetEdgeMode(this, EdgeMode.Aliased); }
        tb.Text = txt; tb.FontSize = fonte; tb.FontWeight = FontWeights.Bold;
        tb.HorizontalAlignment = HorizontalAlignment.Center; tb.VerticalAlignment = VerticalAlignment.Center;
        tb.TextAlignment = TextAlignment.Center; tb.TextWrapping = TextWrapping.Wrap;
        Child = tb;
        MouseEnter += delegate { sobre = true; Pintar(); };
        MouseLeave += delegate { sobre = false; Pintar(); };
        MouseLeftButtonDown += delegate (object s, MouseButtonEventArgs e) { e.Handled = true; if (ativo && Clique != null) Clique(); };
        Pintar();
    }
    public string Texto { get { return tb.Text; } set { if (tb.Text != value) tb.Text = value; } }
    public bool Aceso { get { return aceso; } set { if (aceso != value) { aceso = value; Pintar(); } } }
    public bool Ativo { get { return ativo; } set { if (ativo != value) { ativo = value; Pintar(); } } }
    public void Pintar() {
        if (Ui.Bisel) {
            // Win98: face cinza, sem realce no mouse; o relevo e desenhado em OnRender
            Background = !ativo ? CorNormal : aceso ? CorAceso : CorNormal;
            tb.FontWeight = FontWeights.Normal;
            tb.Foreground = !ativo ? Ui.Cor("#808080") : Ui.TextoSobre(Background);
            tb.Margin = aceso ? new Thickness(1, 1, -1, -1) : new Thickness(0);   // texto desce 1 px quando afundado
            InvalidateVisual();
            return;
        }
        Background = !ativo ? Ui.Painel : aceso ? CorAceso : sobre ? CorSobre : CorNormal;
        tb.Foreground = ativo ? Ui.TextoSobre(Background) : Ui.Cinza;
        BorderBrush = aceso ? Ui.Cor("#FF8A80") : Ui.Borda2;
    }

    // relevo classico do Windows 98: 2 linhas por lado
    static readonly Brush b98Branco = Ui.Cor("#FFFFFF"), b98Claro = Ui.Cor("#DFDFDF"), b98Escuro = Ui.Cor("#808080"), b98Preto = Ui.Cor("#000000");
    protected override void OnRender(DrawingContext dc) {
        base.OnRender(dc);
        if (!Ui.Bisel) return;
        double w = Math.Floor(ActualWidth), h = Math.Floor(ActualHeight);
        if (w < 4 || h < 4) return;
        Brush tl1, tl2, br1, br2;   // externo / interno: cima-esquerda e baixo-direita
        if (aceso) { tl1 = b98Preto; tl2 = b98Escuro; br1 = b98Branco; br2 = b98Claro; }
        else { tl1 = b98Branco; tl2 = b98Claro; br1 = b98Preto; br2 = b98Escuro; }
        // externo
        dc.DrawRectangle(tl1, null, new Rect(0, 0, w - 1, 1));
        dc.DrawRectangle(tl1, null, new Rect(0, 0, 1, h - 1));
        dc.DrawRectangle(br1, null, new Rect(0, h - 1, w, 1));
        dc.DrawRectangle(br1, null, new Rect(w - 1, 0, 1, h));
        // interno
        dc.DrawRectangle(tl2, null, new Rect(1, 1, w - 3, 1));
        dc.DrawRectangle(tl2, null, new Rect(1, 1, 1, h - 3));
        dc.DrawRectangle(br2, null, new Rect(1, h - 2, w - 2, 1));
        dc.DrawRectangle(br2, null, new Rect(w - 2, 1, 1, h - 2));
    }
}

public class UniformGrid3 {
    public Grid G = new Grid(); int n;
    public UniformGrid3() { for (int i = 0; i < 3; i++) G.ColumnDefinitions.Add(new ColumnDefinition()); }
    public void Add(UIElement e) { Grid.SetColumn(e, n++); G.Children.Add(e); }
}

public class JanelaInfo { public IntPtr H; public string Titulo = "", Processo = "", Classe = ""; public bool Minimizada; public int Pid; }

// janelas de programas abertas (as que aparecem na barra de tarefas)
public static class Janelas {
    delegate bool EP(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumWindows(EP p, IntPtr l);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
    [DllImport("user32.dll")] static extern int GetWindowTextLength(IntPtr h);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] static extern IntPtr GetWindow(IntPtr h, uint cmd);
    [DllImport("user32.dll")] static extern int GetWindowLong(IntPtr h, int i);
    [DllImport("user32.dll")] static extern bool ShowWindowAsync(IntPtr h, int cmd);
    [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out Nativo.RECT r);
    [DllImport("user32.dll")] static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint f);
    [DllImport("dwmapi.dll")] static extern int DwmGetWindowAttribute(IntPtr h, int a, out int v, int tam);
    static Dictionary<int, string> nomes = new Dictionary<int, string>();

    static string NomeProc(int pid) {
        string n;
        lock (nomes) { if (nomes.TryGetValue(pid, out n)) return n; }
        try { n = System.Diagnostics.Process.GetProcessById(pid).ProcessName; } catch { n = ""; }
        lock (nomes) nomes[pid] = n;
        return n;
    }

    public static List<JanelaInfo> Listar() {
        var res = new List<JanelaInfo>();
        int meu = System.Diagnostics.Process.GetCurrentProcess().Id;
        EnumWindows(delegate (IntPtr h, IntPtr l) {
            if (!IsWindowVisible(h) || GetWindow(h, 4) != IntPtr.Zero) return true;            // so janelas de topo, sem dono
            if ((GetWindowLong(h, -20) & 0x80) != 0) return true;                                // WS_EX_TOOLWINDOW
            int cl; if (DwmGetWindowAttribute(h, 14, out cl, 4) == 0 && cl != 0) return true;   // escondida (apps suspensos)
            int n = GetWindowTextLength(h); if (n <= 0) return true;
            uint pid; GetWindowThreadProcessId(h, out pid); if ((int)pid == meu) return true;
            var sb = new StringBuilder(n + 1); GetWindowText(h, sb, n + 1);
            var cs = new StringBuilder(256); GetClassName(h, cs, 256);
            string c = cs.ToString();
            if (c == "Progman" || c == "WorkerW" || c == "Shell_TrayWnd") return true;
            if (string.Equals(NomeProc((int)pid), "powershell", StringComparison.OrdinalIgnoreCase)) return true;   // ferramentas OLGA
            var j = new JanelaInfo(); j.H = h; j.Titulo = sb.ToString(); j.Classe = c; j.Pid = (int)pid; j.Minimizada = IsIconic(h); j.Processo = NomeProc((int)pid);
            res.Add(j);
            return true;
        }, IntPtr.Zero);
        return res;
    }

    public static bool Visivel(IntPtr h) { return h != IntPtr.Zero && IsWindowVisible(h); }
    public static string ProcessoDe(IntPtr h) { uint pid; GetWindowThreadProcessId(h, out pid); return NomeProc((int)pid); }
    public static string ClasseDe(IntPtr h) { var cs = new StringBuilder(256); GetClassName(h, cs, 256); return cs.ToString(); }

    public static string Titulo(IntPtr h) {
        int n = GetWindowTextLength(h); if (n <= 0) return "";
        var sb = new StringBuilder(n + 1); GetWindowText(h, sb, n + 1); return sb.ToString();
    }

    public static void Restaurar(IntPtr h) { if (h != IntPtr.Zero && IsIconic(h)) ShowWindowAsync(h, 4); }   // SW_SHOWNOACTIVATE

    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr h, int cmd);
    [DllImport("user32.dll")] static extern bool IsZoomed(IntPtr h);
    [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] static extern IntPtr MonitorFromWindow(IntPtr h, uint f);
    [DllImport("user32.dll")] static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
    [StructLayout(LayoutKind.Sequential)] public struct PT { public int X, Y; }
    [DllImport("user32.dll")] static extern IntPtr ChildWindowFromPointEx(IntPtr h, PT p, uint f);
    [DllImport("user32.dll")] static extern bool ClientToScreen(IntPtr h, ref PT p);
    [DllImport("user32.dll")] static extern bool ScreenToClient(IntPtr h, ref PT p);

    // dispositivo do monitor onde a janela esta (ex.: \\.\DISPLAY1)
    public static string Monitor(IntPtr h) {
        IntPtr m = MonitorFromWindow(h, 2);
        var mi = new Nativo.MONITORINFOEX(); mi.cbSize = Marshal.SizeOf(mi);
        return m != IntPtr.Zero && Nativo.GetMonitorInfo(m, ref mi) ? mi.szDevice : "";
    }

    // leva a janela para a tela e maximiza la (a tela cheia do programa passa a acontecer nessa tela)
    public static void LevarPara(IntPtr h, Tela t) {
        if (h == IntPtr.Zero || t == null || !IsWindowVisible(h)) return;
        if (IsIconic(h) || IsZoomed(h)) ShowWindow(h, 9);   // SW_RESTORE (maximizada nao muda de tela)
        Nativo.SetWindowPos(h, IntPtr.Zero, t.X + 40, t.Y + 40, Math.Max(400, t.W - 80), Math.Max(300, t.H - 80), 0x0004 | 0x0010);
        ShowWindow(h, 3);                                    // SW_MAXIMIZE
    }

    // posicao de antes (para devolver a janela depois de leva-la ao projetor)
    [StructLayout(LayoutKind.Sequential)] public struct LUGAR { public int length, flags, showCmd; public PT minPos, maxPos; public Nativo.RECT normal; }
    [DllImport("user32.dll")] static extern bool GetWindowPlacement(IntPtr h, ref LUGAR wp);
    [DllImport("user32.dll")] static extern bool SetWindowPlacement(IntPtr h, ref LUGAR wp);
    public static bool Lugar(IntPtr h, out LUGAR wp) { wp = new LUGAR(); wp.length = Marshal.SizeOf(wp); return GetWindowPlacement(h, ref wp); }
    public static void Devolver(IntPtr h, LUGAR wp) {
        if (!IsWindow(h) || !IsWindowVisible(h)) return;   // nunca mostra uma janela escondida
        if (IsZoomed(h) || IsIconic(h)) ShowWindow(h, 9);   // SW_RESTORE: sai do maximizado no projetor
        wp.length = Marshal.SizeOf(wp); wp.flags = 0;
        if (wp.showCmd != 3) wp.showCmd = 4;                 // normal: SW_SHOWNOACTIVATE; maximizada: SW_SHOWMAXIMIZED (na tela de antes)
        SetWindowPlacement(h, ref wp);
    }

    public static void Focar(IntPtr h) { if (h != IntPtr.Zero && IsWindowVisible(h)) { Restaurar(h); SetForegroundWindow(h); } }

    // clique na janela sem mexer no ponteiro: no controle mais interno sob o ponto (coordenadas da area interna)
    public static void Clicar(IntPtr h, int cx, int cy, bool direito, bool duplo) {
        IntPtr alvo = h; var p = new PT(); p.X = cx; p.Y = cy;
        for (int n = 0; n < 12; n++) {
            IntPtr c = ChildWindowFromPointEx(alvo, p, 0x1 | 0x2 | 0x4);   // pula invisiveis, desabilitadas, transparentes
            if (c == IntPtr.Zero || c == alvo) break;
            ClientToScreen(alvo, ref p); ScreenToClient(c, ref p);
            alvo = c;
        }
        IntPtr lp = new IntPtr((p.Y << 16) | (p.X & 0xFFFF));
        uint dn = direito ? 0x204u : 0x201u, up = direito ? 0x205u : 0x202u, dbl = direito ? 0x206u : 0x203u;
        IntPtr mk = new IntPtr(direito ? 2 : 1);
        PostMessage(alvo, 0x200, IntPtr.Zero, lp);
        PostMessage(alvo, duplo ? dbl : dn, mk, lp);
        PostMessage(alvo, up, IntPtr.Zero, lp);
    }

    // foto da janela (miniatura da playlist)
    public static BitmapSource Foto(IntPtr h, int maxW) {
        try {
            Nativo.RECT r; if (!GetClientRect(h, out r)) return null;
            int w = r.R - r.L, hh = r.B - r.T; if (w < 10 || hh < 10) return null;
            using (var bmp = new SD.Bitmap(w, hh)) {
                using (var g = SD.Graphics.FromImage(bmp)) {
                    IntPtr dc = g.GetHdc();
                    try { PrintWindow(h, dc, 3); } finally { g.ReleaseHdc(dc); }   // PW_CLIENTONLY | PW_RENDERFULLCONTENT
                }
                double s = Math.Min(1.0, (double)maxW / w);
                using (var pq = new SD.Bitmap(bmp, Math.Max(1, (int)(w * s)), Math.Max(1, (int)(hh * s)))) {
                    IntPtr hb = pq.GetHbitmap();
                    try { var bs = Imaging.CreateBitmapSourceFromHBitmap(hb, IntPtr.Zero, Int32Rect.Empty, BitmapSizeOptions.FromEmptyOptions()); bs.Freeze(); return bs; }
                    finally { Shell.ApagarObjeto(hb); }
                }
            }
        } catch { return null; }
    }
}

// uma janela desenhada ao vivo dentro de outra (DWM thumbnail): na saida, no NO AR e na PROXIMA
public class Vitrine {
    [StructLayout(LayoutKind.Sequential)] struct PSIZE { public int cx, cy; }
    [StructLayout(LayoutKind.Sequential)] struct DTP {
        public int dwFlags; public Nativo.RECT rcDestination; public Nativo.RECT rcSource; public byte opacity;
        [MarshalAs(UnmanagedType.Bool)] public bool fVisible; [MarshalAs(UnmanagedType.Bool)] public bool fSourceClientAreaOnly;
    }
    [DllImport("dwmapi.dll")] static extern int DwmRegisterThumbnail(IntPtr dest, IntPtr src, out IntPtr thumb);
    [DllImport("dwmapi.dll")] static extern int DwmUnregisterThumbnail(IntPtr thumb);
    [DllImport("dwmapi.dll")] static extern int DwmUpdateThumbnailProperties(IntPtr thumb, ref DTP p);
    IntPtr thumb = IntPtr.Zero, src = IntPtr.Zero;
    public Window Dono; public FrameworkElement Alvo; public Item It;
    public bool Inteira;   // video do mpv: a janela inteira no palco inteiro (o enquadramento ja vem do mpv)
    public double Opac, OpacAlvo;
    public bool Ativa { get { return thumb != IntPtr.Zero; } }
    public IntPtr Fonte { get { return src; } }

    public void Usar(IntPtr novaSrc) {
        if (novaSrc == src && thumb != IntPtr.Zero) return;
        Soltar();
        if (novaSrc == IntPtr.Zero || Dono == null) return;
        IntPtr dest = new WindowInteropHelper(Dono).Handle;
        if (dest == IntPtr.Zero) return;
        IntPtr t;
        if (DwmRegisterThumbnail(dest, novaSrc, out t) == 0) { thumb = t; src = novaSrc; }
    }
    public void Soltar() { if (thumb != IntPtr.Zero) { try { DwmUnregisterThumbnail(thumb); } catch { } } thumb = IntPtr.Zero; src = IntPtr.Zero; }

    void Esconder() { var p = new DTP(); p.dwFlags = 0x8; p.fVisible = false; DwmUpdateThumbnailProperties(thumb, ref p); }

    // ponto no palco (coordenadas do Alvo) -> ponto na area interna da janela; false = fora da imagem
    public bool PontoNaFonte(Point q, out int x, out int y) {
        x = 0; y = 0;
        if (src == IntPtr.Zero || Alvo == null) return false;
        Nativo.RECT cr; if (!Janelas.GetClientRect(src, out cr)) return false;
        double sw = cr.R - cr.L, sh = cr.B - cr.T; if (sw < 2 || sh < 2) return false;
        Rect r = new Rect(0, 0, Alvo.ActualWidth, Alvo.ActualHeight);
        double[] rc = !Inteira && It != null && It.JanRecorte != null && It.JanRecorte.Length == 4 ? It.JanRecorte : new double[4];
        double sx0 = sw * rc[0], sy0 = sh * rc[1], cw = Math.Max(1, sw * (1 - rc[0] - rc[2])), ch = Math.Max(1, sh * (1 - rc[1] - rc[3]));
        string aj = Inteira ? "stretch" : It == null || string.IsNullOrEmpty(It.Ajuste) ? "fit" : It.Ajuste;
        double zoom = Inteira || It == null || It.Zoom <= 0 ? 1 : It.Zoom, px = Inteira || It == null ? 0 : It.PosX, py = Inteira || It == null ? 0 : It.PosY;
        double bw, bh;
        if (aj == "stretch") { bw = r.Width; bh = r.Height; }
        else { double s = aj == "fill" ? Math.Max(r.Width / cw, r.Height / ch) : Math.Min(r.Width / cw, r.Height / ch); bw = cw * s; bh = ch * s; }
        bw *= zoom; bh *= zoom;
        double cx = r.Width / 2 + px * r.Width, cy = r.Height / 2 + py * r.Height;
        Rect d = new Rect(cx - bw / 2, cy - bh / 2, bw, bh);
        if (!d.Contains(q) || !r.Contains(q)) return false;
        x = (int)Math.Round(sx0 + (q.X - d.X) / d.Width * cw); y = (int)Math.Round(sy0 + (q.Y - d.Y) / d.Height * ch);
        return true;
    }

    // posicao: a area do palco (Alvo) dentro do Dono, em pixels; o item da o ajuste/zoom/posicao e o recorte
    public void Atualizar() {
        if (thumb == IntPtr.Zero) return;
        try {
            if (!Janelas.IsWindow(src)) { Soltar(); return; }
            if (Dono == null || !Dono.IsVisible || Alvo == null || !Alvo.IsVisible || Opac <= 0.002) { Esconder(); return; }
            var ps = PresentationSource.FromVisual(Dono); if (ps == null || ps.CompositionTarget == null) { Esconder(); return; }
            Rect r = Alvo.TransformToAncestor(Dono).TransformBounds(new Rect(0, 0, Alvo.ActualWidth, Alvo.ActualHeight));
            r = Rect.Transform(r, ps.CompositionTarget.TransformToDevice);
            Nativo.RECT cr; if (!Janelas.GetClientRect(src, out cr)) { Esconder(); return; }
            double sw = cr.R - cr.L, sh = cr.B - cr.T; if (sw < 2 || sh < 2) { Esconder(); return; }
            double[] rc = !Inteira && It != null && It.JanRecorte != null && It.JanRecorte.Length == 4 ? It.JanRecorte : new double[4];
            double sx0 = sw * rc[0], sy0 = sh * rc[1], cw = Math.Max(1, sw * (1 - rc[0] - rc[2])), ch = Math.Max(1, sh * (1 - rc[1] - rc[3]));
            string aj = Inteira ? "stretch" : It == null || string.IsNullOrEmpty(It.Ajuste) ? "fit" : It.Ajuste;
            double zoom = Inteira || It == null || It.Zoom <= 0 ? 1 : It.Zoom, px = Inteira || It == null ? 0 : It.PosX, py = Inteira || It == null ? 0 : It.PosY;
            double bw, bh;
            if (aj == "stretch") { bw = r.Width; bh = r.Height; }
            else { double s = aj == "fill" ? Math.Max(r.Width / cw, r.Height / ch) : Math.Min(r.Width / cw, r.Height / ch); bw = cw * s; bh = ch * s; }
            bw *= zoom; bh *= zoom;
            double cx = r.X + r.Width / 2 + px * r.Width, cy = r.Y + r.Height / 2 + py * r.Height;
            Rect d = new Rect(cx - bw / 2, cy - bh / 2, bw, bh);
            Rect i = Rect.Intersect(d, r);
            if (i.IsEmpty || i.Width < 1 || i.Height < 1) { Esconder(); return; }
            var p = new DTP();
            p.dwFlags = 0x1 | 0x2 | 0x4 | 0x8 | 0x10;
            p.rcDestination.L = (int)Math.Round(i.X); p.rcDestination.T = (int)Math.Round(i.Y);
            p.rcDestination.R = (int)Math.Round(i.Right); p.rcDestination.B = (int)Math.Round(i.Bottom);
            p.rcSource.L = (int)Math.Round(sx0 + (i.X - d.X) / d.Width * cw); p.rcSource.T = (int)Math.Round(sy0 + (i.Y - d.Y) / d.Height * ch);
            p.rcSource.R = (int)Math.Round(sx0 + (i.Right - d.X) / d.Width * cw); p.rcSource.B = (int)Math.Round(sy0 + (i.Bottom - d.Y) / d.Height * ch);
            p.opacity = (byte)Math.Max(0, Math.Min(255, Math.Round(Opac * 255)));
            p.fVisible = true; p.fSourceClientAreaOnly = true;
            DwmUpdateThumbnailProperties(thumb, ref p);
        } catch { }
    }
}

// VU: uma barra por canal (verde / amarelo acima de -12 dB / vermelho acima de -3 dB), pico seguro 1,5 s, CLIP
public class VuBarras : FrameworkElement {
    float[] nivel = new float[0], pico = new float[0];
    DateTime[] picoT = new DateTime[0], clipT = new DateTime[0];
    string[] nomes = new string[0];
    static readonly Brush fundo = Ui.Cor("#0E0E0E"), trilho = Ui.Cor("#262626"), verde = Ui.Cor("#2EB84B"), amarelo = Ui.Cor("#E8C22E"), vermelho = Ui.Cor("#E53935"), branco = Ui.Cor("#F0F0F0"), cinza = Ui.Cor("#9A9A9A");
    public VuBarras() { Height = 58; Width = 60; SnapsToDevicePixels = true; }
    static double Frac(float v) { if (v <= 0.000001f) return 0; double db = 20 * Math.Log10(v); return Math.Max(0, Math.Min(1, (db + 60) / 60)); }
    public void Atualizar(float[] v, string[] nm) {
        int n = v == null ? 0 : v.Length;
        if (nivel.Length != n) { nivel = new float[n]; pico = new float[n]; picoT = new DateTime[n]; clipT = new DateTime[n]; for (int i = 0; i < n; i++) clipT[i] = DateTime.MinValue; }
        nomes = nm ?? new string[0];
        var agora = DateTime.Now;
        for (int i = 0; i < n; i++) {
            float x = v[i];
            nivel[i] = Math.Max(x, nivel[i] * 0.78f);
            if (x >= pico[i] || (agora - picoT[i]).TotalSeconds > 1.5) { pico[i] = x; picoT[i] = agora; }
            if (x >= 0.999f) clipT[i] = agora;
        }
        double w = Math.Max(60, n * 26 + 6);
        if (Math.Abs(Width - w) > 0.5) Width = w;
        InvalidateVisual();
    }
    protected override void OnRender(DrawingContext dc) {
        double h = ActualHeight, rot = 14, barH = Math.Max(4, h - rot - 4);
        dc.DrawRectangle(fundo, null, new Rect(0, 0, ActualWidth, h));
        double g12 = Frac((float)Math.Pow(10, -12 / 20.0)), g3 = Frac((float)Math.Pow(10, -3 / 20.0));
        var agora = DateTime.Now;
        double ppd = 1.0; try { ppd = VisualTreeHelper.GetDpi(this).PixelsPerDip; } catch { }
        for (int i = 0; i < nivel.Length; i++) {
            double x = 4 + i * 26, w = 20, y0 = 3;
            dc.DrawRectangle(trilho, null, new Rect(x, y0, w, barH));
            double f = Frac(nivel[i]);
            // de baixo para cima: verde ate -12, amarelo ate -3, vermelho acima
            double[] lim = { 0, g12, g3, 1 }; Brush[] cor = { verde, amarelo, vermelho };
            for (int k = 0; k < 3; k++) {
                double a = lim[k], b = Math.Min(f, lim[k + 1]);
                if (b <= a) break;
                dc.DrawRectangle(cor[k], null, new Rect(x, y0 + barH * (1 - b), w, barH * (b - a)));
            }
            double fp = Frac(pico[i]);
            if (fp > 0) dc.DrawRectangle(branco, null, new Rect(x, y0 + barH * (1 - fp), w, 2));
            if ((agora - clipT[i]).TotalSeconds < 2) dc.DrawRectangle(vermelho, null, new Rect(x - 1, 0, w + 2, 3));
            string nm = i < nomes.Length ? nomes[i] : (i + 1).ToString();
            var ft = new FormattedText(nm, CultureInfo.InvariantCulture, FlowDirection.LeftToRight, new Typeface("Segoe UI"), 10.5, cinza, ppd);
            dc.DrawText(ft, new Point(x + (w - ft.Width) / 2, y0 + barH + 1));
        }
    }
}

// colunas de detalhes da playlist (ordem do DetalhesPastas); Prioridade: as de menor numero saem primeiro quando falta largura
public static class Colunas {
    public static readonly string[] Titulo = { "Tipo", "Modifica\u00e7\u00e3o", "Cria\u00e7\u00e3o", "Tamanho", "Dura\u00e7\u00e3o", "Resolu\u00e7\u00e3o", "V\u00eddeo", "\u00c1udio", "Quadros" };
    public static readonly double[] Largura = { 130, 118, 118, 78, 70, 100, 82, 72, 62 };
    public static readonly int[] Prioridade = { 3, 1, 0, 5, 8, 7, 4, 2, 6 };   // Criacao some primeiro; Duracao por ultimo
    public static readonly bool[] Direita = { false, false, false, true, true, true, true, true, true };
    public static bool[] Visivel = new bool[9];
    public const double ESQ = 38 + 24 + 86 + 10;   // numero, marca, miniatura, margem do nome
    static readonly CultureInfo BR = new CultureInfo("pt-BR");
    static string Data(DateTime d) { return d == DateTime.MinValue ? "" : d.ToString("dd/MM/yyyy HH:mm"); }
    static string Bits(long b, bool mbps) { if (b <= 0) return ""; return mbps && b >= 1000000 ? (b / 1000000.0).ToString("0.0", BR) + " Mbps" : (b / 1000) + " kbps"; }
    public static string Tam(long b) {
        if (b < 0) return "";
        if (b >= 1L << 30) return (b / (double)(1L << 30)).ToString("0.0", BR) + " GB";
        if (b >= 1L << 20) return (b / (double)(1L << 20)).ToString("0.0", BR) + " MB";
        return Math.Max(1, b / 1024) + " KB";
    }
    public static string Valor(Item it, int c) {
        if (it.EhJanela) {
            if (c == 0) return "Janela ao vivo";
            if (c == 5 && it.JanH != IntPtr.Zero) { Nativo.RECT r; if (Janelas.GetClientRect(it.JanH, out r)) return (r.R - r.L) + " \u00d7 " + (r.B - r.T); }
            return "";
        }
        var m = it.Meta; if (m == null) return "";
        switch (c) {
            case 0: return m.Tipo;
            case 1: return Data(m.Mod);
            case 2: return Data(m.Cri);
            case 3: return Tam(m.Tamanho);
            case 4: TimeSpan d = m.Dur > TimeSpan.Zero ? m.Dur : it.Duracao; return d > TimeSpan.Zero ? Ui.Tempo(d) : "";
            case 5: return m.W > 0 && m.H > 0 ? m.W + " \u00d7 " + m.H : "";
            case 6: return Bits(m.VBits, true);
            case 7: return Bits(m.ABits, false);
            case 8: return m.Fps > 0 ? m.Fps.ToString("0.###", BR) : "";
        }
        return "";
    }
    // quais cabem na largura da lista (a coluna do nome fica com pelo menos 240)
    public static bool Ajustar(double larguraLista) {
        double livre = larguraLista - ESQ - 240 - 30;
        var nova = new bool[9];
        var ordem = new List<int>(); for (int i = 0; i < 9; i++) ordem.Add(i);
        ordem.Sort(delegate (int a, int b) { return Prioridade[b].CompareTo(Prioridade[a]); });   // as mais importantes primeiro
        foreach (int i in ordem) { if (livre >= Largura[i]) { nova[i] = true; livre -= Largura[i]; } }
        bool mudou = false; for (int i = 0; i < 9; i++) if (nova[i] != Visivel[i]) mudou = true;
        Visivel = nova;
        return mudou;
    }
    // cabecalho com as mesmas larguras das linhas
    public static Grid Cabecalho() {
        var g = new Grid(); g.Margin = new Thickness(3, 0, 3, 2);
        var c0 = new ColumnDefinition(); c0.Width = new GridLength(ESQ); g.ColumnDefinitions.Add(c0);
        var cn = new ColumnDefinition(); cn.Width = new GridLength(1, GridUnitType.Star); g.ColumnDefinitions.Add(cn);
        var tn = new TextBlock(); tn.Text = "Nome"; tn.Foreground = Ui.Cinza; tn.FontSize = 11.5; Grid.SetColumn(tn, 1); g.Children.Add(tn);
        for (int i = 0; i < 9; i++) {
            var cd = new ColumnDefinition(); cd.Width = Visivel[i] ? new GridLength(Largura[i]) : new GridLength(0); g.ColumnDefinitions.Add(cd);
            var tb = new TextBlock(); tb.Text = Titulo[i]; tb.Foreground = Ui.Cinza; tb.FontSize = 11.5; tb.Margin = new Thickness(6, 0, 6, 0);
            tb.TextAlignment = Direita[i] ? TextAlignment.Right : TextAlignment.Left; tb.TextTrimming = TextTrimming.CharacterEllipsis;
            Grid.SetColumn(tb, i + 2); g.Children.Add(tb);
        }
        return g;
    }
}

// linha da playlist (o proprio ListBoxItem)
public class Linha : ListBoxItem {
    TextBlock[] cols = new TextBlock[9];
    Grid grade;
    public Item It;
    TextBlock num = new TextBlock(), marca = new TextBlock(), nome = new TextBlock(), det = new TextBlock();
    Image mini = new Image();
    Border caixa = new Border();
    public Linha(Item it) {
        It = it; it.Linha = this;
        HorizontalContentAlignment = HorizontalAlignment.Stretch; Padding = new Thickness(1);
        caixa.BorderThickness = new Thickness(2); caixa.CornerRadius = new CornerRadius(Math.Min(3, Ui.Raio)); caixa.Padding = new Thickness(2);
        var g = new Grid();
        foreach (double w in new double[] { 38, 24, 86 }) { var cd = new ColumnDefinition(); cd.Width = new GridLength(w); g.ColumnDefinitions.Add(cd); }
        var cf = new ColumnDefinition(); cf.Width = new GridLength(1, GridUnitType.Star); g.ColumnDefinitions.Add(cf);
        grade = g;
        for (int i = 0; i < 9; i++) {
            var cd = new ColumnDefinition(); cd.Width = new GridLength(0); g.ColumnDefinitions.Add(cd);
            var tb = new TextBlock(); tb.VerticalAlignment = VerticalAlignment.Center; tb.Margin = new Thickness(6, 0, 6, 0); tb.FontSize = 12.5;
            tb.Foreground = Ui.Cinza; tb.TextTrimming = TextTrimming.CharacterEllipsis; tb.TextAlignment = Colunas.Direita[i] ? TextAlignment.Right : TextAlignment.Left;
            Grid.SetColumn(tb, i + 4); g.Children.Add(tb); cols[i] = tb;
        }
        num.VerticalAlignment = VerticalAlignment.Center; num.HorizontalAlignment = HorizontalAlignment.Right; num.Margin = new Thickness(0, 0, 6, 0);
        num.Foreground = Ui.Cinza; num.FontSize = 14;
        marca.VerticalAlignment = VerticalAlignment.Center; marca.HorizontalAlignment = HorizontalAlignment.Center; marca.FontSize = 15;
        Grid.SetColumn(marca, 1);
        var mb = new Border(); mb.Width = 80; mb.Height = 45; mb.Background = Brushes.Black; Grid.SetColumn(mb, 2);
        mini.Stretch = Stretch.Uniform; RenderOptions.SetBitmapScalingMode(mini, BitmapScalingMode.HighQuality); mb.Child = mini;
        var sp = new StackPanel(); sp.VerticalAlignment = VerticalAlignment.Center; sp.Margin = new Thickness(10, 0, 0, 0); Grid.SetColumn(sp, 3);
        nome.FontSize = 14; nome.TextTrimming = TextTrimming.CharacterEllipsis;
        det.FontSize = 12; det.Foreground = Ui.Azul; det.TextTrimming = TextTrimming.CharacterEllipsis;
        sp.Children.Add(nome); sp.Children.Add(det);
        g.Children.Add(num); g.Children.Add(marca); g.Children.Add(mb); g.Children.Add(sp);
        caixa.Child = g;
        Content = caixa;
        ToolTip = it.Arquivo;
    }
    public void Atualizar(int idx, bool noAr, bool prox) {
        num.Text = (idx + 1).ToString();
        marca.Text = noAr ? "\u25CF" : prox ? "\u25B6" : "";
        marca.Foreground = noAr ? Ui.Vermelho : Ui.Verde;
        caixa.BorderBrush = noAr ? Ui.Vermelho : prox ? Ui.Verde : Brushes.Transparent;
        string n; if (It.EhJanela) n = "\u25AD " + It.JanTitulo; else { try { n = Path.GetFileName(It.Arquivo); } catch { n = It.Arquivo; } }
        nome.Text = (It.Problema ? "\u26A0 " : "") + n + (It.Falta ? (It.EhJanela ? "   (janela n\u00e3o encontrada: abra o programa)" : "   (n\u00e3o encontrado)") : It.ErroAbrir ? (It.EhVideo ? "   (v\u00eddeo n\u00e3o abre: converta para MP4 H.264)" : "   (n\u00e3o abre)") : "");
        nome.Foreground = It.Problema ? (Ui.T.Claro ? Ui.Cor("#C62828") : Ui.Cor("#FF5A5A")) : Ui.Texto;
        if (It.EhVideo && !It.Pronto) {
            det.Text = It.Estado == "convertendo"
                ? "\u23f3 convertendo para MP4 (o Windows n\u00e3o abre o original)" + (It.Progresso >= 0 ? "   " + It.Progresso + "%" : "...") + "   \u00b7   ainda n\u00e3o vai ao ar"
                : "\u23f3 verificando o v\u00eddeo...";
            det.Foreground = Ui.Amarelo; det.Visibility = Visibility.Visible;
        } else if (It.EhJanela) {
            det.Foreground = Ui.Azul;
            double[] rc = It.JanRecorte ?? new double[4];
            bool recorte = rc[0] + rc[1] + rc[2] + rc[3] > 0.0001;
            string q = It.TextoEnquadramento();
            det.Text = "\u25B6 JANELA AO VIVO   \u00b7   " + It.JanProcesso + (recorte ? "   \u00b7   com recorte" : "") + (q != "" ? "   \u00b7   " + q : "");
            det.Visibility = Visibility.Visible;
        } else if (It.EhVideo) {
            det.Foreground = Ui.Azul;
            string d = "\u25B6 V\u00cdDEO" + (!string.IsNullOrEmpty(It.Convertido) ? " (convertido)" : "") + (It.Duracao > TimeSpan.Zero ? "  " + Ui.Tempo(It.Duracao) : "") + "   \u00b7   ao terminar: " + It.TextoFim() +
                (It.VidVolume < 0.995 ? "   \u00b7   volume " + (int)Math.Round(It.VidVolume * 100) + "%" : "");
            string q = It.TextoEnquadramento();
            det.Text = d + (q != "" ? "   ?   " + q : ""); det.Visibility = Visibility.Visible;
        } else {
            string q = It.TextoEnquadramento();
            det.Foreground = Ui.Azul; det.Text = q; det.Visibility = q != "" ? Visibility.Visible : Visibility.Collapsed;
        }
        for (int i = 0; i < 9; i++) {
            double w = Colunas.Visivel[i] ? Colunas.Largura[i] : 0;
            if (grade.ColumnDefinitions[i + 4].Width.Value != w) grade.ColumnDefinitions[i + 4].Width = new GridLength(w);
            string v = Colunas.Visivel[i] ? Colunas.Valor(It, i) : "";
            if (cols[i].Text != v) cols[i].Text = v;
        }
        if (mini.Source != It.Mini) mini.Source = It.Mini;
        int rm = (((It.MiniRot + It.Rotacao) % 360) + 360) % 360;
        mini.LayoutTransform = rm == 0 ? Transform.Identity : new RotateTransform(rm);
    }
}

// fila de trabalho com prioridade: frente = importado agora / linha visivel; um item colocado de novo invalida a
// entrada antiga (numero de sequencia), entao promover nao repete trabalho
public class FilaPrio {
    readonly object trava = new object();
    readonly LinkedList<KeyValuePair<Item, int>> fila = new LinkedList<KeyValuePair<Item, int>>();
    readonly Dictionary<Item, int> seq = new Dictionary<Item, int>();
    int n;
    void Por(Item it, bool frente) {
        n++; seq[it] = n;
        var e = new KeyValuePair<Item, int>(it, n);
        if (frente) fila.AddFirst(e); else fila.AddLast(e);
    }
    public void Add(Item it, bool frente) { if (it == null) return; lock (trava) { Por(it, frente); Monitor.PulseAll(trava); } }
    // lote mantendo a ordem da lista (na frente: o primeiro do lote sai primeiro)
    public void AddLote(IList<Item> lst, bool frente) {
        lock (trava) {
            if (frente) { for (int i = lst.Count - 1; i >= 0; i--) if (lst[i] != null) Por(lst[i], true); }
            else { foreach (var it in lst) if (it != null) Por(it, false); }
            Monitor.PulseAll(trava);
        }
    }
    public bool Pendente(Item it) { lock (trava) return seq.ContainsKey(it); }
    public Item Take() {
        lock (trava) {
            while (true) {
                while (fila.Count == 0) Monitor.Wait(trava);
                var e = fila.First.Value; fila.RemoveFirst();
                int s;
                if (seq.TryGetValue(e.Key, out s) && s == e.Value) { seq.Remove(e.Key); return e.Key; }
            }
        }
    }
}

public class Prog {
    const string FMT = "OlgaPlaybackItens";
    public const string VERSAO = "2.0.4";
    public static string PastaPrograma = "";   // onde esta o Playback.ps1 (o ffmpeg.exe do instalador fica junto)
    Application app;
    Dispatcher disp;
    public WF.NotifyIcon Tray;
    WF.ContextMenuStrip menu;
    Window ctl, saida;
    Palco palcoSaida;
    Visor vProx, vNoAr;
    ListBox lista;
    TextBlock tShow, tSaida, tFade, tPlaylist, tStCoringa, tStCmd, tStAviso, tTempoVid;
    Botao bGo, bVoltar, bPular, bBlack, bCoringa, bImportar, bRemover, bMenu, bPlay, bInicioVid;
    Grid barraVid; Border barraVidCheia;
    DispatcherTimer tSalvar, tPoll, tPosCtl, tTempo;
    EventWaitHandle evMostrar;

    List<Item> itens = new List<Item>();
    int idxNoAr = -1, idxProx = 0;
    bool black, coringa, fimPreto;
    Item itemNoAr; bool noArRemovido;
    Carga cargaNoAr, cargaProx, cargaCoringa;
    Item cargaProxItem; int seqProx;
    List<Carga> vivos = new List<Carga>();                 // videos abertos (players)
    Dictionary<Carga, DispatcherTimer> rampas = new Dictionary<Carga, DispatcherTimer>();
    Dictionary<Carga, double> rampaAlvo = new Dictionary<Carga, double>();
    Dictionary<Carga, Action> rampaFim = new Dictionary<Carga, Action>();   // o que fazer ao chegar (o pedido mais novo vale)
    string arqCoringa = "";
    DateTime ultimoGo = DateTime.MinValue;
    string ultimoCmd = "", aviso = ""; bool avisoErro; DateTime avisoAte = DateTime.MaxValue;
    string telaCfg = "auto"; bool modoJanela, semTela; Tela telaAtual;
    int W = 1920, H = 1080;
    int fadeMs = 0, fadeUltimo = 1000;
    bool somenteLeitura, fechandoSaida, avisouBandeja, checando;
    bool ativo = true;   // false = repouso: so o icone, nada no projetor
    int contaPoll;
    string nomeShow = "";
    Dictionary<string, object> raizExtra;
    string pasta, arqJson;
    FilaPrio filaMini = new FilaPrio(), filaMeta = new FilaPrio();
    HashSet<Item> tentouMini = new HashSet<Item>();   // so na thread da tela
    Queue<Item> filaValid = new Queue<Item>(); bool validando;
    BlockingCollection<Item> filaConv = new BlockingCollection<Item>();
    string ffmpeg, ffprobe, pastaConv;
    IntPtr hIco = IntPtr.Zero; string chaveIco = "";
    Point dragIni; Linha dragLinha; bool dragPend;
    Window editor; bool semFadeUmaVez;
    Border cabCol;    // cabecalho das colunas de detalhes
    bool recriando;   // trocando o tema: a janela de controle antiga pode fechar de verdade
    DateTime proxEstender = DateTime.MinValue;   // proxima tentativa de impor a tela estendida
    string arqShow = ""; bool alterado;       // arquivo .olgashow atual; mudancas nao salvas nele
    // janela ao vivo (DWM): saida, NO AR e PROXIMA
    Vitrine vjSaida = new Vitrine(), vjNoAr = new Vitrine(), vjProx = new Vitrine();
    Vitrine vvProx = new Vitrine();   // video (mpv) da PROXIMA: miniatura inteira
    DispatcherTimer tVideo; DateTime ultStats = DateTime.MinValue; Nativo.RECT ultHosp; bool renderLigado; DateTime ultVit = DateTime.Now;
    Grid linhaVideo, linhaJanela; Botao bTeclado, bLevar; TextBlock tJanInfo;
    IntPtr tecladoEm = IntPtr.Zero;   // janela que esta com o teclado (F12 devolve)
    // modo sessao proprio
    bool sessaoPropria;               // a sessao do proprio Playback esta ligada
    Mutex mxAtivo, mxPropria;         // Local\OLGA_Playback_Ativo (ModoSessao liga sozinho) / Local\OLGA_Playback_SessaoPropria
    Botao bSessao, bMouse; int contaSessao;
    bool mouseSolto;                  // MOUSE solto pelo botao (so ate a sessao desligar)
    string travaMSAntes;              // TravarNaSessao do ModoSessao antes de o botao soltar (para devolver)
    string listaProjetor = null;
    Dictionary<IntPtr, Janelas.LUGAR> levadas = new Dictionary<IntPtr, Janelas.LUGAR>();   // janelas que o Playback levou ao projetor: onde estavam
    DispatcherTimer tJanela;
    // painel AUDIO
    Grid painelAudio; Botao bAudioCab, bSaidaAudio, bFormato, bTom, bRetorno; VuBarras vu; TextBlock tAudioInfo;
    DispatcherTimer tAudio; int contaAudio;
    OlgaPlaybackAudio.Ret.RaMotor retorno;
    int tomCanal = -1; OlgaPlaybackAudio.Tom.TomFormato tomFmt; bool tomCiclo; DateTime tomCicloT = DateTime.MinValue; double tomDur = 4;
    System.Speech.Synthesis.SpeechSynthesizer voz;
    string[] vuNomes = new string[0]; string vuId = "";

    public Prog(bool repouso) {
        ativo = !repouso;
        pasta = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), @"OLGA\Playback");
        try { Directory.CreateDirectory(pasta); } catch { }
        arqJson = Path.Combine(pasta, "atual.json");
        app = new Application(); app.ShutdownMode = ShutdownMode.OnExplicitShutdown;
        disp = Dispatcher.CurrentDispatcher;
        app.DispatcherUnhandledException += delegate (object s, DispatcherUnhandledExceptionEventArgs e) {
            Log(e.Exception.ToString()); e.Handled = true;
            try { Aviso("erro interno (detalhes em erro.log)", true); } catch { }
        };
        Ui.Aplicar(Tema.Achar(Reg.S("Tema", "olga")));
        telaCfg = Reg.S("TelaSaida", "auto");
        modoJanela = Reg.I("SaidaJanela", 0) == 1;
        fadeMs = Math.Max(0, Reg.I("Fade", 0));
        fadeUltimo = Math.Max(250, Reg.I("FadeUltimo", fadeMs > 0 ? fadeMs : 1000));
        var t0 = AlvoSaida(); if (t0 != null) { W = t0.W; H = t0.H; }

        CriarControle();
        CriarTray();
        CarregarJson();
        CarregarCoringa();
        CriarSaida();
        AtualizarTela();
        ReconstruirLista();
        FilaLote(itens, false);
        var th = new Thread(TrabalhoMini); th.IsBackground = true; th.Priority = ThreadPriority.BelowNormal;
        th.SetApartmentState(ApartmentState.STA);   // miniatura do Explorador (COM)
        th.Start();
        var thm = new Thread(TrabalhoMeta); thm.IsBackground = true; thm.Priority = ThreadPriority.BelowNormal;
        thm.SetApartmentState(ApartmentState.STA);  // sistema de propriedades do Windows (COM)
        thm.Start();
        if (!MpvApi.Carregar(PastaPrograma)) Log("mpv: " + MpvApi.Problema);
        AcharFfmpeg();
        pastaConv = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), @"OLGA\Playback\convertidos");
        var tc = new Thread(TrabalhoConv); tc.IsBackground = true; tc.Priority = ThreadPriority.BelowNormal; tc.Start();
        PreCarregarProx();
        AtualizarTudo();
        foreach (var it in itens) if (it.EhVideo) Validar(it);   // o Windows abre? (senao converte)
        if (Reg.S("Sessao_Ligado", "0") == "1") { try { RestaurarSessao(); } catch (Exception ex) { Log("restaurar sessao: " + ex.Message); } }
        else FundoPreto.Sincronizar(false);   // fundo preto que sobrou de uma queda

        tSalvar = new DispatcherTimer(); tSalvar.Interval = TimeSpan.FromSeconds(1);
        tSalvar.Tick += delegate { tSalvar.Stop(); SalvarAgora(); };
        tPosCtl = new DispatcherTimer(); tPosCtl.Interval = TimeSpan.FromMilliseconds(600);
        tPosCtl.Tick += delegate { tPosCtl.Stop(); SalvarPosCtl(); };
        tJanela = new DispatcherTimer(DispatcherPriority.Render); tJanela.Interval = TimeSpan.FromMilliseconds(30);
        tJanela.Tick += delegate { TickJanelas(); };
        tJanela.Start();
        // videos (mpv): eventos (abriu / falhou) e fim do video
        tVideo = new DispatcherTimer(DispatcherPriority.Render); tVideo.Interval = TimeSpan.FromMilliseconds(40);
        tVideo.Tick += delegate {
            foreach (var cv in vivos.ToArray()) {
                if (cv.Player != null) { try { cv.Player.Poll(); } catch (Exception ex) { Log("mpv poll: " + ex.Message); } }
                // seguranca: video que nao esta no ar, nem na PROXIMA, nem no editor, nem saindo (fade): fecha
                if (cv != cargaNoAr && cv != cargaProx && !cv.Editor && !rampas.ContainsKey(cv)) FecharVideo(cv);
            }
            // diagnostico: a cada 5 s com video tocando no ar, os numeros do mpv no video.log
            if (cargaNoAr != null && cargaNoAr.Player != null && cargaNoAr.Tocando && (DateTime.Now - ultStats).TotalSeconds >= 5) {
                ultStats = DateTime.Now;
                try {
                    string est = cargaNoAr.Player.Estatisticas();
                    if (est != "") {
                        string arq = Path.Combine(pasta, "video.log");
                        var fi = new FileInfo(arq); if (fi.Exists && fi.Length > 2000000) File.Delete(arq);
                        File.AppendAllText(arq, DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + " " + Path.GetFileName(cargaNoAr.Player.Arquivo) + " " + est + "\r\n");
                    }
                } catch { }
            }
        };
        tVideo.Start();
        if (!MpvApi.Ok) Aviso("v\u00eddeos n\u00e3o v\u00e3o tocar: " + MpvApi.Problema, true, 0);
        tAudio = new DispatcherTimer(); tAudio.Interval = TimeSpan.FromMilliseconds(50);
        tAudio.Tick += delegate { TickAudio(); };
        tAudio.Start();
        tPoll = new DispatcherTimer(); tPoll.Interval = TimeSpan.FromSeconds(1);
        tPoll.Tick += delegate {
            AtualizarTela();
            if (aviso != "" && DateTime.Now > avisoAte) { aviso = ""; StatusAviso(); }
            if (++contaPoll % 2 == 0) ChecarArquivos();
            DevolverJanelas();
            PublicarJanelasNoProjetor();
            AtualizarSessao();
            AlinharCabecalho();
            if (cargaNoAr != null && cargaNoAr.Janela && !Janelas.IsWindow(cargaNoAr.Hwnd) && aviso.IndexOf("janela no ar") < 0) Aviso("a janela no ar foi fechada (a sa\u00edda mostra preto)", true, 0);
        };
        tPoll.Start();
        tTempo = new DispatcherTimer(); tTempo.Interval = TimeSpan.FromMilliseconds(200);
        tTempo.Tick += delegate { AtualizarVideoUi(); };
        tTempo.Start();
        SystemEvents.DisplaySettingsChanged += delegate { try { disp.BeginInvoke(new Action(AtualizarTela)); } catch { } };

        // segunda instancia: so mostra o controle
        evMostrar = new EventWaitHandle(false, EventResetMode.AutoReset, @"Local\OLGA_Playback_Mostrar");
        var tm = new Thread(delegate () {
            while (true) { try { evMostrar.WaitOne(); disp.BeginInvoke(new Action(Ativar)); } catch { return; } }
        });
        tm.IsBackground = true; tm.Start();

        AtualizarSessao();
        if (somenteLeitura) Aviso("atual.json de vers\u00e3o mais nova: aberto s\u00f3 para leitura (nada ser\u00e1 salvo)", true, 0);
        if (ativo) MostrarControle();
    }

    // sai do repouso: saida no projetor + controle
    void Ativar() {
        if (!ativo) { ativo = true; proxEstender = DateTime.MinValue; Cmd("abrir"); AtualizarTela(); AtualizarTudo(); AtualizarSessao(); }
        MostrarControle();
        string pend = Reg.S("AbrirShow", "");
        if (pend != "") { Reg.Set("AbrirShow", ""); AbrirShow(pend, true); }
    }

    public void AbrirShowExterno(string arq) { Ativar(); AbrirShow(arq, true); }

    // volta ao repouso: apaga a saida, para o video e libera o projetor (a playlist e a proxima ficam)
    void Recolher() {
        if (!ativo) return;
        if (ForaDoPreto() && !Confirmar("A sa\u00edda vai apagar e o projetor fica livre. Recolher?")) return;
        ativo = false;
        black = false; coringa = false; fimPreto = false;
        cargaNoAr = null; itemNoAr = null; noArRemovido = false; idxNoAr = -1;
        SalvarPosCtl();
        ctl.Hide();
        Cmd("recolher");
        SairTeclado(false);
        DevolverJanelas();
        AtualizarSessao();
        AtualizarTela();
        AtualizarTudo();
        try { Tray.ShowBalloonTip(2500, "Playback OLGA", "Em repouso: projetor livre. Clique no \u00edcone para abrir de novo.", WF.ToolTipIcon.Info); } catch { }
    }

    public void Rodar() { app.Run(); }

    void Log(string t) {
        try { File.AppendAllText(Path.Combine(pasta, "erro.log"), DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + " " + t + "\r\n"); } catch { }
    }

    // ================= janela de controle =================
    void CriarControle() {
        ctl = new Window();
        ctl.Title = "Playback OLGA";
        ctl.Width = 1100; ctl.Height = 860; ctl.MinWidth = 760; ctl.MinHeight = 580;
        ctl.Background = Ui.Fundo; ctl.Foreground = Ui.Texto;
        ctl.FontFamily = Ui.Fonte; ctl.FontSize = 13;
        ctl.WindowStartupLocation = WindowStartupLocation.CenterScreen;
        ctl.AllowDrop = true;

        var raiz = new Grid();
        foreach (var gl in new GridLength[] { GridLength.Auto, new GridLength(3, GridUnitType.Star), GridLength.Auto, GridLength.Auto, GridLength.Auto, new GridLength(4, GridUnitType.Star), GridLength.Auto, GridLength.Auto }) {
            var rd = new RowDefinition(); rd.Height = gl; raiz.RowDefinitions.Add(rd);
        }
        raiz.RowDefinitions[1].MinHeight = 200; raiz.RowDefinitions[5].MinHeight = 120;

        // cabecalho
        var topo = new DockPanel(); topo.Background = Ui.Barra; topo.LastChildFill = true;
        bMenu = new Botao("\u2630", 17); bMenu.Width = 46; bMenu.ToolTip = "Menu";
        bMenu.Clique = delegate { MontarMenu(); Point p = bMenu.PointToScreen(new Point(0, bMenu.ActualHeight)); menu.Show((int)p.X, (int)p.Y); };
        DockPanel.SetDock(bMenu, Dock.Right); topo.Children.Add(bMenu);
        tSaida = new TextBlock(); tSaida.VerticalAlignment = VerticalAlignment.Center; tSaida.FontWeight = FontWeights.Bold; tSaida.FontSize = 14; tSaida.Margin = new Thickness(0, 0, 14, 0);
        DockPanel.SetDock(tSaida, Dock.Right); topo.Children.Add(tSaida);
        tFade = new TextBlock(); tFade.VerticalAlignment = VerticalAlignment.Center; tFade.FontWeight = FontWeights.Bold; tFade.FontSize = 14; tFade.Margin = new Thickness(0, 0, 22, 0);
        tFade.Cursor = Cursors.Hand; tFade.ToolTip = "Transi\u00e7\u00e3o de GO, BLACK e CORINGA. Clique ou tecla F: alterna fade / corte.";
        tFade.MouseLeftButtonDown += delegate { CmdFade(); };
        DockPanel.SetDock(tFade, Dock.Right); topo.Children.Add(tFade);
        bMouse = new Botao("\uD83D\uDD12 MOUSE PRESO", 12); bMouse.Height = 30; bMouse.Margin = new Thickness(2, 4, 16, 4); bMouse.CorAceso = Ui.Cor("#B86200");
        bMouse.Clique = CmdMouse;
        bSessao = new Botao("SESS\u00c3O", 12); bSessao.Height = 30; bSessao.Margin = new Thickness(2, 4, 2, 4); bSessao.CorAceso = Ui.Cor("#1F7A35");
        bSessao.Clique = delegate { Reg.Set("ModoSessao", Reg.I("ModoSessao", 1) == 1 ? 0 : 1); AtualizarSessao(); Cmd(Reg.I("ModoSessao", 1) == 1 ? "modo sess\u00e3o ligado" : "modo sess\u00e3o desligado"); AtualizarTudo(); };
        DockPanel.SetDock(bMouse, Dock.Right); topo.Children.Add(bMouse);
        DockPanel.SetDock(bSessao, Dock.Right); topo.Children.Add(bSessao);
        var esq = new StackPanel(); esq.Orientation = Orientation.Horizontal; esq.VerticalAlignment = VerticalAlignment.Center; esq.Margin = new Thickness(10, 6, 0, 6);
        var tit = new TextBlock(); tit.Text = "Playback OLGA"; tit.FontSize = 17; tit.FontWeight = FontWeights.Bold; tit.Foreground = Ui.Acento;
        tShow = new TextBlock(); tShow.Margin = new Thickness(16, 0, 0, 0); tShow.VerticalAlignment = VerticalAlignment.Center; tShow.Foreground = Ui.Cinza;
        esq.Children.Add(tit); esq.Children.Add(tShow);
        topo.Children.Add(esq);
        Grid.SetRow(topo, 0); raiz.Children.Add(topo);

        // monitores + BLACK / CORINGA
        var mon = new Grid(); mon.Margin = new Thickness(6, 6, 6, 0);
        foreach (var gl in new GridLength[] { new GridLength(1, GridUnitType.Star), new GridLength(1, GridUnitType.Star), new GridLength(170) }) {
            var cd = new ColumnDefinition(); cd.Width = gl; mon.ColumnDefinitions.Add(cd);
        }
        vProx = new Visor(); vProx.Moldura.BorderBrush = Ui.Verde; vProx.P.Tamanho(W, H);
        vjProx.Dono = ctl; vjProx.Alvo = vProx.P;
        vvProx.Inteira = true; vvProx.Dono = ctl; vvProx.Alvo = vProx.P;
        vProx.Moldura.PreviewMouseDown += delegate (object s, MouseButtonEventArgs e) { if (CliqueNaJanela(vjProx, vProx.P, e)) e.Handled = true; };
        vProx.Moldura.ToolTip = "Duplo clique: enquadramento da PR\u00d3XIMA (tecla E)";
        vProx.Moldura.MouseLeftButtonDown += delegate (object s, MouseButtonEventArgs e) {
            if (e.ClickCount == 2 && idxProx < itens.Count) { e.Handled = true; AbrirEditor(new List<Item> { itens[idxProx] }); }
        };
        vNoAr = new Visor(); vNoAr.Moldura.BorderBrush = Ui.Vermelho; vNoAr.P.Tamanho(W, H);
        vjNoAr.Dono = ctl; vjNoAr.Alvo = vNoAr.P;
        vNoAr.Moldura.PreviewMouseDown += delegate (object s, MouseButtonEventArgs e) { if (CliqueNaJanela(vjNoAr, vNoAr.P, e)) e.Handled = true; };
        Grid.SetColumn(vNoAr, 1);
        mon.Children.Add(vProx); mon.Children.Add(vNoAr);
        var lado = new Grid(); lado.Margin = new Thickness(4, 26, 0, 22);
        lado.RowDefinitions.Add(new RowDefinition()); lado.RowDefinitions.Add(new RowDefinition());
        bBlack = new Botao("BLACK\n(B)", 20); bBlack.Clique = CmdBlack; bBlack.ToolTip = "Preto na sa\u00edda (liga/desliga). Tecla B ou ponto. V\u00eddeo no ar pausa.";
        bCoringa = new Botao("CORINGA\n(C)", 20); bCoringa.Clique = CmdCoringa;
        Grid.SetRow(bCoringa, 1);
        lado.Children.Add(bBlack); lado.Children.Add(bCoringa);
        Grid.SetColumn(lado, 2); mon.Children.Add(lado);
        Grid.SetRow(mon, 1); raiz.Children.Add(mon);

        // linha do video no ar: PLAY/PAUSE, INICIO, barra de tempo, tempo
        var lv = new Grid(); lv.Margin = new Thickness(8, 0, 8, 2); linhaVideo = lv;
        foreach (var gl in new GridLength[] { new GridLength(150), new GridLength(130), new GridLength(1, GridUnitType.Star), new GridLength(250) }) {
            var cd = new ColumnDefinition(); cd.Width = gl; lv.ColumnDefinitions.Add(cd);
        }
        bPlay = new Botao("\u25B6  PLAY  (P)", 14); bPlay.Height = 38; bPlay.Clique = CmdPlay; bPlay.ToolTip = "Toca / pausa o v\u00eddeo no ar (tecla P).";
        bInicioVid = new Botao("\u23EE  IN\u00cdCIO  (R)", 14); bInicioVid.Height = 38; bInicioVid.Clique = CmdInicioVideo; bInicioVid.ToolTip = "Volta o v\u00eddeo no ar para o come\u00e7o (tecla R).";
        Grid.SetColumn(bInicioVid, 1);
        barraVid = new Grid(); barraVid.Height = 20; barraVid.Margin = new Thickness(10, 0, 10, 0); barraVid.VerticalAlignment = VerticalAlignment.Center;
        barraVid.Background = Ui.Borda; barraVid.Cursor = Cursors.Hand; barraVid.ToolTip = "Clique para ir a este ponto do v\u00eddeo";
        barraVidCheia = new Border(); barraVidCheia.Background = Ui.Vermelho; barraVidCheia.HorizontalAlignment = HorizontalAlignment.Left; barraVidCheia.Width = 0;
        barraVid.Children.Add(barraVidCheia);
        barraVid.MouseLeftButtonDown += delegate (object s, MouseButtonEventArgs e) {
            if (barraVid.ActualWidth > 0) CmdIrPara(e.GetPosition(barraVid).X / barraVid.ActualWidth);
        };
        Grid.SetColumn(barraVid, 2);
        tTempoVid = new TextBlock(); tTempoVid.VerticalAlignment = VerticalAlignment.Center; tTempoVid.FontSize = 15; tTempoVid.FontWeight = FontWeights.Bold;
        tTempoVid.FontFamily = Ui.FonteMono;
        Grid.SetColumn(tTempoVid, 3);
        lv.Children.Add(bPlay); lv.Children.Add(bInicioVid); lv.Children.Add(barraVid); lv.Children.Add(tTempoVid);
        Grid.SetRow(lv, 2); raiz.Children.Add(lv);
        // linha da JANELA (no lugar da do video quando ha janela no ar ou na PROXIMA)
        linhaJanela = new Grid(); linhaJanela.Margin = new Thickness(8, 0, 8, 2); linhaJanela.Visibility = Visibility.Collapsed;
        foreach (var gl in new GridLength[] { new GridLength(250), new GridLength(250), new GridLength(1, GridUnitType.Star) }) { var cd = new ColumnDefinition(); cd.Width = gl; linhaJanela.ColumnDefinitions.Add(cd); }
        bTeclado = new Botao("\u2328  TECLADO \u2192 JANELA", 13); bTeclado.Height = 38; bTeclado.CorAceso = Ui.Cor("#1E6FD9"); bTeclado.Clique = CmdTeclado;
        bTeclado.ToolTip = "Manda teclado e passador para a janela (espa\u00e7o, setas, F para tela cheia...). F12 ou clique no Playback devolve.";
        bLevar = new Botao("\u25B2  LEVAR PARA O PROJETOR", 13); bLevar.Height = 38; bLevar.Clique = CmdLevarJanela;
        bLevar.ToolTip = "Leva a janela para o projetor, maximizada atr\u00e1s da sa\u00edda: a tela cheia dela acontece l\u00e1 e n\u00e3o cobre esta tela.";
        Grid.SetColumn(bLevar, 1);
        tJanInfo = new TextBlock(); tJanInfo.VerticalAlignment = VerticalAlignment.Center; tJanInfo.Margin = new Thickness(10, 0, 0, 0); tJanInfo.Foreground = Ui.Cinza; tJanInfo.TextWrapping = TextWrapping.Wrap;
        Grid.SetColumn(tJanInfo, 2);
        linhaJanela.Children.Add(bTeclado); linhaJanela.Children.Add(bLevar); linhaJanela.Children.Add(tJanInfo);
        Grid.SetRow(linhaJanela, 2); raiz.Children.Add(linhaJanela);

        // VOLTAR / GO / PULAR
        var tr = new Grid(); tr.Margin = new Thickness(8, 2, 8, 6);
        foreach (var gl in new GridLength[] { new GridLength(1, GridUnitType.Star), new GridLength(2, GridUnitType.Star), new GridLength(1, GridUnitType.Star) }) {
            var cd = new ColumnDefinition(); cd.Width = gl; tr.ColumnDefinitions.Add(cd);
        }
        bVoltar = new Botao("|\u25C0\u25C0  VOLTAR", 16); bVoltar.Height = 58; bVoltar.Clique = CmdVoltar; bVoltar.ToolTip = "Pr\u00f3xima = item anterior (n\u00e3o mexe no ar). Esquerda, Cima ou PageUp.";
        bGo = new Botao("GO   (Espa\u00e7o)", 24); bGo.Height = 58; bGo.Clique = CmdGo;
        bGo.CorNormal = Ui.Cor("#1F7A35"); bGo.CorSobre = Ui.Cor("#279443"); bGo.Pintar();
        bGo.ToolTip = "P\u00f5e a PR\u00d3XIMA no ar (desliga BLACK e CORINGA). V\u00eddeo entra tocando.";
        bPular = new Botao("PULAR  \u25B6\u25B6|", 16); bPular.Height = 58; bPular.Clique = CmdPular; bPular.ToolTip = "Pr\u00f3xima = item seguinte (n\u00e3o mexe no ar). Direita, Baixo ou PageDown.";
        Grid.SetColumn(bGo, 1); Grid.SetColumn(bPular, 2);
        tr.Children.Add(bVoltar); tr.Children.Add(bGo); tr.Children.Add(bPular);
        Grid.SetRow(tr, 3); raiz.Children.Add(tr);

        // cabecalho da playlist
        var ph = new DockPanel(); ph.Margin = new Thickness(10, 2, 8, 2);
        bRemover = new Botao("Remover", 13); bRemover.Clique = RemoverSelecionados; bRemover.ToolTip = "Remove os itens selecionados (Delete)";
        bImportar = new Botao("+ Importar", 13); bImportar.Clique = ImportarDialogo; bImportar.ToolTip = "Importar imagens e v\u00eddeos (Ctrl+I). Tamb\u00e9m d\u00e1 para arrastar arquivos e pastas para a lista.";
        var bPasta = new Botao("+ Pasta", 13); bPasta.Clique = ImportarPastaDialogo; bPasta.ToolTip = "Importar pasta(s) inteira(s), com as subpastas (Ctrl+Shift+I)";
        DockPanel.SetDock(bRemover, Dock.Right); DockPanel.SetDock(bPasta, Dock.Right); DockPanel.SetDock(bImportar, Dock.Right);
        var bJanela = new Botao("+ Janela", 13); bJanela.Clique = EscolherJanela; bJanela.ToolTip = "Uma janela do Windows ao vivo na sa\u00edda (navegador, YouTube, PowerPoint...)";
        DockPanel.SetDock(bJanela, Dock.Right);
        ph.Children.Add(bRemover); ph.Children.Add(bJanela); ph.Children.Add(bPasta); ph.Children.Add(bImportar);
        tPlaylist = new TextBlock(); tPlaylist.FontWeight = FontWeights.Bold; tPlaylist.FontSize = 14; tPlaylist.VerticalAlignment = VerticalAlignment.Center; tPlaylist.Foreground = Ui.TextoForte;
        ph.Children.Add(tPlaylist);
        Grid.SetRow(ph, 4); raiz.Children.Add(ph);

        // playlist
        lista = new ListBox();
        lista.Margin = new Thickness(8, 0, 8, 6);
        lista.SelectionMode = SelectionMode.Extended;
        lista.Background = Ui.Lista; lista.Foreground = Ui.Texto; lista.BorderBrush = Ui.Borda;
        lista.AllowDrop = true;
        ScrollViewer.SetHorizontalScrollBarVisibility(lista, ScrollBarVisibility.Disabled);
        lista.AddHandler(ScrollViewer.ScrollChangedEvent, new ScrollChangedEventHandler(delegate (object s, ScrollChangedEventArgs e) {
            PriorizarVisiveis(e.VerticalOffset, e.ViewportHeight);
        }));
        lista.PreviewMouseLeftButtonDown += ListaMouseDown;
        lista.PreviewMouseLeftButtonUp += delegate {
            if (dragPend && dragLinha != null) { lista.SelectedItems.Clear(); dragLinha.IsSelected = true; }
            dragPend = false; dragLinha = null;
        };
        lista.PreviewMouseMove += ListaMouseMove;
        lista.DragOver += delegate (object s, DragEventArgs e) {
            e.Effects = e.Data.GetDataPresent(DataFormats.FileDrop) ? DragDropEffects.Copy : e.Data.GetDataPresent(FMT) ? DragDropEffects.Move : DragDropEffects.None;
            e.Handled = true;
        };
        lista.Drop += delegate (object s, DragEventArgs e) {
            int pos = IndiceDrop(e.GetPosition(lista));
            if (e.Data.GetDataPresent(DataFormats.FileDrop)) { var fs = e.Data.GetData(DataFormats.FileDrop) as string[]; if (fs != null) Importar(fs, pos); }
            else if (e.Data.GetDataPresent(FMT)) { var l = e.Data.GetData(FMT) as List<Item>; if (l != null) Mover(l, pos); }
            e.Handled = true;
        };
        lista.ContextMenu = CriarMenuLista();
        var blocoLista = new DockPanel(); blocoLista.Margin = new Thickness(8, 0, 8, 6);
        lista.Margin = new Thickness(0);
        cabCol = new Border(); cabCol.Padding = new Thickness(0, 2, 0, 0); cabCol.Child = Colunas.Cabecalho();
        DockPanel.SetDock(cabCol, Dock.Top); blocoLista.Children.Add(cabCol); blocoLista.Children.Add(lista);
        lista.SizeChanged += delegate {
            if (Colunas.Ajustar(lista.ActualWidth)) { cabCol.Child = Colunas.Cabecalho(); AtualizarLinhas(); }
            AlinharCabecalho();
        };
        Grid.SetRow(blocoLista, 5); raiz.Children.Add(blocoLista);

        // barra de status
        var st = new StackPanel(); st.Orientation = Orientation.Horizontal; st.Background = Ui.Barra;
        tStCoringa = new TextBlock(); tStCoringa.Margin = new Thickness(10, 5, 0, 5);
        tStCmd = new TextBlock(); tStCmd.Margin = new Thickness(24, 5, 0, 5);
        tStAviso = new TextBlock(); tStAviso.Margin = new Thickness(24, 5, 10, 5); tStAviso.FontWeight = FontWeights.Bold;
        st.Children.Add(tStCoringa); st.Children.Add(tStCmd); st.Children.Add(tStAviso);
        Grid.SetRow(st, 7); raiz.Children.Add(st);
        var pa = CriarPainelAudio(); Grid.SetRow(pa, 6); raiz.Children.Add(pa);

        ctl.Content = raiz;

        ctl.PreviewKeyDown += Teclas;
        ctl.Closing += delegate (object s, System.ComponentModel.CancelEventArgs e) {
            if (recriando) return;
            e.Cancel = true;
            SalvarPosCtl();
            ctl.Hide();
            Reg.Set("Controle_Visivel", 0);
            if (!avisouBandeja) {
                avisouBandeja = true;
                try { Tray.ShowBalloonTip(3000, "Playback OLGA", "Continua na bandeja. A sa\u00edda segue como est\u00e1.", WF.ToolTipIcon.Info); } catch { }
            }
        };
        ctl.SourceInitialized += delegate {
            RestaurarPosCtl();
            var hs = HwndSource.FromHwnd(new WindowInteropHelper(ctl).Handle);
            if (hs != null) hs.AddHook(delegate (IntPtr hwnd, int msg, IntPtr wp, IntPtr lp, ref bool tratado) {
                if (msg == 0x0312 && wp.ToInt32() == 0xB012) { tratado = true; SairTeclado(true); }   // WM_HOTKEY (F12)
                return IntPtr.Zero;
            });
        };
        ctl.Activated += delegate { if (tecladoEm != IntPtr.Zero) SairTeclado(false); };
        ctl.LocationChanged += delegate { if (tPosCtl != null) { tPosCtl.Stop(); tPosCtl.Start(); } };
        ctl.SizeChanged += delegate { if (tPosCtl != null) { tPosCtl.Stop(); tPosCtl.Start(); } };
        ctl.DragOver += delegate (object s, DragEventArgs e) { e.Effects = e.Data.GetDataPresent(DataFormats.FileDrop) ? DragDropEffects.Copy : DragDropEffects.None; e.Handled = true; };
        ctl.Drop += delegate (object s, DragEventArgs e) {
            if (!e.Data.GetDataPresent(DataFormats.FileDrop)) return;
            var fs = e.Data.GetData(DataFormats.FileDrop) as string[]; if (fs != null) Importar(fs, PosInsercao());
        };
    }

    void RestaurarPosCtl() {
        int x = Reg.I("Controle_X", int.MinValue), y = Reg.I("Controle_Y", int.MinValue), w = Reg.I("Controle_W", 0), h = Reg.I("Controle_H", 0);
        if (x == int.MinValue || y == int.MinValue || w < 400 || h < 300) return;
        bool naTela = false;
        foreach (var t in Nativo.Telas()) {
            int ix = Math.Min(x + w, t.X + t.W) - Math.Max(x, t.X), iy = Math.Min(y + h, t.Y + t.H) - Math.Max(y, t.Y);
            if (ix >= 150 && iy >= 80) naTela = true;
        }
        if (!naTela) return;
        Nativo.SetWindowPos(new WindowInteropHelper(ctl).Handle, IntPtr.Zero, x, y, w, h, 0x0004 | 0x0010);
    }

    void SalvarPosCtl() {
        if (ctl == null || !ctl.IsVisible || ctl.WindowState != WindowState.Normal) return;
        Nativo.RECT r;
        if (!Nativo.GetWindowRect(new WindowInteropHelper(ctl).Handle, out r)) return;
        Reg.Set("Controle_X", r.L); Reg.Set("Controle_Y", r.T); Reg.Set("Controle_W", r.R - r.L); Reg.Set("Controle_H", r.B - r.T);
    }

    void MostrarControle() {
        ctl.Show();
        if (ctl.WindowState == WindowState.Minimized) ctl.WindowState = WindowState.Normal;
        ctl.Activate();
        ctl.Topmost = true; ctl.Topmost = false;
        ctl.Focus();
        Reg.Set("Controle_Visivel", 1);
    }

    // ================= teclado =================
    void Teclas(object s, KeyEventArgs e) {
        Key k = e.Key == Key.System ? e.SystemKey : e.Key;
        var mod = Keyboard.Modifiers;
        if (mod == ModifierKeys.Control && k == Key.I) { e.Handled = true; ImportarDialogo(); return; }
        if (mod == (ModifierKeys.Control | ModifierKeys.Shift) && k == Key.I) { e.Handled = true; ImportarPastaDialogo(); return; }
        if (mod == ModifierKeys.Control && k == Key.S) { e.Handled = true; SalvarShow(); return; }
        if (mod == ModifierKeys.Control && k == Key.O) { e.Handled = true; AbrirShowDialogo(); return; }
        if (mod != ModifierKeys.None) return;
        switch (k) {
            case Key.Space: e.Handled = true; if (!e.IsRepeat) CmdGo(); break;
            case Key.Right: case Key.Down: case Key.PageDown: e.Handled = true; CmdPular(); break;
            case Key.Left: case Key.Up: case Key.PageUp: e.Handled = true; CmdVoltar(); break;
            case Key.B: case Key.OemPeriod: case Key.Decimal: e.Handled = true; if (!e.IsRepeat) CmdBlack(); break;
            case Key.C: e.Handled = true; if (!e.IsRepeat) CmdCoringa(); break;
            case Key.P: case Key.MediaPlayPause: e.Handled = true; if (!e.IsRepeat) CmdPlay(); break;
            case Key.R: e.Handled = true; if (!e.IsRepeat) CmdInicioVideo(); break;
            case Key.F: e.Handled = true; if (!e.IsRepeat) CmdFade(); break;
            case Key.E: e.Handled = true; if (!e.IsRepeat) AbrirEditor(); break;
            case Key.Home: e.Handled = true; CmdInicio(); break;
            case Key.Delete: if (lista.IsKeyboardFocusWithin) { e.Handled = true; if (!e.IsRepeat) RemoverSelecionados(); } break;
            case Key.Escape: e.Handled = true; break;   // de proposito: nada
        }
    }

    // ================= comandos =================
    void Cmd(string nome) { ultimoCmd = nome + "  " + DateTime.Now.ToString("HH:mm:ss"); }

    void CmdGo() { GoInterno(false); }

    void GoInterno(bool auto) {
        if (!auto && (DateTime.Now - ultimoGo).TotalMilliseconds < 300) return;
        ultimoGo = DateTime.Now;
        int n = itens.Count;
        if (idxProx >= n) return;
        var it = itens[idxProx];
        string nome = NomeArq(it.Arquivo);
        if (it.EhJanela) {
            IntPtr hj = AcharJanela(it);
            if (hj == IntPtr.Zero) {
                it.Falta = true;
                Aviso((auto ? "GO autom\u00e1tico" : "GO") + " ignorado: janela n\u00e3o encontrada (" + it.JanTitulo + "). Abra o programa. A sa\u00edda n\u00e3o mudou.", true);
                AtualizarTudo(); return;
            }
            Janelas.Restaurar(hj);
            if (it.JanProjetor) LevarJanela(it, hj, false);
            var cj = new Carga(); cj.Janela = true; cj.Hwnd = hj; cj.It = it;
            cargaNoAr = cj; itemNoAr = it; noArRemovido = false; fimPreto = false;
            idxNoAr = idxProx; idxProx++;
            black = false; coringa = false;
            Cmd((auto ? "GO auto " : "GO ") + (idxNoAr + 1) + " (janela)");
            AtualizarNoAr(); PreCarregarProx(); AtualizarTudo(); RolarProx(); AgendarSalvarEstado(); DevolverJanelas();
            return;
        }
        if (it.Falta || !File.Exists(it.Arquivo)) {
            it.Falta = true;
            Aviso((auto ? "GO autom\u00e1tico" : "GO") + " ignorado: arquivo n\u00e3o encontrado (" + nome + "). A sa\u00edda n\u00e3o mudou.", true);
            AtualizarTudo(); return;
        }
        if (it.EhVideo && !it.Pronto) {
            Aviso((auto ? "GO autom\u00e1tico" : "GO") + " ignorado: " + nome + " ainda " + (it.Estado == "convertendo" ? "convertendo" + (it.Progresso >= 0 ? " (" + it.Progresso + "%)" : "") : "sendo verificado") + ". A sa\u00edda n\u00e3o mudou.", true);
            AtualizarTudo(); return;
        }
        Carga c;
        if (it.EhVideo) {
            c = cargaProxItem == it && cargaProx != null && cargaProx.Video && cargaProx != cargaNoAr ? cargaProx : CriarVideo(it);
            if (c.Erro != null) {
                Aviso((auto ? "GO autom\u00e1tico" : "GO") + " ignorado: " + c.Erro + " (" + nome + "). A sa\u00edda n\u00e3o mudou.", true);
                AtualizarTudo(); return;
            }
            if (cargaProx == c) { cargaProx = null; cargaProxItem = null; }
            c.Player.Volume = fadeMs > 0 ? 0 : VolumeDe(c);
            c.Player.Loop = it.VidLoop;
            c.Player.Geometria(it, W, H);
            c.Terminou = false; c.Tocando = true;
            c.Player.Play();
        } else {
            c = cargaProxItem == it && cargaProx != null && cargaProx.Bmp != null ? cargaProx : null;
            if (c == null) c = Imagens.Carregar(it.Arquivo, W, H, it);   // ainda nao pre-carregou: carrega agora
            if (c.Bmp == null) {
                it.Falta = !File.Exists(it.Arquivo); it.ErroAbrir = !it.Falta;
                Aviso((auto ? "GO autom\u00e1tico" : "GO") + " ignorado: " + (c.Erro ?? "erro") + " (" + nome + "). A sa\u00edda n\u00e3o mudou.", true);
                AtualizarTudo(); return;
            }
            c.It = it;
        }
        cargaNoAr = c; itemNoAr = it; noArRemovido = false; fimPreto = false;
        idxNoAr = idxProx; idxProx++;
        black = false; coringa = false;
        Cmd((auto ? "GO auto " : "GO ") + (idxNoAr + 1));
        AtualizarNoAr();            // a saida primeiro
        PreCarregarProx();
        AtualizarTudo();
        RolarProx();
        AgendarSalvarEstado();
        DevolverJanelas();
    }

    void CmdPular() {
        int n = itens.Count; int novo = Math.Min(idxProx + 1, n);
        if (novo == idxProx) return;
        idxProx = novo; Cmd("PULAR"); PreCarregarProx(); AtualizarTudo(); RolarProx(); AgendarSalvarEstado();
    }

    void CmdVoltar() {
        int novo = Math.Max(idxProx - 1, 0);
        if (novo == idxProx) return;
        idxProx = novo; Cmd("VOLTAR"); PreCarregarProx(); AtualizarTudo(); RolarProx(); AgendarSalvarEstado();
    }

    void CmdInicio() {
        if (idxProx == 0) return;
        idxProx = 0; Cmd("IN\u00cdCIO"); PreCarregarProx(); AtualizarTudo(); RolarProx(); AgendarSalvarEstado();
    }

    void CmdBlack() { black = !black; Cmd(black ? "BLACK liga" : "BLACK desliga"); AtualizarTudo(); }

    void CmdCoringa() {
        if (cargaCoringa == null && !coringa) { Aviso("sem imagem coringa: defina no menu (Imagem coringa...)", true); return; }
        coringa = !coringa; Cmd(coringa ? "CORINGA liga" : "CORINGA desliga"); AtualizarTudo();
    }

    void CmdFade() { DefinirFade(fadeMs > 0 ? 0 : fadeUltimo); }

    void DefinirFade(int ms) {
        fadeMs = Math.Max(0, ms);
        if (fadeMs > 0) { fadeUltimo = fadeMs; Reg.Set("FadeUltimo", fadeUltimo); }
        Reg.Set("Fade", fadeMs);
        Cmd(fadeMs > 0 ? "FADE " + TextoFade(fadeMs) : "CORTE");
        AtualizarTudo();
    }

    static string TextoFade(int ms) { return (ms / 1000.0).ToString("0.#", new CultureInfo("pt-BR")) + " s"; }

    void DefinirProx(Item it) {
        int i = itens.IndexOf(it); if (i < 0) return;
        idxProx = i; Cmd("PR\u00d3XIMA = " + (i + 1)); PreCarregarProx(); AtualizarTudo(); AgendarSalvarEstado();
    }

    void RolarProx() { if (idxProx < itens.Count) lista.ScrollIntoView(itens[idxProx].Linha); }

    bool CoringaNoAr() { return coringa && cargaCoringa != null; }
    bool ForaDoPreto() { return !black && (CoringaNoAr() || (cargaNoAr != null && !fimPreto)); }

    // ================= video =================
    double VolumeDe(Carga c) { return c.It == null ? 1.0 : Math.Max(0, Math.Min(1, c.It.VidVolume)); }

    // video: um mpv (janela propria atras da saida), aberto parado no 1o quadro e mudo
    Carga CriarVideo(Item it) {
        var c = new Carga(); c.Video = true; c.Externo = true; c.It = it;
        var r = LugarHospede();
        var p = new MpvVideo(it.ArquivoTocar, r.L, r.T, r.R - r.L, r.B - r.T);
        c.Player = p;
        p.Geometria(it, W, H);
        p.Loop = it.VidLoop;
        p.AoAbrir = delegate {
            c.Aberto = true;
            if (p.VW > 0 && p.VH > 0) { c.PW = p.VW; c.PH = p.VH; }
            if (p.Dur > TimeSpan.Zero) { c.Dur = p.Dur; it.Duracao = c.Dur; }
            it.ErroAbrir = false;
            if (c.AoAbrir != null) { try { c.AoAbrir(); } catch { } }
            if (it.Linha != null) AtualizarLinhas();
            AtualizarVisorProx();
        };
        p.AoFalhar = delegate (string motivo) { c.Erro = "V\u00cdDEO N\u00c3O ABRE"; c.Tocando = false; FalhaVideo(c, motivo); };
        p.AoTerminar = delegate { FimVideo(c); };
        vivos.Add(c);
        if (p.Falhou) {   // falhou ja ao criar (sem libmpv...): o GO ve o erro na hora
            c.Erro = "V\u00cdDEO N\u00c3O ABRE"; string m = p.Erro;
            disp.BeginInvoke(new Action(delegate { FalhaVideo(c, m); }));
        }
        return c;
    }

    // onde ficam as janelas dos videos: no projetor, atras da saida (o mpv acompanha a frequencia dessa tela);
    // fora do ar (repouso, janela de teste, sem segunda tela): fora de todas as telas, para nao aparecerem
    Nativo.RECT LugarHospede() {
        var r = new Nativo.RECT();
        if (ativo && !modoJanela && telaAtual != null) { r.L = telaAtual.X; r.T = telaAtual.Y; r.R = telaAtual.X + telaAtual.W; r.B = telaAtual.Y + telaAtual.H; return r; }
        int dir = 0; foreach (var t in Nativo.Telas()) dir = Math.Max(dir, t.X + t.W);
        r.L = dir + 400; r.T = 0; r.R = r.L + W; r.B = H;
        return r;
    }
    void PosicionarHospedes(bool forcar) {
        var r = LugarHospede();
        if (!forcar && r.L == ultHosp.L && r.T == ultHosp.T && r.R == ultHosp.R && r.B == ultHosp.B) return;
        ultHosp = r;
        foreach (var c in vivos.ToArray()) {
            if (c.Player == null) continue;
            c.Player.Posicionar(r.L, r.T, r.R - r.L, r.B - r.T);
            if (c.It != null) c.Player.Geometria(c.It, W, H);
        }
    }

    // quadro do video para o editor de enquadramento (o editor trabalha com imagem)
    Carga QuadroVideo(Item it) {
        if (ffmpeg == null) { var e = new Carga(); e.Erro = "sem o ffmpeg para tirar um quadro do v\u00eddeo"; return e; }
        string png = Path.Combine(Path.GetTempPath(), "olga_playback_quadro.png");
        foreach (string ss in new string[] { "1", "0" }) {
            try {
                if (File.Exists(png)) File.Delete(png);
                var psi = new System.Diagnostics.ProcessStartInfo(ffmpeg, "-v error -ss " + ss + " -i \"" + it.Arquivo + "\" -frames:v 1 -y \"" + png + "\"");
                psi.UseShellExecute = false; psi.CreateNoWindow = true; psi.RedirectStandardError = true;
                using (var pr = System.Diagnostics.Process.Start(psi)) { pr.StandardError.ReadToEnd(); pr.WaitForExit(20000); }
                if (File.Exists(png) && new FileInfo(png).Length > 0) {
                    var c = Imagens.Carregar(png, W * 2, H * 2, null);
                    if (c.Bmp != null) return c;
                }
            } catch (Exception ex) { Log("quadro do video: " + ex.Message); }
        }
        var f = new Carga(); f.Erro = "n\u00e3o consegui tirar um quadro do v\u00eddeo"; return f;
    }

    // o mpv nao abriu o arquivo: item marcado (vermelho), sai da PROXIMA; no ar, avisa
    void FalhaVideo(Carga c, string motivo) {
        if (c.Editor) return;
        var it = c.It;
        Log("video " + it.ArquivoTocar + ": " + motivo);
        it.ErroAbrir = true;
        if (c == cargaNoAr) Aviso("v\u00eddeo n\u00e3o abre: " + NomeArq(it.Arquivo) + " (" + motivo + ")", true, 0);
        else Aviso("v\u00eddeo n\u00e3o abre: " + NomeArq(it.Arquivo) + " (" + motivo + ")", true);
        if (c == cargaProx) { cargaProx = null; }
        if (c != cargaNoAr) FecharVideo(c);
        AtualizarTudo();
    }

    // ================= verificar / converter videos (ffmpeg) =================
    void AcharFfmpeg() {
        var cand = new List<string>();
        if (!string.IsNullOrEmpty(PastaPrograma)) cand.Add(Path.Combine(PastaPrograma, "ffmpeg.exe"));
        cand.Add(@"C:\ffmpeg\bin\ffmpeg.exe");
        cand.Add(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles), @"OLGA DCP Hub\ffmpeg.exe"));
        foreach (var d in (Environment.GetEnvironmentVariable("PATH") ?? "").Split(';')) { try { if (d.Trim() != "") cand.Add(Path.Combine(d.Trim(), "ffmpeg.exe")); } catch { } }
        foreach (var f in cand) {
            try {
                if (!File.Exists(f)) continue;
                ffmpeg = f;
                string pr = Path.Combine(Path.GetDirectoryName(f), "ffprobe.exe");
                ffprobe = File.Exists(pr) ? pr : null;
                return;
            } catch { }
        }
    }

    // video novo na lista: o Windows abre? (um por vez; abrir so a imagem e pouco tempo)
    // 2.0: o mpv abre o que o Windows nao abria; o erro (se houver) aparece ao abrir na PROXIMA/no GO
    void Validar(Item it) { it.Estado = ""; it.Progresso = -1; }

    void ProxValid() {
        if (validando || filaValid.Count == 0) return;
        var it = filaValid.Dequeue();
        if (!itens.Contains(it)) { ProxValid(); return; }
        string conv = CaminhoConv(it.Arquivo);
        if (conv != null && File.Exists(conv)) it.Convertido = conv;   // ja convertido antes: reaproveita
        validando = true;
        var p = new MediaPlayer(); p.Volume = 0;
        bool feito = false;
        var t = new DispatcherTimer(); t.Interval = TimeSpan.FromSeconds(15);
        Action<bool, string> fim = delegate (bool ok, string motivo) {
            if (feito) return; feito = true; t.Stop();
            if (ok && p.NaturalDuration.HasTimeSpan) it.Duracao = p.NaturalDuration.TimeSpan;
            try { p.Close(); } catch { }
            validando = false;
            if (ok) { it.Estado = ""; it.ErroAbrir = false; if (itens.IndexOf(it) == idxProx) PreCarregarProx(); }
            else { Log("verificar " + it.ArquivoTocar + ": " + motivo); Converter(it); }
            AtualizarTudo();
            ProxValid();
        };
        p.MediaOpened += delegate { fim(p.NaturalVideoWidth > 0, "sem imagem"); };
        p.MediaFailed += delegate (object s, ExceptionEventArgs e) { fim(false, e.ErrorException != null ? e.ErrorException.Message : "?"); };
        t.Tick += delegate { fim(false, "demorou demais para abrir"); };
        t.Start();
        try { p.Open(new Uri(it.ArquivoTocar)); } catch (Exception ex) { fim(false, ex.Message); }
    }

    // copia convertida: nome do original + marca da origem (caminho, tamanho, data) -> mesma origem reaproveita
    string CaminhoConv(string arq) {
        try {
            var fi = new FileInfo(arq);
            string chave = fi.FullName.ToLowerInvariant() + "|" + fi.Length + "|" + fi.LastWriteTimeUtc.Ticks;
            string h;
            using (var md5 = System.Security.Cryptography.MD5.Create())
                h = BitConverter.ToString(md5.ComputeHash(Encoding.UTF8.GetBytes(chave))).Replace("-", "").Substring(0, 10).ToLowerInvariant();
            return Path.Combine(pastaConv, Path.GetFileNameWithoutExtension(arq) + "_" + h + ".mp4");
        } catch { return null; }
    }

    void Converter(Item it) {
        if (ffmpeg == null) { Recusar(it, "o Windows n\u00e3o abre e n\u00e3o achei o ffmpeg para converter"); return; }
        if (it.Estado == "convertendo") return;
        it.Estado = "convertendo"; it.Progresso = -1; it.ErroAbrir = false;
        try { filaConv.Add(it); } catch { }
        AtualizarTudo();
    }

    // tira da lista um arquivo que nao da para tocar
    void Recusar(Item it, string motivo) {
        Log("recusado " + it.Arquivo + ": " + motivo);
        Aviso("recusado (saiu da lista): " + NomeArq(it.Arquivo) + " - " + motivo, true, 20);
        if (!itens.Contains(it)) return;
        if (it == itemNoAr && cargaNoAr != null) { it.Estado = ""; it.ErroAbrir = true; AtualizarTudo(); return; }   // nao mexe no ar
        RemoverItens(new List<Item> { it });
    }

    void TrabalhoConv() {
        foreach (var it in filaConv.GetConsumingEnumerable()) {
            string orig = it.Arquivo, dest = CaminhoConv(orig), erro = null;
            var item = it;
            try {
                if (dest == null) throw new Exception("caminho");
                if (!File.Exists(dest)) {
                    Directory.CreateDirectory(pastaConv);
                    double dur = Duracao(orig);
                    string tmp = dest + ".parcial.mp4";
                    erro = RodarFfmpeg(orig, tmp, true, dur, item);
                    if (erro != null) erro = RodarFfmpeg(orig, tmp, false, dur, item);   // sem NVIDIA: libx264
                    if (erro == null) { if (File.Exists(dest)) File.Delete(dest); File.Move(tmp, dest); }
                    else { try { File.Delete(tmp); } catch { } }
                }
            } catch (Exception ex) { erro = ex.Message; }
            string e2 = erro, d2 = dest;
            try {
                disp.BeginInvoke(new Action(delegate {
                    item.Progresso = -1;
                    if (e2 != null) { item.Estado = ""; Recusar(item, "nem o ffmpeg conseguiu converter"); Log("ffmpeg " + orig + ": " + e2); return; }
                    item.Convertido = d2; item.Estado = ""; item.ErroAbrir = false;
                    Aviso("v\u00eddeo convertido e pronto: " + NomeArq(orig), false);
                    FilaMini(item);
                    if (itens.IndexOf(item) == idxProx) { cargaProxItem = null; PreCarregarProx(); }
                    AtualizarTudo(); AgendarSalvarEstado();
                }));
            } catch { }
        }
    }

    double Duracao(string arq) {
        if (ffprobe == null) return DuracaoPeloFfmpeg(arq);
        try {
            var psi = new System.Diagnostics.ProcessStartInfo(ffprobe, "-v error -show_entries format=duration -of default=nw=1:nk=1 \"" + arq + "\"");
            psi.UseShellExecute = false; psi.CreateNoWindow = true; psi.RedirectStandardOutput = true;
            using (var pr = System.Diagnostics.Process.Start(psi)) {
                string o = pr.StandardOutput.ReadToEnd(); pr.WaitForExit(15000);
                double d; return double.TryParse(o.Trim(), NumberStyles.Float, CultureInfo.InvariantCulture, out d) ? d : 0;
            }
        } catch { return 0; }
    }

    // sem ffprobe (o instalador so leva o ffmpeg): le a linha "Duration: hh:mm:ss.xx" do ffmpeg -i
    double DuracaoPeloFfmpeg(string arq) {
        try {
            var psi = new System.Diagnostics.ProcessStartInfo(ffmpeg, "-hide_banner -nostdin -i \"" + arq + "\"");
            psi.UseShellExecute = false; psi.CreateNoWindow = true; psi.RedirectStandardError = true;
            using (var pr = System.Diagnostics.Process.Start(psi)) {
                string o = pr.StandardError.ReadToEnd(); pr.WaitForExit(15000);
                var m = System.Text.RegularExpressions.Regex.Match(o, @"Duration:\s*(\d+):(\d+):(\d+(?:\.\d+)?)");
                if (!m.Success) return 0;
                return int.Parse(m.Groups[1].Value) * 3600 + int.Parse(m.Groups[2].Value) * 60 + double.Parse(m.Groups[3].Value, CultureInfo.InvariantCulture);
            }
        } catch { return 0; }
    }

    // MP4 H.264 + AAC, 4:2:0 8 bits (o que o Windows toca), mesma resolucao e quadros; null = deu certo
    string RodarFfmpeg(string orig, string tmp, bool nvenc, double dur, Item item) {
        string v = nvenc ? "-c:v h264_nvenc -preset p5 -rc vbr -cq 17 -b:v 0 -maxrate 80M -bufsize 160M"
                         : "-c:v libx264 -preset fast -crf 16";
        string args = "-y -hide_banner -nostdin -nostats -i \"" + orig + "\" -map 0:v:0 -map 0:a:0? " + v +
            " -vf \"scale=trunc(iw/2)*2:trunc(ih/2)*2,format=yuv420p\" -c:a aac -b:a 320k -movflags +faststart -progress pipe:1 \"" + tmp + "\"";
        var psi = new System.Diagnostics.ProcessStartInfo(ffmpeg, args);
        psi.UseShellExecute = false; psi.CreateNoWindow = true; psi.RedirectStandardOutput = true; psi.RedirectStandardError = true;
        var err = new StringBuilder();
        using (var pr = new System.Diagnostics.Process()) {
            pr.StartInfo = psi;
            pr.ErrorDataReceived += delegate (object s, System.Diagnostics.DataReceivedEventArgs e) { if (e.Data != null) { lock (err) { err.AppendLine(e.Data); if (err.Length > 8000) err.Remove(0, err.Length - 8000); } } };
            pr.Start(); pr.BeginErrorReadLine();
            int ultimo = -1;
            string linha;
            while ((linha = pr.StandardOutput.ReadLine()) != null) {
                if (dur > 0 && linha.StartsWith("out_time_us=")) {
                    long us; if (!long.TryParse(linha.Substring(12), out us)) continue;
                    int pc = (int)Math.Max(0, Math.Min(99, us / 10000.0 / dur));
                    if (pc != ultimo) {
                        ultimo = pc;
                        try { disp.BeginInvoke(new Action(delegate { item.Progresso = pc; AtualizarLinhas(); if (itens.IndexOf(item) == idxProx) AtualizarVisorProx(); })); } catch { }
                    }
                }
            }
            pr.WaitForExit();
            if (pr.ExitCode == 0 && File.Exists(tmp) && new FileInfo(tmp).Length > 0) return null;
            string e2; lock (err) e2 = err.ToString();
            return "codigo " + pr.ExitCode + ": " + (e2.Length > 600 ? e2.Substring(e2.Length - 600) : e2);
        }
    }

    void FecharVideo(Carga c) {
        if (c == null || !c.Video) return;
        DispatcherTimer t;
        if (rampas.TryGetValue(c, out t)) { t.Stop(); rampas.Remove(c); rampaAlvo.Remove(c); }
        rampaFim.Remove(c);
        try { c.Player.Stop(); c.Player.Close(); } catch { }
        if (c.VS != null) c.VS.Soltar(); if (c.VN != null) c.VN.Soltar();
        if (cargaProx == c || vvProx.Fonte == (c.Player != null ? c.Player.Janela : IntPtr.Zero)) vvProx.Soltar();
        c.Tocando = false;
        vivos.Remove(c);
    }

    // video que saiu do ar: fecha depois do fade (se nao voltou a ser usado)
    void FecharDepois(Carga c) {
        var t = new DispatcherTimer(); t.Interval = TimeSpan.FromMilliseconds(150);
        t.Tick += delegate { t.Stop(); if (c != cargaNoAr && c != cargaProx) FecharVideo(c); };
        t.Start();
    }

    // muda o volume aos poucos (acompanha o fade); fim roda ao chegar
    void Rampa(Carga c, double alvo, Action fim) {
        if (c.Player == null) return;
        double ja;
        // ja indo para la: so troca o que fazer ao chegar (ex.: BLACK pediu 'pausar', o Recolher pede 'fechar')
        if (rampaAlvo.TryGetValue(c, out ja) && Math.Abs(ja - alvo) < 0.001) { if (fim != null) rampaFim[c] = fim; return; }
        DispatcherTimer velho;
        if (rampas.TryGetValue(c, out velho)) { velho.Stop(); rampas.Remove(c); rampaAlvo.Remove(c); rampaFim.Remove(c); }
        double de = c.Player.Volume;
        if (fadeMs <= 0 || Math.Abs(de - alvo) < 0.01) { c.Player.Volume = alvo; if (fim != null) fim(); return; }
        var ini = DateTime.Now; int ms = fadeMs;
        var t = new DispatcherTimer(DispatcherPriority.Render); t.Interval = TimeSpan.FromMilliseconds(30);
        t.Tick += delegate {
            double f = Math.Min(1, (DateTime.Now - ini).TotalMilliseconds / ms);
            try { c.Player.Volume = de + (alvo - de) * f; } catch { }
            if (f >= 1) {
                t.Stop(); rampas.Remove(c); rampaAlvo.Remove(c);
                Action fz; if (!rampaFim.TryGetValue(c, out fz)) fz = null; rampaFim.Remove(c);
                if (fz != null) fz();
            }
        };
        rampas[c] = t; rampaAlvo[c] = alvo; if (fim != null) rampaFim[c] = fim;
        t.Start();
    }

    // som: so o video que o publico ve toca com som; debaixo de BLACK/CORINGA pausa; o que saiu do ar fecha
    void AjustarAudio() {
        Carga aud = !black && !CoringaNoAr() && !fimPreto && cargaNoAr != null && cargaNoAr.Video ? cargaNoAr : null;
        foreach (var c in vivos.ToArray()) {
            if (c.Editor) continue;                           // previa do editor: muda, parada
            if (c == cargaProx && c != cargaNoAr) continue;   // PROXIMA: aberta, parada, sem som
            var cc = c;
            if (c == aud) Rampa(c, VolumeDe(c), null);
            else if (c == cargaNoAr) Rampa(c, 0, delegate {
                if (cc == cargaNoAr && cc.Tocando && (black || CoringaNoAr())) { cc.Player.Pause(); cc.Tocando = false; }
            });
            else Rampa(c, 0, delegate { FecharDepois(cc); });
        }
    }

    void FimVideo(Carga c) {
        c.Terminou = true; c.Tocando = false;
        if (c != cargaNoAr) return;
        var it = c.It;
        if (it != null && it.VidLoop) { c.Player.Position = TimeSpan.Zero; c.Player.Play(); c.Tocando = true; c.Terminou = false; return; }
        string fim = it == null ? "proximo" : it.VidFim;
        if (black || CoringaNoAr()) { c.Player.Pause(); AtualizarVideoUi(); return; }
        if (fim == "preto") { fimPreto = true; Cmd("fim do v\u00eddeo: preto"); AtualizarTudo(); return; }
        if (fim == "proximo" || string.IsNullOrEmpty(fim)) {
            if (idxProx < itens.Count) { GoInterno(true); if (cargaNoAr != c) return; }
            else Aviso("fim do v\u00eddeo e fim da lista: fica no \u00faltimo quadro", false);
        }
        c.Player.Pause();   // segura o ultimo quadro
        AtualizarVideoUi();
    }

    void CmdPlay() {
        var c = cargaNoAr;
        if (c == null || !c.Video) return;
        if (c.Erro != null) return;
        if (black || CoringaNoAr()) { Aviso("saia do BLACK / CORINGA para tocar o v\u00eddeo", true); return; }
        if (c.Tocando) { c.Player.Pause(); c.Tocando = false; Cmd("PAUSE"); }
        else {
            if (c.Terminou || fimPreto) { c.Player.Position = TimeSpan.Zero; c.Terminou = false; fimPreto = false; }
            c.Player.Play(); c.Tocando = true; Cmd("PLAY");
        }
        AtualizarTudo();
    }

    void CmdInicioVideo() {
        var c = cargaNoAr;
        if (c == null || !c.Video || c.Erro != null) return;
        c.Player.Position = TimeSpan.Zero; c.Terminou = false;
        if (fimPreto) fimPreto = false;
        Cmd("v\u00eddeo do in\u00edcio");
        AtualizarTudo();
    }

    void CmdIrPara(double frac) {
        var c = cargaNoAr;
        if (c == null || !c.Video || c.Dur <= TimeSpan.Zero) return;
        frac = Math.Max(0, Math.Min(0.999, frac));
        c.Player.Position = TimeSpan.FromMilliseconds(c.Dur.TotalMilliseconds * frac);
        c.Terminou = false; if (fimPreto) fimPreto = false;
        Cmd("v\u00eddeo em " + Ui.Tempo(c.Player.Position));
        AtualizarTudo();
    }

    void AtualizarVideoUi() {
        if (bPlay == null) return;
        Item ji = JanelaEmFoco();
        if (linhaJanela != null) {
            linhaJanela.Visibility = ji != null ? Visibility.Visible : Visibility.Collapsed;
            linhaVideo.Visibility = ji != null ? Visibility.Collapsed : Visibility.Visible;
            if (ji != null) { AtualizarLinhaJanela(ji); return; }
        }
        var c = cargaNoAr;
        bool vid = c != null && c.Video && c.Erro == null;
        bPlay.Ativo = vid; bInicioVid.Ativo = vid;
        bPlay.Texto = vid && c.Tocando ? "\u275A\u275A  PAUSE  (P)" : "\u25B6  PLAY  (P)";
        bPlay.Aceso = false;
        if (!vid) { tTempoVid.Text = c != null && c.Video ? "v\u00eddeo com erro" : "(sem v\u00eddeo no ar)"; tTempoVid.Foreground = Ui.Cinza; barraVidCheia.Width = 0; return; }
        TimeSpan pos = TimeSpan.Zero;
        try { pos = c.Player.Position; } catch { }
        if (c.Dur > TimeSpan.Zero) {
            if (pos > c.Dur) pos = c.Dur;
            tTempoVid.Text = Ui.Tempo(pos) + " / " + Ui.Tempo(c.Dur) + "   -" + Ui.Tempo(c.Dur - pos);
            barraVidCheia.Width = Math.Max(0, barraVid.ActualWidth * pos.TotalMilliseconds / c.Dur.TotalMilliseconds);
        } else { tTempoVid.Text = Ui.Tempo(pos); barraVidCheia.Width = 0; }
        string estado = black || CoringaNoAr() ? "pausado (BLACK/CORINGA)" : fimPreto ? "fim (preto)" : c.Terminou ? "fim" : c.Tocando ? "tocando" : "pausado";
        tTempoVid.Foreground = c.Tocando ? Ui.Verde : Ui.Amarelo;
        barraVidCheia.Background = c.Tocando ? Ui.Vermelho : Ui.Amarelo;
        if (vNoAr != null && cargaNoAr != null) {
            string nm = itemNoAr != null ? NomeArq(itemNoAr.Arquivo) : "";
            string t = nm + "   (" + estado + ")";
            if (vNoAr.Nome.Text != t && !black && !CoringaNoAr()) vNoAr.Nome.Text = t;
        }
    }

    // ================= carga em segundo plano =================
    void LiberarProx(Item manter) {
        if (cargaProx != null && cargaProx.Video && cargaProx != cargaNoAr && cargaProx.It != manter) FecharVideo(cargaProx);
    }

    void PreCarregarProx() {
        seqProx++; int seq = seqProx;
        if (idxProx >= itens.Count) { LiberarProx(null); cargaProx = null; cargaProxItem = null; AtualizarVisorProx(); return; }
        var it = itens[idxProx];
        if (it.EhJanela) { LiberarProx(null); cargaProx = null; cargaProxItem = it; AtualizarVisorProx(); return; }
        if (it.EhVideo) {
            if (cargaProxItem == it && cargaProx != null && cargaProx.Video && cargaProx != cargaNoAr && cargaProx.Erro == null) { AtualizarVisorProx(); return; }
            LiberarProx(null);
            cargaProxItem = it; cargaProx = null;
            if (!it.Falta && it.Pronto && !it.ErroAbrir) cargaProx = CriarVideo(it);
            AtualizarVisorProx();
            return;
        }
        LiberarProx(null);
        if (cargaProxItem == it && cargaProx != null && cargaProx.Bmp != null) { AtualizarVisorProx(); return; }
        if (it == itemNoAr && cargaNoAr != null && !cargaNoAr.Video) { cargaProx = cargaNoAr; cargaProxItem = it; AtualizarVisorProx(); return; }
        cargaProx = null; cargaProxItem = it;
        if (it.Falta) { AtualizarVisorProx(); return; }
        string arq = it.Arquivo; int w = W, h = H;
        ThreadPool.QueueUserWorkItem(delegate {
            var c = Imagens.Carregar(arq, w, h, it);
            disp.BeginInvoke(new Action(delegate {
                if (seq != seqProx || cargaProxItem != it) return;
                c.It = it;
                cargaProx = c;
                if (c.Bmp == null) { it.Falta = !File.Exists(arq); it.ErroAbrir = !it.Falta; AtualizarLinhas(); }
                AtualizarVisorProx();
            }));
        });
        AtualizarVisorProx();
    }

    void TrabalhoMini() {
        while (true) {
            var it = filaMini.Take();
            if (it.Linha == null) continue;   // saiu da lista (show trocado, removido): nao gasta tempo com ele
            string arq = it.Arquivo;
            bool video = it.EhVideo;
            BitmapSource mini = null; int rot = 0;
            if (it.EhJanela) { mini = it.JanH != IntPtr.Zero ? Janelas.Foto(it.JanH, 160) : null; }
            else if (video) { mini = Shell.Miniatura(it.ArquivoTocar, 160, 160); if (mini == null) mini = Shell.Miniatura(arq, 160, 160); }
            else { Carga c = Imagens.Carregar(arq, 160, 120); mini = c.Bmp; rot = c.Rot; }
            bool existe = it.EhJanela ? it.JanH != IntPtr.Zero : File.Exists(arq);
            var item = it;
            try {
                disp.BeginInvoke(new Action(delegate {
                    item.Mini = mini; item.MiniRot = rot; tentouMini.Add(item);
                    item.Falta = !existe;
                    if (!video && !item.EhJanela) item.ErroAbrir = existe && mini == null;
                    int i = itens.IndexOf(item);
                    if (i >= 0 && item.Linha != null) item.Linha.Atualizar(i, i == idxNoAr, i == idxProx);
                    if (i >= 0 && i == idxProx) AtualizarVisorProx();
                }));
            } catch { }
        }
    }

    // colunas de detalhes: fila propria (rapida), nao espera a miniatura
    void TrabalhoMeta() {
        while (true) {
            var it = filaMeta.Take();
            if (it.Linha == null || it.EhJanela) continue;
            Meta meta = null;
            try { if (File.Exists(it.Arquivo)) meta = Propriedades.Arquivo(it.Arquivo); } catch { }
            if (meta == null) continue;
            var item = it;
            try {
                disp.BeginInvoke(new Action(delegate {
                    item.Meta = meta;
                    if (item.Linha == null) return;
                    int i = itens.IndexOf(item);
                    if (i >= 0) item.Linha.Atualizar(i, i == idxNoAr, i == idxProx);
                }));
            } catch { }
        }
    }

    // um item (relink, convertido, voltou, janela nova): vai para a frente
    void FilaMini(Item it) { try { filaMini.Add(it, true); filaMeta.Add(it, true); } catch { } }
    // lote: importado/aberto agora vai para a frente; o show carregado ao abrir o programa vai para o fim
    void FilaLote(IList<Item> lst, bool frente) { try { filaMini.AddLote(lst, frente); filaMeta.AddLote(lst, frente); } catch { } }

    // ao rolar a lista, as linhas visiveis que ainda nao tem miniatura/detalhes passam na frente
    void PriorizarVisiveis(double off, double vp) {
        if (itens.Count == 0) return;
        int ini, n;
        if (ScrollViewer.GetCanContentScroll(lista)) { ini = (int)off; n = (int)Math.Ceiling(vp); }   // rolagem por item
        else { ini = (int)(off / 55); n = (int)Math.Ceiling(vp / 55); }                              // rolagem por pixel (linha ~55)
        ini = Math.Max(0, ini - 2); int fim = Math.Min(itens.Count, ini + n + 6);
        var meta = new List<Item>(); var mini = new List<Item>();
        for (int i = ini; i < fim; i++) {
            var it = itens[i];
            if (it.Falta) continue;
            if (!it.EhJanela && it.Meta == null && filaMeta.Pendente(it)) meta.Add(it);
            if (it.Mini == null && !it.ErroAbrir && !tentouMini.Contains(it) && filaMini.Pendente(it)) mini.Add(it);
        }
        if (meta.Count > 0) filaMeta.AddLote(meta, true);
        if (mini.Count > 0) filaMini.AddLote(mini, true);
    }

    // arquivo sumiu / voltou (a cada 2 s, fora da tela)
    void ChecarArquivos() {
        if (checando || itens.Count == 0) return;
        checando = true;
        var lst = itens.ToArray();
        ThreadPool.QueueUserWorkItem(delegate {
            var ex = new bool[lst.Length];
            for (int i = 0; i < lst.Length; i++) { if (lst[i].EhJanela) continue; try { ex[i] = File.Exists(lst[i].Arquivo); } catch { ex[i] = false; } }
            disp.BeginInvoke(new Action(delegate {
                checando = false;
                bool mudou = false;
                for (int i = 0; i < lst.Length; i++) {
                    var it = lst[i]; bool falta = it.EhJanela ? AcharJanela(it) == IntPtr.Zero : !ex[i];
                    if (falta == it.Falta) continue;
                    mudou = true; it.Falta = falta;
                    if (!falta) {
                        it.ErroAbrir = false; FilaMini(it);
                        if (cargaProxItem == it && (cargaProx == null || cargaProx.Src == null || cargaProx.Erro != null)) { LiberarProx(null); cargaProx = null; cargaProxItem = null; }
                    }
                }
                if (mudou) {
                    if (idxProx < itens.Count && cargaProxItem != itens[idxProx]) PreCarregarProx();
                    AtualizarTudo();
                }
            }));
        });
    }

    // ================= coringa =================
    void CarregarCoringa() {
        cargaCoringa = null;
        if (string.IsNullOrEmpty(arqCoringa)) return;
        var c = Imagens.Carregar(arqCoringa, W, H);
        if (c.Bmp != null) cargaCoringa = c;
        else Aviso("imagem coringa n\u00e3o abre: " + NomeArq(arqCoringa), true);
        if (cargaCoringa == null) coringa = false;
    }

    void DefinirCoringa(string arq) {
        if (Imagens.EhVideo(arq)) { Aviso("o coringa tem que ser uma imagem (n\u00e3o v\u00eddeo)", true); return; }
        var c = Imagens.Carregar(arq, W, H);
        if (c.Bmp == null) { Aviso("n\u00e3o consegui usar como coringa: " + NomeArq(arq), true); return; }
        arqCoringa = arq; cargaCoringa = c;
        Reg.Set("Coringa", arq);
        Aviso("coringa: " + NomeArq(arq), false);
        AgendarSalvar(); AtualizarTudo();
    }

    void EscolherCoringa() {
        var d = new Microsoft.Win32.OpenFileDialog();
        d.Title = "Imagem coringa";
        d.Filter = "Imagens|*.jpg;*.jpeg;*.jfif;*.png;*.bmp;*.gif;*.tif;*.tiff;*.webp;*.heic;*.heif|Todos os arquivos|*.*";
        try { if (!string.IsNullOrEmpty(arqCoringa)) d.InitialDirectory = Path.GetDirectoryName(arqCoringa); } catch { }
        bool? r = ctl.IsVisible ? d.ShowDialog(ctl) : d.ShowDialog();
        if (r == true) DefinirCoringa(d.FileName);
    }

    static string FiltroImport() {
        return "Imagens e v\u00eddeos|*.jpg;*.jpeg;*.jfif;*.png;*.bmp;*.gif;*.tif;*.tiff;*.webp;*.heic;*.heif;*.mp4;*.mov;*.m4v;*.wmv;*.avi;*.mkv;*.webm;*.mpg;*.mpeg;*.ts;*.m2ts" +
            "|Imagens|*.jpg;*.jpeg;*.jfif;*.png;*.bmp;*.gif;*.tif;*.tiff;*.webp;*.heic;*.heif|V\u00eddeos|*.mp4;*.mov;*.m4v;*.wmv;*.avi;*.mkv;*.webm;*.mpg;*.mpeg;*.ts;*.m2ts|Todos os arquivos|*.*";
    }

    // ================= saida =================
    Tela AlvoSaida() {
        var ts = Nativo.Telas();
        if (string.IsNullOrEmpty(telaCfg) || telaCfg == "auto") { foreach (var t in ts) if (!t.Principal) return t; return null; }
        foreach (var t in ts) if (t.Dev == telaCfg) return t;
        return null;
    }

    void CriarSaida() {
        if (saida != null) { fechandoSaida = true; try { saida.Close(); } catch { } fechandoSaida = false; saida = null; }
        var w = new Window();
        w.Title = "Playback OLGA - sa\u00edda";
        w.Background = Brushes.Black;
        w.ShowInTaskbar = false; w.ShowActivated = false; w.Focusable = false;
        if (modoJanela) {
            w.WindowStyle = WindowStyle.SingleBorderWindow; w.ResizeMode = ResizeMode.CanResize; w.Topmost = false;
            w.Width = 800; w.Height = 470; w.WindowStartupLocation = WindowStartupLocation.CenterScreen;
            w.Title = "Playback OLGA - sa\u00edda (janela de teste)";
        } else {
            w.WindowStyle = WindowStyle.None; w.ResizeMode = ResizeMode.NoResize; w.Topmost = true;
            w.WindowStartupLocation = WindowStartupLocation.Manual;
            w.Left = -30000; w.Top = -30000; w.Width = 320; w.Height = 180;
            w.Cursor = Cursors.None;
        }
        var vb = new Viewbox(); vb.Stretch = modoJanela ? Stretch.Uniform : Stretch.Fill;
        palcoSaida = new Palco(); palcoSaida.Tamanho(W, H); vb.Child = palcoSaida;
        vjSaida.Soltar(); vjSaida.Dono = w; vjSaida.Alvo = palcoSaida;
        foreach (var cv in vivos) if (cv.VS != null) cv.VS.Soltar();
        w.Content = vb;
        bool janela = modoJanela;
        w.SourceInitialized += delegate {
            var h = new WindowInteropHelper(w).Handle;
            int ex = Nativo.GetWindowLong(h, -20);
            ex |= 0x08000000;                 // WS_EX_NOACTIVATE: nunca rouba o foco
            if (!janela) ex |= 0x00000080;    // WS_EX_TOOLWINDOW: fora do Alt+Tab
            Nativo.SetWindowLong(h, -20, ex);
        };
        w.Closing += delegate (object s, System.ComponentModel.CancelEventArgs e) {
            if (fechandoSaida) return;
            e.Cancel = true;
            if (janela) disp.BeginInvoke(new Action(delegate { DefinirTela(telaCfg, false); }));
        };
        saida = w;
        AtualizarNoAr();
    }

    void DefinirTela(string cfg, bool janela) {
        telaCfg = string.IsNullOrEmpty(cfg) ? "auto" : cfg;
        Reg.Set("TelaSaida", telaCfg);
        bool mudouModo = janela != modoJanela;
        modoJanela = janela; Reg.Set("SaidaJanela", janela ? 1 : 0);
        if (mudouModo) CriarSaida();
        telaAtual = null;
        AtualizarTela();
        AtualizarTudo();
    }

    void Redimensionar(int w, int h) {
        if (w <= 0 || h <= 0 || (w == W && h == H)) return;
        W = w; H = h;
        PosicionarHospedes(true);
        palcoSaida.Tamanho(W, H); vProx.P.Tamanho(W, H); vNoAr.P.Tamanho(W, H);
        if (!string.IsNullOrEmpty(arqCoringa)) { var c = Imagens.Carregar(arqCoringa, W, H); if (c.Bmp != null) cargaCoringa = c; }
        if (cargaProx == null || !cargaProx.Video) { cargaProxItem = null; PreCarregarProx(); }
    }

    void Redesenhar() {
        if (palcoSaida != null) palcoSaida.Redesenhar();
        if (vNoAr != null) vNoAr.P.Redesenhar();
        if (vProx != null) vProx.P.Redesenhar();
    }

    void AtualizarTela() {
        if (saida == null) return;
        bool antes = semTela;
        if (!ativo) {
            semTela = false; telaAtual = null;
            if (saida.IsVisible) saida.Hide();
        } else if (modoJanela) {
            semTela = false; telaAtual = null;
            var a = AlvoSaida(); if (a != null) Redimensionar(a.W, a.H);
            if (!saida.IsVisible) saida.Show();
        } else {
            var t = AlvoSaida();
            if (t == null) {
                semTela = true; telaAtual = null;
                if (saida.IsVisible) saida.Hide();
                ImporEstendida();
            } else {
                semTela = false; telaAtual = t;
                Redimensionar(t.W, t.H);
                if (!saida.IsVisible) saida.Show();
                Encaixar();
                disp.BeginInvoke(DispatcherPriority.Background, new Action(Encaixar));
            }
        }
        PosicionarHospedes(false);
        CabecalhoSaida();
        if (antes != semTela) { StatusAviso(); AtualizarIcone(); }
    }

    // a saida exatamente no retangulo da tela (pixels fisicos), sempre na frente, sem ativar
    void Encaixar() {
        if (saida == null || !ativo || modoJanela || telaAtual == null || !saida.IsVisible) return;
        var h = new WindowInteropHelper(saida).Handle; if (h == IntPtr.Zero) return;
        var t = telaAtual;
        Nativo.RECT r; Nativo.GetWindowRect(h, out r);
        if (r.L != t.X || r.T != t.Y || r.R - r.L != t.W || r.B - r.T != t.H)
            Nativo.SetWindowPos(h, new IntPtr(-1), t.X, t.Y, t.W, t.H, 0x0010 | 0x0040);
    }

    // aberto com uma tela so (Duplicar): volta para Estender; sem segundo monitor o Windows recusa (tenta de novo em 30 s)
    void ImporEstendida() {
        if (!ativo || modoJanela || Reg.I("ImporEstendida", 1) != 1 || DateTime.Now < proxEstender) return;
        if (Nativo.Telas().Count > 1) return;   // ha duas telas (so a escolhida sumiu): nao mexe
        int r = Nativo.Estender();
        if (r == 0) { proxEstender = DateTime.Now.AddSeconds(5); Cmd("tela estendida (imposta)"); Aviso("o Windows estava com uma tela s\u00f3 (Duplicar): voltei para Estender", false); }
        else proxEstender = DateTime.Now.AddSeconds(30);
    }

    void CabecalhoSaida() {
        if (!ativo) { tSaida.Text = "EM REPOUSO (projetor livre)"; tSaida.Foreground = Ui.Cinza; }
        else if (modoJanela) { tSaida.Text = "SA\u00cdDA: janela de teste"; tSaida.Foreground = Ui.Amarelo; }
        else if (semTela || telaAtual == null) { tSaida.Text = "SEM SEGUNDA TELA"; tSaida.Foreground = Ui.Vermelho; }
        else { tSaida.Text = "SA\u00cdDA: Tela " + telaAtual.Num + "  " + telaAtual.W + "x" + telaAtual.H; tSaida.Foreground = Ui.Verde; }
        tFade.Text = fadeMs > 0 ? "FADE " + TextoFade(fadeMs) : "CORTE";
        tFade.Foreground = fadeMs > 0 ? Ui.Amarelo : Ui.Cinza;
    }

    // ================= atualizacao da tela de controle =================
    void AtualizarTudo() {
        if (itemNoAr != null && !noArRemovido) idxNoAr = itens.IndexOf(itemNoAr);
        AtualizarLinhas();
        tPlaylist.Text = "PLAYLIST  (" + itens.Count + ")";
        AtualizarNoAr();
        AtualizarVisorProx();
        bGo.Ativo = idxProx < itens.Count;
        bBlack.Aceso = black;
        bCoringa.Aceso = coringa;
        bCoringa.Ativo = cargaCoringa != null;
        bCoringa.ToolTip = cargaCoringa != null ? "Mostra a imagem coringa (liga/desliga). Tecla C. V\u00eddeo no ar pausa." : "defina a imagem coringa no menu";
        AtualizarTitulo();
        tStCoringa.Text = "Coringa: " + (string.IsNullOrEmpty(arqCoringa) ? "(nenhuma)" : NomeArq(arqCoringa));
        tStCmd.Text = ultimoCmd == "" ? "" : "\u00daltimo comando: " + ultimoCmd;
        CabecalhoSaida();
        StatusAviso();
        AtualizarIcone();
        AtualizarVideoUi();
    }

    void AtualizarLinhas() {
        for (int i = 0; i < itens.Count; i++) if (itens[i].Linha != null) itens[i].Linha.Atualizar(i, i == idxNoAr, i == idxProx);
    }

    // o que o publico ve: saida e monitor NO AR juntos (com o fade global) + o som
    void AtualizarNoAr() {
        Carga c = null; Item it = null; string etq = null; Brush cor = null; string nome;
        if (black) { etq = "BLACK"; nome = "(preto)"; }
        else if (CoringaNoAr()) { c = cargaCoringa; etq = "CORINGA"; cor = Ui.Amarelo; nome = "Coringa: " + NomeArq(arqCoringa); }
        else if (cargaNoAr != null && fimPreto) { etq = "FIM DO V\u00cdDEO (preto)"; cor = Ui.Cinza; nome = itemNoAr != null ? NomeArq(itemNoAr.Arquivo) : ""; }
        else if (cargaNoAr != null) { c = cargaNoAr; it = itemNoAr; nome = itemNoAr != null ? NomeArq(itemNoAr.Arquivo) : ""; if (noArRemovido) { etq = "(removido da lista)"; cor = Ui.Cinza; } }
        else { nome = "(nada no ar)"; }
        int f = ativo && !semFadeUmaVez ? fadeMs : 0;
        semFadeUmaVez = false;
        if (palcoSaida != null) palcoSaida.Mostrar(c, it, f);
        // janela ao vivo por cima do palco (preto): entra/sai com o mesmo fade
        IntPtr hj = c != null && c.Janela ? c.Hwnd : IntPtr.Zero;
        foreach (var v in new Vitrine[] { vjSaida, vjNoAr }) {
            if (hj != IntPtr.Zero) { v.It = it; v.Usar(hj); v.OpacAlvo = 1; }
            else v.OpacAlvo = 0;
            if (f <= 0) v.Opac = v.OpacAlvo;
        }
        // videos (mpv): cada um tem a sua miniatura na saida e no NO AR; so o que esta no ar fica visivel (fade = opacidade)
        Carga cv = c != null && c.Video && c.Player != null && c.Erro == null ? c : null;
        foreach (var v in vivos.ToArray()) {
            if (v.Editor || v.Player == null) continue;
            bool quer = v == cv;
            if (quer) {
                if (v.VS == null) { v.VS = new Vitrine(); v.VS.Inteira = true; }
                if (v.VN == null) { v.VN = new Vitrine(); v.VN.Inteira = true; }
                v.VS.Dono = saida; v.VS.Alvo = palcoSaida;
                v.VN.Dono = ctl; v.VN.Alvo = vNoAr != null ? vNoAr.P : null;
                v.VS.Usar(v.Player.Janela); v.VN.Usar(v.Player.Janela);
            }
            foreach (var vt in new Vitrine[] { v.VS, v.VN }) {
                if (vt == null) continue;
                vt.OpacAlvo = quer ? 1 : 0;
                if (f <= 0) vt.Opac = vt.OpacAlvo;
            }
        }
        if (vNoAr != null) {
            vNoAr.P.Mostrar(c, it, f);
            vNoAr.Etq(etq, cor);
            if (c == null || !c.Video) vNoAr.Nome.Text = nome;
            vNoAr.Titulo.Text = "NO AR" + (idxNoAr >= 0 ? "  (" + (idxNoAr + 1) + "/" + itens.Count + ")" : "") + (c != null ? "   \u25CF" : "") + (hj != IntPtr.Zero ? "   (janela ao vivo)" : "");
            vNoAr.Titulo.Foreground = c != null ? Ui.Vermelho : Ui.TextoForte;
        }
        AjustarAudio();
        PassoVitrines();
    }

    // PROXIMA: o palco/etiquetas e, se for video aberto, a miniatura do mpv por cima
    void AtualizarVisorProx() {
        AtualizarVisorProx0();
        bool vid = vProx != null && idxProx < itens.Count && cargaProxItem == itens[idxProx] && cargaProx != null && cargaProx.Video
            && cargaProx.Erro == null && cargaProx.Player != null && !cargaProx.Player.Fechado;
        if (vid) { vvProx.Usar(cargaProx.Player.Janela); vvProx.Opac = vvProx.OpacAlvo = 1; vvProx.Atualizar(); }
        else vvProx.Soltar();
    }

    void AtualizarVisorProx0() {
        if (vProx == null) return;
        int n = itens.Count;
        if (idxProx >= n) {
            vjProx.Soltar();
            vProx.P.Mostrar(null, null, 0); vProx.Etq(n == 0 ? "LISTA VAZIA" : "FIM DA LISTA", Brushes.White);
            vProx.Titulo.Text = "PR\u00d3XIMA"; vProx.Nome.Text = "";
            return;
        }
        var it = itens[idxProx];
        vProx.Titulo.Text = "PR\u00d3XIMA  (" + (idxProx + 1) + "/" + n + ")";
        if (it.EhJanela) {
            IntPtr hj = AcharJanela(it);
            it.Falta = hj == IntPtr.Zero;
            vProx.Nome.Text = "\u25AD " + it.JanTitulo + "   (janela ao vivo: " + it.JanProcesso + ")";
            vProx.P.Mostrar(null, null, 0);
            if (hj == IntPtr.Zero) { vjProx.Soltar(); vProx.Etq("JANELA N\u00c3O ENCONTRADA\n(abra o programa)", Ui.Vermelho); }
            else {
                vjProx.It = it; vjProx.Usar(hj); vjProx.Opac = vjProx.OpacAlvo = 1;
                vProx.Etq(Janelas.IsIconic(hj) ? "janela minimizada\n(o GO restaura)" : null, Ui.Amarelo);
            }
            return;
        }
        vjProx.Soltar();
        vProx.Nome.Text = NomeArq(it.Arquivo) + (it.EhVideo ? "   (v\u00eddeo" + (it.Duracao > TimeSpan.Zero ? " " + Ui.Tempo(it.Duracao) : "") + ", ao terminar: " + it.TextoFim() + ")" : "");
        if (it.Falta) { vProx.P.Mostrar(null, null, 0); vProx.Etq("ARQUIVO N\u00c3O ENCONTRADO", Ui.Vermelho); }
        else if (it.EhVideo && it.ErroAbrir) { vProx.P.Mostrar(null, null, 0); vProx.Etq("V\u00cdDEO N\u00c3O ABRE", Ui.Vermelho); }
        else if (it.EhVideo && !it.Pronto) {
            vProx.P.Mostrar(null, null, 0);
            vProx.Etq(it.Estado == "convertendo" ? "CONVERTENDO" + (it.Progresso >= 0 ? " " + it.Progresso + "%" : "...") + "\n(ainda n\u00e3o vai ao ar)" : "verificando o v\u00eddeo...", Ui.Amarelo);
        }
        else if (cargaProxItem == it && cargaProx != null) {
            if ((cargaProx.Src == null && !cargaProx.Externo) || cargaProx.Erro != null) { vProx.P.Mostrar(null, null, 0); vProx.Etq(cargaProx.Erro ?? "ERRO", Ui.Vermelho); }
            else {
                vProx.P.Mostrar(cargaProx, it, 0);
                vProx.Etq(cargaProx.Video && !cargaProx.Aberto ? "abrindo v\u00eddeo..." : null, Ui.Cinza);
            }
        } else { vProx.P.Mostrar(null, null, 0); vProx.Etq("carregando...", Ui.Cinza); }
    }

    void Aviso(string t, bool erro) { Aviso(t, erro, 10); }
    void Aviso(string t, bool erro, int segundos) {
        aviso = t ?? ""; avisoErro = erro;
        avisoAte = segundos > 0 ? DateTime.Now.AddSeconds(segundos) : DateTime.MaxValue;
        StatusAviso();
    }

    void StatusAviso() {
        if (tStAviso == null) return;
        if (aviso != "") { tStAviso.Text = aviso; tStAviso.Foreground = avisoErro ? Ui.Amarelo : Ui.Verde; }
        else if (semTela && !modoJanela && ativo) { tStAviso.Text = "SEM SEGUNDA TELA: a sa\u00edda est\u00e1 escondida (o estado continua)"; tStAviso.Foreground = Ui.Vermelho; }
        else tStAviso.Text = "";
    }

    static string NomeArq(string p) {
        if (p != null && p.StartsWith("janela://")) return "\u25AD " + p.Substring(9);
        try { return Path.GetFileName(p); } catch { return p ?? ""; }
    }

    // ================= bandeja / menu =================
    void CriarTray() {
        Tray = new WF.NotifyIcon();
        menu = new WF.ContextMenuStrip();
        menu.Opening += delegate { MontarMenu(); };
        MontarMenu();
        Tray.ContextMenuStrip = menu;
        Tray.MouseClick += delegate (object s, WF.MouseEventArgs e) { if (e.Button == WF.MouseButtons.Left) Ativar(); };
        AtualizarIcone();
        Tray.Visible = true;
    }

    WF.ToolStripMenuItem Mi(string txt, Action a) {
        var mi = new WF.ToolStripMenuItem(txt);
        mi.Click += delegate { try { a(); } catch (Exception ex) { Log(ex.ToString()); } };
        return mi;
    }

    void MontarMenu() {
        menu.Items.Clear();
        menu.Items.Add(Mi(ativo ? "Abrir controle" : "Abrir (sa\u00edda no projetor + controle)", Ativar));
        var mr = Mi("Recolher (libera o projetor)", Recolher); mr.Enabled = ativo;
        menu.Items.Add(mr);
        menu.Items.Add(new WF.ToolStripSeparator());
        menu.Items.Add(Mi("Novo show", NovoShow));
        menu.Items.Add(Mi("Abrir show...   (Ctrl+O)", AbrirShowDialogo));
        var mrec = new WF.ToolStripMenuItem("Shows recentes");
        foreach (var r in Recentes()) {
            string arq = r;
            var x = Mi(Path.GetFileNameWithoutExtension(arq) + "   (" + Path.GetDirectoryName(arq) + ")", delegate { AbrirShow(arq, true); });
            x.Enabled = File.Exists(arq);
            mrec.DropDownItems.Add(x);
        }
        if (mrec.DropDownItems.Count == 0) { var x = new WF.ToolStripMenuItem("(nenhum)"); x.Enabled = false; mrec.DropDownItems.Add(x); }
        menu.Items.Add(mrec);
        menu.Items.Add(Mi("Salvar show   (Ctrl+S)", delegate { SalvarShow(); }));
        menu.Items.Add(Mi("Salvar show como...", delegate { SalvarShowComo(); }));
        menu.Items.Add(Mi("Procurar arquivos que faltam...", ProcurarFaltando));
        menu.Items.Add(new WF.ToolStripSeparator());
        var mt = new WF.ToolStripMenuItem("Tela de sa\u00edda");
        var ma = Mi("Autom\u00e1tico (primeira que n\u00e3o \u00e9 a principal)", delegate { DefinirTela("auto", false); });
        ma.Checked = !modoJanela && (telaCfg == "auto" || telaCfg == "");
        mt.DropDownItems.Add(ma);
        foreach (var t in Nativo.Telas()) {
            string dev = t.Dev;
            var mi = Mi("Tela " + t.Num + "  -  " + t.W + "x" + t.H + "  (" + dev.Replace(@"\\.\", "") + ")" + (t.Principal ? "  principal" : ""), delegate { DefinirTela(dev, false); });
            mi.Checked = !modoJanela && telaCfg == dev;
            mt.DropDownItems.Add(mi);
        }
        mt.DropDownItems.Add(new WF.ToolStripSeparator());
        var mj = Mi("Sa\u00edda em janela (teste)", delegate { DefinirTela(telaCfg, !modoJanela); });
        mj.Checked = modoJanela;
        mt.DropDownItems.Add(mj);
        mt.DropDownItems.Add(new WF.ToolStripSeparator());
        var mie = Mi("Impor tela estendida enquanto aberto (Duplicar volta para Estender)", delegate { Reg.Set("ImporEstendida", Reg.I("ImporEstendida", 1) == 1 ? 0 : 1); proxEstender = DateTime.MinValue; AtualizarTela(); });
        mie.Checked = Reg.I("ImporEstendida", 1) == 1;
        mt.DropDownItems.Add(mie);
        menu.Items.Add(mt);
        var mf = new WF.ToolStripMenuItem("Transi\u00e7\u00e3o (GO, BLACK, CORINGA)");
        foreach (int ms in new int[] { 0, 500, 1000, 2000 }) {
            int v = ms;
            var x = Mi(v == 0 ? "Corte seco" : "Fade " + TextoFade(v), delegate { DefinirFade(v); });
            x.Checked = fadeMs == v;
            mf.DropDownItems.Add(x);
        }
        mf.DropDownItems.Add(new WF.ToolStripSeparator());
        var mfi = new WF.ToolStripMenuItem("Tecla F: alterna fade / corte"); mfi.Enabled = false; mf.DropDownItems.Add(mfi);
        menu.Items.Add(mf);
        var mSes = new WF.ToolStripMenuItem("Modo sess\u00e3o");
        var ms1 = Mi("Ligar com o Playback aberto (sem suspens\u00e3o, sons do sistema mudos, Alto desempenho)", delegate { Reg.Set("ModoSessao", Reg.I("ModoSessao", 1) == 1 ? 0 : 1); AtualizarSessao(); });
        ms1.Checked = Reg.I("ModoSessao", 1) == 1;
        var ms2 = Mi("Prender o mouse na tela principal durante a sess\u00e3o", delegate { Reg.Set("TravarMouse", Reg.I("TravarMouse", 1) == 1 ? 0 : 1); if (Reg.I("TravarMouse", 1) != 1) SoltarTrava(); });
        ms2.Checked = Reg.I("TravarMouse", 1) == 1;
        var ms5 = Mi("Fundo preto no projetor durante a sess\u00e3o (esconde o papel de parede)", delegate { Reg.Set("FundoPreto", Reg.I("FundoPreto", 1) == 1 ? 0 : 1); if (sessaoPropria) FundoPreto.Sincronizar(Reg.I("FundoPreto", 1) == 1); });
        ms5.Checked = Reg.I("FundoPreto", 1) == 1;
        ms5.ToolTipText = "Se o Playback fechar, o projetor mostra preto e n\u00e3o a imagem da \u00e1rea de trabalho (em Duplicar, nas duas telas). Com o ModoSess\u00e3o dos Alternadores cuidando da sess\u00e3o, vale a op\u00e7\u00e3o dele.";
        var ms3 = new WF.ToolStripMenuItem(TextoSessao()); ms3.Enabled = false;
        var ms4 = new WF.ToolStripMenuItem("Ctrl+Alt+Del solta o mouse em emerg\u00eancia"); ms4.Enabled = false;
        mSes.DropDownItems.Add(ms1); mSes.DropDownItems.Add(ms2); mSes.DropDownItems.Add(ms5); mSes.DropDownItems.Add(new WF.ToolStripSeparator()); mSes.DropDownItems.Add(ms3); mSes.DropDownItems.Add(ms4);
        menu.Items.Add(mSes);
        var mTema = new WF.ToolStripMenuItem("Tema");
        foreach (var tm in Tema.Todos) { string id = tm.Id; var x = Mi(tm.Nome, delegate { TrocarTema(id); }); x.Checked = Ui.T.Id == id; mTema.DropDownItems.Add(x); }
        menu.Items.Add(mTema);
        menu.Items.Add(Mi("Imagem coringa...", EscolherCoringa));
        menu.Items.Add(Mi("Limpar playlist", LimparPlaylist));
        menu.Items.Add(new WF.ToolStripSeparator());
        menu.Items.Add(Mi("Sobre", Sobre));
    }

    void AtualizarIcone() {
        if (Tray == null) return;
        bool noAr = ForaDoPreto(); bool sem = semTela && !modoJanela && ativo;
        string dica = !ativo ? "Playback OLGA: em repouso (clique para abrir)" : "Playback OLGA: " + (black ? "BLACK" : CoringaNoAr() ? "CORINGA" : cargaNoAr != null && itemNoAr != null ? "no ar " + NomeArq(itemNoAr.Arquivo) : "preto") + (sem ? " (sem 2a tela)" : "");
        if (dica.Length > 63) dica = dica.Substring(0, 60) + "...";
        if (Tray.Text != dica) Tray.Text = dica;
        string chave = (noAr ? "1" : "0") + (sem ? "s" : "") + (black ? "b" : "") + (ativo ? "a" : "r");
        if (chave == chaveIco) return;
        chaveIco = chave;
        using (var bmp = new SD.Bitmap(32, 32)) {
            using (var g = SD.Graphics.FromImage(bmp)) {
                g.SmoothingMode = SD.Drawing2D.SmoothingMode.AntiAlias;
                g.Clear(SD.Color.Transparent);
                // quadrado arredondado laranja com play branco (cinza em repouso / escuro com BLACK): diferente do TelaPreta
                var fundo = !ativo ? SD.Color.FromArgb(128, 128, 128) : black ? SD.Color.FromArgb(70, 70, 70) : SD.Color.FromArgb(255, 140, 0);
                using (var path = new SD.Drawing2D.GraphicsPath()) {
                    int x = 1, y = 1, w = 29, hq = 29, r = 8;
                    path.AddArc(x, y, r, r, 180, 90); path.AddArc(x + w - r, y, r, r, 270, 90);
                    path.AddArc(x + w - r, y + hq - r, r, r, 0, 90); path.AddArc(x, y + hq - r, r, r, 90, 90); path.CloseFigure();
                    using (var b = new SD.SolidBrush(fundo)) g.FillPath(b, path);
                }
                g.FillPolygon(SD.Brushes.White, new SD.Point[] { new SD.Point(11, 8), new SD.Point(11, 23), new SD.Point(24, 15) });
                if (noAr) { using (var b = new SD.SolidBrush(SD.Color.FromArgb(230, 30, 30))) g.FillEllipse(b, 19, 0, 13, 13); using (var p = new SD.Pen(SD.Color.White, 1.5f)) g.DrawEllipse(p, 19, 0, 12, 12); }
                if (sem) using (var p = new SD.Pen(SD.Color.FromArgb(230, 30, 30), 3)) g.DrawLine(p, 4, 4, 28, 28);
            }
            IntPtr h = bmp.GetHicon();
            Tray.Icon = SD.Icon.FromHandle(h);
            try { ctl.Icon = Imaging.CreateBitmapSourceFromHIcon(h, Int32Rect.Empty, BitmapSizeOptions.FromEmptyOptions()); } catch { }
            if (hIco != IntPtr.Zero) Nativo.DestroyIcon(hIco);
            hIco = h;
        }
    }

    bool Confirmar(string texto) {
        MessageBoxResult r;
        if (ctl.IsVisible) r = MessageBox.Show(ctl, texto, "Playback OLGA", MessageBoxButton.YesNo, MessageBoxImage.Warning, MessageBoxResult.No);
        else r = MessageBox.Show(texto, "Playback OLGA", MessageBoxButton.YesNo, MessageBoxImage.Warning, MessageBoxResult.No, MessageBoxOptions.DefaultDesktopOnly);
        return r == MessageBoxResult.Yes;
    }

    void Sobre() {
        string t = "Playback OLGA " + VERSAO + "\n\n" +
            "Espa\u00e7o = GO (a PR\u00d3XIMA vai ao ar; v\u00eddeo entra tocando)\n" +
            "Direita / Baixo / PageDown = PULAR\n" +
            "Esquerda / Cima / PageUp = VOLTAR\n" +
            "B ou . = BLACK      C = CORINGA   (v\u00eddeo no ar pausa)\n" +
            "P = PLAY / PAUSE do v\u00eddeo      R = v\u00eddeo do in\u00edcio\n" +
            "F = alterna fade / corte (tempo no menu Transi\u00e7\u00e3o)\n" +
            "Home = pr\u00f3xima no in\u00edcio\n" +
            "Delete = remover (com a lista selecionada)\n" +
            "Ctrl+I = importar      Duplo clique = define a pr\u00f3xima\n\n" +
            "V\u00eddeo, ao terminar (clique direito no item): GO autom\u00e1tico (padr\u00e3o),\nfica no \u00faltimo quadro, vai para preto ou repete.\n\n" +
            "Recolher (menu) = apaga a sa\u00edda e libera o projetor; clique no \u00edcone abre de novo.\n\n" +
            "Playlist salva sozinha em:\n" + arqJson;
        if (ctl.IsVisible) MessageBox.Show(ctl, t, "Playback OLGA", MessageBoxButton.OK, MessageBoxImage.Information);
        else MessageBox.Show(t, "Playback OLGA", MessageBoxButton.OK, MessageBoxImage.Information, MessageBoxResult.OK, MessageBoxOptions.DefaultDesktopOnly);
    }

    // ================= playlist =================
    ContextMenu CriarMenuLista() {
        var cm = new ContextMenu();
        var m1 = new MenuItem(); m1.Header = "Definir como pr\u00f3xima"; m1.Click += delegate { var l = PrimeiraSel(); if (l != null) DefinirProx(l.It); };
        var m2 = new MenuItem(); m2.Header = "Usar como coringa"; m2.Click += delegate { var l = PrimeiraSel(); if (l != null) DefinirCoringa(l.It.Arquivo); };
        var m3 = new MenuItem(); m3.Header = "Mostrar no Explorer"; m3.Click += delegate {
            var l = PrimeiraSel(); if (l == null) return;
            try {
                if (File.Exists(l.It.Arquivo)) System.Diagnostics.Process.Start("explorer.exe", "/select,\"" + l.It.Arquivo + "\"");
                else { string d = Path.GetDirectoryName(l.It.Arquivo); if (Directory.Exists(d)) System.Diagnostics.Process.Start("explorer.exe", "\"" + d + "\""); }
            } catch { }
        };
        // video: ao terminar / volume (vale para todos os videos selecionados)
        var mFim = new MenuItem(); mFim.Header = "V\u00eddeo: ao terminar";
        var opFim = new string[][] { new string[] { "proximo", "GO autom\u00e1tico (padr\u00e3o)" }, new string[] { "parar", "Fica no \u00faltimo quadro" },
            new string[] { "preto", "Vai para preto" }, new string[] { "loop", "Repete (loop)" } };
        var itensFim = new List<MenuItem>();
        foreach (var op in opFim) {
            string cod = op[0];
            var mi = new MenuItem(); mi.Header = op[1]; mi.Tag = cod;
            mi.Click += delegate { DefinirFimVideo(cod); };
            mFim.Items.Add(mi); itensFim.Add(mi);
        }
        var mVol = new MenuItem(); mVol.Header = "V\u00eddeo: volume";
        var itensVol = new List<MenuItem>();
        foreach (int pc in new int[] { 100, 75, 50, 25, 0 }) {
            int v = pc;
            var mi = new MenuItem(); mi.Header = v == 0 ? "Sem som" : v + "%"; mi.Tag = v;
            mi.Click += delegate { DefinirVolumeVideo(v / 100.0); };
            mVol.Items.Add(mi); itensVol.Add(mi);
        }
        var mLoc = new MenuItem(); mLoc.Header = "Localizar arquivo..."; mLoc.Click += delegate { LocalizarArquivo(); };
        cm.Opened += delegate { var ls = PrimeiraSel(); mLoc.IsEnabled = ls != null && ls.It.Falta && !ls.It.EhJanela; };
        var mLev = new MenuItem(); mLev.Header = "Levar a janela para o projetor agora"; mLev.Click += delegate { var ls = PrimeiraSel(); if (ls != null && ls.It.EhJanela) { IntPtr h = AcharJanela(ls.It); if (h != IntPtr.Zero) LevarJanela(ls.It, h, true); } };
        var mTraz = new MenuItem(); mTraz.Header = "Trazer a janela para a tela principal"; mTraz.Click += delegate { var ls = PrimeiraSel(); if (ls != null && ls.It.EhJanela) { IntPtr h = AcharJanela(ls.It); if (h != IntPtr.Zero) TrazerJanela(ls.It, h); } };
        var mAuto = new MenuItem(); mAuto.Header = "No GO, levar a janela para o projetor"; mAuto.IsCheckable = true;
        mAuto.Click += delegate { foreach (var x in Selecionados()) if (x.EhJanela) x.JanProjetor = mAuto.IsChecked; AtualizarTudo(); AgendarSalvar(); };
        cm.Opened += delegate { var ls = PrimeiraSel(); bool j = ls != null && ls.It.EhJanela; mLev.IsEnabled = j; mTraz.IsEnabled = j; mAuto.IsEnabled = j; mAuto.IsChecked = j && ls.It.JanProjetor; };
        var mRec = new MenuItem(); mRec.Header = "Recorte da janela..."; mRec.Click += delegate { var ls = PrimeiraSel(); if (ls != null && ls.It.EhJanela) AbrirRecorte(ls.It); };
        var m4 = new MenuItem(); m4.Header = "Remover"; m4.Click += delegate { RemoverSelecionados(); };
        // enquadramento (vale para todos os selecionados)
        var mEnq = new MenuItem(); mEnq.Header = "Enquadramento...   (E)"; mEnq.Click += delegate { AbrirEditor(); };
        var mGirD = new MenuItem(); mGirD.Header = "Girar 90\u00b0 \u00e0 direita"; mGirD.Click += delegate { MudarEnquadramento(delegate (Item x) { x.Rotacao = (x.Rotacao + 90) % 360; }, "girar \u00e0 direita"); };
        var mGirE = new MenuItem(); mGirE.Header = "Girar 90\u00b0 \u00e0 esquerda"; mGirE.Click += delegate { MudarEnquadramento(delegate (Item x) { x.Rotacao = (x.Rotacao + 270) % 360; }, "girar \u00e0 esquerda"); };
        var mAj = new MenuItem(); mAj.Header = "Ajuste";
        foreach (var op in new string[][] { new string[] { "fit", "Encaixar (inteira, com barras)" }, new string[] { "fill", "Preencher (cobre a tela, corta)" }, new string[] { "stretch", "Esticar (deforma)" } }) {
            string cod = op[0];
            var mi = new MenuItem(); mi.Header = op[1]; mi.Click += delegate { MudarEnquadramento(delegate (Item x) { x.Ajuste = cod; }, "ajuste " + cod); };
            mAj.Items.Add(mi);
        }
        var mRest = new MenuItem(); mRest.Header = "Restaurar enquadramento"; mRest.Click += delegate { MudarEnquadramento(delegate (Item x) { x.RestaurarEnquadramento(); }, "restaurar enquadramento"); };
        cm.Items.Add(m1); cm.Items.Add(m2); cm.Items.Add(m3); cm.Items.Add(mLoc); cm.Items.Add(new Separator());
        cm.Items.Add(mEnq); cm.Items.Add(mRec); cm.Items.Add(mLev); cm.Items.Add(mTraz); cm.Items.Add(mAuto); cm.Items.Add(mGirD); cm.Items.Add(mGirE); cm.Items.Add(mAj); cm.Items.Add(mRest); cm.Items.Add(new Separator());
        cm.Items.Add(mFim); cm.Items.Add(mVol); cm.Items.Add(new Separator()); cm.Items.Add(m4);
        cm.Opened += delegate {
            var l = PrimeiraSel();
            bool tem = l != null;
            m1.IsEnabled = tem; m3.IsEnabled = tem; m4.IsEnabled = tem;
            m2.IsEnabled = tem && !l.It.EhVideo && !l.It.EhJanela;
            m3.IsEnabled = tem && !l.It.EhJanela;
            mRec.IsEnabled = tem && l.It.EhJanela;
            Item v = null;
            foreach (var x in Selecionados()) if (x.EhVideo) { v = x; break; }
            mFim.IsEnabled = v != null; mVol.IsEnabled = v != null;
            if (v != null) {
                string cod = v.VidLoop ? "loop" : (v.VidFim ?? "proximo");
                foreach (var mi in itensFim) mi.IsChecked = (string)mi.Tag == cod;
                foreach (var mi in itensVol) mi.IsChecked = Math.Abs((int)mi.Tag / 100.0 - v.VidVolume) < 0.01;
            }
        };
        return cm;
    }

    void DefinirFimVideo(string cod) {
        int n = 0;
        foreach (var it in Selecionados()) {
            if (!it.EhVideo) continue;
            if (cod == "loop") it.VidLoop = true; else { it.VidLoop = false; it.VidFim = cod; }
            n++;
        }
        if (n == 0) return;
        foreach (var cv in vivos.ToArray()) if (cv.Player != null && cv.It != null) cv.Player.Loop = cv.It.VidLoop;
        Cmd("ao terminar: " + cod);
        AtualizarTudo(); AgendarSalvar();
    }

    void DefinirVolumeVideo(double v) {
        int n = 0;
        foreach (var it in Selecionados()) { if (!it.EhVideo) continue; it.VidVolume = v; n++; }
        if (n == 0) return;
        if (cargaNoAr != null && cargaNoAr.Video) { rampaAlvo.Remove(cargaNoAr); }
        Cmd("volume " + (int)Math.Round(v * 100) + "%");
        AtualizarTudo(); AgendarSalvar();
    }

    // ================= enquadramento (etapa 3) =================
    void MudarEnquadramento(Action<Item> f, string nome) {
        var sel = Selecionados();
        if (sel.Count == 0) return;
        foreach (var it in sel) f(it);
        AplicarEnquadramento(sel, nome);
    }

    // depois de mudar o enquadramento: redesenha; imagem que precisa de mais resolucao e recarregada (sem fade)
    void AplicarEnquadramento(List<Item> mudados, string nome) {
        if (cargaNoAr != null && !cargaNoAr.Video && !cargaNoAr.Janela && itemNoAr != null && mudados.Contains(itemNoAr) && !noArRemovido) {
            var c = Imagens.Carregar(itemNoAr.Arquivo, W, H, itemNoAr);
            if (c.Bmp != null) { c.It = itemNoAr; cargaNoAr = c; semFadeUmaVez = true; }
        }
        if (idxProx < itens.Count && mudados.Contains(itens[idxProx]) && cargaProx != null && !cargaProx.Video) { cargaProxItem = null; PreCarregarProx(); }
        foreach (var cv in vivos.ToArray()) if (cv.Player != null && cv.It != null && mudados.Contains(cv.It)) cv.Player.Geometria(cv.It, W, H);
        Redesenhar();
        Cmd(nome + (mudados.Count > 1 ? " (" + mudados.Count + " itens)" : ""));
        AtualizarTudo();
        AgendarSalvar();
    }

    void AbrirEditor() {
        var sel = Selecionados();
        if (sel.Count == 0 && idxProx < itens.Count) sel.Add(itens[idxProx]);
        AbrirEditor(sel);
    }

    // editor nao modal: previa grande na proporcao da saida; muda uma copia; OK aplica a todos os itens
    void AbrirEditor(List<Item> sel) {
        if (sel == null || sel.Count == 0) return;
        if (editor != null) { editor.Activate(); return; }
        var alvo = sel[0];
        if (alvo.EhJanela) { AbrirRecorte(alvo); Aviso("janela: o ajuste (Encaixar/Preencher) fica no clique direito; aqui vai o recorte", false); return; }
        if (alvo.Falta) { Aviso("arquivo n\u00e3o encontrado: " + NomeArq(alvo.Arquivo), true); return; }
        if (alvo.EhVideo && !alvo.Pronto) { Aviso("o v\u00eddeo ainda est\u00e1 sendo verificado/convertido", true); return; }
        var tmp = new Item(); tmp.CopiarEnquadramento(alvo); tmp.Arquivo = alvo.Arquivo; tmp.Tipo = alvo.Tipo;
        Carga carga;
        if (alvo.EhVideo) {
            carga = QuadroVideo(alvo); carga.Editor = true;
            if (carga.Bmp == null) { Aviso(carga.Erro ?? "n\u00e3o consegui abrir o v\u00eddeo", true); return; }
        }
        else {
            carga = Imagens.Carregar(alvo.Arquivo, W * 2, H * 2, null);
            if (carga.Bmp == null) { Aviso("n\u00e3o consegui abrir: " + NomeArq(alvo.Arquivo), true); return; }
        }
        bool noAr = itemNoAr != null && !noArRemovido && sel.Contains(itemNoAr) && cargaNoAr != null;

        var w = new Window();
        w.Title = "Enquadramento - " + NomeArq(alvo.Arquivo) + (sel.Count > 1 ? "  (+" + (sel.Count - 1) + ")" : "");
        w.Owner = ctl.IsVisible ? ctl : null;
        w.Width = 1100; w.Height = 760; w.MinWidth = 760; w.MinHeight = 480;
        w.Background = Ui.Fundo; w.Foreground = Ui.Texto; w.FontFamily = Ui.Fonte; w.FontSize = 13;
        w.WindowStartupLocation = WindowStartupLocation.CenterOwner;
        w.ShowInTaskbar = false;

        var dock = new DockPanel();
        // rodape: aviso + Cancelar / OK
        var rod = new DockPanel(); rod.Margin = new Thickness(10, 6, 10, 10);
        var bOk = new Botao("OK  (Enter)", 15); bOk.Width = 150; bOk.Height = 44; bOk.CorNormal = Ui.Cor("#1F7A35"); bOk.CorSobre = Ui.Cor("#279443"); bOk.Pintar();
        var bCanc = new Botao("Cancelar  (Esc)", 15); bCanc.Width = 160; bCanc.Height = 44;
        DockPanel.SetDock(bOk, Dock.Right); DockPanel.SetDock(bCanc, Dock.Right);
        rod.Children.Add(bOk); rod.Children.Add(bCanc);
        var tAviso = new TextBlock(); tAviso.VerticalAlignment = VerticalAlignment.Center; tAviso.TextWrapping = TextWrapping.Wrap; tAviso.FontWeight = FontWeights.Bold;
        if (noAr) { tAviso.Text = "\u26A0 Este item est\u00e1 NO AR: o OK muda o projetor na hora."; tAviso.Foreground = Ui.Vermelho; }
        else { tAviso.Text = sel.Count > 1 ? "O OK aplica este enquadramento aos " + sel.Count + " itens selecionados." : "Nada muda no projetor at\u00e9 o OK."; tAviso.Foreground = Ui.Cinza; }
        rod.Children.Add(tAviso);
        DockPanel.SetDock(rod, Dock.Bottom); dock.Children.Add(rod);

        // painel de controles
        var pn = new StackPanel(); pn.Width = 270; pn.Margin = new Thickness(6, 10, 10, 0);
        DockPanel.SetDock(pn, Dock.Right); dock.Children.Add(pn);
        Func<string, TextBlock> rot = delegate (string s) { var x = new TextBlock(); x.Text = s; x.FontWeight = FontWeights.Bold; x.Foreground = Ui.TextoForte; x.Margin = new Thickness(4, 12, 0, 2); return x; };

        // previa
        var palco = new Palco(); palco.Tamanho(W, H);
        var vb = new Viewbox(); vb.Stretch = Stretch.Uniform; vb.Child = palco; vb.Margin = new Thickness(14);
        var area = new Grid(); area.Background = Ui.Cor("#4A4A4A"); area.Margin = new Thickness(10, 10, 4, 0); area.ClipToBounds = true;
        area.Cursor = Cursors.SizeAll; area.ToolTip = "Arraste para posicionar (com Shift: s\u00f3 na horizontal ou s\u00f3 na vertical). Rodinha = zoom.";
        area.Children.Add(vb);
        dock.Children.Add(area);
        palco.Mostrar(carga, tmp, 0);
        carga.AoAbrir = delegate { palco.Redesenhar(); };

        var tRot = new TextBlock(); var tZoom = new TextBlock(); var tPos = new TextBlock();
        foreach (var x in new TextBlock[] { tRot, tZoom, tPos }) { x.Margin = new Thickness(6, 2, 0, 2); x.Foreground = Ui.Azul; x.FontSize = 14; }
        var bFit = new Botao("Encaixar", 13); var bFill = new Botao("Preencher", 13); var bStr = new Botao("Esticar", 13);
        foreach (var b in new Botao[] { bFit, bFill, bStr }) { b.CorAceso = Ui.Cor("#1E6FD9"); b.Padding = new Thickness(2, 6, 2, 6); b.Margin = new Thickness(2, 4, 2, 4); }
        bFit.ToolTip = "Imagem inteira, com barras pretas onde sobrar"; bFill.ToolTip = "Cobre a tela inteira, cortando o que passar"; bStr.ToolTip = "Ocupa a tela inteira deformando a imagem";
        var zoom = new Slider(); zoom.Minimum = 10; zoom.Maximum = 400; zoom.Margin = new Thickness(4, 2, 4, 2); zoom.SmallChange = 1; zoom.LargeChange = 10;
        bool ajustandoSlider = false;
        // zoom digitado: numero exato em % (Enter ou sair do campo aplica; Esc desfaz; setas cima/baixo = 1%, Shift = 10%)
        var cZoom = new TextBox(); cZoom.Width = 70; cZoom.FontSize = 15; cZoom.Padding = new Thickness(4, 2, 4, 2); cZoom.Margin = new Thickness(6, 2, 4, 2);
        cZoom.Background = Ui.Lista; cZoom.Foreground = Ui.TextoForte; cZoom.CaretBrush = Ui.TextoForte; cZoom.BorderBrush = Ui.Borda2;
        cZoom.HorizontalContentAlignment = HorizontalAlignment.Right; cZoom.VerticalContentAlignment = VerticalAlignment.Center;
        cZoom.ToolTip = "Digite a porcentagem exata (10 a 400) e Enter. Aceita decimal (87,5). Setas \u2191\u2193 = 1% (Shift = 10%).";
        bool cZoomMexido = false;

        Action atual = delegate {
            palco.Redesenhar();
            tRot.Text = "Rota\u00e7\u00e3o: " + (((tmp.Rotacao % 360) + 360) % 360) + "\u00b0" + (carga.Rot != 0 ? "   (+ " + carga.Rot + "\u00b0 da foto)" : "");
            tZoom.Text = "Zoom: " + (tmp.Zoom * 100).ToString("0.#", CultureInfo.InvariantCulture).Replace('.', ',') + "%";
            cZoom.Text = (tmp.Zoom * 100).ToString("0.#", CultureInfo.InvariantCulture).Replace('.', ','); cZoomMexido = false;
            tPos.Text = "Posi\u00e7\u00e3o: X " + (tmp.PosX * 100).ToString("+0.0;-0.0;0", CultureInfo.InvariantCulture) + "%   Y " + (tmp.PosY * 100).ToString("+0.0;-0.0;0", CultureInfo.InvariantCulture) + "%";
            bFit.Aceso = tmp.Ajuste == "fit"; bFill.Aceso = tmp.Ajuste == "fill"; bStr.Aceso = tmp.Ajuste == "stretch";
            ajustandoSlider = true; zoom.Value = Math.Max(10, Math.Min(400, tmp.Zoom * 100)); ajustandoSlider = false;
        };
        Action<double> mudarZoom = delegate (double z) { tmp.Zoom = Math.Max(0.1, Math.Min(4.0, z)); atual(); };

        pn.Children.Add(rot("Girar"));
        var gr = new Grid(); gr.ColumnDefinitions.Add(new ColumnDefinition()); gr.ColumnDefinitions.Add(new ColumnDefinition());
        var bGE = new Botao("\u21BA 90\u00b0", 15); var bGD = new Botao("\u21BB 90\u00b0", 15); Grid.SetColumn(bGD, 1);
        bGE.Clique = delegate { tmp.Rotacao = (tmp.Rotacao + 270) % 360; atual(); };
        bGD.Clique = delegate { tmp.Rotacao = (tmp.Rotacao + 90) % 360; atual(); };
        gr.Children.Add(bGE); gr.Children.Add(bGD); pn.Children.Add(gr); pn.Children.Add(tRot);

        pn.Children.Add(rot("Ajuste"));
        var ga = new UniformGrid3(); ga.Add(bFit); ga.Add(bFill); ga.Add(bStr); pn.Children.Add(ga.G);
        bFit.Clique = delegate { tmp.Ajuste = "fit"; atual(); };
        bFill.Clique = delegate { tmp.Ajuste = "fill"; atual(); };
        bStr.Clique = delegate { tmp.Ajuste = "stretch"; atual(); };

        pn.Children.Add(rot("Zoom  (rodinha, + / -, ou digite)"));
        pn.Children.Add(zoom);
        var lz = new StackPanel(); lz.Orientation = Orientation.Horizontal;
        var tPct = new TextBlock(); tPct.Text = "%"; tPct.Foreground = Ui.Azul; tPct.FontSize = 15; tPct.VerticalAlignment = VerticalAlignment.Center;
        var tZl = new TextBlock(); tZl.Text = "Zoom:"; tZl.Foreground = Ui.Azul; tZl.FontSize = 14; tZl.VerticalAlignment = VerticalAlignment.Center; tZl.Margin = new Thickness(6, 2, 0, 2);
        lz.Children.Add(tZl); lz.Children.Add(cZoom); lz.Children.Add(tPct); pn.Children.Add(lz);
        Func<bool> aplicarCampo = delegate {
            string t = cZoom.Text.Trim().TrimEnd('%').Trim().Replace(',', '.');
            double v;
            if (!double.TryParse(t, NumberStyles.Float, CultureInfo.InvariantCulture, out v) || v <= 0) { System.Media.SystemSounds.Beep.Play(); atual(); return false; }
            v = Math.Max(10, Math.Min(400, v));
            mudarZoom(v / 100.0); return true;
        };
        cZoom.TextChanged += delegate { cZoomMexido = true; };
        cZoom.GotKeyboardFocus += delegate { cZoom.Dispatcher.BeginInvoke(new Action(delegate { cZoom.SelectAll(); })); };
        cZoom.PreviewMouseLeftButtonDown += delegate (object s, MouseButtonEventArgs e) { if (!cZoom.IsKeyboardFocusWithin) { e.Handled = true; cZoom.Focus(); } };
        cZoom.LostKeyboardFocus += delegate { if (cZoomMexido) aplicarCampo(); };
        cZoom.PreviewKeyDown += delegate (object s, KeyEventArgs e) {
            double passo = (Keyboard.Modifiers & ModifierKeys.Shift) != 0 ? 10 : 1;
            if (e.Key == Key.Enter) { e.Handled = true; if (aplicarCampo()) cZoom.SelectAll(); }
            else if (e.Key == Key.Escape) { e.Handled = true; atual(); cZoom.SelectAll(); }
            else if (e.Key == Key.Up || e.Key == Key.Down) {
                e.Handled = true; if (cZoomMexido) aplicarCampo();
                double atualPct = Math.Round(tmp.Zoom * 100, 1);
                double novo = e.Key == Key.Up ? Math.Floor(atualPct / passo) * passo + passo : Math.Ceiling(atualPct / passo) * passo - passo;
                mudarZoom(Math.Max(10, Math.Min(400, novo)) / 100.0); cZoom.SelectAll();
            }
            else if (e.Key == Key.Tab) { if (cZoomMexido) aplicarCampo(); }
        };
        zoom.ValueChanged += delegate { if (!ajustandoSlider) mudarZoom(zoom.Value / 100.0); };
        var b100 = new Botao("100%", 13); b100.Clique = delegate { mudarZoom(1.0); }; pn.Children.Add(b100);

        pn.Children.Add(rot("Posi\u00e7\u00e3o  (arrastar; Shift = um eixo s\u00f3; setas)"));
        pn.Children.Add(tPos);
        var bCen = new Botao("Centralizar", 13); bCen.Clique = delegate { tmp.PosX = 0; tmp.PosY = 0; atual(); }; pn.Children.Add(bCen);

        pn.Children.Add(rot(" "));
        var bRest = new Botao("Restaurar tudo", 13); bRest.Clique = delegate { tmp.RestaurarEnquadramento(); atual(); }; pn.Children.Add(bRest);

        // arrastar = posicao (em fracao da tela); rodinha = zoom
        // Shift segurado: so no eixo em que o mouse andou mais (horizontal OU vertical)
        Point? ini = null; double iniX = 0, iniY = 0;
        area.MouseLeftButtonDown += delegate (object s, MouseButtonEventArgs e) { if (cZoom.IsKeyboardFocusWithin) { if (cZoomMexido) aplicarCampo(); Keyboard.ClearFocus(); w.Focus(); } ini = e.GetPosition(palco); iniX = tmp.PosX; iniY = tmp.PosY; area.CaptureMouse(); e.Handled = true; };
        area.MouseMove += delegate (object s, MouseEventArgs e) {
            if (ini == null || e.LeftButton != MouseButtonState.Pressed) return;
            Point p = e.GetPosition(palco);
            double dx = (p.X - ini.Value.X) / W, dy = (p.Y - ini.Value.Y) / H;
            if ((Keyboard.Modifiers & ModifierKeys.Shift) != 0) { if (Math.Abs(dx * W) >= Math.Abs(dy * H)) dy = 0; else dx = 0; }
            tmp.PosX = Math.Max(-1, Math.Min(1, iniX + dx)); tmp.PosY = Math.Max(-1, Math.Min(1, iniY + dy));
            atual();
        };
        area.MouseLeftButtonUp += delegate { ini = null; area.ReleaseMouseCapture(); };
        area.MouseWheel += delegate (object s, MouseWheelEventArgs e) { mudarZoom(tmp.Zoom * Math.Pow(1.08, e.Delta / 120.0)); e.Handled = true; };

        bool aplicado = false;
        Action ok = delegate {
            if (cZoomMexido && !aplicarCampo()) return;   // digitou e clicou OK sem Enter: vale o numero digitado
            aplicado = true;
            foreach (var it in sel) it.CopiarEnquadramento(tmp);
            w.Close();
            AplicarEnquadramento(sel, "enquadramento");
        };
        bOk.Clique = ok;
        bCanc.Clique = delegate { w.Close(); };
        w.PreviewKeyDown += delegate (object s, KeyEventArgs e) {
            if (cZoom.IsKeyboardFocusWithin) return;
            double passo = (Keyboard.Modifiers & ModifierKeys.Shift) != 0 ? 0.05 : 0.005;
            switch (e.Key) {
                case Key.Enter: e.Handled = true; ok(); break;
                case Key.Escape: e.Handled = true; w.Close(); break;
                case Key.Left: e.Handled = true; tmp.PosX -= passo; atual(); break;
                case Key.Right: e.Handled = true; tmp.PosX += passo; atual(); break;
                case Key.Up: e.Handled = true; tmp.PosY -= passo; atual(); break;
                case Key.Down: e.Handled = true; tmp.PosY += passo; atual(); break;
                case Key.Add: case Key.OemPlus: e.Handled = true; mudarZoom(tmp.Zoom * 1.05); break;
                case Key.Subtract: case Key.OemMinus: e.Handled = true; mudarZoom(tmp.Zoom / 1.05); break;
            }
        };
        w.Closed += delegate {
            if (carga.Video) FecharVideo(carga);
            editor = null;
            if (!aplicado) Cmd("enquadramento cancelado");
            try { if (ctl.IsVisible) ctl.Activate(); } catch { }
        };
        w.Content = dock;
        editor = w;
        atual();
        w.Show();
    }

    // ================= janela ao vivo =================
    // acha a janela do item: a mesma de antes; senao programa + titulo; senao programa + parte do titulo; senao a unica do programa
    IntPtr AcharJanela(Item it) {
        if (it.JanH != IntPtr.Zero && !JanelaConfere(it, it.JanH)) it.JanH = IntPtr.Zero;   // endereco reaproveitado por outra janela
        if (it.JanH != IntPtr.Zero && Janelas.IsWindow(it.JanH)) {
            string tt = Janelas.Titulo(it.JanH);
            if (tt != "" && tt != it.JanTitulo) { it.JanTitulo = tt; it.Arquivo = "janela://" + tt; }   // ex.: o YouTube troca o titulo
            return it.JanH;
        }
        it.JanH = IntPtr.Zero;
        List<JanelaInfo> l; try { l = Janelas.Listar(); } catch { return IntPtr.Zero; }
        JanelaInfo m = null;
        Func<JanelaInfo, bool> mesmoProg = delegate (JanelaInfo j) { return string.Equals(j.Processo, it.JanProcesso, StringComparison.OrdinalIgnoreCase); };
        foreach (var j in l) if (mesmoProg(j) && j.Titulo == it.JanTitulo) { m = j; break; }
        if (m == null && it.JanTitulo.Length >= 6) {
            string ini = it.JanTitulo.Substring(0, Math.Min(20, it.JanTitulo.Length));
            foreach (var j in l) if (mesmoProg(j) && (j.Titulo.StartsWith(ini) || it.JanTitulo.StartsWith(j.Titulo.Substring(0, Math.Min(20, j.Titulo.Length))))) { m = j; break; }
        }
        if (m == null) {
            var mesmos = l.FindAll(delegate (JanelaInfo j) { return mesmoProg(j) && j.Classe == it.JanClasse; });
            if (mesmos.Count == 1) m = mesmos[0];
        }
        if (m == null) return IntPtr.Zero;
        it.JanH = m.H; it.JanTitulo = m.Titulo; it.Arquivo = "janela://" + m.Titulo;
        return m.H;
    }

    // cabecalho das colunas alinhado com as linhas (recua a largura da barra de rolagem quando ela aparece)
    void AlinharCabecalho() {
        if (cabCol == null || lista == null) return;
        ScrollViewer sv = null;
        if (VisualTreeHelper.GetChildrenCount(lista) > 0) { var b = VisualTreeHelper.GetChild(lista, 0) as Border; if (b != null) sv = b.Child as ScrollViewer; }
        double dir = sv != null && sv.ComputedVerticalScrollBarVisibility == Visibility.Visible ? SystemParameters.VerticalScrollBarWidth : 0;
        var g = cabCol.Child as Grid;
        if (g != null && Math.Abs(g.Margin.Right - (dir + 3)) > 0.5) g.Margin = new Thickness(3, 0, dir + 3, 2);
    }

    // ================= tema =================
    // troca o tema: refaz a janela de controle (o que esta no ar, a playlist e a sessao continuam)
    void TrocarTema(string id) {
        if (id == Ui.T.Id) return;
        Ui.Aplicar(Tema.Achar(id)); Reg.Set("Tema", id);
        bool vis = ctl.IsVisible;
        SalvarPosCtl();
        SairTeclado(false);
        if (editor != null) { try { editor.Close(); } catch { } }
        vjNoAr.Soltar(); vjProx.Soltar(); vvProx.Soltar();
        foreach (var cv in vivos) if (cv.VN != null) cv.VN.Soltar();
        var velho = ctl;
        recriando = true;
        try { velho.Close(); } catch { }
        recriando = false;
        foreach (var it in itens) it.Linha = null;
        CriarControle();
        ReconstruirLista();
        chaveIco = "";
        AtualizarTela();
        AtualizarTudo();
        AtualizarSessao();
        PreCarregarProx();
        if (vis) MostrarControle();
        Cmd("tema: " + Ui.T.Nome);
        AtualizarTudo();
    }

    // ================= modo sessao =================
    static bool MutexExiste(string nome) { Mutex m; if (Mutex.TryOpenExisting(nome, out m)) { m.Dispose(); return true; } return false; }

    // chamado ao abrir/recolher e a cada 1 s: decide quem cuida da sessao (o ModoSessao, se estiver rodando; senao o Playback)
    void AtualizarSessao() {
        bool desejado = ativo && Reg.I("ModoSessao", 1) == 1;
        if (desejado) {
            if (mxAtivo == null) { try { mxAtivo = new Mutex(true, @"Local\OLGA_Playback_Ativo"); } catch { } }
            if (!sessaoPropria && !MutexExiste(@"Local\OLGA_ModoSessao")) LigarSessao();
            if (sessaoPropria && contaPoll % 2 == 0) {
                // tela mudou (Duplicar/Estender, projetor ligado): confere o fundo preto de novo
                string sig = AssinaturaTelas();
                if (sig != sigTelas) { sigTelas = sig; FundoPreto.Sincronizar(Reg.I("FundoPreto", 1) == 1); }
                // saida de audio trocada no meio: os sons do sistema da nova tambem ficam mudos
                try { string l0 = Reg.S("Sessao_SomAnterior", ""); string l1 = OlgaPlaybackAudio.Sessao.OlgaSessao.SilenciarSistema(l0); if (l1 != l0) Reg.Set("Sessao_SomAnterior", l1); } catch { }
            }
        } else {
            if (sessaoPropria) RestaurarSessao();
            if (mxAtivo != null) { try { mxAtivo.ReleaseMutex(); } catch { } mxAtivo.Dispose(); mxAtivo = null; }
            mouseSolto = false;
            if (travaMSAntes != null) { GravarMS("TravarNaSessao", travaMSAntes); travaMSAntes = null; }
        }
        if (bSessao != null) {
            bool ext = !sessaoPropria && desejado && MutexExiste(@"Local\OLGA_ModoSessao");
            bool ligada = sessaoPropria || (ext && LerMS("Ligado", "0") == "1");
            bSessao.Aceso = ligada;
            bool opcao = Reg.I("ModoSessao", 1) == 1;
            bSessao.Texto = ligada ? "SESS\u00c3O \u2713" + (ext ? " (ModoSess\u00e3o)" : "") : !opcao ? "SESS\u00c3O desligada" : !ativo ? "SESS\u00c3O (liga ao abrir)" : "SESS\u00c3O ...";
            bSessao.ToolTip = TextoSessao() + "\nClique: " + (opcao ? "desligar" : "ligar") + " o modo sess\u00e3o" + (ativo ? "." : " (vale quando o Playback abrir).");
            bool presa = sessaoPropria ? (Reg.I("TravarMouse", 1) == 1 && !mouseSolto) : (ext && ligada && LerMS("TravarNaSessao", "1") == "1");
            bMouse.Ativo = ligada;
            bMouse.Aceso = ligada && presa;
            bMouse.Texto = !ligada ? "\uD83D\uDD13 MOUSE" : presa ? "\uD83D\uDD12 MOUSE PRESO" : "\uD83D\uDD13 MOUSE LIVRE";
            bMouse.ToolTip = presa ? "O cursor est\u00e1 preso na tela principal. Clique para soltar (por exemplo, para levar o cursor ao projetor)." : "Cursor livre. Clique para prender de novo na tela principal.";
        }
    }

    string sigTelas = "";
    static string AssinaturaTelas() { var sb = new StringBuilder(); foreach (var t in Nativo.Telas()) sb.Append(t.Dev).Append('=').Append(t.X).Append(',').Append(t.Y).Append(',').Append(t.W).Append(',').Append(t.H).Append(';'); return sb.ToString(); }

    // valores do ModoSessao (Alternadores), que os grava como texto
    static string LerMS(string n, string d) {
        try { using (var k = Registry.CurrentUser.OpenSubKey(@"Software\OLGA\ModoSessao")) { object v = k == null ? null : k.GetValue(n); return v == null ? d : v.ToString(); } } catch { return d; }
    }
    static void GravarMS(string n, string v) {
        try { using (var k = Registry.CurrentUser.CreateSubKey(@"Software\OLGA\ModoSessao")) k.SetValue(n, v, RegistryValueKind.String); } catch { }
    }

    // MOUSE: solta ou prende o cursor sem desligar o resto da sessao
    void CmdMouse() {
        if (sessaoPropria) {
            mouseSolto = !mouseSolto;
            if (mouseSolto) SoltarTrava(); else GarantirTrava();
        } else if (MutexExiste(@"Local\OLGA_ModoSessao")) {
            string cur = LerMS("TravarNaSessao", "1");
            if (cur != "0") { if (travaMSAntes == null) travaMSAntes = cur; GravarMS("TravarNaSessao", "0"); }
            else { GravarMS("TravarNaSessao", travaMSAntes ?? "1"); travaMSAntes = null; }
        } else return;
        AtualizarSessao();
        Cmd(bMouse.Aceso ? "mouse preso" : "mouse livre");
        AtualizarTudo();
    }

    string TextoSessao() {
        if (sessaoPropria) return "Sess\u00e3o do Playback ligada: sem suspens\u00e3o, sem prote\u00e7\u00e3o de tela, Alto desempenho, sons do sistema mudos" + (Reg.I("TravarMouse", 1) == 1 ? ", mouse preso na tela principal" : "");
        if (ativo && Reg.I("ModoSessao", 1) == 1 && MutexExiste(@"Local\OLGA_ModoSessao")) return "Sess\u00e3o pelo ModoSess\u00e3o dos Alternadores (liga sozinho com o Playback aberto)";
        return ativo ? "Modo sess\u00e3o desligado" : "Em repouso: modo sess\u00e3o desligado";
    }

    static string PlanoAtivo() {
        try {
            var psi = new System.Diagnostics.ProcessStartInfo("powercfg.exe", "/getactivescheme");
            psi.UseShellExecute = false; psi.CreateNoWindow = true; psi.RedirectStandardOutput = true;
            using (var p = System.Diagnostics.Process.Start(psi)) {
                string o = p.StandardOutput.ReadToEnd(); p.WaitForExit(5000);
                var m = System.Text.RegularExpressions.Regex.Match(o, "[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}");
                return m.Success ? m.Value.ToLowerInvariant() : "";
            }
        } catch { return ""; }
    }
    static void DefinirPlano(string g) {
        if (string.IsNullOrEmpty(g)) return;
        try { var psi = new System.Diagnostics.ProcessStartInfo("powercfg.exe", "/setactive " + g); psi.UseShellExecute = false; psi.CreateNoWindow = true; using (var p = System.Diagnostics.Process.Start(psi)) p.WaitForExit(5000); } catch { }
    }
    const string ALTO = "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c";
    static bool Win10 { get { return Environment.OSVersion.Version.Build < 22000; } }

    void LigarSessao() {
        if (sessaoPropria) return;
        try { mxPropria = new Mutex(true, @"Local\OLGA_Playback_SessaoPropria"); } catch { }
        var falhas = new List<string>();
        try {
            Reg.Set("Sessao_PlanoAnterior", PlanoAtivo());
            Reg.Set("Sessao_ProtecaoAnterior", OlgaPlaybackAudio.Sessao.OlgaSessao.ProtecaoAtiva());
            Reg.Set("Sessao_FocoAnterior", Win10 ? OlgaPlaybackAudio.Sessao.OlgaSessao.LerFoco().ToString() : "");
            Reg.Set("Sessao_Ligado", "1");
            OlgaPlaybackAudio.Sessao.OlgaSessao.ManterAcordado(true);
            OlgaPlaybackAudio.Sessao.OlgaSessao.DefinirProtecao(0);
            DefinirPlano(ALTO); if (PlanoAtivo() != ALTO) falhas.Add("Alto desempenho");
            if (Win10 && !OlgaPlaybackAudio.Sessao.OlgaSessao.DefinirFoco(2)) falhas.Add("Assistente de foco");
            Reg.Set("Sessao_SomAnterior", OlgaPlaybackAudio.Sessao.OlgaSessao.SilenciarSistema(""));
            if (!OlgaPlaybackAudio.Sessao.OlgaSessao.SistemaMudo()) falhas.Add("sons do sistema mudos");
            if (!PedirUAC("sessao")) falhas.Add("UAC sem escurecer (reinstale o Playback)");
            SilenciarSomUAC(true);
            sigTelas = AssinaturaTelas();
            if (Reg.I("FundoPreto", 1) == 1) FundoPreto.Sincronizar(true);
        } catch (Exception ex) { Log("ligar sessao: " + ex.Message); falhas.Add("erro"); }
        sessaoPropria = true;
        Cmd("modo sess\u00e3o ligado");
        if (falhas.Count > 0) Aviso("modo sess\u00e3o: n\u00e3o consegui " + string.Join(", ", falhas.ToArray()), true);
    }

    void RestaurarSessao() {
        try {
            OlgaPlaybackAudio.Sessao.OlgaSessao.ManterAcordado(false);
            string p = Reg.S("Sessao_ProtecaoAnterior", ""); int pv; if (int.TryParse(p, out pv)) OlgaPlaybackAudio.Sessao.OlgaSessao.DefinirProtecao(pv);
            string pl = Reg.S("Sessao_PlanoAnterior", ""); if (pl != "" && pl != ALTO) DefinirPlano(pl);
            string fo = Reg.S("Sessao_FocoAnterior", ""); int fv; if (Win10 && int.TryParse(fo, out fv) && fv >= 0) OlgaPlaybackAudio.Sessao.OlgaSessao.DefinirFoco(fv);
            OlgaPlaybackAudio.Sessao.OlgaSessao.RestaurarSistema(Reg.S("Sessao_SomAnterior", ""));
            PedirUAC("normal");
            SilenciarSomUAC(false);
            FundoPreto.Sincronizar(false);
        } catch (Exception ex) { Log("restaurar sessao: " + ex.Message); }
        Reg.Set("Sessao_Ligado", "0");
        SoltarTrava();
        if (sessaoPropria) Cmd("modo sess\u00e3o desligado");
        sessaoPropria = false;
        if (mxPropria != null) { try { mxPropria.ReleaseMutex(); } catch { } mxPropria.Dispose(); mxPropria = null; }
    }

    // UAC sem escurecer: a tarefa OLGA_PlaybackUAC (do instalador) muda PromptOnSecureDesktop; false = sem a tarefa
    static int Rodar(string exe, string args) {
        try {
            var psi = new System.Diagnostics.ProcessStartInfo(exe, args); psi.UseShellExecute = false; psi.CreateNoWindow = true;
            psi.RedirectStandardOutput = true; psi.RedirectStandardError = true;
            using (var p = System.Diagnostics.Process.Start(psi)) { p.StandardOutput.ReadToEnd(); p.WaitForExit(10000); return p.ExitCode; }
        } catch { return -1; }
    }
    bool PedirUAC(string pedido) {
        if (Rodar("schtasks.exe", "/query /tn OLGA_PlaybackUAC") != 0) return false;
        Reg.Set("Sessao_UACFeito", ""); Reg.Set("Sessao_UACPedido", pedido);
        return Rodar("schtasks.exe", "/run /tn OLGA_PlaybackUAC") == 0;
    }
    // som da janela do UAC (nao passa pelos "Sons do sistema" mudos): vazio durante a sessao
    const string SOMUAC = @"AppEvents\Schemes\Apps\.Default\WindowsUAC\.Current";
    void SilenciarSomUAC(bool silenciar) {
        try {
            using (var k = Registry.CurrentUser.OpenSubKey(SOMUAC, true)) {
                if (k == null) return;
                if (silenciar) {
                    if (Reg.S("Sessao_SomUACAnterior", "") == "") { object v = k.GetValue(""); Reg.Set("Sessao_SomUACAnterior", "v:" + (v == null ? "" : v.ToString())); }
                    k.SetValue("", "");
                } else {
                    string a = Reg.S("Sessao_SomUACAnterior", "");
                    if (a.StartsWith("v:")) k.SetValue("", a.Substring(2));
                    Reg.Set("Sessao_SomUACAnterior", "");
                }
            }
        } catch { }
    }

    // trava do mouse na tela principal (sessao propria); solta durante o clique remoto do Retorno
    [StructLayout(LayoutKind.Sequential)] struct RECTC { public int L, T, R, B; }
    [DllImport("user32.dll")] static extern bool ClipCursor(ref RECTC r);
    [DllImport("user32.dll", EntryPoint = "ClipCursor")] static extern bool ClipCursorNulo(IntPtr r);
    [DllImport("user32.dll")] static extern bool GetClipCursor(out RECTC r);
    bool travaAplicada;

    void GarantirTrava() {
        if (!sessaoPropria || Reg.I("TravarMouse", 1) != 1 || mouseSolto) { if (travaAplicada) SoltarTrava(); return; }
        if (MutexExiste(@"Local\OLGA_CliqueRemoto")) return;
        Tela pr = null; foreach (var x in Nativo.Telas()) if (x.Principal) pr = x;
        if (pr == null) return;
        RECTC a; GetClipCursor(out a);
        if (a.L == pr.X && a.T == pr.Y && a.R == pr.X + pr.W && a.B == pr.Y + pr.H) { travaAplicada = true; return; }
        var r = new RECTC(); r.L = pr.X; r.T = pr.Y; r.R = pr.X + pr.W; r.B = pr.Y + pr.H;
        ClipCursor(ref r); travaAplicada = true;
    }
    void SoltarTrava() { if (travaAplicada) { ClipCursorNulo(IntPtr.Zero); travaAplicada = false; } }

    // janela que a linha da janela controla: a do NO AR; senao a da PROXIMA
    Item JanelaEmFoco() {
        if (cargaNoAr != null && cargaNoAr.Janela && itemNoAr != null) return itemNoAr;
        if (idxProx < itens.Count && itens[idxProx].EhJanela) return itens[idxProx];
        return null;
    }

    bool NoProjetor(IntPtr h) { return h != IntPtr.Zero && telaAtual != null && !modoJanela && Janelas.Monitor(h) == telaAtual.Dev; }

    void AtualizarLinhaJanela(Item ji) {
        IntPtr h = ji.JanH != IntPtr.Zero && Janelas.IsWindow(ji.JanH) ? ji.JanH : IntPtr.Zero;
        bool noAr = cargaNoAr != null && cargaNoAr.Janela && itemNoAr == ji;
        bool proj = NoProjetor(h);
        bTeclado.Ativo = h != IntPtr.Zero; bLevar.Ativo = h != IntPtr.Zero && (proj || (telaAtual != null && !modoJanela));
        bTeclado.Aceso = tecladoEm != IntPtr.Zero && tecladoEm == h;
        bTeclado.Texto = bTeclado.Aceso ? "\u2328  TECLADO NA JANELA (F12 volta)" : "\u2328  TECLADO \u2192 JANELA";
        bLevar.Texto = proj ? "\u25BC  TRAZER PARA ESTA TELA" : "\u25B2  LEVAR PARA O PROJETOR";
        string t = (noAr ? "NO AR: " : "PR\u00d3XIMA: ") + ji.JanTitulo + "   \u00b7   ";
        if (h == IntPtr.Zero) t += "janela n\u00e3o encontrada";
        else t += (proj ? "no projetor, atr\u00e1s da sa\u00edda (tela cheia fica l\u00e1)" : "na tela principal") + "   \u00b7   clique no monitor = clique na janela";
        if (tJanInfo.Text != t) tJanInfo.Text = t;
    }

    void CmdLevarJanela() {
        var ji = JanelaEmFoco(); if (ji == null) return;
        IntPtr h = AcharJanela(ji); if (h == IntPtr.Zero) { Aviso("janela n\u00e3o encontrada: abra o programa", true); return; }
        if (NoProjetor(h)) TrazerJanela(ji, h); else LevarJanela(ji, h, true);
    }

    void LevarJanela(Item it, IntPtr h, bool avisar) {
        if (telaAtual == null || modoJanela) { if (avisar) Aviso("sem projetor (segunda tela) para levar a janela", true); return; }
        if (NoProjetor(h)) return;
        Janelas.LUGAR antes;
        if (!levadas.ContainsKey(h) && Janelas.Lugar(h, out antes)) levadas[h] = antes;
        Janelas.LevarPara(h, telaAtual);
        PublicarJanelasNoProjetor();
        Cmd("janela no projetor");
        if (avisar) Aviso("janela levada para o projetor (atr\u00e1s da sa\u00edda): a tela cheia dela fica l\u00e1. Opere pelo monitor ou pelo TECLADO \u2192 JANELA.", false, 15);
        disp.BeginInvoke(DispatcherPriority.Background, new Action(delegate { try { if (ctl.IsVisible) ctl.Activate(); } catch { } AtualizarTudo(); }));
    }

    void TrazerJanela(Item it, IntPtr h) {
        Janelas.LUGAR antes;
        if (levadas.TryGetValue(h, out antes)) { levadas.Remove(h); Janelas.Devolver(h, antes); }
        else {
            Tela princ = null; foreach (var t in Nativo.Telas()) if (t.Principal) princ = t;
            if (princ == null) return;
            Janelas.LevarPara(h, princ);
        }
        PublicarJanelasNoProjetor();
        Cmd("janela na tela principal");
        disp.BeginInvoke(DispatcherPriority.Background, new Action(delegate { try { if (ctl.IsVisible) ctl.Activate(); } catch { } AtualizarTudo(); }));
    }

    // janela levada ao projetor que nao esta mais no ar nem na PROXIMA: volta para onde estava
    void DevolverJanelas() {
        if (levadas.Count == 0) return;
        IntPtr noAr = cargaNoAr != null && cargaNoAr.Janela ? cargaNoAr.Hwnd : IntPtr.Zero;
        IntPtr prox = idxProx < itens.Count && itens[idxProx].EhJanela ? itens[idxProx].JanH : IntPtr.Zero;
        bool mudou = false;
        foreach (var h in new List<IntPtr>(levadas.Keys)) {
            if (!Janelas.IsWindow(h)) { levadas.Remove(h); continue; }
            if (h == noAr || h == prox) continue;
            var antes = levadas[h]; levadas.Remove(h);
            Item dono = null; foreach (var it in itens) if (it.EhJanela && it.JanH == h) { dono = it; break; }
            if (dono == null || !JanelaConfere(dono, h)) continue;   // nao e mais a janela do item: nao mexe
            if (NoProjetor(h)) { Janelas.Devolver(h, antes); mudou = true; }
        }
        if (mudou) {
            PublicarJanelasNoProjetor();
            Cmd("janela de volta para a tela principal");
            disp.BeginInvoke(DispatcherPriority.Background, new Action(delegate { try { if (ctl.IsVisible) ctl.Activate(); } catch { } }));
        }
    }

    // janelas do Playback que estao no projetor: o ModoSessao (Alternadores) nao as devolve para a tela principal
    void PublicarJanelasNoProjetor() {
        var l = new List<string>();
        foreach (var it in itens) if (it.EhJanela && it.JanH != IntPtr.Zero && Janelas.IsWindow(it.JanH) && NoProjetor(it.JanH)) l.Add(it.JanH.ToInt64().ToString());
        string s = string.Join(";", l.ToArray());
        if (s == listaProjetor) return;
        listaProjetor = s;
        try { using (var k = Registry.CurrentUser.CreateSubKey(@"Software\OLGA\JanelasNoProjetor")) k.SetValue("Lista", s, RegistryValueKind.String); } catch { }
    }

    // clique no monitor (NO AR / PROXIMA) com janela ao vivo: o mesmo clique na janela
    bool CliqueNaJanela(Vitrine v, Palco p, MouseButtonEventArgs e) {
        if (!v.Ativa || v.Opac < 0.5) return false;
        if (e.ChangedButton != MouseButton.Left && e.ChangedButton != MouseButton.Right) return false;
        int x, y;
        if (!v.PontoNaFonte(e.GetPosition(p), out x, out y)) return false;
        Janelas.Clicar(v.Fonte, x, y, e.ChangedButton == MouseButton.Right, e.ClickCount >= 2);
        Cmd("clique na janela");
        return true;
    }

    [DllImport("user32.dll")] static extern bool RegisterHotKey(IntPtr h, int id, uint mod, uint vk);
    [DllImport("user32.dll")] static extern bool UnregisterHotKey(IntPtr h, int id);

    void CmdTeclado() {
        var ji = JanelaEmFoco(); if (ji == null) return;
        IntPtr h = AcharJanela(ji); if (h == IntPtr.Zero) { Aviso("janela n\u00e3o encontrada", true); return; }
        if (tecladoEm == h) { SairTeclado(true); return; }
        tecladoEm = h;
        try { RegisterHotKey(new WindowInteropHelper(ctl).Handle, 0xB012, 0x4000, 0x7B); } catch { }   // F12, sem repetir
        Janelas.Focar(h);
        Aviso("\u2328 teclado e passador indo para a janela \"" + ji.JanTitulo + "\"   \u00b7   F12 ou clique no Playback devolve", true, 0);
        AtualizarVideoUi();
    }

    void SairTeclado(bool ativar) {
        if (tecladoEm == IntPtr.Zero) return;
        tecladoEm = IntPtr.Zero;
        try { UnregisterHotKey(new WindowInteropHelper(ctl).Handle, 0xB012); } catch { }
        if (aviso.StartsWith("\u2328")) { aviso = ""; StatusAviso(); }
        if (ativar) { try { ctl.Activate(); } catch { } }
        Cmd("teclado de volta ao Playback");
        AtualizarVideoUi();
    }

    // a janela guardada ainda e a do item? (mesmo programa e classe, visivel, nao e ferramenta OLGA)
    static bool JanelaConfere(Item it, IntPtr h) {
        if (!Janelas.IsWindow(h) || !Janelas.Visivel(h)) return false;
        string p = Janelas.ProcessoDe(h);
        if (string.Equals(p, "powershell", StringComparison.OrdinalIgnoreCase)) return false;
        if (!string.IsNullOrEmpty(it.JanProcesso) && !string.Equals(p, it.JanProcesso, StringComparison.OrdinalIgnoreCase)) return false;
        if (!string.IsNullOrEmpty(it.JanClasse) && Janelas.ClasseDe(h) != it.JanClasse) return false;
        return true;
    }

    // fade das janelas ao vivo e dos videos (miniaturas) e posicao (acompanha redimensionar/rolar)
    void TickJanelas() {
        if (++contaSessao % 5 == 0) GarantirTrava();   // ~150 ms
        PassoVitrines();
    }

    // opacidade das miniaturas pelo tempo real do fade; durante o fade roda a cada quadro da tela (Rendering)
    void PassoVitrines() {
        var ag = DateTime.Now; double dt = Math.Max(0, Math.Min(200, (ag - ultVit).TotalMilliseconds)); ultVit = ag;
        double passo = fadeMs > 0 ? dt / fadeMs : 1;
        bool animando = false;
        var todas = new List<Vitrine> { vjSaida, vjNoAr, vjProx, vvProx };
        foreach (var c in vivos.ToArray()) { if (c.VS != null) todas.Add(c.VS); if (c.VN != null) todas.Add(c.VN); }
        foreach (var v in todas) {
            if (!v.Ativa) continue;
            if (v.Opac < v.OpacAlvo) v.Opac = Math.Min(v.OpacAlvo, v.Opac + passo);
            else if (v.Opac > v.OpacAlvo) v.Opac = Math.Max(v.OpacAlvo, v.Opac - passo);
            if (Math.Abs(v.Opac - v.OpacAlvo) > 0.0001) animando = true;
            if (v.Opac <= 0 && v.OpacAlvo <= 0 && v != vjProx && v != vvProx) { v.Soltar(); continue; }
            v.Atualizar();
        }
        if (animando && !renderLigado) { renderLigado = true; CompositionTarget.Rendering += AoRender; }
        else if (!animando && renderLigado) { renderLigado = false; CompositionTarget.Rendering -= AoRender; }
    }
    void AoRender(object s, EventArgs e) { PassoVitrines(); }

    void EscolherJanela() {
        var w = new Window();
        w.Title = "Adicionar janela ao vivo"; w.Owner = ctl.IsVisible ? ctl : null;
        w.Width = 760; w.Height = 560; w.WindowStartupLocation = WindowStartupLocation.CenterOwner; w.ShowInTaskbar = false;
        w.Background = Ui.Fundo; w.Foreground = Ui.Texto; w.FontFamily = Ui.Fonte; w.FontSize = 13;
        var dock = new DockPanel(); dock.Margin = new Thickness(10);
        var dica = new TextBlock(); dica.TextWrapping = TextWrapping.Wrap; dica.Foreground = Ui.Cinza; dica.Margin = new Thickness(2, 0, 2, 8);
        dica.Text = "Escolha a janela que vai aparecer AO VIVO no projetor. Voc\u00ea opera a janela na tela principal (play no YouTube, passar slide) e o p\u00fablico v\u00ea s\u00f3 o conte\u00fado dela. " +
            "A janela n\u00e3o pode ficar minimizada (o GO restaura). Para tirar a barra do navegador, use o Recorte (clique direito no item) ou abra a p\u00e1gina como app (Edge: Aplicativos > Instalar este site como um aplicativo). " +
            "PowerPoint: Apresenta\u00e7\u00e3o de Slides > Configurar > Apresentada por uma pessoa (janela).";
        DockPanel.SetDock(dica, Dock.Top); dock.Children.Add(dica);
        var rod = new DockPanel(); rod.Margin = new Thickness(0, 8, 0, 0);
        var bOk = new Botao("Adicionar", 14); bOk.Width = 140; bOk.Height = 40; bOk.CorNormal = Ui.Cor("#1F7A35"); bOk.CorSobre = Ui.Cor("#279443"); bOk.Pintar();
        var bCanc = new Botao("Cancelar", 14); bCanc.Width = 120; bCanc.Height = 40;
        var bAtu = new Botao("Atualizar lista", 13); bAtu.Height = 40;
        DockPanel.SetDock(bOk, Dock.Right); DockPanel.SetDock(bCanc, Dock.Right); DockPanel.SetDock(bAtu, Dock.Left);
        rod.Children.Add(bOk); rod.Children.Add(bCanc); rod.Children.Add(bAtu); rod.Children.Add(new Border());
        DockPanel.SetDock(rod, Dock.Bottom); dock.Children.Add(rod);
        var lb = new ListBox(); lb.Background = Ui.Lista; lb.Foreground = Ui.Texto; lb.BorderBrush = Ui.Borda;
        dock.Children.Add(lb);
        w.Content = dock;
        Action carregar = delegate {
            lb.Items.Clear();
            foreach (var j in Janelas.Listar()) {
                var li = new ListBoxItem(); li.Tag = j; li.Padding = new Thickness(6, 4, 6, 4);
                var sp = new StackPanel();
                var t1 = new TextBlock(); t1.Text = j.Titulo; t1.FontSize = 14; t1.TextTrimming = TextTrimming.CharacterEllipsis;
                var t2 = new TextBlock(); t2.Text = j.Processo + (j.Minimizada ? "   (minimizada)" : ""); t2.Foreground = Ui.Cinza; t2.FontSize = 12;
                sp.Children.Add(t1); sp.Children.Add(t2); li.Content = sp;
                lb.Items.Add(li);
            }
        };
        carregar();
        Action ok = delegate {
            var li = lb.SelectedItem as ListBoxItem; if (li == null) return;
            var j = (JanelaInfo)li.Tag;
            w.Close();
            AdicionarJanela(j);
        };
        bOk.Clique = ok; bCanc.Clique = delegate { w.Close(); }; bAtu.Clique = carregar;
        lb.MouseDoubleClick += delegate { ok(); };
        w.PreviewKeyDown += delegate (object s, KeyEventArgs e) { if (e.Key == Key.Escape) { e.Handled = true; w.Close(); } else if (e.Key == Key.Enter) { e.Handled = true; ok(); } };
        w.Show();
    }

    void AdicionarJanela(JanelaInfo j) {
        var it = new Item(); it.Id = NovoId(); it.Tipo = "janela";
        it.JanProcesso = j.Processo; it.JanTitulo = j.Titulo; it.JanClasse = j.Classe; it.JanH = j.H;
        it.Arquivo = "janela://" + j.Titulo;
        Item antesProx = idxProx < itens.Count ? itens[idxProx] : null;
        int nAntes = itens.Count, pos = Math.Max(0, Math.Min(PosInsercao(), nAntes));
        itens.Insert(pos, it);
        if (antesProx == null) idxProx = pos >= nAntes ? nAntes : itens.Count; else idxProx = itens.IndexOf(antesProx);
        ReconstruirLista();
        lista.SelectedItems.Clear(); it.Linha.IsSelected = true; lista.ScrollIntoView(it.Linha);
        FilaMini(it);
        PreCarregarProx();
        Cmd("+ janela"); Aviso("janela adicionada: " + j.Titulo + " (" + j.Processo + ")", false);
        AtualizarTudo(); AgendarSalvar();
    }

    // recorte da janela (tira barra do navegador, bordas): muda na hora (PROXIMA/NO AR mostram); Cancelar volta
    void AbrirRecorte(Item it) {
        var antes = (double[])it.JanRecorte.Clone();
        var w = new Window();
        w.Title = "Recorte - " + it.JanTitulo; w.Owner = ctl.IsVisible ? ctl : null;
        w.Width = 460; w.SizeToContent = SizeToContent.Height; w.ResizeMode = ResizeMode.NoResize;
        w.WindowStartupLocation = WindowStartupLocation.CenterOwner; w.ShowInTaskbar = false;
        w.Background = Ui.Fundo; w.Foreground = Ui.Texto; w.FontFamily = Ui.Fonte; w.FontSize = 13;
        var sp = new StackPanel(); sp.Margin = new Thickness(14);
        var info = new TextBlock(); info.TextWrapping = TextWrapping.Wrap; info.Foreground = Ui.Cinza; info.Margin = new Thickness(0, 0, 0, 8);
        info.Text = "Corta as bordas da janela (em % do tamanho dela). A mudan\u00e7a aparece na hora nos monitores" + (it == itemNoAr ? " e NO PROJETOR (o item est\u00e1 no ar)." : ".");
        if (it == itemNoAr) info.Foreground = Ui.Amarelo;
        sp.Children.Add(info);
        string[] nomes = { "Esquerda", "Topo", "Direita", "Base" };
        for (int k = 0; k < 4; k++) {
            int kk = k;
            var g = new Grid(); g.Margin = new Thickness(0, 4, 0, 4);
            g.ColumnDefinitions.Add(new ColumnDefinition { Width = new GridLength(80) });
            g.ColumnDefinitions.Add(new ColumnDefinition());
            g.ColumnDefinitions.Add(new ColumnDefinition { Width = new GridLength(54) });
            var tn = new TextBlock(); tn.Text = nomes[k]; tn.VerticalAlignment = VerticalAlignment.Center;
            var sl = new Slider(); sl.Minimum = 0; sl.Maximum = 45; sl.Value = it.JanRecorte[k] * 100; sl.SmallChange = 0.5; sl.LargeChange = 5; sl.VerticalAlignment = VerticalAlignment.Center;
            var tv = new TextBlock(); tv.Text = sl.Value.ToString("0.0") + "%"; tv.VerticalAlignment = VerticalAlignment.Center; tv.HorizontalAlignment = HorizontalAlignment.Right;
            sl.ValueChanged += delegate { it.JanRecorte[kk] = sl.Value / 100.0; tv.Text = sl.Value.ToString("0.0") + "%"; };
            Grid.SetColumn(sl, 1); Grid.SetColumn(tv, 2);
            g.Children.Add(tn); g.Children.Add(sl); g.Children.Add(tv);
            sp.Children.Add(g);
        }
        var rod = new StackPanel(); rod.Orientation = Orientation.Horizontal; rod.HorizontalAlignment = HorizontalAlignment.Right; rod.Margin = new Thickness(0, 10, 0, 0);
        var bZero = new Botao("Sem recorte", 13); var bCanc = new Botao("Cancelar", 13); var bOk = new Botao("OK", 13); bOk.Width = 90;
        bOk.CorNormal = Ui.Cor("#1F7A35"); bOk.CorSobre = Ui.Cor("#279443"); bOk.Pintar();
        rod.Children.Add(bZero); rod.Children.Add(bCanc); rod.Children.Add(bOk);
        sp.Children.Add(rod);
        w.Content = sp;
        bool ok = false;
        bZero.Clique = delegate { foreach (var o in sp.Children) { var g = o as Grid; if (g == null) continue; foreach (var c in g.Children) { var s = c as Slider; if (s != null) s.Value = 0; } } };
        bOk.Clique = delegate { ok = true; w.Close(); };
        bCanc.Clique = delegate { w.Close(); };
        w.Closed += delegate {
            if (!ok) { it.JanRecorte = antes; return; }
            Cmd("recorte da janela"); AtualizarTudo(); AgendarSalvar();
        };
        w.Show();
    }

    // ================= painel AUDIO =================
    FrameworkElement CriarPainelAudio() {
        var borda = new Border(); borda.Background = Ui.Painel; borda.BorderBrush = Ui.Borda; borda.BorderThickness = new Thickness(0, 1, 0, 0);
        var dp = new DockPanel(); dp.Margin = new Thickness(8, 4, 8, 4);
        bAudioCab = new Botao("\u00c1UDIO \u25BE", 13); bAudioCab.Width = 92; bAudioCab.Height = 58; bAudioCab.ToolTip = "Mostra / esconde o painel de \u00e1udio";
        DockPanel.SetDock(bAudioCab, Dock.Left); dp.Children.Add(bAudioCab);
        painelAudio = new Grid();
        foreach (var gl in new GridLength[] { GridLength.Auto, new GridLength(1, GridUnitType.Star), GridLength.Auto, GridLength.Auto, GridLength.Auto }) { var cd = new ColumnDefinition(); cd.Width = gl; painelAudio.ColumnDefinitions.Add(cd); }
        vu = new VuBarras(); vu.Margin = new Thickness(6, 0, 10, 0); vu.ToolTip = "VU da sa\u00edda de \u00e1udio (por canal). Barra branca = pico; vermelho em cima = CLIP.";
        var meio = new StackPanel(); meio.VerticalAlignment = VerticalAlignment.Center; meio.Margin = new Thickness(0, 0, 8, 0);
        bSaidaAudio = new Botao("Sa\u00edda: ...", 12); bSaidaAudio.HorizontalAlignment = HorizontalAlignment.Left; bSaidaAudio.MaxWidth = 380;
        bSaidaAudio.ToolTip = "Sa\u00edda de \u00e1udio do Windows (clique: escolher / mudo)";
        tAudioInfo = new TextBlock(); tAudioInfo.Foreground = Ui.Cinza; tAudioInfo.Margin = new Thickness(6, 2, 0, 0); tAudioInfo.TextTrimming = TextTrimming.CharacterEllipsis;
        meio.Children.Add(bSaidaAudio); meio.Children.Add(tAudioInfo);
        bFormato = new Botao("-- kHz", 13); bFormato.Width = 150; bFormato.Height = 50; bFormato.ToolTip = "Formato da sa\u00edda (Propriedades > Avan\u00e7ado do Windows). Verde = 48 kHz.";
        bTom = new Botao("TOM TESTE", 13); bTom.Width = 120; bTom.Height = 50; bTom.CorAceso = Ui.Cor("#C66A00"); bTom.ToolTip = "Pink noise (ou voz) em um canal de cada vez, para conferir a sala";
        bRetorno = new Botao("\uD83C\uDFA7 RETORNO", 13); bRetorno.Width = 130; bRetorno.Height = 50; bRetorno.CorAceso = Ui.Cor("#1E6FD9"); bRetorno.ToolTip = "Ouvir no fone do PC o que sai pela sa\u00edda (HDMI). Clique: menu.";
        Grid.SetColumn(vu, 0); Grid.SetColumn(meio, 1); Grid.SetColumn(bFormato, 2); Grid.SetColumn(bTom, 3); Grid.SetColumn(bRetorno, 4);
        painelAudio.Children.Add(vu); painelAudio.Children.Add(meio); painelAudio.Children.Add(bFormato); painelAudio.Children.Add(bTom); painelAudio.Children.Add(bRetorno);
        dp.Children.Add(painelAudio);
        borda.Child = dp;
        bool aberto = Reg.I("PainelAudio", 1) == 1;
        Action aplicar = delegate { painelAudio.Visibility = aberto ? Visibility.Visible : Visibility.Collapsed; bAudioCab.Texto = aberto ? "\u00c1UDIO \u25BE" : "\u00c1UDIO \u25B8"; bAudioCab.Height = aberto ? 58 : 30; };
        aplicar();
        bAudioCab.Clique = delegate { aberto = !aberto; Reg.Set("PainelAudio", aberto ? 1 : 0); aplicar(); };
        bSaidaAudio.Clique = delegate { AbrirMenu(bSaidaAudio, MenuSaidas()); };
        bFormato.Clique = delegate { AbrirMenu(bFormato, MenuFormato()); };
        bTom.Clique = delegate { AbrirMenu(bTom, MenuTom()); };
        bRetorno.Clique = delegate { AbrirMenu(bRetorno, MenuRetorno()); };
        return borda;
    }

    static void AbrirMenu(FrameworkElement alvo, ContextMenu cm) { cm.PlacementTarget = alvo; cm.Placement = System.Windows.Controls.Primitives.PlacementMode.Top; cm.IsOpen = true; }
    static MenuItem Mn(string txt, bool marcado, Action a) { var m = new MenuItem(); m.Header = txt; m.IsChecked = marcado; m.Click += delegate { a(); }; return m; }
    static MenuItem MnTitulo(string txt) { var m = new MenuItem(); m.Header = txt; m.IsEnabled = false; return m; }

    ContextMenu MenuSaidas() {
        var cm = new ContextMenu();
        string atual = null; try { atual = OlgaPlaybackAudio.Alt.AltAudio.Atual(); } catch { }
        try {
            foreach (var s in OlgaPlaybackAudio.Alt.AltAudio.Listar()) {
                string id = s.Id, nm = s.Nome;
                cm.Items.Add(Mn(nm, id == atual, delegate {
                    PararTom();
                    int r = OlgaPlaybackAudio.Alt.AltAudio.Definir(id);
                    if (r != 0) Aviso("o Windows n\u00e3o trocou a sa\u00edda (0x" + r.ToString("X8") + ")", true); else Cmd("sa\u00edda de \u00e1udio: " + nm);
                }));
            }
        } catch (Exception ex) { cm.Items.Add(MnTitulo("n\u00e3o consegui listar: " + ex.Message)); }
        cm.Items.Add(new Separator());
        bool mudo = false; try { mudo = atual != null && OlgaPlaybackAudio.Alt.AltAudio.Mudo(atual); } catch { }
        cm.Items.Add(Mn("Mudo (Windows)", mudo, delegate { try { OlgaPlaybackAudio.Alt.AltAudio.DefinirMudo(atual, !mudo); Cmd(!mudo ? "mudo" : "som"); } catch { } }));
        cm.Items.Add(Mn("Painel de som do Windows...", false, delegate { try { System.Diagnostics.Process.Start("control.exe", "mmsys.cpl"); } catch { } }));
        return cm;
    }

    ContextMenu MenuFormato() {
        var cm = new ContextMenu();
        OlgaPlaybackAudio.Fmt.FaInfo f = null; try { f = OlgaPlaybackAudio.Fmt.OlgaFormato.Ler(); } catch { }
        cm.Items.Add(MnTitulo(f == null ? "sem sa\u00edda de \u00e1udio" : f.Nome + ": " + (f.Taxa / 1000.0).ToString("0.#", new CultureInfo("pt-BR")) + " kHz / " + f.Validos + " bits, " + OlgaPlaybackAudio.Fmt.OlgaFormato.Canais(f)));
        cm.Items.Add(new Separator());
        foreach (var op in new int[][] { new int[] { 44100, 16 }, new int[] { 48000, 16 }, new int[] { 48000, 24 }, new int[] { 96000, 24 } }) {
            int tx = op[0], bt = op[1];
            bool marc = f != null && f.Taxa == tx && f.Validos == bt;
            cm.Items.Add(Mn((tx / 1000.0).ToString("0.#", new CultureInfo("pt-BR")) + " kHz / " + bt + " bits", marc, delegate {
                PararTom();
                string r = OlgaPlaybackAudio.Fmt.OlgaFormato.Definir(tx, bt);
                if (r != "") Aviso("formato: " + r, true); else Cmd("formato " + (tx / 1000.0).ToString("0.#", new CultureInfo("pt-BR")) + " kHz / " + bt + " bits");
            }));
        }
        cm.Items.Add(new Separator());
        cm.Items.Add(Mn("Configurar alto-falantes (5.1, est\u00e9reo)...", false, delegate { try { System.Diagnostics.Process.Start("control.exe", "mmsys.cpl"); } catch { } }));
        return cm;
    }

    // ---- tom teste (pink noise / voz por canal) ----
    static readonly Dictionary<string, string> FALA = new Dictionary<string, string> {
        { "L", "Esquerdo" }, { "R", "Direito" }, { "C", "Centro" }, { "LFE", "Subwoofer" }, { "Ls", "Surround esquerdo" }, { "Rs", "Surround direito" },
        { "Lss", "Surround lateral esquerdo" }, { "Rss", "Surround lateral direito" }, { "Lrs", "Surround traseiro esquerdo" },
        { "Rrs", "Surround traseiro direito" }, { "Lc", "Centro esquerdo" }, { "Rc", "Centro direito" }, { "Cs", "Surround central" } };

    int TomNivel() { return Reg.I("TomNivel", -20); }
    bool TomVoz() { return Reg.S("TomSinal", "ruido") == "voz"; }

    byte[] Falar(string texto, int taxa) {
        try {
            if (voz == null) {
                voz = new System.Speech.Synthesis.SpeechSynthesizer();
                foreach (var v in voz.GetInstalledVoices()) if (v.Enabled && v.VoiceInfo.Culture.Name == "pt-BR") { voz.SelectVoice(v.VoiceInfo.Name); break; }
                voz.Rate = -1;
            }
            using (var ms = new MemoryStream()) {
                voz.SetOutputToAudioStream(ms, new System.Speech.AudioFormat.SpeechAudioFormatInfo(taxa, System.Speech.AudioFormat.AudioBitsPerSample.Sixteen, System.Speech.AudioFormat.AudioChannel.Mono));
                voz.Speak(texto);
                voz.SetOutputToNull();
                return ms.ToArray();
            }
        } catch { return null; }
    }

    void TocarTom(int c) {
        OlgaPlaybackAudio.Tom.OlgaTom.Parar();
        tomFmt = OlgaPlaybackAudio.Tom.OlgaTom.Formato();
        if (tomFmt == null || c < 0 || c >= tomFmt.Canais) { PararTom(); return; }
        int r = -1;
        try {
            byte[] pcm;
            string nm = tomFmt.Nomes[c];
            if (TomVoz()) {
                byte[] mono = null;
                if (nm != "LFE") { string tx; mono = Falar(FALA.TryGetValue(nm, out tx) ? tx : "Canal " + (c + 1), tomFmt.Taxa); if (mono == null) Aviso("sem voz do Windows instalada: tocando pink noise", true); }
                pcm = nm != "LFE" && mono == null ? OlgaPlaybackAudio.Tom.OlgaTom.Gerar(tomFmt, c, TomNivel()) : OlgaPlaybackAudio.Tom.OlgaTom.GerarVoz(tomFmt, c, TomNivel(), mono);
            } else pcm = OlgaPlaybackAudio.Tom.OlgaTom.Gerar(tomFmt, c, TomNivel());
            tomDur = pcm.Length / (double)(tomFmt.Taxa * tomFmt.Canais * 2);
            r = OlgaPlaybackAudio.Tom.OlgaTom.Tocar(tomFmt, pcm);
        } catch { r = -1; }
        if (r != 0) { Aviso("tom teste: n\u00e3o consegui tocar nesta sa\u00edda (c\u00f3digo " + r + ")", true); PararTom(); return; }
        tomCanal = c;
        Cmd("tom teste " + tomFmt.Nomes[c]);
    }

    void PararTom() {
        bool estava = tomCanal >= 0;
        try { OlgaPlaybackAudio.Tom.OlgaTom.Parar(); } catch { }
        tomCanal = -1; tomCiclo = false;
        if (estava) Cmd("tom teste parado");
    }

    ContextMenu MenuTom() {
        var cm = new ContextMenu();
        OlgaPlaybackAudio.Tom.TomFormato fi = null; try { fi = OlgaPlaybackAudio.Tom.OlgaTom.Formato(); } catch { }
        if (fi == null) { cm.Items.Add(MnTitulo("sem sa\u00edda de \u00e1udio")); return cm; }
        cm.Items.Add(Mn(tomCanal >= 0 ? "Pr\u00f3ximo canal" : "Tocar (primeiro canal)", false, delegate { tomCiclo = false; int p = tomCanal + 1; if (p >= fi.Canais) PararTom(); else TocarTom(p); }));
        cm.Items.Add(new Separator());
        for (int i = 0; i < fi.Canais; i++) { int c = i; cm.Items.Add(Mn(fi.Nomes[i] + (FALA.ContainsKey(fi.Nomes[i]) ? "   (" + FALA[fi.Nomes[i]] + ")" : ""), tomCanal == c, delegate { tomCiclo = false; TocarTom(c); })); }
        cm.Items.Add(new Separator());
        cm.Items.Add(Mn("Ciclo autom\u00e1tico (todos os canais)", tomCiclo, delegate { if (tomCiclo) PararTom(); else { TocarTom(0); tomCiclo = tomCanal >= 0; tomCicloT = DateTime.Now; } }));
        cm.Items.Add(Mn("N\u00edvel -20 dBFS (refer\u00eancia)", TomNivel() == -20, delegate { Reg.Set("TomNivel", -20); if (tomCanal >= 0) { bool ci = tomCiclo; TocarTom(tomCanal); tomCiclo = ci; } }));
        cm.Items.Add(Mn("N\u00edvel -30 dBFS", TomNivel() == -30, delegate { Reg.Set("TomNivel", -30); if (tomCanal >= 0) { bool ci = tomCiclo; TocarTom(tomCanal); tomCiclo = ci; } }));
        cm.Items.Add(new Separator());
        cm.Items.Add(Mn("Sinal: pink noise", !TomVoz(), delegate { Reg.Set("TomSinal", "ruido"); if (tomCanal >= 0) { bool ci = tomCiclo; TocarTom(tomCanal); tomCiclo = ci; } }));
        cm.Items.Add(Mn("Sinal: voz (diz o nome do canal)", TomVoz(), delegate { Reg.Set("TomSinal", "voz"); if (tomCanal >= 0) { bool ci = tomCiclo; TocarTom(tomCanal); tomCiclo = ci; } }));
        cm.Items.Add(new Separator());
        var mp = Mn("Parar", false, PararTom); mp.IsEnabled = tomCanal >= 0; cm.Items.Add(mp);
        return cm;
    }

    // ---- retorno no fone ----
    OlgaPlaybackAudio.Ret.RaMotor Retorno() {
        if (retorno == null) { retorno = new OlgaPlaybackAudio.Ret.RaMotor(null); retorno.EscolherDestinoSeVazio(); }
        return retorno;
    }

    ContextMenu MenuRetorno() {
        var r = Retorno();
        var cm = new ContextMenu();
        cm.Items.Add(Mn(r.Ligado ? "Desligar o retorno" : "Ligar o retorno", r.Ligado, delegate { r.Alternar(); Cmd(r.Ligado ? "retorno ligado" : "retorno desligado"); }));
        cm.Items.Add(MnTitulo(r.Ligado ? (r.Erro ? r.Status : r.OrigemNome + " \u2192 " + r.DestinoNome) : "ouve no fone o que sai pela sa\u00edda padr\u00e3o (o som do PC, n\u00e3o o da sala)"));
        cm.Items.Add(new Separator());
        var mo = new MenuItem(); mo.Header = "O que ouvir";
        mo.Items.Add(Mn("Mix (tudo em est\u00e9reo)", r.Modo == "mix", delegate { r.DefinirModo("mix"); }));
        mo.Items.Add(Mn("S\u00f3 a frente (L R)", r.Modo == "frente", delegate { r.DefinirModo("frente"); }));
        mo.Items.Add(Mn("S\u00f3 os surrounds", r.Modo == "surround", delegate { r.DefinirModo("surround"); }));
        var bits = r.CanaisBits; var nms = r.CanaisNomes;
        for (int i = 0; i < bits.Length && i < nms.Length; i++) { string cod = "c" + bits[i]; string nm = nms[i]; mo.Items.Add(Mn("S\u00f3 " + nm, r.Modo == cod, delegate { r.DefinirModo(cod); })); }
        cm.Items.Add(mo);
        var mv = new MenuItem(); mv.Header = "Volume do retorno";
        foreach (int pc in new int[] { 100, 70, 50, 30 }) { int v = pc; mv.Items.Add(Mn(v + "%", Math.Abs(r.Volume * 100 - v) < 1, delegate { r.DefinirVolume(v); })); }
        cm.Items.Add(mv);
        var md = new MenuItem(); md.Header = "Sa\u00edda do retorno (fone)";
        string padrao = OlgaPlaybackAudio.Ret.RaDisp.Padrao();
        foreach (var s in OlgaPlaybackAudio.Ret.RaDisp.Listar()) {
            int i = s.IndexOf('|'); string id = s.Substring(0, i), nm = s.Substring(i + 1);
            var m = Mn(nm + (id == padrao ? "   (sa\u00edda da sala)" : ""), r.Destino == id, delegate { r.DefinirDestino(id); });
            m.IsEnabled = id != padrao; md.Items.Add(m);
        }
        md.Items.Add(new Separator());
        md.Items.Add(Mn("Preferir o fone quando estiver ligado", r.PreferirFone, delegate { r.DefinirPreferirFone(!r.PreferirFone); }));
        cm.Items.Add(md);
        return cm;
    }

    // a cada 50 ms: VU; a cada ~1 s: saida, formato, tom (ciclo / saida mudou), retorno
    void TickAudio() {
        if (painelAudio == null || !ctl.IsVisible || painelAudio.Visibility != Visibility.Visible) { TickTom(); return; }
        float[] pk = OlgaPlaybackAudio.Medidor.Vu.Picos();
        string id = OlgaPlaybackAudio.Medidor.Vu.Id;
        if (id != vuId || vuNomes.Length != pk.Length) {
            vuId = id;
            try { var tf = OlgaPlaybackAudio.Tom.OlgaTom.Formato(); vuNomes = tf != null && tf.Nomes.Length == pk.Length ? tf.Nomes : new string[0]; } catch { vuNomes = new string[0]; }
        }
        vu.Atualizar(pk, vuNomes);
        if (++contaAudio % 5 == 0) {
            if (retorno != null) {
                bRetorno.Aceso = retorno.Ligado;
                bRetorno.Texto = retorno.Ligado ? (retorno.Erro ? "\uD83C\uDFA7 RETORNO !" : "\uD83C\uDFA7 RETORNO ON") : "\uD83C\uDFA7 RETORNO";
                bRetorno.ToolTip = retorno.Ligado ? (retorno.Erro ? "Retorno: " + retorno.Status : "Retorno: " + retorno.OrigemNome + " \u2192 " + retorno.DestinoNome) : "Retorno desligado (clique: menu)";
            }
            bTom.Aceso = tomCanal >= 0;
            bTom.Texto = tomCanal >= 0 && tomFmt != null ? "TOM: " + tomFmt.Nomes[tomCanal] + (tomCiclo ? " \u21BB" : "") : "TOM TESTE";
        }
        if (contaAudio % 20 == 0) {
            try {
                var f = OlgaPlaybackAudio.Fmt.OlgaFormato.Ler();
                if (f == null) { bSaidaAudio.Texto = "Sa\u00edda: (nenhuma)"; bFormato.Texto = "--"; tAudioInfo.Text = ""; }
                else {
                    bool mudo = false; try { mudo = OlgaPlaybackAudio.Alt.AltAudio.Mudo(f.Id); } catch { }
                    bSaidaAudio.Texto = "\uD83D\uDD0A " + f.Nome + (mudo ? "   (MUDO)" : "");
                    bSaidaAudio.Aceso = mudo;
                    bFormato.Texto = (f.Taxa / 1000.0).ToString("0.#", new CultureInfo("pt-BR")) + " kHz / " + f.Validos + " bit\n" + OlgaPlaybackAudio.Fmt.OlgaFormato.Canais(f);
                    bool ok48 = f.Taxa == 48000;
                    bFormato.CorNormal = ok48 ? Ui.Cor("#1F5E33") : Ui.Cor("#7A5A12"); bFormato.CorSobre = ok48 ? Ui.Cor("#267341") : Ui.Cor("#8E6A17"); bFormato.Pintar();
                    tAudioInfo.Text = (retorno != null && retorno.Ligado && !retorno.Erro ? "retorno no fone: " + retorno.DestinoNome + "   " : "") + (mudo ? "SA\u00cdDA EM MUDO" : "");
                }
            } catch { }
        }
        TickTom();
    }

    void TickTom() {
        if (tomCanal < 0) return;
        if (++contaAudio % 10 != 0) return;   // ~0,5 s
        var f = OlgaPlaybackAudio.Tom.OlgaTom.Formato();
        if (f == null || tomFmt == null || f.Id != tomFmt.Id || f.Canais != tomFmt.Canais) { PararTom(); Aviso("tom teste parado: a sa\u00edda de \u00e1udio mudou", false); return; }
        double passo = TomVoz() ? Math.Max(2.5, tomDur) : 3;
        if (tomCiclo && (DateTime.Now - tomCicloT).TotalSeconds >= passo) {
            tomCicloT = DateTime.Now;
            int p = tomCanal + 1;
            if (p >= tomFmt.Canais) PararTom(); else { TocarTom(p); tomCiclo = true; }
        }
    }

    Linha PrimeiraSel() {
        Linha melhor = null; int mi = int.MaxValue;
        foreach (var o in lista.SelectedItems) { var l = o as Linha; if (l == null) continue; int i = itens.IndexOf(l.It); if (i >= 0 && i < mi) { mi = i; melhor = l; } }
        return melhor;
    }

    List<Item> Selecionados() {
        var r = new List<Item>();
        foreach (var o in lista.SelectedItems) { var l = o as Linha; if (l != null && itens.Contains(l.It)) r.Add(l.It); }
        r.Sort(delegate (Item a, Item b) { return itens.IndexOf(a).CompareTo(itens.IndexOf(b)); });
        return r;
    }

    void ReconstruirLista() {
        var sel = new HashSet<Item>();
        foreach (var o in lista.SelectedItems) { var l = o as Linha; if (l != null) sel.Add(l.It); }
        lista.Items.Clear();
        foreach (var it in itens) { if (it.Linha == null) new Linha(it); lista.Items.Add(it.Linha); }
        foreach (var it in itens) if (sel.Contains(it)) it.Linha.IsSelected = true;
    }

    int PosInsercao() {
        int m = -1;
        foreach (var o in lista.SelectedItems) { var l = o as Linha; if (l != null) m = Math.Max(m, itens.IndexOf(l.It)); }
        return m >= 0 ? m + 1 : itens.Count;
    }

    static string NovoId() { return Guid.NewGuid().ToString("N").Substring(0, 8); }

    void ImportarDialogo() {
        var d = new Microsoft.Win32.OpenFileDialog();
        d.Multiselect = true; d.Title = "Importar imagens e v\u00eddeos";
        d.Filter = FiltroImport();
        string up = Reg.S("UltimaPasta", "");
        try { if (up != "" && Directory.Exists(up)) d.InitialDirectory = up; } catch { }
        bool? r = ctl.IsVisible ? d.ShowDialog(ctl) : d.ShowDialog();
        if (r != true || d.FileNames.Length == 0) return;
        try { Reg.Set("UltimaPasta", Path.GetDirectoryName(d.FileNames[0])); } catch { }
        Importar(d.FileNames, PosInsercao());
    }

    void ImportarPastaDialogo() {
        var ps = Pastas.Escolher(new WindowInteropHelper(ctl).Handle, "Importar pasta(s) inteira(s), com as subpastas", Reg.S("UltimaPasta", ""), true);
        if (ps == null || ps.Length == 0) return;
        try { Reg.Set("UltimaPasta", ps[0]); } catch { }
        Importar(ps, PosInsercao());
    }

    // imagens e videos da pasta (ordem natural), depois cada subpasta; pula ocultas/sistema/atalhos de pasta
    static void ListarMidia(string dir, List<string> arqs, int nivel) {
        if (nivel > 12) return;
        string[] fs; try { fs = Directory.GetFiles(dir); } catch { return; }
        Array.Sort(fs, Nativo.Natural);
        foreach (var f in fs) {
            if (!Imagens.EhImagem(f) && !Imagens.EhVideo(f)) continue;
            try { if ((File.GetAttributes(f) & (FileAttributes.Hidden | FileAttributes.System)) != 0) continue; } catch { }
            arqs.Add(f);
        }
        string[] ds; try { ds = Directory.GetDirectories(dir); } catch { return; }
        Array.Sort(ds, Nativo.Natural);
        foreach (var d in ds) {
            try { var a = new DirectoryInfo(d).Attributes; if ((a & (FileAttributes.Hidden | FileAttributes.System | FileAttributes.ReparsePoint)) != 0) continue; } catch { continue; }
            ListarMidia(d, arqs, nivel + 1);
        }
    }

    void Importar(string[] caminhos, int pos) {
        var ent = new List<string>(caminhos);
        ent.Sort(Nativo.Natural);
        var arqs = new List<string>(); int outros = 0;
        foreach (var p in ent) {
            if (Directory.Exists(p)) {
                ListarMidia(p, arqs, 0);
            } else if (File.Exists(p)) {
                if (Imagens.EhImagem(p) || Imagens.EhVideo(p)) arqs.Add(p); else outros++;
            }
        }
        if (arqs.Count > 300 && !Confirmar("Importar " + arqs.Count + " arquivos (com as subpastas)?")) return;
        int vids = 0;
        if (arqs.Count > 0) {
            Item antesProx = idxProx < itens.Count ? itens[idxProx] : null;
            int nAntes = itens.Count;
            pos = Math.Max(0, Math.Min(pos, nAntes));
            var novos = new List<Item>();
            foreach (var a in arqs) {
                var it = new Item(); it.Id = NovoId(); it.Arquivo = a; try { it.Tamanho = new FileInfo(a).Length; } catch { }
                if (Imagens.EhVideo(a)) { it.Tipo = "video"; vids++; }
                novos.Add(it);
            }
            itens.InsertRange(pos, novos);
            if (antesProx == null) idxProx = pos >= nAntes ? nAntes : itens.Count;   // estava no fim: entra o primeiro novo (se foi no fim)
            else idxProx = itens.IndexOf(antesProx);
            ReconstruirLista();
            lista.SelectedItems.Clear();
            FilaLote(novos, true);
            foreach (var it in novos) { it.Linha.IsSelected = true; if (it.EhVideo) Validar(it); }
            lista.ScrollIntoView(novos[0].Linha);
            PreCarregarProx();
            AgendarSalvar();
        }
        int imgs = arqs.Count - vids;
        string msg = imgs + (imgs == 1 ? " imagem" : " imagens") + " e " + vids + (vids == 1 ? " v\u00eddeo importado" : " v\u00eddeos importados");
        if (outros > 0) msg += "; " + outros + " arquivo(s) ignorado(s) (formato)";
        Aviso(msg, outros > 0 || arqs.Count == 0);
        AtualizarTudo();
    }

    void Mover(List<Item> mov, int pos) {
        mov = new List<Item>(mov);
        mov.RemoveAll(delegate (Item x) { return !itens.Contains(x); });
        if (mov.Count == 0) return;
        Item antesProx = idxProx < itens.Count ? itens[idxProx] : null;
        mov.Sort(delegate (Item a, Item b) { return itens.IndexOf(a).CompareTo(itens.IndexOf(b)); });
        int alvo = pos;
        foreach (var m in mov) if (itens.IndexOf(m) < pos) alvo--;
        foreach (var m in mov) itens.Remove(m);
        alvo = Math.Max(0, Math.Min(alvo, itens.Count));
        itens.InsertRange(alvo, mov);
        idxProx = antesProx == null ? itens.Count : itens.IndexOf(antesProx);
        ReconstruirLista();
        lista.SelectedItems.Clear();
        foreach (var m in mov) m.Linha.IsSelected = true;
        Cmd("reordenar");
        AtualizarTudo();
        AgendarSalvar();
    }

    void RemoverSelecionados() {
        var sel = Selecionados();
        if (sel.Count == 0) return;
        if (itemNoAr != null && !noArRemovido && sel.Contains(itemNoAr)) {
            if (!Confirmar("O item NO AR vai sair da lista (continua na sa\u00edda at\u00e9 o pr\u00f3ximo comando). Remover?")) return;
        }
        RemoverItens(sel);
    }

    void RemoverItens(List<Item> sel) {
        int n = itens.Count;
        Item antesProx = idxProx < n ? itens[idxProx] : null;
        int antesAntes = 0;   // quantos itens que ficam estao antes da proxima
        for (int i = 0; i < Math.Min(idxProx, n); i++) if (!sel.Contains(itens[i])) antesAntes++;
        foreach (var it in sel) itens.Remove(it);
        if (itemNoAr != null && sel.Contains(itemNoAr)) { noArRemovido = true; idxNoAr = -1; }
        if (antesProx == null) idxProx = itens.Count;
        else if (sel.Contains(antesProx)) idxProx = Math.Min(antesAntes, itens.Count);   // o seguinte assume o lugar
        else idxProx = itens.IndexOf(antesProx);
        foreach (var it in sel) it.Linha = null;
        ReconstruirLista();
        Cmd("remover " + sel.Count);
        PreCarregarProx();
        AtualizarTudo();
        AgendarSalvar();
    }

    void LimparPlaylist() {
        if (itens.Count == 0) return;
        if (!Confirmar("Limpar a playlist inteira? (o que est\u00e1 no ar continua na sa\u00edda)")) return;
        if (itemNoAr != null) noArRemovido = true;
        foreach (var it in itens) it.Linha = null;
        itens.Clear(); idxNoAr = -1; idxProx = 0;
        ReconstruirLista();
        Cmd("limpar playlist");
        PreCarregarProx();
        AtualizarTudo();
        AgendarSalvar();
    }

    // ---- arrastar dentro da lista ----
    static Linha LinhaEm(object o) {
        var d = o as DependencyObject;
        while (d != null && !(d is Linha)) d = (d is Visual || d is System.Windows.Media.Media3D.Visual3D) ? VisualTreeHelper.GetParent(d) : LogicalTreeHelper.GetParent(d);
        return d as Linha;
    }

    void ListaMouseDown(object s, MouseButtonEventArgs e) {
        var ln = LinhaEm(e.OriginalSource);
        if (ln == null) { dragLinha = null; return; }
        if (e.ClickCount == 2) { e.Handled = true; dragLinha = null; DefinirProx(ln.It); return; }
        dragIni = e.GetPosition(lista); dragLinha = ln; dragPend = false;
        // clique em item ja selecionado (sem Ctrl/Shift): espera para ver se e arrasto de varios
        if (ln.IsSelected && Keyboard.Modifiers == ModifierKeys.None) { dragPend = true; e.Handled = true; lista.Focus(); }
    }

    void ListaMouseMove(object s, MouseEventArgs e) {
        if (e.LeftButton != MouseButtonState.Pressed || dragLinha == null) return;
        Point p = e.GetPosition(lista);
        if (Math.Abs(p.X - dragIni.X) < SystemParameters.MinimumHorizontalDragDistance && Math.Abs(p.Y - dragIni.Y) < SystemParameters.MinimumVerticalDragDistance) return;
        if (!dragLinha.IsSelected) dragLinha.IsSelected = true;
        var sel = Selecionados();
        dragPend = false; dragLinha = null;
        if (sel.Count == 0) return;
        Mouse.Capture(null);
        var dados = new DataObject();
        dados.SetData(FMT, sel);
        try { DragDrop.DoDragDrop(lista, dados, DragDropEffects.Move); } catch { }
    }

    int IndiceDrop(Point p) {
        var hit = lista.InputHitTest(p) as DependencyObject;
        var l = LinhaEm(hit);
        if (l == null) return itens.Count;
        int i = itens.IndexOf(l.It);
        if (i < 0) return itens.Count;
        Point pl = lista.TranslatePoint(p, l);
        if (pl.Y > l.ActualHeight / 2) i++;
        return i;
    }

    // ================= salvar / abrir =================
    // atual.json = sessao (salva sozinha); .olgashow = o show em arquivo (so no Salvar), com caminhos relativos
    void AgendarSalvar() { MarcarAlterado(); AgendarSalvarEstado(); }
    void AgendarSalvarEstado() { if (tSalvar == null || somenteLeitura) return; tSalvar.Stop(); tSalvar.Start(); }
    void MarcarAlterado() { if (alterado) return; alterado = true; if (tShow != null) AtualizarTitulo(); }

    void AtualizarTitulo() {
        bool naoSalvo = alterado && itens.Count > 0;
        tShow.Text = "show: " + (nomeShow == "" ? "(sem nome)" : nomeShow) + (naoSalvo ? "   \u25CF n\u00e3o salvo (Ctrl+S)" : (arqShow != "" ? "   salvo" : "")) + (somenteLeitura ? "   (somente leitura)" : "");
        tShow.Foreground = naoSalvo ? Ui.Amarelo : Ui.Cinza;
        tShow.ToolTip = arqShow != "" ? arqShow : "Ainda n\u00e3o salvo como arquivo de show (Ctrl+S)";
    }

    static Dictionary<string, object> LerArquivoJson(string arq) {
        var js = new System.Web.Script.Serialization.JavaScriptSerializer(); js.MaxJsonLength = int.MaxValue;
        var d = js.DeserializeObject(File.ReadAllText(arq, Encoding.UTF8)) as Dictionary<string, object>;
        if (d == null) throw new Exception("formato inesperado");
        return d;
    }

    // baseShow = pasta do .olgashow (procura tambem pelo caminho relativo); null = atual.json
    Item LerItem(Dictionary<string, object> x, string baseShow) {
        string a = J.S(x, "arquivo", "");
        string rel = J.S(x, "arquivoRel", "");
        if (baseShow != null && rel != "" && (a == "" || !File.Exists(a))) {
            try { string r = Path.GetFullPath(Path.Combine(baseShow, rel)); if (File.Exists(r) || a == "") a = r; } catch { }
        }
        if (J.S(x, "tipo", "") == "janela") {
            var jn = new Item(); jn.Extra = x; jn.Tipo = "janela"; jn.Id = J.S(x, "id", NovoId());
            object jv; x.TryGetValue("janela", out jv); var jd = jv as Dictionary<string, object>;
            if (jd != null) {
                jn.JanProcesso = J.S(jd, "processo", ""); jn.JanTitulo = J.S(jd, "titulo", ""); jn.JanClasse = J.S(jd, "classe", "");
                jn.JanProjetor = J.B(jd, "projetor", true);
                object rv; jd.TryGetValue("recorte", out rv); var ra = rv as object[];
                if (ra == null && rv is System.Collections.ArrayList) ra = ((System.Collections.ArrayList)rv).ToArray();
                if (ra != null && ra.Length == 4) for (int k = 0; k < 4; k++) { try { jn.JanRecorte[k] = Math.Max(0, Math.Min(0.45, Convert.ToDouble(ra[k], CultureInfo.InvariantCulture))); } catch { } }
            }
            jn.Arquivo = "janela://" + jn.JanTitulo;
            jn.Ajuste = J.S(x, "ajuste", "fit"); jn.Zoom = J.D(x, "zoom", 1.0); jn.PosX = J.D(x, "posX", 0); jn.PosY = J.D(x, "posY", 0);
            jn.Falta = AcharJanela(jn) == IntPtr.Zero;
            return jn;
        }
        if (a == "") return null;
        var it = new Item();
        it.Extra = x;
        it.Id = J.S(x, "id", NovoId()); it.Arquivo = a;
        it.Tipo = Imagens.EhVideo(a) ? "video" : "imagem";
        it.Nota = J.S(x, "nota", "");
        it.Ajuste = J.S(x, "ajuste", "fit"); it.Rotacao = J.I(x, "rotacao", 0);
        it.Zoom = J.D(x, "zoom", 1.0); it.PosX = J.D(x, "posX", 0); it.PosY = J.D(x, "posY", 0);
        it.Tamanho = (long)J.D(x, "tamanho", 0);
        object v; x.TryGetValue("video", out v); it.Video = v;
        var vd = v as Dictionary<string, object>;
        if (vd != null) {
            it.VidLoop = J.B(vd, "loop", false);
            it.VidVolume = Math.Max(0, Math.Min(1, J.D(vd, "volume", 1.0)));
            it.VidFim = J.S(vd, "aoTerminar", "proximo");
            if (it.VidFim != "parar" && it.VidFim != "preto") it.VidFim = "proximo";
        }
        if (baseShow == null) it.Convertido = J.S(x, "convertido", "");
        it.Falta = !File.Exists(a);
        return it;
    }

    List<Item> LerItens(Dictionary<string, object> d, string baseShow) {
        var res = new List<Item>();
        object arr; d.TryGetValue("itens", out arr);
        var lst = arr as object[];
        if (lst == null && arr is System.Collections.ArrayList) lst = ((System.Collections.ArrayList)arr).ToArray();
        if (lst != null) foreach (var o in lst) {
            var x = o as Dictionary<string, object>; if (x == null) continue;
            var it = LerItem(x, baseShow); if (it != null) res.Add(it);
        }
        return res;
    }

    void CarregarJson() {
        arqCoringa = Reg.S("Coringa", "");
        if (!File.Exists(arqJson)) return;
        try {
            var d = LerArquivoJson(arqJson);
            raizExtra = d;
            if (J.I(d, "versao", 1) > 1) somenteLeitura = true;
            nomeShow = J.S(d, "nome", "");
            arqShow = J.S(d, "arquivoShow", "");
            alterado = J.B(d, "alterado", false);
            string c = J.S(d, "coringa", null); if (c != null) arqCoringa = c;
            itens.AddRange(LerItens(d, null));
            idxProx = Math.Max(0, Math.Min(J.I(d, "proxima", 0), itens.Count));
        } catch (Exception ex) {
            Log("ler atual.json: " + ex.Message);
            // nao perder o arquivo que nao deu para ler
            try { File.Copy(arqJson, Path.Combine(pasta, "atual_ilegivel_" + DateTime.Now.ToString("yyyyMMdd_HHmmss") + ".json"), true); } catch { }
            itens.Clear(); idxProx = 0; raizExtra = null;
            Aviso("atual.json ileg\u00edvel: guardei uma c\u00f3pia e comecei vazio", true, 0);
        }
    }

    // caminho relativo a pasta do show (mesmo disco); null = outro disco
    static string Relativo(string baseDir, string arq) {
        try {
            if (string.IsNullOrEmpty(arq)) return null;
            if (!string.Equals(Path.GetPathRoot(Path.GetFullPath(baseDir)), Path.GetPathRoot(Path.GetFullPath(arq)), StringComparison.OrdinalIgnoreCase)) return null;
            var b = new Uri(baseDir.TrimEnd('\\') + "\\"); var a = new Uri(arq);
            return Uri.UnescapeDataString(b.MakeRelativeUri(a).ToString()).Replace('/', '\\');
        } catch { return null; }
    }

    // baseShow != null: para o .olgashow (relativos, sem a copia convertida, sem o estado da sessao)
    Dictionary<string, object> MontarRaiz(string baseShow) {
        bool show = baseShow != null;
        var raiz = !show && raizExtra != null ? new Dictionary<string, object>(raizExtra) : new Dictionary<string, object>();
        raiz["formato"] = "olga-playback"; raiz["versao"] = 1; raiz["nome"] = nomeShow;
        raiz["coringa"] = arqCoringa ?? "";
        if (show) {
            string cr = Relativo(baseShow, arqCoringa); if (cr != null) raiz["coringaRel"] = cr;
            raiz["proxima"] = 0;
        } else {
            raiz["proxima"] = idxProx; raiz["arquivoShow"] = arqShow ?? ""; raiz["alterado"] = alterado;
        }
        var l = new List<object>();
        foreach (var it in itens) {
            var x = it.Extra != null ? new Dictionary<string, object>(it.Extra) : new Dictionary<string, object>();
            if (it.Tamanho <= 0 && !it.Falta) { try { it.Tamanho = new FileInfo(it.Arquivo).Length; } catch { } }
            x["id"] = it.Id; x["arquivo"] = it.Arquivo; x["tipo"] = it.Tipo; x["nota"] = it.Nota ?? "";
            x["ajuste"] = it.Ajuste; x["rotacao"] = it.Rotacao; x["zoom"] = it.Zoom; x["posX"] = it.PosX; x["posY"] = it.PosY;
            x["tamanho"] = it.Tamanho;
            if (it.EhJanela) {
                var jd = new Dictionary<string, object>();
                jd["processo"] = it.JanProcesso; jd["titulo"] = it.JanTitulo; jd["classe"] = it.JanClasse;
                jd["recorte"] = new List<object> { it.JanRecorte[0], it.JanRecorte[1], it.JanRecorte[2], it.JanRecorte[3] };
                jd["projetor"] = it.JanProjetor;
                x["janela"] = jd; x.Remove("tamanho");
            }
            if (it.EhVideo) {
                var ant = it.Video as Dictionary<string, object>;
                var vd = ant != null ? new Dictionary<string, object>(ant) : new Dictionary<string, object>();
                vd["loop"] = it.VidLoop; vd["volume"] = it.VidVolume; vd["aoTerminar"] = it.VidFim ?? "proximo";
                x["video"] = vd;
            } else x["video"] = it.Video;
            if (show) {
                x.Remove("convertido");
                string r = Relativo(baseShow, it.Arquivo); if (r != null) x["arquivoRel"] = r; else x.Remove("arquivoRel");
            } else {
                x.Remove("arquivoRel");
                if (it.EhVideo && !string.IsNullOrEmpty(it.Convertido)) x["convertido"] = it.Convertido; else x.Remove("convertido");
            }
            l.Add(x);
        }
        raiz["itens"] = l;
        return raiz;
    }

    static void GravarAtomico(string arq, Dictionary<string, object> raiz) {
        var js = new System.Web.Script.Serialization.JavaScriptSerializer(); js.MaxJsonLength = int.MaxValue;
        string txt = js.Serialize(raiz);
        string tmp = arq + ".tmp";
        File.WriteAllText(tmp, txt, new UTF8Encoding(false));
        if (!File.Exists(arq)) { File.Move(tmp, arq); return; }
        try { File.Replace(tmp, arq, null); }
        catch { File.Copy(tmp, arq, true); try { File.Delete(tmp); } catch { } }   // ex.: pasta do Google Drive
    }

    void SalvarAgora() {
        if (somenteLeitura) return;
        try { GravarAtomico(arqJson, MontarRaiz(null)); } catch (Exception ex) { Log("salvar atual.json: " + ex.Message); }
    }

    // ---- show (.olgashow) ----
    List<string> Recentes() {
        var r = new List<string>();
        foreach (var s in Reg.S("Recentes", "").Split('|')) if (s.Trim() != "") r.Add(s.Trim());
        return r;
    }

    void AddRecente(string arq) {
        var r = Recentes();
        r.RemoveAll(delegate (string x) { return string.Equals(x, arq, StringComparison.OrdinalIgnoreCase); });
        r.Insert(0, arq);
        while (r.Count > 8) r.RemoveAt(r.Count - 1);
        Reg.Set("Recentes", string.Join("|", r.ToArray()));
    }

    // mudancas nao salvas: Sim = salva, Nao = descarta, Cancelar = desiste
    bool ConfirmarDescartar() {
        if (!alterado || itens.Count == 0) return true;
        var r = MessageBox.Show(ctl, "O show atual tem mudan\u00e7as que n\u00e3o foram salvas" + (nomeShow != "" ? " (" + nomeShow + ")" : "") + ".\n\nSalvar antes?",
            "Playback OLGA", MessageBoxButton.YesNoCancel, MessageBoxImage.Question, MessageBoxResult.Yes);
        if (r == MessageBoxResult.Cancel) return false;
        if (r == MessageBoxResult.Yes) return SalvarShow();
        return true;
    }

    // troca a playlist inteira (o que esta no ar continua ate o proximo comando)
    void TrocarConteudo(List<Item> novos, string nome, string arq, string coringaArq) {
        if (itemNoAr != null) noArRemovido = true;
        idxNoAr = -1;
        foreach (var it in itens) it.Linha = null;
        LiberarProx(null); cargaProx = null; cargaProxItem = null;
        itens.Clear(); itens.AddRange(novos); idxProx = 0;
        nomeShow = nome ?? ""; arqShow = arq ?? ""; alterado = false;
        if ((coringaArq ?? "") != arqCoringa) { arqCoringa = coringaArq ?? ""; CarregarCoringa(); }
        ReconstruirLista();
        FilaLote(itens, true);
        foreach (var it in itens) { if (it.EhVideo) Validar(it); }
        PreCarregarProx();
        AtualizarTudo();
        AgendarSalvarEstado();
    }

    void NovoShow() {
        MostrarControle();
        if (!ConfirmarDescartar()) return;
        TrocarConteudo(new List<Item>(), "", "", Reg.S("Coringa", ""));
        Cmd("novo show");
        AtualizarTudo();
    }

    void AbrirShowDialogo() {
        MostrarControle();
        if (!ConfirmarDescartar()) return;
        var d = new Microsoft.Win32.OpenFileDialog();
        d.Title = "Abrir show"; d.Filter = "Show do Playback OLGA (*.olgashow)|*.olgashow|Todos os arquivos|*.*";
        string up = Reg.S("UltimaPastaShow", ""); try { if (up != "" && Directory.Exists(up)) d.InitialDirectory = up; } catch { }
        if (d.ShowDialog(ctl) != true) return;
        AbrirShow(d.FileName, false);
    }

    void AbrirShow(string arq, bool perguntar) {
        if (perguntar) { MostrarControle(); if (!ConfirmarDescartar()) return; }
        Dictionary<string, object> d;
        try {
            arq = Path.GetFullPath(arq);
            d = LerArquivoJson(arq);
            if (J.S(d, "formato", "") != "olga-playback") throw new Exception("n\u00e3o \u00e9 um show do Playback OLGA");
        } catch (Exception ex) { Aviso("n\u00e3o consegui abrir o show: " + ex.Message, true, 20); return; }
        if (J.I(d, "versao", 1) > 1) { Aviso("show feito numa vers\u00e3o mais nova do Playback: atualize o programa", true, 20); return; }
        string baseShow = Path.GetDirectoryName(arq);
        var novos = LerItens(d, baseShow);
        string cor = J.S(d, "coringa", "");
        if (cor != "" && !File.Exists(cor)) {
            string cr = J.S(d, "coringaRel", "");
            if (cr != "") { try { string r = Path.GetFullPath(Path.Combine(baseShow, cr)); if (File.Exists(r)) cor = r; } catch { } }
        }
        TrocarConteudo(novos, Path.GetFileNameWithoutExtension(arq), arq, cor);
        AddRecente(arq); Reg.Set("UltimaPastaShow", baseShow);
        Cmd("abrir show");
        int falta = 0; foreach (var it in itens) if (it.Falta) falta++;
        if (cor != "" && !File.Exists(cor)) falta++;
        if (falta > 0) {
            AtualizarTudo();
            if (Confirmar(falta + " arquivo(s) do show n\u00e3o foram encontrados (mudaram de lugar ou est\u00e3o em outro disco).\n\nProcurar numa pasta agora? (inclui as subpastas)")) ProcurarFaltando();
            else Aviso(falta + " arquivo(s) faltando: menu > Procurar arquivos que faltam, ou clique direito > Localizar arquivo", true, 0);
        } else Aviso("show aberto: " + itens.Count + " itens", false);
        AtualizarTudo();
    }

    bool SalvarShow() { return string.IsNullOrEmpty(arqShow) ? SalvarShowComo() : GravarShow(arqShow); }

    bool SalvarShowComo() {
        MostrarControle();
        var d = new Microsoft.Win32.SaveFileDialog();
        d.Title = "Salvar show como"; d.Filter = "Show do Playback OLGA (*.olgashow)|*.olgashow";
        d.DefaultExt = ".olgashow"; d.AddExtension = true; d.OverwritePrompt = true;
        d.FileName = nomeShow != "" ? nomeShow : "Show";
        string up = arqShow != "" ? Path.GetDirectoryName(arqShow) : Reg.S("UltimaPastaShow", "");
        try { if (up != "" && Directory.Exists(up)) d.InitialDirectory = up; } catch { }
        if (d.ShowDialog(ctl) != true) return false;
        return GravarShow(d.FileName);
    }

    bool GravarShow(string arq) {
        try {
            arq = Path.GetFullPath(arq);
            string nomeAntes = nomeShow;
            nomeShow = Path.GetFileNameWithoutExtension(arq);
            try { GravarAtomico(arq, MontarRaiz(Path.GetDirectoryName(arq))); }
            catch { nomeShow = nomeAntes; throw; }
            arqShow = arq; alterado = false;
            AddRecente(arq); Reg.Set("UltimaPastaShow", Path.GetDirectoryName(arq));
            Cmd("salvar show");
            Aviso("show salvo: " + arq, false);
            AgendarSalvarEstado();
            AtualizarTudo();
            return true;
        } catch (Exception ex) {
            Log("salvar show: " + ex);
            Aviso("n\u00e3o consegui salvar o show: " + ex.Message, true, 20);
            return false;
        }
    }

    // ---- relink: arquivos que mudaram de lugar ----
    void Relinkar(Item it, string novo) {
        it.Arquivo = novo; it.Falta = false; it.ErroAbrir = false; it.Convertido = ""; it.Mini = null;
        try { it.Tamanho = new FileInfo(novo).Length; } catch { }
        if (it.Linha != null) it.Linha.ToolTip = novo;
        FilaMini(it);
        if (it.EhVideo) Validar(it);
        if (cargaProxItem == it) { LiberarProx(null); cargaProx = null; cargaProxItem = null; }
    }

    void ProcurarFaltando() {
        MostrarControle();
        var faltam = new List<Item>(); foreach (var it in itens) if (it.Falta && !it.EhJanela) faltam.Add(it);
        bool corFalta = !string.IsNullOrEmpty(arqCoringa) && !File.Exists(arqCoringa);
        if (faltam.Count == 0 && !corFalta) { Aviso("nenhum arquivo faltando", false); return; }
        var p = Pastas.Escolher(new WindowInteropHelper(ctl).Handle, "Onde est\u00e3o os " + (faltam.Count + (corFalta ? 1 : 0)) + " arquivos que faltam? (procura nas subpastas)", Reg.S("UltimaPasta", ""), false);
        if (p == null || p.Length == 0) return;
        string raizBusca = p[0];
        Aviso("procurando em " + raizBusca + " ...", false, 0);
        var nomes = new Dictionary<string, List<string>>(StringComparer.OrdinalIgnoreCase);
        foreach (var it in faltam) nomes[Path.GetFileName(it.Arquivo)] = new List<string>();
        string corNome = corFalta ? Path.GetFileName(arqCoringa) : null;
        if (corNome != null) nomes[corNome] = new List<string>();
        ThreadPool.QueueUserWorkItem(delegate {
            Varrer(raizBusca, nomes, 0);
            try { disp.BeginInvoke(new Action(delegate { AplicarRelink(faltam, nomes, corNome); })); } catch { }
        });
    }

    static void Varrer(string dir, Dictionary<string, List<string>> nomes, int nivel) {
        if (nivel > 15) return;
        try { foreach (var f in Directory.GetFiles(dir)) { List<string> l; if (nomes.TryGetValue(Path.GetFileName(f), out l)) l.Add(f); } } catch { }
        string[] ds; try { ds = Directory.GetDirectories(dir); } catch { return; }
        foreach (var s in ds) {
            try { if ((new DirectoryInfo(s).Attributes & FileAttributes.ReparsePoint) != 0) continue; } catch { continue; }
            Varrer(s, nomes, nivel + 1);
        }
    }

    void AplicarRelink(List<Item> faltam, Dictionary<string, List<string>> nomes, string corNome) {
        int ok = 0;
        foreach (var it in faltam) {
            if (!itens.Contains(it) || !it.Falta) continue;
            List<string> l;
            if (!nomes.TryGetValue(Path.GetFileName(it.Arquivo), out l) || l.Count == 0) continue;
            string esc = l[0];
            if (it.Tamanho > 0) foreach (var c in l) { try { if (new FileInfo(c).Length == it.Tamanho) { esc = c; break; } } catch { } }
            Relinkar(it, esc); ok++;
        }
        bool corOk = false;
        if (corNome != null) { List<string> l; if (nomes.TryGetValue(corNome, out l) && l.Count > 0) { arqCoringa = l[0]; CarregarCoringa(); corOk = true; } }
        int ainda = 0; foreach (var it in itens) if (it.Falta) ainda++;
        Aviso(ok + " de " + faltam.Count + " arquivo(s) encontrados" + (corOk ? " + o coringa" : "") +
            (ainda > 0 ? "; ainda faltam " + ainda + " (clique direito > Localizar arquivo...)" : ""), ainda > 0, ainda > 0 ? 0 : 15);
        if (ok > 0 || corOk) { PreCarregarProx(); AgendarSalvar(); }
        AtualizarTudo();
    }

    void LocalizarArquivo() {
        var ls = PrimeiraSel(); if (ls == null) return;
        var it = ls.It;
        var d = new Microsoft.Win32.OpenFileDialog();
        d.Title = "Onde est\u00e1 " + NomeArq(it.Arquivo) + "?"; d.FileName = NomeArq(it.Arquivo); d.Filter = FiltroImport();
        try { string od = Path.GetDirectoryName(it.Arquivo); if (Directory.Exists(od)) d.InitialDirectory = od; } catch { }
        if (d.ShowDialog(ctl) != true) return;
        string velha = "", nova = "";
        try { velha = Path.GetDirectoryName(it.Arquivo); nova = Path.GetDirectoryName(d.FileName); } catch { }
        Relinkar(it, d.FileName);
        int n = 1;
        // os outros que estavam na mesma pasta antiga: mesma pasta nova
        foreach (var x in itens) {
            if (!x.Falta || x == it) continue;
            try {
                if (!string.Equals(Path.GetDirectoryName(x.Arquivo), velha, StringComparison.OrdinalIgnoreCase)) continue;
                string c = Path.Combine(nova, Path.GetFileName(x.Arquivo));
                if (File.Exists(c)) { Relinkar(x, c); n++; }
            } catch { }
        }
        Aviso(n + " arquivo(s) localizado(s)", false);
        PreCarregarProx(); AtualizarTudo(); AgendarSalvar();
    }
}
}
'@

# motores de audio (painel AUDIO): PlaybackAudio.cs na mesma pasta, compilado junto
$arqAudio = Join-Path $PSScriptRoot 'PlaybackAudio.cs'
if (Test-Path $arqAudio) { $cs = $cs + "`n" + [IO.File]::ReadAllText($arqAudio) } else { Write-ErroLog "faltou o PlaybackAudio.cs em $PSScriptRoot (reinstale)" }
try {
    Add-Type -ReferencedAssemblies $refs -TypeDefinition $cs -ErrorAction Stop
} catch {
    Write-ErroLog ("compilacao: " + ($_ | Out-String))
    Add-Type -AssemblyName System.Windows.Forms
    [void][System.Windows.Forms.MessageBox]::Show("Playback OLGA nao abriu (erro ao compilar). Detalhes em $PASTA_DADOS\erro.log", 'Playback OLGA')
    $mutex.ReleaseMutex(); exit
}

[OlgaPlayback.Nativo]::Dpi()
[OlgaPlayback.Prog]::PastaPrograma = $PSScriptRoot

try {
    $prog = New-Object OlgaPlayback.Prog([bool]$Repouso)
} catch {
    Write-ErroLog ("inicio: " + ($_.Exception | Out-String))
    [void][System.Windows.Forms.MessageBox]::Show("Playback OLGA nao abriu. Detalhes em $PASTA_DADOS\erro.log", 'Playback OLGA')
    $mutex.ReleaseMutex(); exit
}

# Barra OLGA (opcional): manda este icone para a barra do topo enquanto ela estiver aberta
try {
    foreach ($bc in (Join-Path $PSScriptRoot 'BarraCliente.ps1'), 'C:\Scripts\BarraCliente.ps1') {
        if (Test-Path $bc) { . $bc; [OlgaBarCliente]::Ligar($prog.Tray, 'Playback', 6); break }
    }
} catch { }

# aberto por duplo clique num .olgashow
if ($Show) { try { $prog.AbrirShowExterno($Show) } catch { Write-ErroLog ("abrir show: " + $_) } }

$prog.Rodar()

$mutex.ReleaseMutex()
