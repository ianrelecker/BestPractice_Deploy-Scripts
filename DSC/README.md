# Microsoft365DSC baselines

These are standard PowerShell DSC configurations for selected settings from Microsoft's [BestPractice_Deploy-Scripts baseline](https://github.com/microsoft/BestPractice_Deploy-Scripts/tree/8ee20d6bcd0134e6e832c7d5188bff5106813ced/Products). Each file can be compiled independently with the pinned Microsoft365DSC module.

| Configuration | Source settings | Initial state |
| --- | --- | --- |
| [Intune device compliance](Intune/DeviceCompliance.ps1) | Windows, iOS/iPadOS, and Android Enterprise work profile compliance policies and their immediate mark-noncompliant actions | No assignments |
| [Intune app protection](Intune/AppProtection.ps1) | Level 1 iOS/iPadOS and Android protection policies for the eight Microsoft apps in the source | No assignments |
| [Intune default compliance](Intune/DefaultCompliance.ps1) | Mark devices with no assigned compliance policy noncompliant and set the compliance status validity period to 30 days | Tenant-wide if applied independently |
| [Entra Conditional Access](Entra/ConditionalAccess.ps1) | The 12 default Business Premium policy templates, including MFA and device access policies | Report-only |
| [Purview DLP](Purview/DataLossPrevention.ps1) | Two sensitivity-label-based external sharing policies and rules for Exchange and SharePoint/OneDrive | Simulation without notifications |
| [Purview Exchange retention](Purview/ExchangeRetention.ps1) | Exchange-wide policy and a rule to retain mail for 2,555 days from creation, then delete | Policy disabled |

The port covers these six configurations. Intune enrollment, app deployment, Settings Catalog, and Apple provisioning remain in the upstream toolkit. Entra group provisioning, emergency account provisioning, migration checks, and the opt-in phishing-resistant CA template remain upstream. Purview label provisioning and publishing, Endpoint DLP, Copilot/AI controls, and tenant settings remain upstream. Endpoint and Copilot DLP use controls with no direct equivalent in the pinned resources. The Defender toolkit is outside this conversion.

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

## Review before applying

Use [Microsoft365DSC's permission guidance](https://microsoft365dsc.com/user-guide/get-started/authentication-and-permissions/) for the resources in the chosen file. For example, the following calculates application permissions for updating Windows device compliance. Use `-AccessType Read` for a separate read-only identity.

```powershell
Get-M365DSCCompiledPermissionList `
    -ResourceNameList IntuneDeviceCompliancePolicyWindows10 `
    -PermissionType Application -AccessType Update
```

Verify group membership and label IDs against the target tenant before applying. Check for same-name policies first. A matching policy can be updated in place, and the empty Intune compliance and app protection assignments can clear its existing assignments. Review the tenant-wide default compliance setting separately, particularly where Conditional Access requires compliant devices.

Set up the [Microsoft365DSC deployment prerequisites](https://microsoft365dsc.com/user-guide/get-started/prerequisites/) and use the [standard deployment procedure](https://microsoft365dsc.com/user-guide/get-started/deploying-configurations/) against a pilot tenant after review. Verify device assignments in Intune, report-only results in Entra sign-in logs, and simulation results in Purview before changing the initial states. For retention, confirm the policy is disabled and verify the scope and deletion behavior before enabling it.
