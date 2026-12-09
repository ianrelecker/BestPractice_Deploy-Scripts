# Converted from Microsoft BestPractice_Deploy-Scripts. See DSC/README.md.
Configuration EntraConditionalAccessBaseline
{
    param(
        [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9-]+\.onmicrosoft\.com$')][string] $TenantId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f-]{36}$')][string] $ApplicationId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f]{40}$')][string] $CertificateThumbprint,
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string] $PilotGroup,
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string] $EmergencyAccessGroup
    )

    Import-DscResource -ModuleName Microsoft365DSC -ModuleVersion 2.26.1104.1

    if ($PilotGroup.Trim() -eq $EmergencyAccessGroup.Trim() -or
        [string]::IsNullOrWhiteSpace($PilotGroup) -or [string]::IsNullOrWhiteSpace($EmergencyAccessGroup))
    {
        throw 'Supply distinct, existing pilot and emergency-access group display names.'
    }

    Node localhost
    {
        AADConditionalAccessPolicy 'BlockDeviceCodeFlow'
        {
            DisplayName = 'Block device code flow'
            State = 'enabledForReportingButNotEnforced'
            IncludeApplications = @('All')
            IncludeGroups = @($PilotGroup)
            ExcludeGroups = @($EmergencyAccessGroup)
            ClientAppTypes = @('all')
            TransferMethods = 'deviceCodeFlow'
            GrantControlOperator = 'OR'
            BuiltInControls = @('block')
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        AADConditionalAccessPolicy 'BlockLegacyAuthentication'
        {
            DisplayName = 'Block legacy authentication'
            State = 'enabledForReportingButNotEnforced'
            IncludeApplications = @('All')
            IncludeGroups = @($PilotGroup)
            ExcludeGroups = @($EmergencyAccessGroup)
            ClientAppTypes = @('exchangeActiveSync', 'other')
            GrantControlOperator = 'OR'
            BuiltInControls = @('block')
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        AADConditionalAccessPolicy 'BlockUnsupportedDevicePlatform'
        {
            DisplayName = 'Block access for unknown or unsupported device platform'
            State = 'enabledForReportingButNotEnforced'
            IncludeApplications = @('All')
            IncludeGroups = @($PilotGroup)
            ExcludePlatforms = @('android', 'iOS', 'windows', 'macOS', 'linux', 'windowsPhone')
            IncludePlatforms = @('all')
            ExcludeGroups = @($EmergencyAccessGroup)
            ClientAppTypes = @('all')
            GrantControlOperator = 'OR'
            BuiltInControls = @('block')
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        AADConditionalAccessPolicy 'NoPersistentBrowserSession'
        {
            DisplayName = 'No persistent browser session'
            State = 'enabledForReportingButNotEnforced'
            IncludeApplications = @('All')
            IncludeGroups = @($PilotGroup)
            ExcludeGroups = @($EmergencyAccessGroup)
            ClientAppTypes = @('all')
            DeviceFilterMode = 'include'
            DeviceFilterRule = 'device.trustType -ne "ServerAD" -or device.isCompliant -ne True'
            SignInFrequencyIsEnabled = $true
            SignInFrequencyType = 'hours'
            SignInFrequencyValue = 1
            SignInFrequencyInterval = 'timeBased'
            SignInFrequencyAuthenticationType = 'primaryAndSecondaryAuthentication'
            PersistentBrowserIsEnabled = $true
            PersistentBrowserMode = 'never'
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        AADConditionalAccessPolicy 'ProtectSecurityInfoRegistration'
        {
            DisplayName = 'Protect security information registration'
            State = 'enabledForReportingButNotEnforced'
            IncludeUserActions = @('urn:user:registersecurityinfo')
            IncludeGroups = @($PilotGroup)
            ExcludeUsers = @('GuestsOrExternalUsers')
            ExcludeGroups = @($EmergencyAccessGroup)
            ClientAppTypes = @('all')
            GrantControlOperator = 'OR'
            BuiltInControls = @('mfa')
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        AADConditionalAccessPolicy 'RequireApprovedClientApps'
        {
            DisplayName = 'Require app protection policy'
            State = 'enabledForReportingButNotEnforced'
            IncludeApplications = @('All')
            IncludeGroups = @($PilotGroup)
            ExcludePlatforms = @()
            IncludePlatforms = @('android', 'iOS')
            ExcludeGroups = @($EmergencyAccessGroup)
            ClientAppTypes = @('all')
            GrantControlOperator = 'OR'
            BuiltInControls = @('compliantApplication')
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        AADConditionalAccessPolicy 'RequireCompliantDeviceOrMfa'
        {
            DisplayName = 'Require compliant or Microsoft Entra hybrid joined device or multifactor authentication for all users'
            State = 'enabledForReportingButNotEnforced'
            IncludeApplications = @('All')
            ExcludeRoles = @('Directory Synchronization Accounts')
            IncludeGroups = @($PilotGroup)
            ExcludeGroups = @($EmergencyAccessGroup)
            ClientAppTypes = @('all')
            GrantControlOperator = 'OR'
            BuiltInControls = @('compliantDevice', 'domainJoinedDevice', 'mfa')
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        AADConditionalAccessPolicy 'RequireMfaAdminPortals'
        {
            DisplayName = 'Require multifactor authentication for Microsoft admin portals'
            State = 'enabledForReportingButNotEnforced'
            IncludeApplications = @('MicrosoftAdminPortals')
            IncludeRoles = @('Global Administrator', 'Security Administrator', 'SharePoint Administrator', 'Exchange Administrator', 'Conditional Access Administrator', 'Helpdesk Administrator', 'Billing Administrator', 'User Administrator', 'Authentication Administrator', 'Application Administrator', 'Cloud Application Administrator', 'Password Administrator', 'Privileged Authentication Administrator', 'Privileged Role Administrator')
            ExcludeGroups = @($EmergencyAccessGroup)
            ClientAppTypes = @('all')
            GrantControlOperator = 'OR'
            BuiltInControls = @('mfa')
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        AADConditionalAccessPolicy 'RequireMfaAdmins'
        {
            DisplayName = 'Require multifactor authentication for admins'
            State = 'enabledForReportingButNotEnforced'
            IncludeApplications = @('All')
            IncludeRoles = @('Global Administrator', 'Security Administrator', 'SharePoint Administrator', 'Exchange Administrator', 'Conditional Access Administrator', 'Helpdesk Administrator', 'Billing Administrator', 'User Administrator', 'Authentication Administrator', 'Application Administrator', 'Cloud Application Administrator', 'Password Administrator', 'Privileged Authentication Administrator', 'Privileged Role Administrator')
            ExcludeGroups = @($EmergencyAccessGroup)
            ClientAppTypes = @('all')
            GrantControlOperator = 'OR'
            BuiltInControls = @('mfa')
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        AADConditionalAccessPolicy 'RequireMfaAllUsers'
        {
            DisplayName = 'Require multifactor authentication for all users'
            State = 'enabledForReportingButNotEnforced'
            IncludeApplications = @('All')
            ExcludeRoles = @('Directory Synchronization Accounts')
            IncludeGroups = @($PilotGroup)
            ExcludeGroups = @($EmergencyAccessGroup)
            ClientAppTypes = @('all')
            GrantControlOperator = 'OR'
            BuiltInControls = @('mfa')
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        AADConditionalAccessPolicy 'RequireMfaAzureManagement'
        {
            DisplayName = 'Require multifactor authentication for Azure management'
            State = 'enabledForReportingButNotEnforced'
            IncludeApplications = @('797f4846-ba00-4fd7-ba43-dac1f8f63013')
            IncludeUsers = @('All')
            ExcludeGroups = @($EmergencyAccessGroup)
            ClientAppTypes = @('all')
            GrantControlOperator = 'OR'
            BuiltInControls = @('mfa')
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        AADConditionalAccessPolicy 'RequireMfaGuests'
        {
            DisplayName = 'Require multifactor authentication for guest access'
            State = 'enabledForReportingButNotEnforced'
            IncludeApplications = @('All')
            IncludeUsers = @('GuestsOrExternalUsers')
            ExcludeGroups = @($EmergencyAccessGroup)
            ClientAppTypes = @('all')
            GrantControlOperator = 'OR'
            BuiltInControls = @('mfa')
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }
    }
}
