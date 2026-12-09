# Converted from Microsoft BestPractice_Deploy-Scripts. See DSC/README.md.
Configuration PurviewFinancialDataLossPreventionExample
{
    param(
        [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9-]+\.onmicrosoft\.com$')][string] $TenantId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f-]{36}$')][string] $ApplicationId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f]{40}$')][string] $CertificateThumbprint,
        [Parameter(Mandatory)][ValidatePattern('^[A-Za-z0-9._+%-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')][string] $IncidentReportRecipient,
        [ValidateRange(2, 500)][int] $HighVolumeMinimum = 10
    )

    Import-DscResource -ModuleName Microsoft365DSC -ModuleVersion 2.26.1104.1

    $lowVolumeMaximum = [string]($HighVolumeMinimum - 1)
    $highVolumeThreshold = [string]$HighVolumeMinimum

    Node localhost
    {
        SCDLPCompliancePolicy 'FinancialDataPolicy'
        {
            Name = 'SMBTool - DLP - US Financial Data Example'
            Comment = 'Simulates detection of US financial identifiers in externally shared Exchange email.'
            Mode = 'TestWithoutNotifications'
            ExchangeLocation = @('All')
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }

        SCDLPComplianceRule 'FinancialDataLowVolume'
        {
            Name = 'SMBTool - DLP Rule - US Financial Data Low Volume'
            Policy = 'SMBTool - DLP - US Financial Data Example'
            DependsOn = '[SCDLPCompliancePolicy]FinancialDataPolicy'
            AccessScope = 'NotInOrganization'
            ReportSeverityLevel = 'Low'
            ContentContainsSensitiveInformation = @(
                MSFT_SCDLPContainsSensitiveInformation {
                    Operator = 'And'
                    Groups = @(
                        MSFT_SCDLPContainsSensitiveInformationGroup {
                            Name = 'Financial identifiers'
                            Operator = 'Or'
                            SensitiveInformation = @(
                                MSFT_SCDLPSensitiveInformation {
                                    Name = 'Credit Card Number'
                                    MinCount = '1'
                                    MaxCount = $lowVolumeMaximum
                                }
                                MSFT_SCDLPSensitiveInformation {
                                    Name = 'U.S. Bank Account Number'
                                    MinCount = '1'
                                    MaxCount = $lowVolumeMaximum
                                }
                                MSFT_SCDLPSensitiveInformation {
                                    Name = 'ABA Routing Number'
                                    MinCount = '1'
                                    MaxCount = $lowVolumeMaximum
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

        SCDLPComplianceRule 'FinancialDataHighVolume'
        {
            Name = 'SMBTool - DLP Rule - US Financial Data High Volume'
            Policy = 'SMBTool - DLP - US Financial Data Example'
            DependsOn = '[SCDLPCompliancePolicy]FinancialDataPolicy'
            AccessScope = 'NotInOrganization'
            ReportSeverityLevel = 'High'
            GenerateIncidentReport = @($IncidentReportRecipient)
            IncidentReportContent = @('RulesMatched', 'Severity')
            ContentContainsSensitiveInformation = @(
                MSFT_SCDLPContainsSensitiveInformation {
                    Operator = 'And'
                    Groups = @(
                        MSFT_SCDLPContainsSensitiveInformationGroup {
                            Name = 'Financial identifiers'
                            Operator = 'Or'
                            SensitiveInformation = @(
                                MSFT_SCDLPSensitiveInformation {
                                    Name = 'Credit Card Number'
                                    MinCount = $highVolumeThreshold
                                    MaxCount = '-1'
                                }
                                MSFT_SCDLPSensitiveInformation {
                                    Name = 'U.S. Bank Account Number'
                                    MinCount = $highVolumeThreshold
                                    MaxCount = '-1'
                                }
                                MSFT_SCDLPSensitiveInformation {
                                    Name = 'ABA Routing Number'
                                    MinCount = $highVolumeThreshold
                                    MaxCount = '-1'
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
