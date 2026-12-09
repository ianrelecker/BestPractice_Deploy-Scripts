# Converted from Microsoft BestPractice_Deploy-Scripts. See DSC/README.md.
Configuration IntuneDeviceComplianceBaseline
{
    param(
        [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9-]+\.onmicrosoft\.com$')][string] $TenantId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f-]{36}$')][string] $ApplicationId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f]{40}$')][string] $CertificateThumbprint
    )

    Import-DscResource -ModuleName Microsoft365DSC -ModuleVersion 2.26.1104.1

    Node localhost
    {
        IntuneDeviceCompliancePolicyWindows10 'WindowsCompliance'
        {
            DisplayName = 'Windows - Baseline security compliance'
            Description = 'Windows device compliance baseline (guide task 7): BitLocker, Secure Boot, code integrity, firewall, TPM, and Microsoft Defender with real-time protection.'
            RoleScopeTagIds = @('0')
            DeviceThreatProtectionRequiredSecurityLevel = 'unavailable'
            PasswordRequiredType = 'alphanumeric'
            BitLockerEnabled = $true
            SecureBootEnabled = $true
            CodeIntegrityEnabled = $true
            PasswordRequired = $true
            PasswordBlockSimple = $true
            PasswordMinimumCharacterSetCount = 2
            PasswordMinutesOfInactivityBeforeLock = 15
            StorageRequireEncryption = $true
            ActiveFirewallRequired = $true
            TpmRequired = $true
            AntivirusRequired = $true
            AntiSpywareRequired = $true
            DefenderEnabled = $true
            SignatureOutOfDate = $true
            RTPEnabled = $true
            DeviceThreatProtectionEnabled = $false
            Assignments = @()
            ScheduledActionsForRule = @(
                MSFT_MicrosoftGraphDeviceComplianceScheduledActionsForRuleConfiguration {
                    ActionType = 'block'
                    GracePeriodHours = 0
                }
            )
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        IntuneDeviceCompliancePolicyiOs 'IosCompliance'
        {
            DisplayName = 'iOS - Baseline security compliance'
            Description = 'Minimum security configuration for personal and supervised iOS/iPadOS devices that access work or school data (guide task 7).'
            PasscodeBlockSimple = $true
            PasscodeMinimumLength = 6
            PasscodeMinutesOfInactivityBeforeLock = 5
            PasscodeMinutesOfInactivityBeforeScreenTimeout = 5
            PasscodeRequiredType = 'numeric'
            PasscodeRequired = $true
            OsMinimumVersion = '14.8'
            SecurityBlockJailbrokenDevices = $true
            DeviceThreatProtectionEnabled = $false
            DeviceThreatProtectionRequiredSecurityLevel = 'unavailable'
            AdvancedThreatProtectionRequiredSecurityLevel = 'unavailable'
            ManagedEmailProfileRequired = $false
            RestrictedApps = @()
            Assignments = @()
            ScheduledActionsForRule = @(
                MSFT_ScheduledActionConfigurations {
                    ActionType = 'block'
                    GracePeriodHours = 0
                }
            )
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        IntuneDeviceCompliancePolicyAndroidWorkProfile 'AndroidWorkProfileCompliance'
        {
            DisplayName = 'Android Work Profile - Baseline security compliance'
            Description = 'Minimum security configuration for personal Android devices that access work or school data (guide task 7).'
            PasswordRequired = $true
            PasswordMinimumLength = 6
            PasswordRequiredType = 'numericComplex'
            PasswordMinutesOfInactivityBeforeLock = 5
            SecurityPreventInstallAppsFromUnknownSources = $true
            SecurityDisableUsbDebugging = $true
            SecurityRequireVerifyApps = $false
            DeviceThreatProtectionEnabled = $false
            DeviceThreatProtectionRequiredSecurityLevel = 'unavailable'
            AdvancedThreatProtectionRequiredSecurityLevel = 'unavailable'
            SecurityBlockJailbrokenDevices = $true
            OsMinimumVersion = '9.0'
            StorageRequireEncryption = $true
            SecurityRequireSafetyNetAttestationBasicIntegrity = $true
            SecurityRequireSafetyNetAttestationCertifiedDevice = $true
            SecurityRequireGooglePlayServices = $true
            SecurityRequireUpToDateSecurityProviders = $true
            SecurityRequireCompanyPortalAppIntegrity = $true
            SecurityRequiredAndroidSafetyNetEvaluationType = 'hardwareBacked'
            Assignments = @()
            ScheduledActionsForRule = @(
                MSFT_ScheduledActionConfigurations {
                    ActionType = 'block'
                    GracePeriodHours = 0
                }
            )
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }
    }
}
