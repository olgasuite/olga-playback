# Monta PLAYBACK\PlaybackAudio.cs com os motores de audio dos Alternadores (copia adaptada, sem bandeja/icone)
$a = 'G:\Outros computadores\NITRO 5\OLGA_SOFTWARE\ALTERNADORES'
$p = 'G:\Outros computadores\NITRO 5\OLGA_SOFTWARE\PLAYBACK'
function Bloco([string]$arq) {
    $t = [IO.File]::ReadAllText($arq)
    $i = $t.IndexOf("@'"); $i = $t.IndexOf("`n", $i) + 1
    $j = $t.IndexOf("`n'@", $i)
    $c = $t.Substring($i, $j - $i)
    # tira os "using" do topo (vao para dentro do namespace)
    $linhas = $c -split "`r?`n"
    $usings = @(); $resto = @(); $noTopo = $true
    foreach ($l in $linhas) { if ($noTopo -and ($l -match '^\s*using [\w\.]+;\s*$' -or $l.Trim() -eq '')) { if ($l.Trim()) { $usings += $l.Trim() } } else { $noTopo = $false; $resto += $l } }
    return @{ Usings = $usings; Codigo = ($resto -join "`n") }
}
function Ns([string]$nome, $b, [string[]]$extra) {
    $u = @($b.Usings) + @($extra) | Select-Object -Unique
    return "namespace OlgaPlaybackAudio.$nome {`n" + (($u | ForEach-Object { "    $_" }) -join "`n") + "`n`n" + $b.Codigo + "`n}`n"
}

$alt = Bloco "$a\AlternarAudio.ps1"
$fmt = Bloco "$a\FormatoAudio.ps1"
$tom = Bloco "$a\TomTeste.ps1"
$ret = Bloco "$a\RetornoAudio.ps1"
$ses = Bloco "$a\ModoSessao.ps1"   # OlgaSessao: acordado, protecao de tela, foco (Win10), sons do sistema mudos

# RetornoAudio: sem bandeja (o Playback mostra o estado), configuracao propria, comeca desligado
$c = $ret.Codigo
function Exige([string]$de) { if (-not $script:c.Contains($de)) { throw "RetornoAudio mudou: nao achei '$de'" } }
Exige 'const string REG = @"Software\OLGA\RetornoAudio";'
$c = $c.Replace('const string REG = @"Software\OLGA\RetornoAudio";', 'const string REG = @"Software\OLGA\Playback\Retorno";   // separado do alternador RetornoAudio')
Exige 'Ligado = (string)k.GetValue("Ligado", "0") == "1";'
$c = $c.Replace('Ligado = (string)k.GetValue("Ligado", "0") == "1";', '// (no Playback o retorno sempre comeca desligado)')
Exige '        Nivel = Math.Max(pk, Nivel * 0.6f);'
$c = $c.Replace('        Nivel = Math.Max(pk, Nivel * 0.6f);', "        Nivel = Math.Max(pk, Nivel * 0.6f);`n        if (tray == null) return;   // Playback: sem icone de bandeja")
Exige 'public void Encerrar() { Parar = true; tmr.Stop(); Salvar(); if (hIcone != IntPtr.Zero) DestroyIcon(hIcone); }'
$ret.Codigo = $c

$cab = @'
// PlaybackAudio.cs - motores de audio do Playback OLGA (painel AUDIO): copia adaptada dos Alternadores OLGA
// (AlternarAudio = saidas e mudo; FormatoAudio = kHz/bits; TomTeste = pink noise / voz por canal; RetornoAudio =
// ouvir no fone o que sai no HDMI, aqui sem icone de bandeja e com configuracao em HKCU\Software\OLGA\Playback\Retorno)
// + ModoSessao (OlgaSessao: sem suspensao, protecao de tela, Assistente de foco, sons do sistema mudos) + medidor de picos por canal (VU). Gerado por monta_audio.ps1 a partir dos .ps1 dos Alternadores em 02/12/2026;
// se um motor mudar nos Alternadores, gerar de novo. Compilado junto com o Playback.ps1 (cada parte no seu namespace).
// Arquivo em ASCII puro.

'@
$vu = @'
namespace OlgaPlaybackAudio.Medidor {
    using System;
    using System.Runtime.InteropServices;

    [Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IVmEnum { int EnumAudioEndpoints(int f, int m, out IntPtr c); int GetDefaultAudioEndpoint(int f, int r, out IVmDisp d); }
    [ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")] class VmEnumCo { }
    [Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IVmDisp {
        int Activate(ref Guid iid, int ctx, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o);
        int OpenPropertyStore(int a, out IntPtr ps);
        int GetId([MarshalAs(UnmanagedType.LPWStr)] out string id);
    }
    [Guid("C02216F6-8C67-4B5B-9D00-D008E73E0064"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IVmMedidor {
        int GetPeakValue(out float p);
        int GetMeteringChannelCount(out uint n);
        int GetChannelsPeakValues(uint n, [In, Out, MarshalAs(UnmanagedType.LPArray, SizeParamIndex = 0)] float[] v);
    }

    // picos por canal da saida padrao; o medidor e reaproveitado e so e trocado quando a saida muda
    public static class Vu {
        static IVmEnum en; static IVmMedidor med; static string id; static DateTime ultimo = DateTime.MinValue;
        public static string Id { get { return id ?? ""; } }
        public static float[] Picos() {
            try {
                if (en == null) en = (IVmEnum)(new VmEnumCo());
                if (med == null || (DateTime.Now - ultimo).TotalMilliseconds > 1000) {
                    ultimo = DateTime.Now;
                    IVmDisp d;
                    if (en.GetDefaultAudioEndpoint(0, 0, out d) != 0 || d == null) { med = null; id = null; return new float[0]; }
                    string nid; d.GetId(out nid);
                    if (nid != id || med == null) {
                        Guid g = typeof(IVmMedidor).GUID; object o;
                        if (d.Activate(ref g, 23, IntPtr.Zero, out o) != 0) { med = null; return new float[0]; }
                        med = (IVmMedidor)o; id = nid;
                    }
                }
                uint n; med.GetMeteringChannelCount(out n);
                var v = new float[n];
                if (n > 0) med.GetChannelsPeakValues(n, v);
                return v;
            } catch { med = null; return new float[0]; }
        }
    }
}
'@
# mesma CLSID em varias classes ComImport no mesmo programa: o .NET reaproveita o objeto com o tipo da primeira e o "new XCo()" da InvalidCast; criar pela CLSID resolve
$saida = $cab + (Ns 'Alt' $alt @()) + "`n" + (Ns 'Fmt' $fmt @()) + "`n" + (Ns 'Tom' $tom @()) + "`n" + (Ns 'Ret' $ret @()) + "`n" + (Ns 'Sessao' $ses @()) + "`n" + $vu
$saida = [regex]::Replace($saida, 'new (\w+Co)\(\)', 'Activator.CreateInstance(Type.GetTypeFromCLSID(typeof($1).GUID))')
# ASCII: acentos (se houver) viram \uXXXX
$sb = New-Object Text.StringBuilder
foreach ($ch in $saida.ToCharArray()) { if ([int]$ch -gt 127) { [void]$sb.Append(('\u{0:x4}' -f [int]$ch)) } else { [void]$sb.Append($ch) } }
[IO.File]::WriteAllText("$p\PlaybackAudio.cs", $sb.ToString(), [Text.Encoding]::ASCII)
"PlaybackAudio.cs: $((Get-Content "$p\PlaybackAudio.cs").Count) linhas"
