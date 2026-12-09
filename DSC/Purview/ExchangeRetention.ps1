# Converted from Microsoft BestPractice_Deploy-Scripts. See DSC/README.md.
Configuration PurviewExchangeRetentionBaseline
{
    param(
        [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9-]+\.onmicrosoft\.com$')][string] $TenantId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f-]{36}$')][string] $ApplicationId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f]{40}$')][string] $CertificateThumbprint
    )

    Import-DscResource -ModuleName Microsoft365DSC -ModuleVersion 2.26.1104.1

    Node localhost
    {
        SCRetentionCompliancePolicy 'ExchangeRetentionPolicy'
        {
            Name = 'SMBTool - Exchange 7-year retention'
            ExchangeLocation = @('All')
            Enabled = $false
            Comment = '[Managed by SMBTool Purview Toolkit] Retains Exchange mailbox content for 7 years from creation, then deletes. Aligned with common SMB regulatory record-keeping requirements (ATO/IRS/SEC/ASIC) but partners must confirm against the customer''s vertical.'
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        SCRetentionComplianceRule 'ExchangeRetentionRule'
        {
            Name = 'SMBTool - Exchange 7yr Rule'
            Policy = 'SMBTool - Exchange 7-year retention'
            DependsOn = '[SCRetentionCompliancePolicy]ExchangeRetentionPolicy'
            Comment = '[Managed by SMBTool Purview Toolkit] Retention rule'
            RetentionDuration = '2555'
            RetentionDurationDisplayHint = 'Years'
            RetentionComplianceAction = 'KeepAndDelete'
            ExpirationDateOption = 'CreationAgeInDays'
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }
    }
}
