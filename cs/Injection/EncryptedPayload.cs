namespace Injection
{
    public struct EncryptedPayload <T, U>
    {
        public T shellcode;
        public U ivSeed;
    }
}