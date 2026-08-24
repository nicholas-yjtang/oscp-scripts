using System;
using System.Reflection;
using System.Runtime.InteropServices;

namespace Injection {
    public static class CoreDInvoke
    {
        /// <summary>
        /// Manually locates a function pointer inside a loaded DLL module.
        /// This keeps the function out of your binary's Import Address Table (IAT).
        /// </summary>
        public static IntPtr GetNativeFunctionPointer(string moduleName, string functionName)
        {
            // 1. Get a handle to the loaded module (e.g., kernel32.dll)
            // In full D/Invoke, this is done by parsing the Process Environment Block (PEB) 
            // to avoid calling the easily-monitored GetModuleHandle API.
            IntPtr hModule = IntPtr.Zero;
            foreach (ProcessModule mod in Process.GetCurrentProcess().Modules)
            {
                if (mod.ModuleName.Equals(moduleName, StringComparison.OrdinalIgnoreCase))
                {
                    hModule = mod.BaseAddress;
                    break;
                }
            }

            // Fallback: If not found in our process yet, load it
            if (hModule == IntPtr.Zero)
            {
                // Using a low-level P/Invoke fallback for explanation simplicity
                hModule = LoadLibrary(moduleName);
            }

            // 2. Fetch the raw memory address of the function from the Export Address Table (EAT)
            return GetProcAddress(hModule, functionName);
        }

        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Ansi)]
        private static extern IntPtr GetProcAddress(IntPtr hModule, string procName);

        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Ansi)]
        private static extern IntPtr LoadLibrary(string lpszLib);
    }
}