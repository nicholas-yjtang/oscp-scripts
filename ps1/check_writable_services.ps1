$code = @"
using System;
using System.Runtime.InteropServices;
using System.Security.AccessControl;

public class ServiceAcl {
    [DllImport("advapi32.dll", SetLastError = true, CharSet = CharSet.Auto)]
    static extern IntPtr OpenSCManager(string lpMachineName, string lpDatabaseName, uint dwDesiredAccess);

    [DllImport("advapi32.dll", SetLastError = true, CharSet = CharSet.Auto)]
    static extern IntPtr OpenService(IntPtr hSCManager, string lpServiceName, uint dwDesiredAccess);

    [DllImport("advapi32.dll", SetLastError = true)]
    static extern bool QueryServiceObjectSecurity(IntPtr hService, uint dwSecurityInformation, byte[] lpSecurityDescriptor, uint cbBufSize, out uint pcbBytesNeeded);

    [DllImport("advapi32.dll", SetLastError = true)]
    static extern bool CloseServiceHandle(IntPtr hSCObject);

    public static string GetServiceSddl(string serviceName) {
        IntPtr scm = OpenSCManager(null, null, 0x0001); // SC_MANAGER_CONNECT
        if (scm == IntPtr.Zero) return null;
        IntPtr svc = OpenService(scm, serviceName, 0x00020000); // READ_CONTROL
        if (svc == IntPtr.Zero) { CloseServiceHandle(scm); return null; }

        uint needed = 0;
        QueryServiceObjectSecurity(svc, 4, null, 0, out needed); // DACL_SECURITY_INFORMATION = 4
        if (needed == 0) { CloseServiceHandle(svc); CloseServiceHandle(scm); return null; }

        byte[] sd = new byte[needed];
        if (QueryServiceObjectSecurity(svc, 4, sd, needed, out needed)) {
            RawSecurityDescriptor rsd = new RawSecurityDescriptor(sd, 0);
            CloseServiceHandle(svc);
            CloseServiceHandle(scm);
            return rsd.GetSddlForm(AccessControlSections.Access);
        }
        CloseServiceHandle(svc);
        CloseServiceHandle(scm);
        return null;
    }
}
"@
Add-Type -TypeDefinition $code

$identity = [System.Security.Principal.WindowsIdentity]::GetCurrent()
$userSids = @($identity.User.Value) + ($identity.Groups | ForEach-Object { $_.Value })
$aliasMap = @{ "AU"="S-1-5-11"; "BU"="S-1-5-32-545"; "WD"="S-1-1-0"; "IU"="S-1-5-4"; "SY"="S-1-5-18"; "BA"="S-1-5-32-544" }

Get-Service | ForEach-Object {
    $sddl = [ServiceAcl]::GetServiceSddl($_.Name)
    if ($sddl) {
        $aces = [regex]::Matches($sddl, "\(([^)]+)\)")
        foreach ($ace in $aces) {
            $parts = $ace.Groups[1].Value.Split(';')
            if ($parts[0] -eq "A") {
                $sid = if ($aliasMap.ContainsKey($parts[5])) { $aliasMap[$parts[5]] } else { $parts[5] }
                # DC = SERVICE_CHANGE_CONFIG, WD = WRITE_DAC, WO = WRITE_OWNER, GA = GENERIC_ALL, RP/WP = Start/Stop
                if (($userSids -contains $sid) -and ($parts[2] -match "DC|WD|WO|GA")) {
                    [PSCustomObject]@{
                        ServiceName = $_.Name
                        DisplayName = $_.DisplayName
                        GrantedTo   = $parts[5]
                        Permissions = $parts[2]
                    }
                }
            }
        }
    }
} | Format-Table -AutoSize