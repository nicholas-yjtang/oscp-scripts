using System.Collections;

namespace Injection {

    class CustomDecoder {
        public static byte[] defaultSeed = {{ivSeed}};

        public static void DecryptRollingXORMultiSeed(byte[] encryptedShellcode )
        {
            DecryptRollingXORMultiSeed(encryptedShellcode, defaultSeed);
        }

        public static void DecryptRollingXORMultiSeed(byte[] encryptedShellcode, byte [] ivSeed )
        {
            for (int i = encryptedShellcode.Length - 1; i >= 0; i--)
            {
                if (i >= ivSeed.Length)
                {
                    encryptedShellcode[i] ^= encryptedShellcode[i - ivSeed.Length];
                }
                else
                {
                    encryptedShellcode[i] ^= ivSeed[i];
                }
            }
        }      

    }
}