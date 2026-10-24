using System;
using System.Collections.Generic;
using System.Diagnostics;

namespace Injection
{
    public abstract class InjectionStrategyAbstract {

        public abstract void Inject<T, U>(EncryptedPayload<T, U> payload);
        public abstract void run();

        public string processName = "explorer";
        public virtual void SetProcessName(string processName)
        {
            this.processName = processName;
        }
        public string processId = null;
        public virtual void SetProcessId(string processId)
        {
            this.processId = processId;
        }
        public string downloadUrl = null;
        public virtual void SetDownloadUrl(string downloadUrl)
        {
            this.downloadUrl = downloadUrl;
        }
        public string payloadLoadPath = null;
        public virtual void SetPayloadLoadPath(string payloadLoadPath)
        {
            this.payloadLoadPath = payloadLoadPath;
        }
        public string payloadType = null;
        public virtual void SetPayloadType(string payloadType)
        {
            this.payloadType = payloadType;
        }
        public string payloadReflectionString = null;
        public virtual void SetPayloadReflectionString(string payloadReflectionString)
        {
            this.payloadReflectionString = payloadReflectionString;
        }
        public int GetProcessId()
        {
            Process[] processes = Process.GetProcessesByName(this.processName);
            if (processes.Length == 0)
            {
                Console.WriteLine("Error: Process not found.");
                return -1;
            }
            int pid = processes[0].Id;
            if (this.processId != null && this.processId != "")
            {
                for (int i = 0; i < processes.Length; i++)
                {
                    if (processes[i].Id.ToString() == this.processId)
                    {
                        Console.WriteLine($"Using process ID {this.processId} for injection.");
                        pid = processes[i].Id;
                        break;
                    }
                }
            }
            return pid;
        }
    }
}