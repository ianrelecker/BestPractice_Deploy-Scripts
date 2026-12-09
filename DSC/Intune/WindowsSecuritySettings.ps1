# Converted from Microsoft BestPractice_Deploy-Scripts. See DSC/README.md.
Configuration IntuneWindowsSecuritySettingsBaseline
{
    param(
        [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9-]+\.onmicrosoft\.com$')][string] $TenantId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f-]{36}$')][string] $ApplicationId,
        [Parameter(Mandatory)][ValidatePattern('^[0-9A-Fa-f]{40}$')][string] $CertificateThumbprint
    )

    Import-DscResource -ModuleName Microsoft365DSC -ModuleVersion 2.26.1104.1

    Node localhost
    {
        IntuneSettingCatalogCustomPolicyWindows10 'WindowsSecuritySettings'
        {
            Name = 'SMBTool - Windows Lock Screen and AutoPlay Pilot'
            Description = 'Unassigned pilot settings for lock screen and AutoPlay from the Microsoft Windows security baseline.'
            Platforms = 'windows10'
            Technologies = 'mdm'
            RoleScopeTagIds = @('0')
            Settings = @(
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting {
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance {
                        odataType = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                        SettingDefinitionId = 'device_vendor_msft_policy_config_devicelock_preventenablinglockscreencamera'
                        ChoiceSettingValue = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue {
                            odataType = '#microsoft.graph.deviceManagementConfigurationChoiceSettingValue'
                            Value = 'device_vendor_msft_policy_config_devicelock_preventenablinglockscreencamera_1'
                        }
                    }
                }
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting {
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance {
                        odataType = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                        SettingDefinitionId = 'device_vendor_msft_policy_config_devicelock_preventlockscreenslideshow'
                        ChoiceSettingValue = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue {
                            odataType = '#microsoft.graph.deviceManagementConfigurationChoiceSettingValue'
                            Value = 'device_vendor_msft_policy_config_devicelock_preventlockscreenslideshow_1'
                        }
                    }
                }
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting {
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance {
                        odataType = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                        SettingDefinitionId = 'device_vendor_msft_policy_config_autoplay_disallowautoplayfornonvolumedevices'
                        ChoiceSettingValue = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue {
                            odataType = '#microsoft.graph.deviceManagementConfigurationChoiceSettingValue'
                            Value = 'device_vendor_msft_policy_config_autoplay_disallowautoplayfornonvolumedevices_1'
                        }
                    }
                }
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting {
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance {
                        odataType = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                        SettingDefinitionId = 'device_vendor_msft_policy_config_autoplay_setdefaultautorunbehavior'
                        ChoiceSettingValue = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue {
                            odataType = '#microsoft.graph.deviceManagementConfigurationChoiceSettingValue'
                            Value = 'device_vendor_msft_policy_config_autoplay_setdefaultautorunbehavior_1'
                            Children = @(
                                MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance {
                                    odataType = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                                    SettingDefinitionId = 'device_vendor_msft_policy_config_autoplay_setdefaultautorunbehavior_noautorun_dropdown'
                                    ChoiceSettingValue = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue {
                                        odataType = '#microsoft.graph.deviceManagementConfigurationChoiceSettingValue'
                                        Value = 'device_vendor_msft_policy_config_autoplay_setdefaultautorunbehavior_noautorun_dropdown_1'
                                    }
                                }
                            )
                        }
                    }
                }
                MSFT_MicrosoftGraphdeviceManagementConfigurationSetting {
                    SettingInstance = MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance {
                        odataType = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                        SettingDefinitionId = 'device_vendor_msft_policy_config_autoplay_turnoffautoplay'
                        ChoiceSettingValue = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue {
                            odataType = '#microsoft.graph.deviceManagementConfigurationChoiceSettingValue'
                            Value = 'device_vendor_msft_policy_config_autoplay_turnoffautoplay_1'
                            Children = @(
                                MSFT_MicrosoftGraphDeviceManagementConfigurationSettingInstance {
                                    odataType = '#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance'
                                    SettingDefinitionId = 'device_vendor_msft_policy_config_autoplay_turnoffautoplay_autorun_box'
                                    ChoiceSettingValue = MSFT_MicrosoftGraphDeviceManagementConfigurationChoiceSettingValue {
                                        odataType = '#microsoft.graph.deviceManagementConfigurationChoiceSettingValue'
                                        Value = 'device_vendor_msft_policy_config_autoplay_turnoffautoplay_autorun_box_255'
                                    }
                                }
                            )
                        }
                    }
                }
            )
            Assignments = @()
            Ensure = 'Present'
            ApplicationId = $ApplicationId
            TenantId = $TenantId
            CertificateThumbprint = $CertificateThumbprint
        }
    }
}
