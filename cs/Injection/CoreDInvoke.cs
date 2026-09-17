using System;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Diagnostics;

namespace Injection {
    public static class CoreDInvoke
    {

        public static IntPtr GetNativeFunctionPointer(string moduleName, string functionName)
        {

            IntPtr hModule = IntPtr.Zero;
            foreach (ProcessModule mod in Process.GetCurrentProcess().Modules)
            {
                if (mod.ModuleName.Equals(moduleName, StringComparison.OrdinalIgnoreCase))
                {
                    hModule = mod.BaseAddress;
                    break;
                }
            }

            if (hModule == IntPtr.Zero)
            {
                hModule = LoadLibrary(moduleName);
            }

            return GetProcAddress(hModule, functionName);
        }

        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Ansi)]
        private static extern IntPtr GetProcAddress(IntPtr hModule, string procName);

        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Ansi)]
        private static extern IntPtr LoadLibrary(string lpszLib);
    }
}