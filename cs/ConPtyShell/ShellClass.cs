using System;
using System.Runtime.InteropServices;
using System.Threading;
using System.ComponentModel;

[ComVisible(true)]
public class ShellClass
{    
    public ShellClass()
    {
        string [] args = {};
        ConPtyShellMainClass.ConPtyShellMain(args);
    }
}

public class ThreadRunner
{
    public static void Run(string arguments)
    {

        string [] args = arguments.Split(' ');
        Thread thread = new Thread(() => Program.Main(args));
        thread.IsBackground = false;
        thread.Start();

    }
}

[System.ComponentModel.RunInstaller(true)]
public class Sample : System.Configuration.Install.Installer
{
    string arguments = null;
    public void initalize()
    {
        if (Context.Parameters.ContainsKey("arguments"))
        {
            arguments = Context.Parameters["arguments"];
        }
    }
    public override void Uninstall(System.Collections.IDictionary savedState)
    {
        initalize();    
        ThreadRunner.Run( this.arguments);
    }

    private void LaunchThread()
    {
        initalize();    
        ThreadRunner.Run(this.arguments);
    }
}