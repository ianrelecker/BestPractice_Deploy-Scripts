# Converted from Microsoft BestPractice_Deploy-Scripts. See DSC/README.md.
Configuration IntuneDefaultComplianceBaseline
{
    param(
        [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9-]+\.onmicrosoft\.com$')][string] $TenantId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f-]{36}$')][string] $ApplicationId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f]{40}$')][string] $CertificateThumbprint
    )

    Import-DscResource -ModuleName Microsoft365DSC -ModuleVersion 2.26.1104.1

    Node localhost
    {
        IntuneDeviceManagementComplianceSettings 'TenantDefaultCompliance'
        {
            IsSingleInstance = 'Yes'
            SecureByDefault = $true
            DeviceComplianceCheckinThresholdDays = 30
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }
    }
}
