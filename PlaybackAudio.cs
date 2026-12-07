// PlaybackAudio.cs - motores de audio do Playback OLGA (painel AUDIO): copia adaptada dos Alternadores OLGA
// (AlternarAudio = saidas e mudo; FormatoAudio = kHz/bits; TomTeste = pink noise / voz por canal; RetornoAudio =
// ouvir no fone o que sai no HDMI, aqui sem icone de bandeja e com configuracao em HKCU\Software\OLGA\Playback\Retorno)
// + ModoSessao (OlgaSessao: sem suspensao, protecao de tela, Assistente de foco, sons do sistema mudos) + medidor de picos por canal (VU). Gerado por monta_audio.ps1 a partir dos .ps1 dos Alternadores em 02/12/2026;
// se um motor mudar nos Alternadores, gerar de novo. Compilado junto com o Playback.ps1 (cada parte no seu namespace).
// Arquivo em ASCII puro.
namespace OlgaPlaybackAudio.Alt {
    using System;
    using System.Collections.Generic;
    using System.Runtime.InteropServices;

[StructLayout(LayoutKind.Sequential)]
public struct PROPERTYKEY { public Guid fmtid; public int pid; }

[StructLayout(LayoutKind.Sequential)]
public struct PROPVARIANT { public short vt; public short r1, r2, r3; public IntPtr p; public int p2; }

[Guid("886d8eeb-8cf2-4446-8d02-cdba1dbdcf99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IPropertyStore {
    int GetCount(out int c);
    int GetAt(int i, out PROPERTYKEY k);
    int GetValue(ref PROPERTYKEY k, out PROPVARIANT v);
    int SetValue(ref PROPERTYKEY k, ref PROPVARIANT v);
    int Commit();
}

[Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDevice {
    int Activate(ref Guid iid, int ctx, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o);
    int OpenPropertyStore(int access, out IPropertyStore ps);
    int GetId([MarshalAs(UnmanagedType.LPWStr)] out string id);
    int GetState(out int st);
}

[Guid("0BD7A1BE-7A1A-44DB-8397-CC5392387B5E"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDeviceCollection {
    int GetCount(out int c);
    int Item(int i, out IMMDevice d);
}

[Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDeviceEnumerator {
    int EnumAudioEndpoints(int flow, int mask, out IMMDeviceCollection col);
    int GetDefaultAudioEndpoint(int flow, int role, out IMMDevice d);
    int GetDevice([MarshalAs(UnmanagedType.LPWStr)] string id, out IMMDevice d);
}

[Guid("5CDF2C82-841E-4546-9722-0CF74078229A"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IAudioEndpointVolume {
    int RegisterControlChangeNotify(); int UnregisterControlChangeNotify(); int GetChannelCount();
    int SetMasterVolumeLevel(); int SetMasterVolumeLevelScalar(); int GetMasterVolumeLevel();
    int GetMasterVolumeLevelScalar(); int SetChannelVolumeLevel(); int SetChannelVolumeLevelScalar();
    int GetChannelVolumeLevel(); int GetChannelVolumeLevelScalar();
    int SetMute([MarshalAs(UnmanagedType.Bool)] bool mudo, ref Guid ctx);
    int GetMute([MarshalAs(UnmanagedType.Bool)] out bool mudo);
}

[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")]
class MMDeviceEnumeratorCo { }

[Guid("f8679f50-850a-41cf-9c72-430f290290c8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IPolicyConfig {
    int GetMixFormat(); int GetDeviceFormat(); int ResetDeviceFormat(); int SetDeviceFormat();
    int GetProcessingPeriod(); int SetProcessingPeriod(); int GetShareMode(); int SetShareMode();
    int GetPropertyValue(); int SetPropertyValue();
    int SetDefaultEndpoint([MarshalAs(UnmanagedType.LPWStr)] string id, int role);
}

[ComImport, Guid("870af99c-171d-4f9e-af0d-e63df40c2bc9")]
class PolicyConfigCo { }

public class Saida { public string Id; public string Nome; }

public static class AltAudio {
    [DllImport("user32.dll")] public static extern bool DestroyIcon(IntPtr handle);
    [DllImport("ole32.dll")] static extern int PropVariantClear(ref PROPVARIANT v);

    static IMMDeviceEnumerator En() { return (IMMDeviceEnumerator)(Activator.CreateInstance(Type.GetTypeFromCLSID(typeof(MMDeviceEnumeratorCo).GUID))); }

    // saidas (render=0) ativas (DEVICE_STATE_ACTIVE=1)
    public static List<Saida> Listar() {
        var lista = new List<Saida>();
        IMMDeviceCollection col;
        Marshal.ThrowExceptionForHR(En().EnumAudioEndpoints(0, 1, out col));
        int n; col.GetCount(out n);
        PROPERTYKEY nome = new PROPERTYKEY();
        nome.fmtid = new Guid("a45c254e-df1c-4efd-8020-67d146a850e0"); nome.pid = 14;
        for (int i = 0; i < n; i++) {
            IMMDevice d; col.Item(i, out d);
            var s = new Saida(); d.GetId(out s.Id);
            IPropertyStore ps; d.OpenPropertyStore(0, out ps);
            PROPVARIANT v; ps.GetValue(ref nome, out v);
            s.Nome = Marshal.PtrToStringUni(v.p);
            PropVariantClear(ref v);
            lista.Add(s);
        }
        lista.Sort(delegate(Saida a, Saida b) { return string.Compare(a.Nome, b.Nome, StringComparison.CurrentCultureIgnoreCase); });
        return lista;
    }

    public static string Atual() {
        IMMDevice d;
        if (En().GetDefaultAudioEndpoint(0, 0, out d) != 0 || d == null) return null;
        string id; d.GetId(out id); return id;
    }

    // muda para todos os papeis: console, multimidia e comunicacao
    public static int Definir(string id) {
        var pc = (IPolicyConfig)(Activator.CreateInstance(Type.GetTypeFromCLSID(typeof(PolicyConfigCo).GUID)));
        int r = 0;
        for (int role = 0; role < 3; role++) { int x = pc.SetDefaultEndpoint(id, role); if (x != 0) r = x; }
        return r;
    }

    // mudo do Windows (o mesmo da tecla de mudo / icone de volume), por saida
    static IAudioEndpointVolume Vol(string id) {
        IMMDevice d;
        if (id == null || En().GetDevice(id, out d) != 0 || d == null) return null;
        Guid iid = typeof(IAudioEndpointVolume).GUID; object o;
        if (d.Activate(ref iid, 23, IntPtr.Zero, out o) != 0) return null;
        return (IAudioEndpointVolume)o;
    }
    public static bool Mudo(string id) {
        var v = Vol(id); if (v == null) return false;
        bool m; v.GetMute(out m); return m;
    }
    public static int DefinirMudo(string id, bool mudo) {
        var v = Vol(id); if (v == null) return -1;
        Guid g = Guid.Empty; return v.SetMute(mudo, ref g);
    }

    // ---- acompanhamento do timer, no esquema do VUMeter (30/11/2026) ----
    // enumerador e volume da saida atual criados uma vez e reaproveitados; o nome so e lido
    // quando a saida muda (antes, cada mudanca de mudo varria todas as saidas: suspeito do X preso)
    static IMMDeviceEnumerator enCache;
    static string cId;
    static IAudioEndpointVolume cVol;
    static string cNome = "";
    public static string NomeAtual { get { return cNome; } }
    public static void Resetar() { enCache = null; cId = null; cVol = null; cNome = ""; }

    public static string Checar() {
        if (enCache == null) enCache = En();
        IMMDevice d;
        if (enCache.GetDefaultAudioEndpoint(0, 0, out d) != 0 || d == null) { cId = null; cVol = null; cNome = ""; return null; }
        string id; d.GetId(out id);
        if (id != cId || cVol == null) {
            cId = id; cVol = null; cNome = "";
            Guid iid = typeof(IAudioEndpointVolume).GUID; object o;
            if (d.Activate(ref iid, 23, IntPtr.Zero, out o) == 0) cVol = (IAudioEndpointVolume)o;
            try {
                IPropertyStore ps; d.OpenPropertyStore(0, out ps);
                PROPERTYKEY k = new PROPERTYKEY();
                k.fmtid = new Guid("a45c254e-df1c-4efd-8020-67d146a850e0"); k.pid = 14;
                PROPVARIANT v; ps.GetValue(ref k, out v);
                cNome = Marshal.PtrToStringUni(v.p) ?? "";
                PropVariantClear(ref v);
            } catch { cNome = ""; }
        }
        return id;
    }

    public static bool MudoAtual() {
        if (cVol == null) return false;
        bool m; cVol.GetMute(out m); return m;
    }
}
}

namespace OlgaPlaybackAudio.Fmt {
    using System;
    using System.Drawing;
    using System.Drawing.Drawing2D;
    using System.Runtime.InteropServices;

[StructLayout(LayoutKind.Sequential)] public struct FaPROPERTYKEY { public Guid fmtid; public int pid; }
[StructLayout(LayoutKind.Sequential)] public struct FaPROPVARIANT { public short vt; public short r1, r2, r3; public IntPtr p; public int p2; }
[Guid("886d8eeb-8cf2-4446-8d02-cdba1dbdcf99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IFaProps { int GetCount(out int c); int GetAt(int i, out FaPROPERTYKEY k); int GetValue(ref FaPROPERTYKEY k, out FaPROPVARIANT v); }
[Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IFaEnum { int EnumAudioEndpoints(int f, int m, out IntPtr c); int GetDefaultAudioEndpoint(int f, int r, out IFaDisp d); }
[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")] class FaEnumCo { }
[Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IFaDisp {
    int Activate(ref Guid iid, int ctx, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o);
    int OpenPropertyStore(int a, out IFaProps ps);
    int GetId([MarshalAs(UnmanagedType.LPWStr)] out string id);
}
[Guid("1CB9AD4C-DBFA-4c32-B178-C2F568A703B2"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IFaCliente {
    int Initialize(); int GetBufferSize(); int GetStreamLatency(); int GetCurrentPadding();
    [PreserveSig] int IsFormatSupported(int modo, IntPtr fmt, IntPtr maisProximo);
}
[Guid("f8679f50-850a-41cf-9c72-430f290290c8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IFaPolicy {
    [PreserveSig] int GetMixFormat([MarshalAs(UnmanagedType.LPWStr)] string id, out IntPtr f);
    [PreserveSig] int GetDeviceFormat([MarshalAs(UnmanagedType.LPWStr)] string id, int padrao, out IntPtr f);
    [PreserveSig] int ResetDeviceFormat([MarshalAs(UnmanagedType.LPWStr)] string id);
    [PreserveSig] int SetDeviceFormat([MarshalAs(UnmanagedType.LPWStr)] string id, IntPtr disp, IntPtr mix);
}
[ComImport, Guid("870af99c-171d-4f9e-af0d-e63df40c2bc9")] class FaPolicyCo { }

public class FaInfo { public string Id = "", Nome = ""; public int Taxa, Bits, Validos, Canais; public uint Mascara; }

public static class OlgaFormato {
    [DllImport("ole32.dll")] static extern void CoTaskMemFree(IntPtr p);
    [DllImport("ole32.dll")] static extern int PropVariantClear(ref FaPROPVARIANT v);
    [DllImport("user32.dll")] public static extern bool DestroyIcon(IntPtr h);
    static readonly Guid PCM = new Guid("00000001-0000-0010-8000-00aa00389b71");
    static readonly Guid FLOAT = new Guid("00000003-0000-0010-8000-00aa00389b71");

    static IFaDisp Padrao() {
        IFaDisp d;
        if (((IFaEnum)(Activator.CreateInstance(Type.GetTypeFromCLSID(typeof(FaEnumCo).GUID)))).GetDefaultAudioEndpoint(0, 0, out d) != 0) return null;
        return d;
    }

    // formato do dispositivo (o de "Propriedades > Avancado")
    public static FaInfo Ler() {
        var d = Padrao(); if (d == null) return null;
        var f = new FaInfo();
        d.GetId(out f.Id);
        try {
            IFaProps ps; d.OpenPropertyStore(0, out ps);
            var k = new FaPROPERTYKEY(); k.fmtid = new Guid("a45c254e-df1c-4efd-8020-67d146a850e0"); k.pid = 14;
            FaPROPVARIANT v; ps.GetValue(ref k, out v); f.Nome = Marshal.PtrToStringUni(v.p) ?? ""; PropVariantClear(ref v);
        } catch { }
        IntPtr p;
        if (((IFaPolicy)(Activator.CreateInstance(Type.GetTypeFromCLSID(typeof(FaPolicyCo).GUID)))).GetDeviceFormat(f.Id, 0, out p) != 0 || p == IntPtr.Zero) return null;
        try {
            int tag = (ushort)Marshal.ReadInt16(p, 0);
            f.Canais = (ushort)Marshal.ReadInt16(p, 2); f.Taxa = Marshal.ReadInt32(p, 4);
            f.Bits = (ushort)Marshal.ReadInt16(p, 14); f.Validos = f.Bits;
            if (tag == 0xFFFE) { f.Validos = (ushort)Marshal.ReadInt16(p, 18); f.Mascara = (uint)Marshal.ReadInt32(p, 20); }
            else f.Mascara = f.Canais == 2 ? 0x3u : f.Canais == 6 ? 0x3Fu : f.Canais == 8 ? 0x63Fu : 0u;
        } finally { CoTaskMemFree(p); }
        return f;
    }

    static IntPtr Wfex(int canais, int taxa, int bits, int validos, uint mascara, Guid sub) {
        IntPtr p = Marshal.AllocCoTaskMem(40);
        Marshal.WriteInt16(p, 0, unchecked((short)0xFFFE)); Marshal.WriteInt16(p, 2, (short)canais);
        Marshal.WriteInt32(p, 4, taxa); Marshal.WriteInt32(p, 8, taxa * canais * bits / 8);
        Marshal.WriteInt16(p, 12, (short)(canais * bits / 8)); Marshal.WriteInt16(p, 14, (short)bits);
        Marshal.WriteInt16(p, 16, 22); Marshal.WriteInt16(p, 18, (short)validos); Marshal.WriteInt32(p, 20, (int)mascara);
        byte[] g = sub.ToByteArray(); Marshal.Copy(g, 0, new IntPtr(p.ToInt64() + 24), 16);
        return p;
    }

    // troca taxa/bits mantendo canais e mascara; devolve "" se deu certo, senao o motivo
    public static string Definir(int taxa, int bits) {
        var atual = Ler(); if (atual == null) return "sem saida de audio";
        var d = Padrao(); object o; Guid iid = typeof(IFaCliente).GUID;
        if (d == null || d.Activate(ref iid, 23, IntPtr.Zero, out o) != 0) return "nao consegui abrir a saida";
        var cli = (IFaCliente)o;
        // 24 bits: primeiro conteiner de 24; se o driver nao aceitar, conteiner de 32 com 24 validos
        int[][] tentativas = bits == 24 ? new[] { new[] { 24, 24 }, new[] { 32, 24 } } : new[] { new[] { bits, bits } };
        foreach (var t in tentativas) {
            IntPtr disp = Wfex(atual.Canais, taxa, t[0], t[1], atual.Mascara, PCM);
            IntPtr mix = Wfex(atual.Canais, taxa, 32, 32, atual.Mascara, FLOAT);
            try {
                if (cli.IsFormatSupported(1, disp, IntPtr.Zero) != 0) continue;   // AUDCLNT_SHAREMODE_EXCLUSIVE
                int r = ((IFaPolicy)(Activator.CreateInstance(Type.GetTypeFromCLSID(typeof(FaPolicyCo).GUID)))).SetDeviceFormat(atual.Id, disp, mix);
                if (r != 0) return "o Windows recusou (codigo 0x" + r.ToString("X8") + ")";
                return "";
            } finally { Marshal.FreeCoTaskMem(disp); Marshal.FreeCoTaskMem(mix); }
        }
        return "esta saida nao aceita " + (taxa / 1000.0).ToString("0.#") + " kHz / " + bits + " bits";
    }

    public static string Canais(FaInfo f) {
        if (f == null) return "-";
        if (f.Canais == 1) return "Mono";
        if (f.Canais == 2) return "Estereo";
        if (f.Canais == 6) return "5.1";
        if (f.Canais == 8) return "7.1";
        return f.Canais + " canais";
    }

    // icone: fundo transparente, taxa em preto (laranja escuro se nao confere) e "kHz" pequeno ao lado
    static FontFamily Familia() {
        foreach (FontFamily x in new System.Drawing.Text.InstalledFontCollection().Families)
            if (x.Name == "Bahnschrift SemiBold Condensed") return x;
        return new FontFamily("Arial");
    }
    // texto encaixado (pelo contorno real) no retangulo
    static GraphicsPath Encaixar(string t, FontFamily fam, RectangleF r) {
        var path = new GraphicsPath();
        path.AddString(t, fam, (int)FontStyle.Bold, 100, new PointF(0, 0), StringFormat.GenericTypographic);
        var bd = path.GetBounds();
        float esc = Math.Min(r.Width / bd.Width, r.Height / bd.Height);
        using (var m = new Matrix()) {
            m.Translate(r.X, r.Y + (r.Height - bd.Height * esc) / 2);
            m.Scale(esc, esc); m.Translate(-bd.X, -bd.Y);
            path.Transform(m);
        }
        return path;
    }
    public static IntPtr Icone(string texto, bool ok, int s) {
        using (var bmp = new Bitmap(s, s)) {
            using (var g = Graphics.FromImage(bmp)) {
                g.SmoothingMode = SmoothingMode.AntiAlias;
                g.Clear(Color.Transparent);
                var fam = Familia();
                // laranja OLGA (aparece na barra escura e na clara); vermelho se o formato nao confere
                Color cor = ok ? Color.FromArgb(255, 140, 0) : Color.FromArgb(230, 40, 40);
                // numero ocupa ~56% da largura (3 digitos: 66%); "kHz" no resto, na linha de base do numero
                float fr = texto.Length >= 3 ? 0.66f : 0.56f;
                float alt = s * 0.72f, topo = (s - alt) / 2;
                using (var pn = Encaixar(texto, fam, new RectangleF(0, topo, s * fr - 1, alt))) {
                    var bn = pn.GetBounds();
                    using (var b = new SolidBrush(cor)) g.FillPath(b, pn);
                    float xk = bn.Right + Math.Max(0.5f, s / 32f);
                    using (var pk = Encaixar("kHz", fam, new RectangleF(xk, bn.Top, s - xk, bn.Height * 0.62f))) {
                        var bk = pk.GetBounds();
                        using (var m = new Matrix()) { m.Translate(0, bn.Bottom - bk.Bottom); pk.Transform(m); }
                        using (var b = new SolidBrush(cor)) g.FillPath(b, pk);
                    }
                }
            }
            return bmp.GetHicon();
        }
    }
    static GraphicsPath Arred(Rectangle r, int raio) {
        var p = new GraphicsPath(); int d = raio * 2;
        p.AddArc(r.X, r.Y, d, d, 180, 90); p.AddArc(r.Right - d, r.Y, d, d, 270, 90);
        p.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90); p.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
        p.CloseFigure(); return p;
    }
}
}

namespace OlgaPlaybackAudio.Tom {
    using System;
    using System.Collections.Generic;
    using System.IO;
    using System.Runtime.InteropServices;

[Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ITomEnum {
    int EnumAudioEndpoints(int flow, int mask, out IntPtr col);
    int GetDefaultAudioEndpoint(int flow, int role, out ITomDisp d);
}
[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")] class TomEnumCo { }
[Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ITomDisp {
    int Activate(ref Guid iid, int ctx, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o);
    int OpenPropertyStore(int a, out IntPtr ps);
    int GetId([MarshalAs(UnmanagedType.LPWStr)] out string id);
}
[Guid("1CB9AD4C-DBFA-4c32-B178-C2F568A703B2"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ITomCliente {
    int Initialize(); int GetBufferSize(); int GetStreamLatency(); int GetCurrentPadding(); int IsFormatSupported();
    int GetMixFormat(out IntPtr fmt);
}
[Guid("C02216F6-8C67-4B5B-9D00-D008E73E0064"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ITomMedidor {
    int GetPeakValue(out float p);
    int GetMeteringChannelCount(out uint n);
    int GetChannelsPeakValues(uint n, [In, Out, MarshalAs(UnmanagedType.LPArray, SizeParamIndex = 0)] float[] v);
}

public class TomFormato { public string Id = ""; public int Taxa, Canais, Bits; public uint Mascara; public string[] Nomes = new string[0]; }

public static class OlgaTom {
    [DllImport("ole32.dll")] static extern void CoTaskMemFree(IntPtr p);
    [DllImport("user32.dll")] public static extern bool DestroyIcon(IntPtr h);

    static ITomDisp Padrao() {
        var en = (ITomEnum)(Activator.CreateInstance(Type.GetTypeFromCLSID(typeof(TomEnumCo).GUID)));
        ITomDisp d;
        if (en.GetDefaultAudioEndpoint(0, 0, out d) != 0) return null;
        return d;
    }

    // formato da saida padrao (o mesmo que o motor de audio do Windows usa para mixar)
    public static TomFormato Formato() {
        var f = new TomFormato();
        var d = Padrao(); if (d == null) return null;
        d.GetId(out f.Id);
        Guid iid = typeof(ITomCliente).GUID; object o;
        if (d.Activate(ref iid, 23, IntPtr.Zero, out o) != 0 || o == null) return null;
        IntPtr p;
        if (((ITomCliente)o).GetMixFormat(out p) != 0 || p == IntPtr.Zero) return null;
        try {
            int tag = (ushort)Marshal.ReadInt16(p, 0);
            f.Canais = (ushort)Marshal.ReadInt16(p, 2);
            f.Taxa = Marshal.ReadInt32(p, 4);
            f.Bits = (ushort)Marshal.ReadInt16(p, 14);
            if (tag == 0xFFFE) f.Mascara = (uint)Marshal.ReadInt32(p, 20);
            else f.Mascara = f.Canais == 1 ? 0x4u : f.Canais == 2 ? 0x3u : f.Canais == 6 ? 0x3Fu : f.Canais == 8 ? 0x63Fu : 0u;
        } finally { CoTaskMemFree(p); }
        f.Nomes = Nomes(f.Mascara, f.Canais);
        return f;
    }

    // nomes de cinema pela mascara (ordem dos canais = ordem crescente dos bits)
    public static string[] Nomes(uint m, int canais) {
        bool bl = (m & 0x30) != 0, sl = (m & 0x600) != 0;
        var r = new List<string>();
        for (int b = 0; b < 32 && r.Count < canais; b++) {
            uint bit = 1u << b;
            if ((m & bit) == 0) continue;
            string n;
            switch (bit) {
                case 0x1: n = "L"; break;
                case 0x2: n = "R"; break;
                case 0x4: n = "C"; break;
                case 0x8: n = "LFE"; break;
                case 0x10: n = sl ? "Lrs" : "Ls"; break;
                case 0x20: n = sl ? "Rrs" : "Rs"; break;
                case 0x40: n = "Lc"; break;
                case 0x80: n = "Rc"; break;
                case 0x100: n = "Cs"; break;
                case 0x200: n = bl ? "Lss" : "Ls"; break;
                case 0x400: n = bl ? "Rss" : "Rs"; break;
                default: n = "Ch" + (r.Count + 1); break;
            }
            r.Add(n);
        }
        while (r.Count < canais) r.Add("Ch" + (r.Count + 1));
        return r.ToArray();
    }

    // WAV PCM 16 bits WAVE_FORMAT_EXTENSIBLE: pink noise so no canal escolhido, RMS em dBFS, loop sem emenda
    public static byte[] Gerar(TomFormato f, int canal, double dbfs) {
        int taxa = f.Taxa, nc = f.Canais;
        int n = taxa * 4, fade = taxa / 2;
        var x = new double[n + fade];
        var rnd = new Random(1234 + canal);
        double b0 = 0, b1 = 0, b2 = 0, b3 = 0, b4 = 0, b5 = 0, b6 = 0;
        for (int i = 0; i < x.Length; i++) {
            double w = rnd.NextDouble() * 2 - 1;
            b0 = 0.99886 * b0 + w * 0.0555179; b1 = 0.99332 * b1 + w * 0.0750759; b2 = 0.96900 * b2 + w * 0.1538520;
            b3 = 0.86650 * b3 + w * 0.3104856; b4 = 0.55000 * b4 + w * 0.5329522; b5 = -0.7616 * b5 - w * 0.0168980;
            x[i] = b0 + b1 + b2 + b3 + b4 + b5 + b6 + w * 0.5362; b6 = w * 0.115926;
        }
        if (canal < f.Nomes.Length && f.Nomes[canal] == "LFE") {
            // passa-baixa de 2a ordem (Butterworth) em ~120 Hz, aplicado duas vezes
            for (int k = 0; k < 2; k++) {
                double w0 = 2 * Math.PI * 120 / taxa, cs = Math.Cos(w0), al = Math.Sin(w0) / (2 * 0.7071);
                double a0 = 1 + al, c0 = (1 - cs) / 2 / a0, c1 = (1 - cs) / a0, c2 = c0, d1 = -2 * cs / a0, d2 = (1 - al) / a0;
                double x1 = 0, x2 = 0, y1 = 0, y2 = 0;
                for (int i = 0; i < x.Length; i++) {
                    double y = c0 * x[i] + c1 * x1 + c2 * x2 - d1 * y1 - d2 * y2;
                    x2 = x1; x1 = x[i]; y2 = y1; y1 = y; x[i] = y;
                }
            }
        }
        // loop sem emenda: o ultimo meio segundo e misturado ao comeco
        var s = new double[n];
        for (int i = 0; i < n; i++) s[i] = x[i];
        for (int i = 0; i < fade; i++) { double a = (double)i / fade; s[i] = x[i] * a + x[n + i] * (1 - a); }
        // RMS no alvo
        double soma = 0; for (int i = 0; i < n; i++) soma += s[i] * s[i];
        double rms = Math.Sqrt(soma / n), alvo = Math.Pow(10, dbfs / 20.0), g = rms > 0 ? alvo / rms : 0;
        // PCM 16 bits intercalado (o formato vai separado para o waveOut)
        var pcm = new byte[n * nc * 2];
        for (int i = 0; i < n; i++) {
            short v = (short)Math.Max(-32767, Math.Min(32767, Math.Round(s[i] * g * 32767)));
            int o = (i * nc + canal) * 2;
            pcm[o] = (byte)(v & 0xFF); pcm[o + 1] = (byte)((v >> 8) & 0xFF);
        }
        return pcm;
    }

    // CHANNEL ID: voz (PCM 16 bits mono na taxa da saida, ja sintetizada) so no canal escolhido, com silencio
    // em volta, em loop. Corta o silencio da sintese e normaliza o pico em (dbfs + 14). LFE: tres pulsos de 50 Hz.
    public static byte[] GerarVoz(TomFormato f, int canal, double dbfs, byte[] mono) {
        int taxa = f.Taxa, nc = f.Canais;
        double[] v;
        bool lfe = canal < f.Nomes.Length && f.Nomes[canal] == "LFE";
        if (lfe || mono == null || mono.Length < 4) {
            // 3 pulsos de 250 ms com rampas de 15 ms, 150 ms entre eles, RMS do pulso = dbfs
            int pul = taxa / 4, gap = taxa * 15 / 100, ramp = taxa * 15 / 1000;
            v = new double[3 * pul + 2 * gap];
            double a = Math.Pow(10, dbfs / 20.0) * Math.Sqrt(2);
            for (int k = 0; k < 3; k++)
                for (int i = 0; i < pul; i++) {
                    double env = Math.Min(1.0, Math.Min((double)i / ramp, (double)(pul - 1 - i) / ramp));
                    v[k * (pul + gap) + i] = a * env * Math.Sin(2 * Math.PI * 50 * i / taxa);
                }
        } else {
            int n = mono.Length / 2;
            var x = new double[n];
            double pico = 0;
            for (int i = 0; i < n; i++) { x[i] = (short)(mono[2 * i] | (mono[2 * i + 1] << 8)) / 32768.0; pico = Math.Max(pico, Math.Abs(x[i])); }
            if (pico <= 0) return Gerar(f, canal, dbfs);
            int ini = 0, fim = n - 1;
            while (ini < n && Math.Abs(x[ini]) < pico * 0.02) ini++;
            while (fim > ini && Math.Abs(x[fim]) < pico * 0.02) fim--;
            ini = Math.Max(0, ini - taxa / 50); fim = Math.Min(n - 1, fim + taxa / 20);
            double g = Math.Pow(10, (dbfs + 14) / 20.0) / pico;
            v = new double[fim - ini + 1];
            for (int i = 0; i < v.Length; i++) v[i] = x[ini + i] * g;
        }
        // 0,3 s de silencio, o sinal, e silencio ate completar (no minimo 2,5 s; ~1,2 s de pausa entre as falas)
        int antes = taxa * 3 / 10;
        int total = Math.Max(taxa * 5 / 2, antes + v.Length + taxa * 6 / 5);
        var pcm = new byte[total * nc * 2];
        for (int i = 0; i < v.Length; i++) {
            short s = (short)Math.Max(-32767, Math.Min(32767, Math.Round(v[i] * 32767)));
            int o = ((antes + i) * nc + canal) * 2;
            pcm[o] = (byte)(s & 0xFF); pcm[o + 1] = (byte)((s >> 8) & 0xFF);
        }
        return pcm;
    }

    // ---- reproducao em loop pelo waveOut (o SoundPlayer nao aceita WAVE_FORMAT_EXTENSIBLE) ----
    [StructLayout(LayoutKind.Sequential, Pack = 2)]
    struct WFEX {
        public ushort wFormatTag, nChannels; public uint nSamplesPerSec, nAvgBytesPerSec;
        public ushort nBlockAlign, wBitsPerSample, cbSize, wValidBitsPerSample; public uint dwChannelMask; public Guid SubFormat;
    }
    [StructLayout(LayoutKind.Sequential)]
    struct WAVEHDR { public IntPtr lpData; public uint dwBufferLength, dwBytesRecorded; public IntPtr dwUser; public uint dwFlags, dwLoops; public IntPtr lpNext, reserved; }
    [DllImport("winmm.dll")] static extern int waveOutOpen(out IntPtr h, int dev, ref WFEX fmt, IntPtr cb, IntPtr inst, int flags);
    [DllImport("winmm.dll")] static extern int waveOutPrepareHeader(IntPtr h, IntPtr hdr, int tam);
    [DllImport("winmm.dll")] static extern int waveOutUnprepareHeader(IntPtr h, IntPtr hdr, int tam);
    [DllImport("winmm.dll")] static extern int waveOutWrite(IntPtr h, IntPtr hdr, int tam);
    [DllImport("winmm.dll")] static extern int waveOutReset(IntPtr h);
    [DllImport("winmm.dll")] static extern int waveOutClose(IntPtr h);
    static IntPtr hwo = IntPtr.Zero, dadosPtr = IntPtr.Zero, hdrPtr = IntPtr.Zero;

    // devolve 0 se tocou; senao o codigo de erro do waveOut
    public static int Tocar(TomFormato f, byte[] pcm) {
        Parar();
        var w = new WFEX();
        w.wFormatTag = 0xFFFE; w.nChannels = (ushort)f.Canais; w.nSamplesPerSec = (uint)f.Taxa;
        w.nBlockAlign = (ushort)(f.Canais * 2); w.nAvgBytesPerSec = (uint)(f.Taxa * f.Canais * 2);
        w.wBitsPerSample = 16; w.cbSize = 22; w.wValidBitsPerSample = 16; w.dwChannelMask = f.Mascara;
        w.SubFormat = new Guid("00000001-0000-0010-8000-00aa00389b71");
        int r = waveOutOpen(out hwo, -1, ref w, IntPtr.Zero, IntPtr.Zero, 0);   // WAVE_MAPPER = saida padrao
        if (r != 0) { hwo = IntPtr.Zero; return r; }
        dadosPtr = Marshal.AllocHGlobal(pcm.Length);
        Marshal.Copy(pcm, 0, dadosPtr, pcm.Length);
        var hdr = new WAVEHDR(); hdr.lpData = dadosPtr; hdr.dwBufferLength = (uint)pcm.Length;
        hdr.dwFlags = 0x4 | 0x8; hdr.dwLoops = 0x7FFFFFFF;   // WHDR_BEGINLOOP | WHDR_ENDLOOP: repete o buffer
        int tam = Marshal.SizeOf(typeof(WAVEHDR));
        hdrPtr = Marshal.AllocHGlobal(tam);
        Marshal.StructureToPtr(hdr, hdrPtr, false);
        r = waveOutPrepareHeader(hwo, hdrPtr, tam);
        if (r == 0) r = waveOutWrite(hwo, hdrPtr, tam);
        if (r != 0) Parar();
        return r;
    }
    public static void Parar() {
        int tam = Marshal.SizeOf(typeof(WAVEHDR));
        if (hwo != IntPtr.Zero) {
            waveOutReset(hwo);
            if (hdrPtr != IntPtr.Zero) waveOutUnprepareHeader(hwo, hdrPtr, tam);
            waveOutClose(hwo); hwo = IntPtr.Zero;
        }
        if (hdrPtr != IntPtr.Zero) { Marshal.FreeHGlobal(hdrPtr); hdrPtr = IntPtr.Zero; }
        if (dadosPtr != IntPtr.Zero) { Marshal.FreeHGlobal(dadosPtr); dadosPtr = IntPtr.Zero; }
    }

    // picos por canal da saida padrao (para conferir no teste)
    public static float[] Picos() {
        var d = Padrao(); if (d == null) return new float[0];
        Guid iid = typeof(ITomMedidor).GUID; object o;
        if (d.Activate(ref iid, 23, IntPtr.Zero, out o) != 0) return new float[0];
        var m = (ITomMedidor)o; uint n; m.GetMeteringChannelCount(out n);
        var v = new float[n]; m.GetChannelsPeakValues(n, v); return v;
    }
}
}

namespace OlgaPlaybackAudio.Ret {
    using System;
    using System.Collections.Generic;
    using System.Drawing;
    using System.Drawing.Drawing2D;
    using System.Windows.Forms;
    using System.Runtime.InteropServices;
    using System.Threading;
    using Microsoft.Win32;

[StructLayout(LayoutKind.Sequential)]
public struct RaPROPERTYKEY { public Guid fmtid; public int pid; }
[StructLayout(LayoutKind.Sequential)]
public struct RaPROPVARIANT { public short vt; public short r1, r2, r3; public IntPtr p; public int p2; }

[Guid("886d8eeb-8cf2-4446-8d02-cdba1dbdcf99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IRaPropertyStore {
    int GetCount(out int c);
    int GetAt(int i, out RaPROPERTYKEY k);
    int GetValue(ref RaPROPERTYKEY k, out RaPROPVARIANT v);
}
[Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IRaDevice {
    int Activate(ref Guid iid, int ctx, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o);
    int OpenPropertyStore(int access, out IRaPropertyStore ps);
    int GetId([MarshalAs(UnmanagedType.LPWStr)] out string id);
    int GetState(out int st);
}
[Guid("0BD7A1BE-7A1A-44DB-8397-CC5392387B5E"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IRaColecao {
    int GetCount(out uint n);
    int Item(uint i, out IRaDevice d);
}
[Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IRaEnum {
    int EnumAudioEndpoints(int flow, int mask, out IRaColecao col);
    int GetDefaultAudioEndpoint(int flow, int role, out IRaDevice d);
    int GetDevice([MarshalAs(UnmanagedType.LPWStr)] string id, out IRaDevice d);
}
[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")]
class RaEnumCo { }

[Guid("1CB9AD4C-DBFA-4c32-B178-C2F568A703B2"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IRaCliente {
    int Initialize(int share, uint flags, long dur, long period, IntPtr fmt, IntPtr sessao);
    int GetBufferSize(out uint n);
    int GetStreamLatency(out long l);
    int GetCurrentPadding(out uint p);
    int IsFormatSupported(int share, IntPtr fmt, out IntPtr perto);
    int GetMixFormat(out IntPtr fmt);
    int GetDevicePeriod(out long d, out long m);
    int Start();
    int Stop();
    int Reset();
    int SetEventHandle(IntPtr h);
    int GetService(ref Guid iid, [MarshalAs(UnmanagedType.IUnknown)] out object o);
}
[Guid("C8ADBD64-E71E-48a0-A4DE-185C395CD317"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IRaCaptura {
    int GetBuffer(out IntPtr data, out uint frames, out uint flags, out ulong pos, out ulong qpc);
    int ReleaseBuffer(uint n);
    int GetNextPacketSize(out uint n);
}
[Guid("F294ACFC-3146-4483-A7BF-ADDCA7C260E2"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IRaRender {
    int GetBuffer(uint n, out IntPtr data);
    int ReleaseBuffer(uint n, uint flags);
}

[Guid("5CDF2C82-841E-4546-9722-0CF74078229A"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IRaVolume {
    int RegisterControlChangeNotify(); int UnregisterControlChangeNotify(); int GetChannelCount(out uint n);
    int SetMasterVolumeLevel(float db, ref Guid ctx);
    int SetMasterVolumeLevelScalar(float v, ref Guid ctx);
    int GetMasterVolumeLevel(out float db);
    int GetMasterVolumeLevelScalar(out float v);
    int SetChannelVolumeLevel(); int SetChannelVolumeLevelScalar(); int GetChannelVolumeLevel(); int GetChannelVolumeLevelScalar();
    int SetMute([MarshalAs(UnmanagedType.Bool)] bool mudo, ref Guid ctx);
    int GetMute([MarshalAs(UnmanagedType.Bool)] out bool mudo);
}

// lista de saidas (thread da interface)
public static class RaDisp {
    [DllImport("ole32.dll")] static extern int PropVariantClear(ref RaPROPVARIANT v);
    internal static string NomeDo(IRaDevice d) {
        try {
            IRaPropertyStore ps; d.OpenPropertyStore(0, out ps);
            RaPROPERTYKEY k = new RaPROPERTYKEY();
            k.fmtid = new Guid("a45c254e-df1c-4efd-8020-67d146a850e0"); k.pid = 14;
            RaPROPVARIANT v; ps.GetValue(ref k, out v);
            string s = Marshal.PtrToStringUni(v.p);
            PropVariantClear(ref v);
            return s ?? "";
        } catch { return ""; }
    }
    // "id|nome" das saidas ativas
    public static string[] Listar() {
        List<string> r = new List<string>();
        try {
            IRaEnum en = (IRaEnum)(Activator.CreateInstance(Type.GetTypeFromCLSID(typeof(RaEnumCo).GUID)));
            IRaColecao col;
            if (en.EnumAudioEndpoints(0, 1, out col) != 0 || col == null) return r.ToArray();
            uint n; col.GetCount(out n);
            for (uint i = 0; i < n; i++) {
                IRaDevice d; if (col.Item(i, out d) != 0 || d == null) continue;
                string id; d.GetId(out id);
                r.Add(id + "|" + NomeDo(d));
            }
        } catch { }
        return r.ToArray();
    }
    public static string Padrao() {
        try {
            IRaEnum en = (IRaEnum)(Activator.CreateInstance(Type.GetTypeFromCLSID(typeof(RaEnumCo).GUID)));
            IRaDevice d; string id;
            if (en.GetDefaultAudioEndpoint(0, 0, out d) == 0 && d != null) { d.GetId(out id); return id; }
        } catch { }
        return "";
    }
}

public class RaMotor {
    [DllImport("ole32.dll")] static extern void CoTaskMemFree(IntPtr p);
    [DllImport("user32.dll")] static extern bool DestroyIcon(IntPtr h);

    // canais (bits do dwChannelMask)
    const int FL = 0x1, FR = 0x2, FC = 0x4, LFE = 0x8, BL = 0x10, BR = 0x20, FLC = 0x40, FRC = 0x80, BC = 0x100, SL = 0x200, SR = 0x400;
    const string REG = @"Software\OLGA\Playback\Retorno";   // separado do alternador RetornoAudio

    // ---- publico (interface) ----
    public volatile bool Ligado;
    public volatile bool Parar;
    public volatile string Destino = "";    // id da saida do retorno escolhida no menu
    public volatile bool PreferirFone = true; // havendo uma saida de fone (fone/headphone/headset/2nd output), usa ela
    public volatile string Modo = "mix";    // mix | frente | surround | c<bit>
    public volatile float Volume = 0.7f;
    public volatile string Status = "desligado";
    public volatile bool Erro;
    public string OrigemNome = "", DestinoNome = "";
    public volatile string AjusteVolume = "";   // aviso: o retorno mexeu no volume/mudo da saida dele
    public int[] CanaisBits = new int[0];
    public string[] CanaisNomes = new string[0];
    public volatile float Nivel;           // pico da saida (0..1)
    NotifyIcon tray;
    System.Windows.Forms.Timer tmr;
    IntPtr hIcone = IntPtr.Zero;
    string chaveIcone = null;

    // ---- audio (thread propria) ----
    IRaCliente capC, rndC; IRaCaptura cap; IRaRender rnd;
    string srcId = "", dstAberto = "", destinoVisto = null;
    int nCh, taxa, bits; bool flutuante; int alinh;
    uint rndFrames;
    float[] gL = new float[0], gR = new float[0];
    string modoAplicado = null;
    float[] anel; int anelIni, anelQtd;    // estereo intercalado, em quadros
    bool preBuffer = true;
    DateTime ultimoPadrao = DateTime.MinValue;
    float picoJanela;

    public RaMotor(NotifyIcon t) {
        tray = t;
        Carregar();
        tmr = new System.Windows.Forms.Timer();
        tmr.Interval = 120;
        tmr.Tick += delegate { AtualizarIcone(); };
        tmr.Start();
        Thread th = new Thread(Rodar);
        th.IsBackground = true;
        th.SetApartmentState(ApartmentState.MTA);
        th.Start();
    }

    // ---------- configuracao ----------
    void Carregar() {
        try {
            RegistryKey k = Registry.CurrentUser.OpenSubKey(REG);
            if (k != null) {
                Destino = (string)k.GetValue("Destino", "");
                Modo = (string)k.GetValue("Modo", "mix");
                float v; if (float.TryParse((string)k.GetValue("Volume", "70"), out v)) Volume = Math.Max(0, Math.Min(100, v)) / 100f;
                // (no Playback o retorno sempre comeca desligado)
                PreferirFone = (string)k.GetValue("PreferirFone", "1") == "1";
                k.Close();
            }
        } catch { }
    }
    public void Salvar() {
        try {
            RegistryKey k = Registry.CurrentUser.CreateSubKey(REG);
            k.SetValue("Destino", Destino ?? "");
            k.SetValue("Modo", Modo ?? "mix");
            k.SetValue("Volume", ((int)Math.Round(Volume * 100)).ToString());
            k.SetValue("Ligado", Ligado ? "1" : "0");
            k.SetValue("PreferirFone", PreferirFone ? "1" : "0");
            k.Close();
        } catch { }
    }
    public void Alternar() { Ligado = !Ligado; Salvar(); AtualizarIcone(); }
    public void DefinirModo(string m) { Modo = m; Salvar(); }
    public void DefinirVolume(int pct) { Volume = pct / 100f; Salvar(); }
    public void DefinirDestino(string id) { Destino = id; Salvar(); }
    public void DefinirPreferirFone(bool sim) { PreferirFone = sim; Salvar(); }

    // fone: o Realtek com "frente e tras em fluxos separados" cria a "Realtek HD Audio 2nd output" (entrada frontal)
    static bool EhFone(string nomeMinusculo) {
        return nomeMinusculo.Contains("fone") || nomeMinusculo.Contains("headphone") || nomeMinusculo.Contains("headset") || nomeMinusculo.Contains("2nd output");
    }
    // saida que o retorno deve usar agora: o fone, se houver e a opcao estiver ligada; senao a escolhida no menu
    string AlvoAgora(string padrao) {
        if (PreferirFone) {
            foreach (string s in RaDisp.Listar()) {
                int i = s.IndexOf('|'); string id = s.Substring(0, i);
                if (id != padrao && EhFone(s.Substring(i + 1).ToLower())) return id;
            }
        }
        return Destino ?? "";
    }
    public void Encerrar() { Parar = true; tmr.Stop(); Salvar(); if (hIcone != IntPtr.Zero) DestroyIcon(hIcone); }

    // escolhe sozinho uma saida para o retorno: fone/alto-falante do PC, nunca HDMI/monitor
    public void EscolherDestinoSeVazio() {
        if (!string.IsNullOrEmpty(Destino)) return;
        string padrao = RaDisp.Padrao();
        string melhor = "", reserva = "";
        foreach (string s in RaDisp.Listar()) {
            int i = s.IndexOf('|'); string id = s.Substring(0, i), nome = s.Substring(i + 1).ToLower();
            if (id == padrao) continue;
            if (nome.Contains("hdmi") || nome.Contains("display") || nome.Contains("nvidia") || nome.Contains("amd high") || nome.Contains("intel(r) display")) continue;
            if (EhFone(nome)) { melhor = id; break; }
            if (reserva == "") reserva = id;
        }
        string esc = melhor != "" ? melhor : reserva;
        if (esc != "") { Destino = esc; Salvar(); }
    }

    // ---------- motor ----------
    void SetStatus(string s, bool erro) { Status = s; Erro = erro; }

    void Fechar() {
        try { if (capC != null) capC.Stop(); } catch { }
        try { if (rndC != null) rndC.Stop(); } catch { }
        foreach (object o in new object[] { cap, rnd, capC, rndC })
            try { if (o != null) Marshal.ReleaseComObject(o); } catch { }
        cap = null; rnd = null; capC = null; rndC = null;
        srcId = ""; dstAberto = "";
        anelQtd = 0; anelIni = 0; preBuffer = true; Nivel = 0;
    }

    static int Hr(int hr) { return hr; }

    bool Abrir() {
        IRaEnum en = (IRaEnum)(Activator.CreateInstance(Type.GetTypeFromCLSID(typeof(RaEnumCo).GUID)));
        IRaDevice src, dst;
        if (en.GetDefaultAudioEndpoint(0, 0, out src) != 0 || src == null) { SetStatus("sem saida de audio padrao", true); return false; }
        string sid; src.GetId(out sid);
        OrigemNome = RaDisp.NomeDo(src);
        string alvo = AlvoAgora(sid);
        destinoVisto = Destino;
        if (string.IsNullOrEmpty(alvo)) { SetStatus("escolha a saida do retorno no menu", true); return false; }
        if (alvo == sid) { SetStatus("a saida do retorno e a mesma que vai para a sala: escolha outra", true); return false; }
        int st = 0;
        if (en.GetDevice(alvo, out dst) != 0 || dst == null || dst.GetState(out st) != 0 || st != 1) { SetStatus("a saida do retorno nao esta disponivel", true); return false; }
        DestinoNome = RaDisp.NomeDo(dst);
        AjusteVolume = AcordarSaida(dst);

        // captura de retorno da saida padrao, no formato do proprio Windows
        object o;
        Guid gCli = typeof(IRaCliente).GUID;
        if (src.Activate(ref gCli, 23, IntPtr.Zero, out o) != 0) { SetStatus("nao abriu a saida padrao", true); return false; }
        capC = (IRaCliente)o;
        IntPtr fmt;
        if (capC.GetMixFormat(out fmt) != 0) { Fechar(); SetStatus("formato da saida padrao ilegivel", true); return false; }
        int hr = capC.Initialize(0, 0x00020000, 1000000, 0, fmt, IntPtr.Zero);   // LOOPBACK, 100 ms
        LerFormato(fmt);
        CoTaskMemFree(fmt);
        if (hr != 0) {
            Fechar();
            if ((uint)hr == 0x8889000A) SetStatus("o player usa o som em modo exclusivo: nao da para copiar", true);
            else SetStatus("captura recusada (0x" + hr.ToString("X8") + ")", true);
            return false;
        }
        Guid gCap = typeof(IRaCaptura).GUID;
        if (capC.GetService(ref gCap, out o) != 0) { Fechar(); SetStatus("captura sem servico", true); return false; }
        cap = (IRaCaptura)o;

        // saida do retorno: estereo float na taxa da origem (o Windows converte se precisar)
        if (dst.Activate(ref gCli, 23, IntPtr.Zero, out o) != 0) { Fechar(); SetStatus("nao abriu a saida do retorno", true); return false; }
        rndC = (IRaCliente)o;
        IntPtr wf = Marshal.AllocCoTaskMem(18);
        try {
            Marshal.WriteInt16(wf, 0, 3);              // WAVE_FORMAT_IEEE_FLOAT
            Marshal.WriteInt16(wf, 2, 2);
            Marshal.WriteInt32(wf, 4, taxa);
            Marshal.WriteInt32(wf, 8, taxa * 8);
            Marshal.WriteInt16(wf, 12, 8);
            Marshal.WriteInt16(wf, 14, 32);
            Marshal.WriteInt16(wf, 16, 0);
            hr = rndC.Initialize(0, 0x80000000 | 0x08000000, 1000000, 0, wf, IntPtr.Zero);   // AUTOCONVERTPCM + SRC_DEFAULT_QUALITY
        } finally { Marshal.FreeCoTaskMem(wf); }
        if (hr != 0) {
            Fechar();
            if ((uint)hr == 0x8889000A) SetStatus("a saida do retorno esta em uso exclusivo", true);
            else SetStatus("saida do retorno recusou o formato (0x" + hr.ToString("X8") + ")", true);
            return false;
        }
        rndC.GetBufferSize(out rndFrames);
        Guid gRnd = typeof(IRaRender).GUID;
        if (rndC.GetService(ref gRnd, out o) != 0) { Fechar(); SetStatus("saida do retorno sem servico", true); return false; }
        rnd = (IRaRender)o;

        anel = new float[taxa * 2];   // 1 s estereo
        anelIni = 0; anelQtd = 0; preBuffer = true;
        modoAplicado = null;
        if (capC.Start() != 0 || rndC.Start() != 0) { Fechar(); SetStatus("nao iniciou", true); return false; }
        srcId = sid; dstAberto = alvo;
        SetStatus("ligado", false);
        return true;
    }

    // a saida do retorno nao e a padrao, entao ninguem mexe no volume dela: se estiver muda ou quase zero
    // (ex.: 0% esquecido), o retorno "funciona" sem som. Ao ligar, tira o mudo e sobe para 50%.
    static string AcordarSaida(IRaDevice d) {
        try {
            object o; Guid g = typeof(IRaVolume).GUID;
            if (d.Activate(ref g, 23, IntPtr.Zero, out o) != 0) return "";
            IRaVolume v = (IRaVolume)o;
            Guid ctx = Guid.Empty;
            float s; bool m;
            v.GetMasterVolumeLevelScalar(out s); v.GetMute(out m);
            string r = "";
            if (m) { v.SetMute(false, ref ctx); r = "tirei o mudo do Windows nesta saida"; }
            if (s < 0.05f) { v.SetMasterVolumeLevelScalar(0.5f, ref ctx); r = (r == "" ? "" : r + "; ") + "volume do Windows nesta saida estava em " + Math.Round(s * 100) + "%, subi para 50%"; }
            Marshal.ReleaseComObject(v);
            return r;
        } catch { return ""; }
    }

    void LerFormato(IntPtr f) {
        int tag = (ushort)Marshal.ReadInt16(f, 0);
        nCh = Marshal.ReadInt16(f, 2);
        taxa = Marshal.ReadInt32(f, 4);
        alinh = Marshal.ReadInt16(f, 12);
        bits = Marshal.ReadInt16(f, 14);
        int mascara = 0;
        flutuante = tag == 3;
        if (tag == 0xFFFE) {
            mascara = Marshal.ReadInt32(f, 20);
            byte[] g = new byte[16]; Marshal.Copy(f + 24, g, 0, 16);
            flutuante = new Guid(g) == new Guid("00000003-0000-0010-8000-00aa00389b71");
        }
        if (mascara == 0) mascara = nCh == 1 ? FC : nCh == 2 ? 0x3 : nCh == 4 ? 0x33 : nCh == 6 ? 0x3F : nCh == 8 ? 0x63F : 0;
        // um bit por canal, na ordem crescente
        int[] b = new int[nCh];
        int bit = 1, i = 0;
        while (i < nCh && bit != 0) { if ((mascara & bit) != 0) b[i++] = bit; bit <<= 1; }
        bool temLado = (mascara & (SL | SR)) != 0;
        string[] nm = new string[nCh];
        for (int c = 0; c < nCh; c++) nm[c] = NomeBit(b[c], temLado, c);
        CanaisBits = b; CanaisNomes = nm;
    }

    static string NomeBit(int b, bool temLado, int c) {
        switch (b) {
            case FL: return "L"; case FR: return "R"; case FC: return "C"; case LFE: return "LFE";
            case SL: return "Ls"; case SR: return "Rs";
            case BL: return temLado ? "Lrs" : "Ls"; case BR: return temLado ? "Rrs" : "Rs";
            case FLC: return "Lc"; case FRC: return "Rc"; case BC: return "Cs";
        }
        return "Canal " + (c + 1);
    }

    void MontarMatriz() {
        string m = Modo ?? "mix";
        gL = new float[nCh]; gR = new float[nCh];
        const float K = 0.7071f;
        for (int c = 0; c < nCh; c++) {
            int b = CanaisBits[c];
            bool esq = b == FL || b == FLC || b == BL || b == SL, dir = b == FR || b == FRC || b == BR || b == SR;
            bool surr = b == BL || b == BR || b == SL || b == SR || b == BC;
            if (m == "mix") {
                if (b == FL || b == FR) { gL[c] = esq ? 1 : 0; gR[c] = dir ? 1 : 0; }
                else if (b == FC) { gL[c] = K; gR[c] = K; }
                else if (b == LFE) { gL[c] = 0.5f; gR[c] = 0.5f; }
                else if (b == BC) { gL[c] = 0.5f; gR[c] = 0.5f; }
                else if (esq) { gL[c] = K; }
                else if (dir) { gR[c] = K; }
                else if (b == 0) { gL[c] = 0.5f; gR[c] = 0.5f; }
            } else if (m == "frente") {
                if (b == FL) gL[c] = 1; else if (b == FR) gR[c] = 1;
            } else if (m == "surround") {
                if (surr && esq) gL[c] = 1; else if (surr && dir) gR[c] = 1; else if (b == BC) { gL[c] = K; gR[c] = K; }
            } else if (m.StartsWith("c")) {
                int alvo; if (int.TryParse(m.Substring(1), out alvo) && b == alvo) { gL[c] = 1; gR[c] = 1; }
            }
        }
        modoAplicado = m;
    }

    void Rodar() {
        while (!Parar) {
            try {
                if (!Ligado) {
                    if (capC != null) Fechar();
                    SetStatus("desligado", false);
                    Thread.Sleep(150); continue;
                }
                if (capC == null) {
                    if (!Abrir()) { Thread.Sleep(1500); continue; }
                }
                // saida padrao trocou (AlternarAudio), fone apareceu/sumiu ou destino trocado no menu: reabre
                if ((DateTime.Now - ultimoPadrao).TotalMilliseconds > 1000) {
                    ultimoPadrao = DateTime.Now;
                    string pd = RaDisp.Padrao();
                    // fone plugado/desplugado (saida aparece/some) tambem reabre
                    if (pd != srcId || AlvoAgora(pd) != dstAberto) { Fechar(); continue; }
                }
                if (Destino != destinoVisto) { Fechar(); continue; }
                if (modoAplicado != Modo) MontarMatriz();
                if (!Ciclo()) { Fechar(); SetStatus("reconectando", true); Thread.Sleep(800); continue; }
                Thread.Sleep(4);
            } catch (Exception ex) {
                Fechar();
                SetStatus("falha: " + ex.Message, true);
                Thread.Sleep(1000);
            }
        }
        Fechar();
    }

    float[] tmpF = new float[0]; short[] tmpS = new short[0]; int[] tmpI = new int[0]; byte[] tmpB = new byte[0];

    bool Ciclo() {
        uint n;
        if (cap.GetNextPacketSize(out n) < 0) return false;
        while (n > 0) {
            IntPtr data; uint frames, flags; ulong a, b;
            if (cap.GetBuffer(out data, out frames, out flags, out a, out b) < 0) return false;
            Acrescentar(data, (int)frames, (flags & 2) != 0);
            cap.ReleaseBuffer(frames);
            if (cap.GetNextPacketSize(out n) < 0) return false;
        }

        uint pad;
        if (rndC.GetCurrentPadding(out pad) < 0) return false;
        int livre = (int)rndFrames - (int)pad;
        // relogios diferentes (HDMI x fone): se a fila cresce, corta para nao acumular atraso
        if (anelQtd > taxa * 12 / 100) { int tirar = anelQtd - taxa * 4 / 100; anelIni = (anelIni + tirar) % (anel.Length / 2); anelQtd -= tirar; }
        if (preBuffer) { if (anelQtd >= taxa * 3 / 100) preBuffer = false; else return true; }
        int k = Math.Min(livre, anelQtd);
        if (k > 0) {
            IntPtr p;
            if (rnd.GetBuffer((uint)k, out p) < 0) return false;
            int cap1 = anel.Length / 2;
            int prim = Math.Min(k, cap1 - anelIni);
            Marshal.Copy(anel, anelIni * 2, p, prim * 2);
            if (k > prim) Marshal.Copy(anel, 0, p + prim * 8, (k - prim) * 2);
            rnd.ReleaseBuffer((uint)k, 0);
            anelIni = (anelIni + k) % cap1; anelQtd -= k;
        }
        if (anelQtd == 0 && pad == 0) preBuffer = true;   // faltou som: junta um pouco antes de voltar
        return true;
    }

    void Acrescentar(IntPtr data, int frames, bool silencio) {
        if (frames <= 0) return;
        int amostras = frames * nCh;
        float[] s;
        if (silencio || data == IntPtr.Zero) {
            if (tmpF.Length < amostras) tmpF = new float[amostras];
            Array.Clear(tmpF, 0, amostras);
            s = tmpF;
        } else if (flutuante && bits == 32) {
            if (tmpF.Length < amostras) tmpF = new float[amostras];
            Marshal.Copy(data, tmpF, 0, amostras); s = tmpF;
        } else if (bits == 16) {
            if (tmpS.Length < amostras) tmpS = new short[amostras];
            if (tmpF.Length < amostras) tmpF = new float[amostras];
            Marshal.Copy(data, tmpS, 0, amostras);
            for (int i = 0; i < amostras; i++) tmpF[i] = tmpS[i] / 32768f;
            s = tmpF;
        } else if (bits == 32) {
            if (tmpI.Length < amostras) tmpI = new int[amostras];
            if (tmpF.Length < amostras) tmpF = new float[amostras];
            Marshal.Copy(data, tmpI, 0, amostras);
            for (int i = 0; i < amostras; i++) tmpF[i] = tmpI[i] / 2147483648f;
            s = tmpF;
        } else if (bits == 24) {
            int nb = frames * alinh;
            if (tmpB.Length < nb) tmpB = new byte[nb];
            if (tmpF.Length < amostras) tmpF = new float[amostras];
            Marshal.Copy(data, tmpB, 0, nb);
            for (int i = 0; i < amostras; i++) { int o = i * 3; tmpF[i] = ((tmpB[o] << 8 | tmpB[o + 1] << 16 | tmpB[o + 2] << 24) >> 8) / 8388608f; }
            s = tmpF;
        } else return;

        int cap1 = anel.Length / 2;
        float vol = Volume, pk = picoJanela;
        for (int f = 0; f < frames; f++) {
            float l = 0, r = 0; int bs = f * nCh;
            for (int c = 0; c < nCh; c++) { float x = s[bs + c]; l += x * gL[c]; r += x * gR[c]; }
            l *= vol; r *= vol;
            if (l > 1) l = 1; else if (l < -1) l = -1;
            if (r > 1) r = 1; else if (r < -1) r = -1;
            float al = l < 0 ? -l : l, ar = r < 0 ? -r : r;
            if (al > pk) pk = al; if (ar > pk) pk = ar;
            if (anelQtd >= cap1) { anelIni = (anelIni + 1) % cap1; anelQtd--; }   // cheio: perde o mais velho
            int pos = (anelIni + anelQtd) % cap1;
            anel[pos * 2] = l; anel[pos * 2 + 1] = r;
            anelQtd++;
        }
        picoJanela = pk;
    }

    // ---------- icone ----------
    public string Dica() {
        string t;
        if (!Ligado) t = "Retorno de audio: desligado";
        else if (Erro) t = "Retorno de audio: " + Status;
        else t = "Retorno: " + OrigemNome + " > " + DestinoNome;
        if (t.Length > 63) t = t.Substring(0, 60) + "...";
        return t;
    }

    void AtualizarIcone() {
        float pk = picoJanela; picoJanela = 0;
        Nivel = Math.Max(pk, Nivel * 0.6f);
        if (tray == null) return;   // Playback: sem icone de bandeja
        int s = SystemInformation.SmallIconSize.Width; if (s < 16) s = 16;
        int nivelPx = 0;
        if (Ligado && !Erro && Nivel > 0.0001f) {
            double db = 20 * Math.Log10(Nivel); double f = (db + 48) / 48; if (f < 0) f = 0; if (f > 1) f = 1;
            nivelPx = (int)Math.Round(f * (s - 4));
        }
        string chave = (Ligado ? "1" : "0") + (Erro ? "e" : "") + nivelPx + "/" + s;
        try { tray.Text = Dica(); } catch { }
        if (chave == chaveIcone) return;
        chaveIcone = chave;
        Color cor = !Ligado ? Color.FromArgb(150, 150, 150) : Erro ? Color.FromArgb(235, 45, 45) : Color.FromArgb(255, 140, 0);
        using (Bitmap bmp = new Bitmap(s, s)) {
            using (Graphics g = Graphics.FromImage(bmp)) {
                g.SmoothingMode = SmoothingMode.AntiAlias;
                g.Clear(Color.Transparent);
                float w = s - 4;   // area do fone (deixa 3 px a direita para o nivel)
                using (Pen p = new Pen(cor, Math.Max(2f, s / 9f)))
                    g.DrawArc(p, 1.5f, 2f, w - 2f, w - 1f, 180, 180);
                float cw = Math.Max(3f, s / 4.5f), ch = s * 0.42f, y = s - ch - 1;
                using (SolidBrush b = new SolidBrush(cor)) {
                    g.FillRectangle(b, 1f, y, cw, ch);
                    g.FillRectangle(b, w - cw, y, cw, ch);
                }
                if (nivelPx > 0) {
                    g.SmoothingMode = SmoothingMode.None;
                    using (SolidBrush b = new SolidBrush(Color.FromArgb(40, 200, 80))) g.FillRectangle(b, s - 3, s - 2 - nivelPx, 3, nivelPx);
                }
            }
            IntPtr h = bmp.GetHicon();
            tray.Icon = Icon.FromHandle(h);
            if (hIcone != IntPtr.Zero) DestroyIcon(hIcone);
            hIcone = h;
        }
    }
}
}

namespace OlgaPlaybackAudio.Sessao {
    using System;
    using System.Collections.Generic;
    using System.Runtime.InteropServices;

[Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ISessEnumDisp {
    int EnumAudioEndpoints(int flow, int mask, out ISessColecao col);
    int GetDefaultAudioEndpoint(int flow, int role, out ISessDisp d);
}
[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")] class SessEnumDispCo { }
[Guid("0BD7A1BE-7A1A-44DB-8397-CC5392387B5E"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ISessColecao { int GetCount(out uint n); int Item(uint i, out ISessDisp d); }
[Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ISessDisp {
    int Activate(ref Guid iid, int ctx, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o);
    int OpenPropertyStore(int a, out IntPtr ps);
    int GetId([MarshalAs(UnmanagedType.LPWStr)] out string id);
}
[Guid("77AA99A0-1BD6-484F-8BC7-2C654C9A9B6F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ISessGerente2 {
    int GetAudioSessionControl(); int GetSimpleAudioVolume();
    int GetSessionEnumerator(out ISessEnum e);
}
[Guid("E2F5BB11-0570-40CA-ACDD-3AA01277DEE8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ISessEnum { int GetCount(out int n); int GetSession(int i, out ISessCtl2 s); }
[Guid("bfb7ff88-7239-4fc9-8fa2-07c950be9c6d"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ISessCtl2 {
    int GetState(); int GetDisplayName(); int SetDisplayName(); int GetIconPath(); int SetIconPath();
    int GetGroupingParam(); int SetGroupingParam(); int RegisterAudioSessionNotification(); int UnregisterAudioSessionNotification();
    int GetSessionIdentifier(); int GetSessionInstanceIdentifier(); int GetProcessId();
    [PreserveSig] int IsSystemSoundsSession();
}
[Guid("87CE5498-68D6-44E5-9215-6DA47EF883D8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ISessVolume {
    int SetMasterVolume(float v, ref Guid ctx); int GetMasterVolume(out float v);
    int SetMute([MarshalAs(UnmanagedType.Bool)] bool m, ref Guid ctx); int GetMute([MarshalAs(UnmanagedType.Bool)] out bool m);
}

public static class OlgaSessao {
    [DllImport("kernel32.dll")] static extern uint SetThreadExecutionState(uint f);
    [DllImport("user32.dll")] static extern bool SystemParametersInfo(uint a, uint p, ref int v, uint w);
    [DllImport("user32.dll")] static extern bool SystemParametersInfo(uint a, uint p, IntPtr v, uint w);
    [DllImport("user32.dll")] public static extern bool DestroyIcon(IntPtr h);
    [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
    [DllImport("ntdll.dll")] static extern int NtQueryWnfStateData(ref ulong nome, IntPtr tipo, IntPtr escopo, out uint carimbo, byte[] buf, ref uint tam);
    [DllImport("ntdll.dll")] static extern int NtUpdateWnfStateData(ref ulong nome, byte[] buf, uint tam, IntPtr tipo, IntPtr escopo, uint carimbo, uint conferir);

    // ---- suspensao / monitor ----
    public static void ManterAcordado(bool sim) {
        // ES_CONTINUOUS | ES_SYSTEM_REQUIRED | ES_DISPLAY_REQUIRED ; so ES_CONTINUOUS devolve
        SetThreadExecutionState(sim ? 0x80000003u : 0x80000000u);
    }

    // ---- protecao de tela (sem SPIF_UPDATEINIFILE: nao fica gravado) ----
    public static int ProtecaoAtiva() { int v = 0; SystemParametersInfo(0x10, 0, ref v, 0); return v; }
    public static void DefinirProtecao(int ativa) { SystemParametersInfo(0x11, (uint)ativa, IntPtr.Zero, 0x2); }   // SPIF_SENDCHANGE

    // ---- Nao perturbe / Assistente de foco (WNF_SHEL_QUIETHOURS_ACTIVE_PROFILE_CHANGED) ----
    // 0 = desligado, 1 = so prioridade, 2 = so alarmes ; -1 = nao consegui ler
    const ulong WNF_FOCO = 0x0D83063EA3BF1C75UL;
    public static int LerFoco() {
        try {
            ulong n = WNF_FOCO; uint c; byte[] b = new byte[4]; uint t = 4;
            int r = NtQueryWnfStateData(ref n, IntPtr.Zero, IntPtr.Zero, out c, b, ref t);
            if (r != 0) return -1;
            return t >= 4 ? BitConverter.ToInt32(b, 0) : 0;
        } catch { return -1; }
    }
    public static bool DefinirFoco(int v) {
        try {
            ulong n = WNF_FOCO; byte[] b = BitConverter.GetBytes(v);
            return NtUpdateWnfStateData(ref n, b, 4, IntPtr.Zero, IntPtr.Zero, 0, 0) == 0;
        } catch { return false; }
    }

    // ---- "Sons do sistema" (bip do volume, avisos, notificacoes): mudo so nessa sessao do mixer ----
    // lista = "idDispositivo|mudoAntes;..." para devolver depois
    public static string SilenciarSistema(string lista) {
        var antes = new Dictionary<string, string>();
        foreach (var it in (lista ?? "").Split(new[] { ';' }, StringSplitOptions.RemoveEmptyEntries)) {
            int k = it.LastIndexOf('|'); if (k > 0) antes[it.Substring(0, k)] = it.Substring(k + 1);
        }
        try {
            foreach (var par in SessoesSistema()) {
                bool mudo; par.Value.GetMute(out mudo);
                if (!antes.ContainsKey(par.Key)) antes[par.Key] = mudo ? "1" : "0";
                if (!mudo) { Guid g = Guid.Empty; par.Value.SetMute(true, ref g); }
            }
        } catch { }
        var sb = new System.Text.StringBuilder();
        foreach (var kv in antes) sb.Append(kv.Key).Append('|').Append(kv.Value).Append(';');
        return sb.ToString();
    }
    public static void RestaurarSistema(string lista) {
        var antes = new Dictionary<string, bool>();
        foreach (var it in (lista ?? "").Split(new[] { ';' }, StringSplitOptions.RemoveEmptyEntries)) {
            int k = it.LastIndexOf('|'); if (k > 0) antes[it.Substring(0, k)] = it.Substring(k + 1) == "1";
        }
        try {
            foreach (var par in SessoesSistema()) {
                bool mudo;
                if (antes.TryGetValue(par.Key, out mudo)) { Guid g = Guid.Empty; par.Value.SetMute(mudo, ref g); }
            }
        } catch { }
    }
    public static bool SistemaMudo() {
        try { foreach (var par in SessoesSistema()) { bool m; par.Value.GetMute(out m); if (!m) return false; } } catch { }
        return true;
    }
    // sessao "Sons do sistema" de cada saida de audio ativa
    static List<KeyValuePair<string, ISessVolume>> SessoesSistema() {
        var res = new List<KeyValuePair<string, ISessVolume>>();
        var en = (ISessEnumDisp)(Activator.CreateInstance(Type.GetTypeFromCLSID(typeof(SessEnumDispCo).GUID)));
        ISessColecao col;
        if (en.EnumAudioEndpoints(0, 1, out col) != 0 || col == null) return res;
        uint n; col.GetCount(out n);
        for (uint i = 0; i < n; i++) {
            ISessDisp d; if (col.Item(i, out d) != 0 || d == null) continue;
            string id; d.GetId(out id);
            Guid iid = typeof(ISessGerente2).GUID; object o;
            if (d.Activate(ref iid, 23, IntPtr.Zero, out o) != 0 || o == null) continue;
            ISessEnum se; if (((ISessGerente2)o).GetSessionEnumerator(out se) != 0 || se == null) continue;
            int c; se.GetCount(out c);
            for (int j = 0; j < c; j++) {
                ISessCtl2 ctl; if (se.GetSession(j, out ctl) != 0 || ctl == null) continue;
                if (ctl.IsSystemSoundsSession() == 0) res.Add(new KeyValuePair<string, ISessVolume>(id, (ISessVolume)ctl));
            }
        }
        return res;
    }

    // ---- DCP-o-matic Player em tela cheia: janela visivel, sem titulo, do tamanho de um monitor ----
    public struct RECT { public int L, T, R, B; }
    delegate bool EnumProc(IntPtr h, IntPtr l);
    delegate bool MonProc(IntPtr hMon, IntPtr hdc, ref RECT r, IntPtr l);
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    struct MONITORINFOEX { public int cbSize; public RECT rcMonitor; public RECT rcWork; public uint dwFlags;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string szDevice; }
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc p, IntPtr l);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] static extern int GetWindowTextLength(IntPtr h);
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out RECT r);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] static extern bool EnumDisplayMonitors(IntPtr hdc, IntPtr clip, MonProc p, IntPtr l);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern bool GetMonitorInfo(IntPtr h, ref MONITORINFOEX mi);

    public static void DpiAware() { SetProcessDPIAware(); }

    static List<RECT> Monitores() {
        var res = new List<RECT>();
        EnumDisplayMonitors(IntPtr.Zero, IntPtr.Zero, delegate (IntPtr h, IntPtr dc, ref RECT rr, IntPtr l) {
            var mi = new MONITORINFOEX(); mi.cbSize = Marshal.SizeOf(mi);
            if (GetMonitorInfo(h, ref mi)) res.Add(mi.rcMonitor);
            return true;
        }, IntPtr.Zero);
        return res;
    }

    public static bool PlayerTelaCheia(int[] pids) {
        if (pids == null || pids.Length == 0) return false;
        var mons = Monitores();
        bool achou = false;
        // qualquer janela visivel do player com o retangulo exato de um monitor (o DCP-o-matic Player
        // em tela cheia nao tem titulo; o PotPlayer tem o nome do arquivo)
        EnumWindows(delegate (IntPtr h, IntPtr l) {
            if (!IsWindowVisible(h)) return true;
            uint pid; GetWindowThreadProcessId(h, out pid);
            if (Array.IndexOf(pids, (int)pid) < 0) return true;
            RECT r; GetWindowRect(h, out r);
            foreach (var m in mons) if (r.L == m.L && r.T == m.T && r.R == m.R && r.B == m.B) { achou = true; return false; }
            return true;
        }, IntPtr.Zero);
        return achou;
    }
}
}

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
                if (en == null) en = (IVmEnum)(Activator.CreateInstance(Type.GetTypeFromCLSID(typeof(VmEnumCo).GUID)));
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