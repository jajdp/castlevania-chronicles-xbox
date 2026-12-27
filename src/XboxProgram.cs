using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Text;
using RecompOne.Runtime;
using RecompOne.Runtime.Config;
using RecompOne.Runtime.Memory;
using GameRuntime = RecompOne.Runtime.Runtime;

namespace Chronicles.Xbox;

// The way in to Castlevania Chronicles on the Xbox (UWP and NativeAOT), in place of the project's Program.cs.
// SDL2 owns the CoreApplication: Main hands it control with SDL_WinRTRunApp, and the game runs inside SdlMain, on the
// CoreWindow's thread, as Program.cs does on the main one. Whatever the runtime writes with relative paths
// (settings.json, interface.ini, carda.sav, cardb.sav) goes to LocalState, which becomes the current directory. The disc
// goes in LocalState\disc\chronicles.cue.
internal static unsafe class XboxProgram
{
    private const string Title = "Castlevania Chronicles";
    private const string CueName = "chronicles.cue";
    private const int SdlWinRtPathLocalFolder = 1;

    private static int _exitCode;

    [DllImport("SDL2", CallingConvention = CallingConvention.Cdecl)]
    private static extern int SDL_WinRTRunApp(delegate* unmanaged[Cdecl]<int, byte**, int> mainFunction,
        void* reserved);

    [DllImport("SDL2", CallingConvention = CallingConvention.Cdecl)]
    private static extern byte* SDL_WinRTGetFSPathUTF8(int pathType);

    [DllImport("SDL2", CallingConvention = CallingConvention.Cdecl)]
    private static extern int SDL_SetHint(byte* name, byte* value);

    private static int Main(string[] args)
    {
#if XBOX_UWP
        // On the Xbox, B is “back”: without this, SDL lets the system close the app.
        SetHint("SDL_WINRT_HANDLE_BACK_BUTTON", "1");
        return SDL_WinRTRunApp(&SdlMain, null);
#else
        // For trying it on the PC: the same code without WinRT. LocalState is the local\ folder next to the .exe.
        return Run(Path.Combine(AppContext.BaseDirectory, "local"), args.Length > 0 ? Path.GetFullPath(args[0]) : null);
#endif
    }

    [UnmanagedCallersOnly(CallConvs = [typeof(CallConvCdecl)])]
    private static int SdlMain(int argc, byte** argv)
    {
        var local = Marshal.PtrToStringUTF8((nint)SDL_WinRTGetFSPathUTF8(SdlWinRtPathLocalFolder));
        return Run(string.IsNullOrEmpty(local) ? AppContext.BaseDirectory : local, null);
    }

    private static int Run(string local, string? cueArgument)
    {
        Directory.CreateDirectory(local);
        Directory.SetCurrentDirectory(local);

        var log = new StreamWriter(
            new FileStream(Path.Combine(local, "run.log"), FileMode.Create, FileAccess.Write, FileShare.ReadWrite),
            new UTF8Encoding(false)) { AutoFlush = true };
        Console.SetOut(log);
        Console.SetError(log);
        Console.WriteLine($"[Xbox] {Title} {DateTime.Now:yyyy-MM-dd HH:mm:ss}");
        Console.WriteLine($"[Xbox] LocalState: {local}");
        SetEnvironment(local);

        try
        {
            var cue = cueArgument ?? PrepareDisc(Path.Combine(local, "disc"));
            Console.WriteLine($"[Xbox] disc: {cue}");

            ConfigManager.Load();
            GameRuntime.Defaults(view =>
            {
                view.Language = "en";
#if XBOX_UWP
                // The menu bar opens with F1 and needs a mouse: on the console it is no use.
                view.HideTopBar = true;
                // Without an interface.ini, which is always the case on the console, vertical sync falls back to off and
                // the picture tears (run.log says «[Host] swap interval: 0»). So it starts turned on; if an interface.ini
                // says otherwise, that one wins.
                if (!view.Values.ContainsKey("VSync")) view.VSync = true;
#endif
            });
            ConfigManager.Game.CdPath = cue;
            ConfigManager.SaveGame();
            Widescreen.Initialize();
            GameRuntime.Run(() =>
            {
                var memory = new PSMemory();
                try
                {
                    Recompiled.Entry.Run(memory, cue, Title);
                }
                catch (HardResetSignal)
                {
                    throw;
                }
                catch (Exception error)
                {
                    _exitCode = 1;
                    Console.Error.WriteLine(error);
                }
            });
            Console.WriteLine($"[Xbox] exit {_exitCode}");
            return _exitCode;
        }
        catch (Exception error)
        {
            Console.Error.WriteLine($"[Xbox] fatal: {error}");
            return 1;
        }
    }

    // A UWP process gets no environment variables, so they are set here. The project's experimental widescreen
    // (Widescreen.cs, only in the first stage) is OFF: its edges show, and objects come in late. LocalState\entorno.txt adds or
    // changes variables, one NAME=value per line («#» is a comment): CHRONICLES_WIDESCREEN=1 turns it on.
    private static void SetEnvironment(string local)
    {
        if (Environment.GetEnvironmentVariable("CHRONICLES_WIDESCREEN") == null)
            Environment.SetEnvironmentVariable("CHRONICLES_WIDESCREEN", "0");
        var file = Path.Combine(local, "entorno.txt");
        if (File.Exists(file))
            foreach (var raw in File.ReadAllLines(file))
            {
                var line = raw.Trim();
                var eq = line.IndexOf('=');
                if (line.Length == 0 || line.StartsWith('#') || eq <= 0) continue;
                Environment.SetEnvironmentVariable(line[..eq].Trim(), line[(eq + 1)..].Trim());
            }
        Console.WriteLine($"[Xbox] CHRONICLES_WIDESCREEN={Environment.GetEnvironmentVariable("CHRONICLES_WIDESCREEN")}");
    }

    // The Device Portal does not always take the whole .bin (528 MB): it is uploaded in parts, «<bin>.partNN», and joined here
    // the first time. The parts are deleted only if the sizes add up.
    private static string PrepareDisc(string discDir)
    {
        Directory.CreateDirectory(discDir);
        var cue = Path.Combine(discDir, CueName);
        if (!File.Exists(cue))
        {
            Console.Error.WriteLine($"[Xbox] missing {cue}");
            return cue;
        }

        foreach (var line in File.ReadAllLines(cue))
        {
            var text = line.Trim();
            if (!text.StartsWith("FILE ", StringComparison.OrdinalIgnoreCase)) continue;
            var open = text.IndexOf('"');
            var close = text.LastIndexOf('"');
            if (open < 0 || close <= open) continue;
            JoinParts(Path.Combine(discDir, text.Substring(open + 1, close - open - 1)));
        }

        return cue;
    }

    private static void JoinParts(string bin)
    {
        var parts = Directory.GetFiles(Path.GetDirectoryName(bin)!, Path.GetFileName(bin) + ".part*")
            .Order(StringComparer.Ordinal).ToArray();
        if (parts.Length == 0)
        {
            Console.WriteLine(File.Exists(bin)
                ? $"[Xbox] {Path.GetFileName(bin)}: {new FileInfo(bin).Length} bytes"
                : $"[Xbox] missing {bin}");
            return;
        }

        var expected = parts.Sum(p => new FileInfo(p).Length);
        var joining = bin + ".joining";
        using (var output = new FileStream(joining, FileMode.Create, FileAccess.Write))
        {
            foreach (var part in parts)
            {
                using var input = File.OpenRead(part);
                input.CopyTo(output, 1 << 20);
            }
        }

        var joined = new FileInfo(joining).Length;
        if (joined != expected)
        {
            Console.Error.WriteLine($"[Xbox] join of {Path.GetFileName(bin)} gave {joined} bytes, expected {expected}");
            return;
        }

        File.Move(joining, bin, true);
        foreach (var part in parts) File.Delete(part);
        Console.WriteLine($"[Xbox] {Path.GetFileName(bin)}: joined {parts.Length} parts, {joined} bytes");
    }

    private static void SetHint(string name, string value)
    {
        var n = Encoding.UTF8.GetBytes(name + "\0");
        var v = Encoding.UTF8.GetBytes(value + "\0");
        fixed (byte* pn = n, pv = v)
        {
            SDL_SetHint(pn, pv);
        }
    }
}
