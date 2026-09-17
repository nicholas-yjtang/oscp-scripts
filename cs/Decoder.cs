#:include CustomDecoder.cs
using System;
using System.Text;

{payload}

byte [] shellcode = Injection.CustomDecoder.DecryptRollingXORMultiSeed(myShellcode, myIvSeed);

Console.WriteLine(FormatAsCSharpDeclaration(shellcode));

static string FormatAsCSharpDeclaration(byte[] encryptedBytes)
{
    StringBuilder sb = new StringBuilder();
    
    sb.AppendLine("byte[] buf = new byte[]");
    sb.AppendLine("{");
    sb.Append("    "); // Initial indentation for clean code formatting

    for (int i = 0; i < encryptedBytes.Length; i++)
    {
        // Format each byte into standard "0xXX" lowercase hex notation
        sb.Append($"0x{encryptedBytes[i]:x2}");

        // Append a comma and space for all items except the final byte
        if (i < encryptedBytes.Length - 1)
        {
            sb.Append(", ");
            
            // Clean code wrap: Breaks the string onto a new line every 12 bytes
            if ((i + 1) % 12 == 0)
            {
                sb.AppendLine();
                sb.Append("    ");
            }
        }
    }

    sb.AppendLine();
    sb.AppendLine("};");

    return sb.ToString();
}