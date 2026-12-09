# Microsoft365DSC baselines

These are standard PowerShell DSC configurations for selected settings from Microsoft's [BestPractice_Deploy-Scripts baseline](https://github.com/microsoft/BestPractice_Deploy-Scripts/tree/8ee20d6bcd0134e6e832c7d5188bff5106813ced/Products). Each file can be compiled independently with the pinned Microsoft365DSC module.

| Configuration | Source settings | Initial state |
| --- | --- | --- |
| [Intune device compliance](Intune/DeviceCompliance.ps1) | Windows, iOS/iPadOS, and Android Enterprise work profile compliance policies and their immediate mark-noncompliant actions | No assignments |
| [Intune app protection](Intune/AppProtection.ps1) | Level 1 iOS/iPadOS and Android protection policies for the eight Microsoft apps in the source | No assignments |
| [Intune Windows security settings](Intune/WindowsSecuritySettings.ps1) | Five lock screen and AutoPlay settings from the [Windows security baseline](../Products/Intune/Config/PolicyCatalog/Windows/windows-security-baseline.json) | No assignments |
| [Intune default compliance](Intune/DefaultCompliance.ps1) | Mark devices with no assigned compliance policy noncompliant and set the compliance status validity period to 30 days | Tenant-wide if applied independently |
| [Entra Conditional Access](Entra/ConditionalAccess.ps1) | The 12 default Business Premium policy templates, including MFA and device access policies | Report-only |
| [Purview DLP](Purview/DataLossPrevention.ps1) | Two sensitivity-label-based external sharing policies and rules for Exchange and SharePoint/OneDrive | Simulation without notifications |
| [Purview sensitivity labels](Purview/SensitivityLabels.ps1) | Modern Purview label groups and labels based on the [Microsoft toolkit](../Products/Purview/Config/PurviewConfig.psd1), with separate pilot publishing | Pilot group only |
| [Purview financial-data DLP](Purview/FinancialDataLossPrevention.ps1) | Optional example that detects U.S. financial data in external Exchange email | Simulation without notifications |
| [Purview Exchange retention](Purview/ExchangeRetention.ps1) | Exchange-wide policy and a rule to retain mail for 2,555 days from creation, then delete | Policy disabled |

Intune enrollment, app deployment, the full Windows Settings Catalog baseline, and Apple provisioning remain in the upstream toolkit. Entra group provisioning, emergency account provisioning, migration checks, and the opt-in phishing-resistant CA template remain upstream. Purview Endpoint DLP, Copilot/AI controls, and tenant settings remain upstream. Endpoint and Copilot DLP use controls with no direct equivalent in the pinned resources. The Defender toolkit is outside this conversion.

## Compile one configuration

Run from the repository root in PowerShell 7.6 or later on Windows x64. The example uses the [standard Microsoft365DSC compiler](https://microsoft365dsc.com/user-guide/cmdlets/Invoke-M365DSCConfigurationBuild/) and sample values. Compiling produces local MOF files without opening a tenant connection.

```powershell
Install-PSResource Microsoft365DSC -Version 2.26.1104.1 -Repository PSGallery -TrustRepository
Install-PSResource M365DSC.PSDesiredStateConfiguration -Version 3.1.10 -Repository PSGallery -TrustRepository
Import-Module Microsoft365DSC -RequiredVersion 2.26.1104.1
Update-M365DSCDependencies -Scope CurrentUser

$tenant = @{
    TenantId              = 'example.onmicrosoft.com'
    ApplicationId         = '00000000-0000-0000-0000-000000000001'
    CertificateThumbprint = '0000000000000000000000000000000000000001'
}

Invoke-M365DSCConfigurationBuild `
    -Path (Resolve-Path ./DSC/Intune/DeviceCompliance.ps1).Path `
    -ConfigurationName IntuneDeviceComplianceBaseline `
    -Parameters $tenant -Engine FastHost `
    -OutputPath (Join-Path ([System.IO.Path]::GetTempPath()) 'IntuneDeviceComplianceBaseline')
```

Use a separate parameter set and output directory per tenant. Keep real tenant data and generated MOFs outside the checkout. Each configuration takes the three common parameters shown above. For other configurations, use the configuration name declared in the selected file and provide these additional values where needed.

- **Conditional Access** requires `PilotGroup` and `EmergencyAccessGroup`, the distinct display names of existing groups. The emergency group applies to policies with an emergency-group exclusion in the source. The separate Directory Synchronization Accounts role exclusion follows the Microsoft templates that include it.
- **Purview DLP** requires `ConfidentialAllEmployees`, `ConfidentialTrustedPeople`, `HighlyConfidentialAllEmployees`, and `HighlyConfidentialSpecificPeople`. Pass the corresponding existing sensitivity label GUIDs for that tenant.

- **Purview sensitivity labels** requires `VerifiedTenantDomain` for tenant-scoped encryption and `PilotGroupAddress` for an existing mail-enabled pilot group. Use the configuration in a lab with modern label groups after checking for existing default or same-name labels. The DSC resource matches by internal name. This example omits the toolkit's built-in label adoption, classic-scheme fallback, parent watermark, and tenant-wide publication defaults. Publishing adds the pilot labels without removing automatically included parent groups. Verify all four published labels in the portal and look up your tenant's four label GUIDs before compiling the label-based DLP baseline.
- **Purview financial-data DLP** requires `IncidentReportRecipient` for the high-volume rule. `HighVolumeMinimum` defaults to 10 matches per sensitive information type. Different types in the same item can match both rules. The configuration uses the low/high-volume pattern from the [community example](https://github.com/CurtisSlone/M365DSC/blob/main/M365Config/1.0.0/DscResources/SecurityCompliance/SecurityCompliance.schema.psm1) and the [Microsoft template](https://learn.microsoft.com/en-us/purview/dlp-policy-reference). Verify all three sensitive information types are available in the tenant.

## Review before applying

Use [Microsoft365DSC's permission guidance](https://microsoft365dsc.com/user-guide/get-started/authentication-and-permissions/) for the resources in the chosen file. For example, the following calculates application permissions for updating Windows device compliance. Use `-AccessType Read` for a separate read-only identity.

```powershell
Get-M365DSCCompiledPermissionList `
    -ResourceNameList IntuneDeviceCompliancePolicyWindows10 `
    -PermissionType Application -AccessType Update
```

Verify group membership and label IDs against the target tenant before applying. Check for same-name policies first. A matching policy can be updated in place, and the empty Intune compliance and app protection assignments can clear its existing assignments. Review the tenant-wide default compliance setting separately, particularly where Conditional Access requires compliant devices.

Set up the [Microsoft365DSC deployment prerequisites](https://microsoft365dsc.com/user-guide/get-started/prerequisites/) and use the [standard deployment procedure](https://microsoft365dsc.com/user-guide/get-started/deploying-configurations/) against a pilot tenant after review. Verify device assignments in Intune, report-only results in Entra sign-in logs, and simulation results in Purview before changing the initial states. For retention, confirm the policy is disabled and verify the scope and deletion behavior before enabling it.


## Test in a dedicated lab tenant

The [compile workflow](../.github/workflows/validate-dsc.yml) runs on pushes and PRs with sample inputs and no Microsoft 365 credentials. The [lab workflow](../.github/workflows/test-dsc-lab.yml) is a manual run from the fork's `main` branch, available once merged. It tests one of the three configurations above against the tenant configured in the `dsc-lab` GitHub environment. Leave **Apply to the lab before testing** unchecked for a read-only drift check. Check it to apply the selected configuration before verifying DSC convergence. Applied example policies persist in the lab.

Configure the following **environment** variables and secrets on the fork.

| Name | Value |
| --- | --- |
| `DSC_LAB_TENANT` | The isolated lab tenant's primary `.onmicrosoft.com` domain |
| `DSC_LAB_APPLICATION_ID` | The lab-only certificate-authenticated application ID |
| `DSC_LAB_VERIFIED_DOMAIN` | Verified lab domain used by the sensitivity labels |
| `DSC_LAB_PILOT_GROUP_ADDRESS` | Mail-enabled lab pilot group used by the sensitivity labels |
| `DSC_LAB_INCIDENT_REPORT_RECIPIENT` | Lab mailbox used by the financial-data DLP example |
| `DSC_LAB_CERTIFICATE_PFX_BASE64` | Secret containing the base64-encoded PFX for the lab app |
| `DSC_LAB_CERTIFICATE_PASSWORD` | Secret containing the PFX password |

Use a single-tenant lab application with the resource-specific permissions for `Test` or `Set`. Intune uses Microsoft Graph. Purview uses Security & Compliance PowerShell and needs the appropriate Exchange application permissions and Purview role assignments. Export current lab settings with a read-only identity before an apply run and review any same-name resources. The lab workflow checks sensitivity label membership on the pilot publishing policy separately because the pinned resource treats the list as additive. Verify the pilot publishing scope and Office client behavior in Purview before extending the rollout.
