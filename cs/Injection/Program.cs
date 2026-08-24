using System;
using System.Runtime.InteropServices;
using System.Diagnostics;

namespace Injection
{
    class Program
    {
        static void Main(string[] args)
        {
            if (!AntiEmulation.BurnEmulatorWithPrimes())
            {
                return;
            }
            Program{InjectionMethod}.run();
        }
    }
}