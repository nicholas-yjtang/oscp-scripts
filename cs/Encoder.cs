using System;
using System.Globalization;
using System.Runtime.CompilerServices;
using System.Text;

if (args.Length == 0)
{
    Console.WriteLine("Error: Please provide a file path as the first argument");
    return;
}

byte[] seed = new byte [] { {ivSeed} };

{payload}

byte [] encrypted = EncryptRollingXORMultiSeed(buf, seed);

try
{
    string filePath = args[0];
    string content = FormatAsCSharpDeclaration(encrypted);
    File.WriteAllText(filePath, content);
    Console.WriteLine($"Successfully written content to {filePath}");
}
catch (Exception ex)
{
    Console.WriteLine($"An error occured: {ex.Message}");
}

void XorWithMultiByteKey(byte[] buffer, byte[] keyArray)
{
    // Prevent division by zero if an empty string was passed
    if (keyArray.Length == 0) return; 

    for (int i = 0; i < buffer.Length; i++)
    {
        // % cycles through the key array bytes repeatedly
        buffer[i] ^= keyArray[i % keyArray.Length];
    }
}

byte[] ConvertHexToBytes(string hex)
{
    // Remove colons or dashes if present
    hex = hex.Replace("-", "").Replace(":", "");
    byte[] bytes = new byte[hex.Length / 2];
    for (int i = 0; i < bytes.Length; i++)
    {
        bytes[i] = byte.Parse(hex.Substring(i * 2, 2), NumberStyles.HexNumber);
    }
    return bytes;
}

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


static byte[] EncryptRollingXOR(byte[] rawShellcode, byte ivSeed)
{
    // Create a new destination buffer to preserve the source data safely
    byte[] encrypted = new byte[rawShellcode.Length];
    byte previousByte = ivSeed;

    for (int i = 0; i < rawShellcode.Length; i++)
    {
        // XOR the current clean byte with the ciphertext byte right before it
        encrypted[i] = (byte)(rawShellcode[i] ^ previousByte);
        
        // This newly generated cipher byte becomes the key for the next loop step
        previousByte = encrypted[i];
    }

    return encrypted;
}

static byte[] EncryptRollingXORMultiSeed(byte[] rawShellcode, byte[] ivSeed)
{
    byte[] encrypted = new byte[rawShellcode.Length];
    
    for (int i = 0; i < rawShellcode.Length; i++)
    {
        if (i < ivSeed.Length)
        {
            // The initial chunk uses your multi-byte seed key array directly
            encrypted[i] = (byte)(rawShellcode[i] ^ ivSeed[i]);
        }
        else
        {
            // The cascade shifts forward by reading ciphertext further back in the stream
            encrypted[i] = (byte)(rawShellcode[i] ^ encrypted[i - ivSeed.Length]);
        }
    }
    return encrypted;
}

static void DecryptRollingXORMultiSeed(byte[] encryptedShellcode, byte[] ivSeed)
{
    // Step backwards through the encrypted payload data stream
    for (int i = encryptedShellcode.Length - 1; i >= 0; i--)
    {
        if (i >= ivSeed.Length)
        {
            // Decrypt using the ciphertext sitting further back in the stream
            encryptedShellcode[i] ^= encryptedShellcode[i - ivSeed.Length];
        }
        else
        {
            // The final front bytes roll back cleanly against your initial seed array
            encryptedShellcode[i] ^= ivSeed[i];
        }
    }
}