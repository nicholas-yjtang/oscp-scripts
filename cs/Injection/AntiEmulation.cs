using System;
using System.Diagnostics;

namespace Injection
{
    class AntiEmulation
    {
        public static bool BurnEmulatorWithPrimes()
        {
            int limit = 500000; 
            bool[] isPrime = new bool[limit + 1];

            for (int i = 2; i <= limit; i++)
            {
                isPrime[i] = true;
            }

            for (int p = 2; p * p <= limit; p++)
            {
                if (isPrime[p] == true)
                {
                    for (int i = p * p; i <= limit; i += p)
                    {
                        isPrime[i] = false;
                    }
                }
            }

            int primeCount = 0;
            for (int i = 2; i <= limit; i++)
            {
                if (isPrime[i]) primeCount++;
            }

            if (primeCount == 41538)
            {
                return true; 
            }

            return false;
        }
        public static bool FastForwardTimeoutCheck()
        {
            // Uses standard 32-bit signed int (supported on all .NET versions)
            int startTicks = Environment.TickCount;

            while (Environment.TickCount - startTicks < 2000)
            {
                System.IO.Path.GetRandomFileName(); 
            }

            int elapsed = Environment.TickCount - startTicks;

            if (elapsed < 1900)
            {
                return true; // Fast-forward detected
            }
            return false;
        }
    }
}