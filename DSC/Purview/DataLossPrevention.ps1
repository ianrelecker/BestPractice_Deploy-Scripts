# Converted from Microsoft BestPractice_Deploy-Scripts. See DSC/README.md.
Configuration PurviewDataLossPreventionBaseline
{
    param(
        [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9-]+\.onmicrosoft\.com$')][string] $TenantId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f-]{36}$')][string] $ApplicationId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f]{40}$')][string] $CertificateThumbprint,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f]{8}-(?:[0-9A-Fa-f]{4}-){3}[0-9A-Fa-f]{12}$')][string] $ConfidentialAllEmployees,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f]{8}-(?:[0-9A-Fa-f]{4}-){3}[0-9A-Fa-f]{12}$')][string] $ConfidentialTrustedPeople,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f]{8}-(?:[0-9A-Fa-f]{4}-){3}[0-9A-Fa-f]{12}$')][string] $HighlyConfidentialAllEmployees,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f]{8}-(?:[0-9A-Fa-f]{4}-){3}[0-9A-Fa-f]{12}$')][string] $HighlyConfidentialSpecificPeople
    )

    Import-DscResource -ModuleName Microsoft365DSC -ModuleVersion 2.26.1104.1

    Node localhost
    {
        SCDLPCompliancePolicy 'ExchangeDlpPolicy'
        {
            Name = 'SMBTool - DLP - Confidential and HC external (EXO)'
            Comment = '[Managed by SMBTool Purview Toolkit] Blocks Exchange messages labelled with any Confidential or Highly Confidential sub-label from being sent outside the organisation.'
            Mode = 'TestWithoutNotifications'
            ExchangeLocation = @('All')
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        SCDLPComplianceRule 'ExchangeDlpRule'
        {
            Name = 'SMBTool - DLP Rule - Confidential and HC - Exchange'
            Policy = 'SMBTool - DLP - Confidential and HC external (EXO)'
            DependsOn = '[SCDLPCompliancePolicy]ExchangeDlpPolicy'
            Comment = '[Managed by SMBTool Purview Toolkit] DLP rule for Exchange.'
            AccessScope = 'NotInOrganization'
            BlockAccess = $true
            BlockAccessScope = 'PerUser'
            NotifyUser = @('SiteAdmin', 'LastModifier', 'Owner')
            GenerateIncidentReport = @('SiteAdmin')
            ContentContainsSensitiveInformation = @(
                MSFT_SCDLPContainsSensitiveInformation {
                    Operator = 'And'
                    Groups = @(
                        MSFT_SCDLPContainsSensitiveInformationGroup {
                            Name = 'Default'
                            Operator = 'Or'
                            Labels = @(
                                MSFT_SCDLPLabel {
                                    Name = $ConfidentialAllEmployees
                                    Type = 'Sensitivity'
                                }
                                MSFT_SCDLPLabel {
                                    Name = $ConfidentialTrustedPeople
                                    Type = 'Sensitivity'
                                }
                                MSFT_SCDLPLabel {
                                    Name = $HighlyConfidentialAllEmployees
                                    Type = 'Sensitivity'
                                }
                                MSFT_SCDLPLabel {
                                    Name = $HighlyConfidentialSpecificPeople
                                    Type = 'Sensitivity'
                                }
                            )
                        }
                    )
                }
            )
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        SCDLPCompliancePolicy 'SharePointOneDriveDlpPolicy'
        {
            Name = 'SMBTool - DLP - Confidential and HC external (SPO+ODB)'
            Comment = '[Managed by SMBTool Purview Toolkit] Blocks SharePoint and OneDrive files labelled with any Confidential or Highly Confidential sub-label from being shared externally.'
            Mode = 'TestWithoutNotifications'
            SharePointLocation = @('All')
            OneDriveLocation = @('All')
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        SCDLPComplianceRule 'SharePointOneDriveDlpRule'
        {
            Name = 'SMBTool - DLP Rule - Confidential and HC - SPO ODFB'
            Policy = 'SMBTool - DLP - Confidential and HC external (SPO+ODB)'
            DependsOn = '[SCDLPCompliancePolicy]SharePointOneDriveDlpPolicy'
            Comment = '[Managed by SMBTool Purview Toolkit] DLP rule for SharePointOneDrive.'
            AccessScope = 'NotInOrganization'
            BlockAccess = $true
            BlockAccessScope = 'PerUser'
            NotifyUser = @('SiteAdmin', 'LastModifier', 'Owner')
            GenerateIncidentReport = @('SiteAdmin')
            ContentContainsSensitiveInformation = @(
                MSFT_SCDLPContainsSensitiveInformation {
                    Operator = 'And'
                    Groups = @(
                        MSFT_SCDLPContainsSensitiveInformationGroup {
                            Name = 'Default'
                            Operator = 'Or'
                            Labels = @(
                                MSFT_SCDLPLabel {
                                    Name = $ConfidentialAllEmployees
                                    Type = 'Sensitivity'
                                }
                                MSFT_SCDLPLabel {
                                    Name = $ConfidentialTrustedPeople
                                    Type = 'Sensitivity'
                                }
                                MSFT_SCDLPLabel {
                                    Name = $HighlyConfidentialAllEmployees
                                    Type = 'Sensitivity'
                                }
                                MSFT_SCDLPLabel {
                                    Name = $HighlyConfidentialSpecificPeople
                                    Type = 'Sensitivity'
                                }
                            )
                        }
                    )
                }
            )
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }
    }
}
