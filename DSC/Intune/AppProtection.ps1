# Converted from Microsoft BestPractice_Deploy-Scripts. See DSC/README.md.
Configuration IntuneAppProtectionBaseline
{
    param(
        [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9-]+\.onmicrosoft\.com$')][string] $TenantId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f-]{36}$')][string] $ApplicationId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f]{40}$')][string] $CertificateThumbprint
    )

    Import-DscResource -ModuleName Microsoft365DSC -ModuleVersion 2.26.1104.1

    Node localhost
    {
        IntuneAppProtectionPolicyiOS 'IosAppProtection'
        {
            DisplayName = 'iOS - App Protection Baseline (L1)'
            AppGroupType = 'selectedPublicApps'
            Apps = @(
                'com.microsoft.Office.Outlook',
                'com.microsoft.skype.teams',
                'com.microsoft.Office.Word',
                'com.microsoft.Office.Excel',
                'com.microsoft.Office.Powerpoint',
                'com.microsoft.skydrive',
                'com.microsoft.onenote',
                'com.microsoft.msedge'
            )
            PeriodOfflineBeforeAccessCheck = 'PT12H'
            PeriodOnlineBeforeAccessCheck = 'PT30M'
            AllowedInboundDataTransferSources = 'allApps'
            AllowedOutboundDataTransferDestinations = 'managedApps'
            OrganizationalCredentialsRequired = $false
            AllowedOutboundClipboardSharingLevel = 'managedAppsWithPasteIn'
            DataBackupBlocked = $true
            DeviceComplianceRequired = $false
            ManagedBrowserToOpenLinksRequired = $false
            SaveAsBlocked = $true
            PeriodOfflineBeforeWipeIsEnforced = 'P90D'
            PinRequired = $true
            MaximumPinRetries = 5
            SimplePinBlocked = $false
            MinimumPinLength = 4
            PinCharacterSet = 'numeric'
            AllowedDataStorageLocations = @('oneDriveForBusiness', 'sharePoint')
            ContactSyncBlocked = $false
            PrintBlocked = $false
            FingerprintBlocked = $false
            DisableAppPinIfDevicePinIsSet = $true
            FaceIdBlocked = $false
            AppDataEncryptionType = 'whenDeviceLocked'
            Assignments = @()
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        IntuneAppProtectionPolicyAndroid 'AndroidAppProtection'
        {
            DisplayName = 'Android - App Protection Baseline (L1)'
            AppGroupType = 'selectedPublicApps'
            Apps = @(
                'com.microsoft.office.outlook',
                'com.microsoft.teams',
                'com.microsoft.office.word',
                'com.microsoft.office.excel',
                'com.microsoft.office.powerpoint',
                'com.microsoft.skydrive',
                'com.microsoft.office.onenote',
                'com.microsoft.emmx'
            )
            PeriodOfflineBeforeAccessCheck = 'PT12H'
            PeriodOnlineBeforeAccessCheck = 'PT30M'
            AllowedInboundDataTransferSources = 'allApps'
            AllowedOutboundDataTransferDestinations = 'managedApps'
            OrganizationalCredentialsRequired = $false
            AllowedOutboundClipboardSharingLevel = 'managedAppsWithPasteIn'
            DataBackupBlocked = $true
            DeviceComplianceRequired = $false
            ManagedBrowserToOpenLinksRequired = $false
            SaveAsBlocked = $true
            PeriodOfflineBeforeWipeIsEnforced = 'P90D'
            PinRequired = $true
            MaximumPinRetries = 5
            SimplePinBlocked = $false
            MinimumPinLength = 4
            PinCharacterSet = 'numeric'
            AllowedDataStorageLocations = @('oneDriveForBusiness', 'sharePoint')
            ContactSyncBlocked = $false
            PrintBlocked = $false
            FingerprintBlocked = $false
            DisableAppEncryptionIfDeviceEncryptionIsEnabled = $false
            EncryptAppData = $true
            ScreenCaptureBlocked = $false
            Assignments = @()
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }
    }
}
