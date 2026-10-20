using System;
using System.Collections.Generic;

namespace Injection
{
    public interface IInjectionStrategy
    {
        void Inject<T, U>(EncryptedPayload<T, U> payload);
        void run();
        void SetProcessName(string processName);
        void SetProcessId(string processId);
        void SetDownloadUrl(string downloadUrl);
        void SetPayloadName(string payloadName);
        void SetPayloadType(string payloadType);
        void SetPayloadReflectionString(string payloadReflectionString);
    }
}