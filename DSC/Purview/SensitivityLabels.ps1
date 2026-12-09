# Converted from Microsoft BestPractice_Deploy-Scripts. See DSC/README.md.
Configuration PurviewSensitivityLabelsBaseline
{
    param(
        [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9-]+\.onmicrosoft\.com$')][string] $TenantId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f-]{36}$')][string] $ApplicationId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f]{40}$')][string] $CertificateThumbprint,
        [Parameter(Mandatory)][ValidatePattern('^[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?)+$')][string] $VerifiedTenantDomain,
        [Parameter(Mandatory)][ValidatePattern('^[A-Za-z0-9._+%-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')][string] $PilotGroupAddress
    )

    Import-DscResource -ModuleName Microsoft365DSC -ModuleVersion 2.26.1104.1

    Node localhost
    {
        SCSensitivityLabel 'Public'
        {
            Name = 'Public'
            DisplayName = 'Public'
            Tooltip = 'Business data that is specifically prepared and approved for public consumption.'
            ContentType = @('File', 'Email')
            EncryptionEnabled = $false
            AdvancedSettings = @(
                MSFT_SCLabelSetting {
                    Key = 'color'
                    Value = @('#13A10E')
                }
            )
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        SCSensitivityLabel 'General'
        {
            Name = 'General'
            DisplayName = 'General'
            Tooltip = 'Business data that is not intended for public consumption. However, this can be shared with external partners, as required. Examples include a company internal telephone directory, organizational charts, internal standards, and most internal communication.'
            AdvancedSettings = @(
                MSFT_SCLabelSetting {
                    Key = 'color'
                    Value = @('#3A96DD')
                }
                MSFT_SCLabelSetting {
                    Key = 'islabelgroup'
                    Value = @('True')
                }
            )
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        SCSensitivityLabel 'GeneralAnyone'
        {
            Name = 'GeneralAnyone'
            DisplayName = 'Anyone (unrestricted)'
            Tooltip = 'Organization data that is not intended for public consumption but can be shared with external partners if appropriate. Examples include customer conversations that do not include sensitive info, or released marketing materials.'
            ParentId = 'General'
            DependsOn = '[SCSensitivityLabel]General'
            ContentType = @('File', 'Email', 'Site', 'UnifiedGroup')
            EncryptionEnabled = $false
            AdvancedSettings = @(
                MSFT_SCLabelSetting {
                    Key = 'color'
                    Value = @('#3A96DD')
                }
            )
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        SCSensitivityLabel 'GeneralAllEmployees'
        {
            Name = 'GeneralAllEmployees'
            DisplayName = 'All Employees (unrestricted)'
            Tooltip = 'Organization data that is not intended for public consumption. If you need to share this content with external partners, confirm with other data owners that it is OK to share and then change the label to General \ Anyone (unrestricted).'
            ParentId = 'General'
            DependsOn = '[SCSensitivityLabel]General'
            ContentType = @('File', 'Email')
            EncryptionEnabled = $false
            AdvancedSettings = @(
                MSFT_SCLabelSetting {
                    Key = 'color'
                    Value = @('#3A96DD')
                }
            )
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        SCSensitivityLabel 'Confidential'
        {
            Name = 'Confidential'
            DisplayName = 'Confidential'
            Tooltip = 'Sensitive business data that could cause damage to the business if shared with unauthorized people. Examples include contracts, security reports, forecast summaries, and sales account data.'
            AdvancedSettings = @(
                MSFT_SCLabelSetting {
                    Key = 'color'
                    Value = @('#EAA300')
                }
                MSFT_SCLabelSetting {
                    Key = 'islabelgroup'
                    Value = @('True')
                }
            )
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        SCSensitivityLabel 'AllEmployees'
        {
            Name = 'AllEmployees'
            DisplayName = 'All Employees'
            Tooltip = 'Confidential data shared internally with all employees. No encryption is applied; the label is informational and adds a footer marking.'
            ParentId = 'Confidential'
            DependsOn = '[SCSensitivityLabel]Confidential'
            ContentType = @('File', 'Email', 'Site', 'UnifiedGroup')
            EncryptionEnabled = $false
            AdvancedSettings = @(
                MSFT_SCLabelSetting {
                    Key = 'color'
                    Value = @('#EAA300')
                }
            )
            ApplyContentMarkingFooterEnabled = $true
            ApplyContentMarkingFooterText = 'Classified as Confidential'
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        SCSensitivityLabel 'TrustedPeople'
        {
            Name = 'TrustedPeople'
            DisplayName = 'Trusted People'
            Tooltip = 'Confidential data shared with specific trusted people inside or outside the organization. Encryption is applied; trusted recipients can reshare as needed (Outlook: Encrypt-Only).'
            ParentId = 'Confidential'
            DependsOn = '[SCSensitivityLabel]Confidential'
            ContentType = @('File', 'Email')
            EncryptionEnabled = $true
            AdvancedSettings = @(
                MSFT_SCLabelSetting {
                    Key = 'color'
                    Value = @('#EAA300')
                }
            )
            ApplyContentMarkingFooterEnabled = $true
            ApplyContentMarkingFooterText = 'Classified as Confidential'
            EncryptionProtectionType = 'UserDefined'
            EncryptionContentExpiredOnDateInDaysOrNever = 'Never'
            EncryptionOfflineAccessDays = 30
            EncryptionPromptUser = $true
            EncryptionEncryptOnly = $true
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        SCSensitivityLabel 'HighlyConfidential'
        {
            Name = 'HighlyConfidential'
            DisplayName = 'Highly Confidential'
            Tooltip = 'Very sensitive business data that would cause damage to the business if it was shared with unauthorized people. Examples include employee and customer information, passwords, source code, and pre-announced financial reports.'
            AdvancedSettings = @(
                MSFT_SCLabelSetting {
                    Key = 'color'
                    Value = @('#A4262C')
                }
                MSFT_SCLabelSetting {
                    Key = 'islabelgroup'
                    Value = @('True')
                }
            )
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        SCSensitivityLabel 'HCAllEmps'
        {
            Name = 'HCAllEmps'
            DisplayName = 'All Employees'
            Tooltip = 'Highly confidential data with Co-Author rights for all users in this tenant only (view, edit, save, copy, print, allow macros, reply, forward). Data owners can track and revoke content.'
            ParentId = 'HighlyConfidential'
            DependsOn = '[SCSensitivityLabel]HighlyConfidential'
            ContentType = @('File', 'Email', 'Site', 'UnifiedGroup')
            EncryptionEnabled = $true
            AdvancedSettings = @(
                MSFT_SCLabelSetting {
                    Key = 'color'
                    Value = @('#A4262C')
                }
            )
            ApplyContentMarkingFooterEnabled = $true
            ApplyContentMarkingFooterText = 'Classified as Highly Confidential'
            EncryptionProtectionType = 'Template'
            EncryptionContentExpiredOnDateInDaysOrNever = 'Never'
            EncryptionOfflineAccessDays = 30
            EncryptionRightsDefinitions = "${VerifiedTenantDomain}:VIEW,VIEWRIGHTSDATA,EDIT,DOCEDIT,EXTRACT,PRINT,OBJMODEL,REPLY,REPLYALL,FORWARD"
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        SCSensitivityLabel 'HCSpecificPeople'
        {
            Name = 'HCSpecificPeople'
            DisplayName = 'Specific People'
            Tooltip = 'Highly confidential data that requires protection and can be viewed only by people you specify and with the permission level you choose.'
            ParentId = 'HighlyConfidential'
            DependsOn = '[SCSensitivityLabel]HighlyConfidential'
            ContentType = @('File', 'Email')
            EncryptionEnabled = $true
            AdvancedSettings = @(
                MSFT_SCLabelSetting {
                    Key = 'color'
                    Value = @('#A4262C')
                }
            )
            ApplyContentMarkingFooterEnabled = $true
            ApplyContentMarkingFooterText = 'Classified as Highly Confidential'
            EncryptionProtectionType = 'UserDefined'
            EncryptionContentExpiredOnDateInDaysOrNever = 'Never'
            EncryptionOfflineAccessDays = 30
            EncryptionPromptUser = $true
            EncryptionDoNotForward = $true
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        SCLabelPolicy 'PilotPublishing'
        {
            Name = 'SMBTool - Sensitivity Labels Pilot'
            Comment = 'Publishes the selected baseline labels to a pilot group.'
            ExchangeLocation = @($PilotGroupAddress)
            AddLabels = @('Public', 'GeneralAnyone', 'AllEmployees', 'HCAllEmps')
            DependsOn = @(
                '[SCSensitivityLabel]Public'
                '[SCSensitivityLabel]GeneralAnyone'
                '[SCSensitivityLabel]AllEmployees'
                '[SCSensitivityLabel]HCAllEmps'
            )
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }
    }
}
