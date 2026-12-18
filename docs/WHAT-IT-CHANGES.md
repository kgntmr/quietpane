# What Quietpane changes

Everything Quietpane can change on your PC from its Privacy, Personalize and Brands pages, in plain terms. Nothing is changed until you tick it and press **Apply**, and every change is saved first so you can put it back from the **Undo** page.

This list is written from the same files the app reads (`src/catalog`), so you can check it against the source. Apps, Startup, Free up space, Safety scan and Network choose from what is actually on your PC, so they are not listed here.

## Privacy

### What Windows sends to Microsoft

| Setting | What it changes |
|---|---|
| **Stop Windows sending diagnostic data** - The main switch. Windows works the same without it. | `service DiagTrack set to Disabled`<br>`service dmwappushservice set to Disabled` |
| **Keep diagnostic data to the minimum** - Also stops "give us feedback" notifications. | `registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection\AllowTelemetry = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection\DoNotShowFeedbackNotifications = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection\LimitDiagnosticLogCollection = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection\LimitDumpCollection = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection\AllowDeviceNameInTelemetry = 0`<br>`registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection\AllowTelemetry = 0` |
| **Switch off data-collection background tasks** - Switched off, never deleted. | `scheduled task \Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser* disabled`<br>`scheduled task \Microsoft\Windows\Application Experience\MareBackup disabled`<br>`scheduled task \Microsoft\Windows\Application Experience\ProgramDataUpdater disabled`<br>`scheduled task \Microsoft\Windows\Customer Experience Improvement Program\* disabled`<br>`scheduled task \Microsoft\Windows\Autochk\Proxy disabled`<br>`scheduled task \Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector disabled`<br>`scheduled task \Microsoft\Windows\Device Information\* disabled`<br>`scheduled task \Microsoft\Windows\DiskFootprint\Diagnostics disabled`<br>`scheduled task \Microsoft\Windows\Feedback\Siuf\* disabled`<br>`scheduled task \Microsoft\Windows\Flighting\FeatureConfig\UsageData* disabled`<br>`scheduled task \Microsoft\Windows\Flighting\FeatureConfig\GovernedFeatureUsageProcessing disabled`<br>`scheduled task \Microsoft\Windows\Windows Error Reporting\QueueReporting disabled`<br>`scheduled task \Microsoft\Windows\Sustainability\* disabled`<br>`scheduled task \Microsoft\Windows\PerformanceTrace\* disabled`<br>`scheduled task \Microsoft\Windows\Power Efficiency Diagnostics\AnalyzeSystem disabled`<br>`scheduled task \Microsoft\Windows\ConsentUX\UnifiedConsent\UnifiedConsentSyncTask disabled`<br>`scheduled task \Microsoft\Windows\Diagnosis\UnexpectedCodepath disabled`<br>`scheduled task \Microsoft\Windows\Maps\MapsToastTask disabled` |
| **Stop sending crash reports to Microsoft** - Programs behave the same; the reports just stay here. | `service WerSvc set to Disabled`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting\Disabled = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting\DontSendAdditionalData = 1`<br>`registry HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting\Disabled = 1` |
| **Turn off Windows 11 usage and health reporting** - Skipped if your Windows doesn't have it. | `service wuqisvc set to Disabled`<br>`service whesvc set to Disabled` |
| **Turn off older Windows data collectors** - Leftovers from earlier versions of Windows. | `registry HKLM:\SOFTWARE\Policies\Microsoft\SQMClient\Windows\CEIPEnable = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat\AITEnable = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat\DisableUAR = 1` |
| **Stop sharing handwriting samples** - Your pen writing stays on this PC. | `registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\TabletPC\PreventHandwritingDataSharing = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\HandwritingErrorReports\PreventHandwritingErrorReports = 1` |

### Privacy

| Setting | What it changes |
|---|---|
| **Turn off the advertising ID** - Apps can't follow you around for ads. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo\Enabled = 0`<br>`registry HKCU:\Control Panel\International\User Profile\HttpAcceptLanguageOptOut = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo\DisabledByGroupPolicy = 1` |
| **Turn off tips and ads based on your data** - Microsoft stops personalising what it shows you. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy\TailoredExperiencesWithDiagnosticDataEnabled = 0`<br>`registry HKCU:\Software\Policies\Microsoft\Windows\CloudContent\DisableTailoredExperiencesWithDiagnosticData = 1` |
| **Turn off activity history** - Windows stops recording what you open. | `registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\System\PublishUserActivities = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\System\UploadUserActivities = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\System\EnableActivityFeed = 0` |
| **Never ask for feedback** - No more survey pop-ups. | `registry HKCU:\Software\Microsoft\Siuf\Rules\NumberOfSIUFInPeriod = 0`<br>`registry HKCU:\Software\Microsoft\Siuf\Rules\PeriodInNanoSeconds = 0` |
| **Turn off typing personalisation** - Side effect: word suggestions learn less from you. | `registry HKCU:\Software\Microsoft\InputPersonalization\RestrictImplicitTextCollection = 1`<br>`registry HKCU:\Software\Microsoft\InputPersonalization\RestrictImplicitInkCollection = 1`<br>`registry HKCU:\Software\Microsoft\InputPersonalization\TrainedDataStore\HarvestContacts = 0`<br>`registry HKCU:\Software\Microsoft\Personalization\Settings\AcceptedPrivacyPolicy = 0`<br>`registry HKCU:\Software\Microsoft\Input\TIPC\Enabled = 0` |
| **Stop Windows tracking which apps you open** - Side effect: Start no longer lists your most used apps. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\Start_TrackProgs = 0` |
| **Turn off online speech recognition** - Side effect: voice typing (Win+H) stops working. | `registry HKCU:\Software\Microsoft\Speech_OneCore\Settings\OnlineSpeechPrivacy\HasAccepted = 0` |
| **Stop syncing your clipboard and apps across devices** - Side effect: Phone Link's "continue on PC" stops. | `registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\System\AllowCrossDeviceClipboard = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\CrossDeviceResume\Configuration\IsResumeAllowed = 0` |
| **Stop sharing Windows updates with other PCs** - Updates still download normally. | `registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization\DODownloadMode = 0` |
| **Turn off location for all apps** - Side effect: weather, maps and Find my device may stop. | `registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location\Value = Deny` |
| **Turn off Find my device** - Side effect: you can't locate this PC if it's lost. | `registry HKLM:\SOFTWARE\Policies\Microsoft\FindMyDevice\AllowFindMyDevice = 0` |

### Ads, tips & suggestions

| Setting | What it changes |
|---|---|
| **Stop Windows installing promoted apps** - Like games you never asked for turning up in Start. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\ContentDeliveryAllowed = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\OemPreInstalledAppsEnabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\PreInstalledAppsEnabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\PreInstalledAppsEverEnabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\SilentInstalledAppsEnabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\SystemPaneSuggestionsEnabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\FeatureManagementEnabled = 0` |
| **Turn off tips and "finish setting up" nags** - Big updates can bring these back. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\SoftLandingEnabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\SubscribedContent-310093Enabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\SubscribedContent-338388Enabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\SubscribedContent-338389Enabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\SubscribedContent-353694Enabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\SubscribedContent-353696Enabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\SubscribedContent-353698Enabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement\ScoobeSystemSettingEnabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\SubscribedContent-338393Enabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\SystemSettings\AccountNotifications\EnableAccountNotifications = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\ShowSyncProviderNotifications = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.SystemToast.Suggested\Enabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.SystemToast.BackupReminder\Enabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Mobility\OptedIn = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\CDP\EnablePromotionalAppsForShare = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent\DisableConsumerAccountStateContent = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent\DisableCopilotPinScreen = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent\DisableGetStarted = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer\HideRecommendedPersonalizedSites = 1`<br>`scheduled task \SoftLanding\** disabled` |
| **Turn off ads on the lock screen** - Your lock-screen picture stays. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\RotatingLockScreenOverlayEnabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\SubscribedContent-338387Enabled = 0` |
| **Turn off Start menu recommendations** - No promoted apps or account nags in Start. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\Start_IrisRecommendations = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\Start_AccountNotifications = 0` |
| **Turn off web results in Start search** - Search looks at your PC only. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings\IsDynamicSearchBoxEnabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Search\BingSearchEnabled = 0` |
| **Stop showing recently opened files** - Side effect: they vanish from Start and File Explorer. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\Start_TrackDocs = 0` |

### Background services

| Setting | What it changes |
|---|---|
| **Turn off offline map downloads** - Only needed for offline maps. | `service MapsBroker set to Disabled` |
| **Turn off printing** - Only if you never print - not even to PDF. | `service Spooler set to Disabled` |
| **Turn off Game Bar recording** - Also stops Game Bar pop-ups after removing Xbox apps. | `registry HKCU:\System\GameConfigStore\GameDVR_Enabled = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR\AppCaptureEnabled = 0` |
| **Turn off Xbox services** - Only if you don't play Xbox or Game Pass games. | `service XblAuthManager set to Disabled`<br>`service XblGameSave set to Disabled`<br>`service XboxNetApiSvc set to Disabled`<br>`scheduled task \Microsoft\XblGameSave\* disabled` |

### Browsers & other software

| Setting | What it changes |
|---|---|
| **Microsoft Edge: stop data sharing and shopping pop-ups** - Edge may then say "Managed by your organization" - that's fine. | `registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\DiagnosticData = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\PersonalizationReportingEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\UserFeedbackAllowed = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\EdgeShoppingAssistantEnabled = 0` |
| **Microsoft Edge: turn off ads and suggestions** - A plain new tab page, and no Rewards or default-browser nags. | `registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\NewTabPageContentEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\NewTabPageHideDefaultTopSites = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\TabServicesEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\AlternateErrorPagesEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\ShowRecommendationsEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\WalletDonationEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\HideFirstRunExperience = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\ShowMicrosoftRewards = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\DefaultBrowserSettingEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\DefaultBrowserSettingsCampaignEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\SpotlightExperiencesAndRecommendationsEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\ShowAcrobatSubscriptionButton = 0` |
| **Brave: turn off VPN, wallet, AI chat and rewards** - Browsing stays the same. Harmless if Brave isn't installed. | `registry HKLM:\SOFTWARE\Policies\BraveSoftware\Brave\BraveVPNDisabled = 1`<br>`registry HKLM:\SOFTWARE\Policies\BraveSoftware\Brave\BraveWalletDisabled = 1`<br>`registry HKLM:\SOFTWARE\Policies\BraveSoftware\Brave\BraveAIChatEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\BraveSoftware\Brave\BraveRewardsDisabled = 1`<br>`registry HKLM:\SOFTWARE\Policies\BraveSoftware\Brave\BraveTalkDisabled = 1`<br>`registry HKLM:\SOFTWARE\Policies\BraveSoftware\Brave\BraveNewsDisabled = 1` |
| **Google Chrome: stop usage and crash reports** - Chrome may then say "Managed by your organization" - that's fine. | `registry HKLM:\SOFTWARE\Policies\Google\Chrome\MetricsReportingEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\ChromeCleanupEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\ChromeCleanupReportingEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\UrlKeyedAnonymizedDataCollectionEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\UserFeedbackAllowed = 0` |
| **Microsoft Office: stop optional data sharing** - Harmless if Office isn't installed. | `registry HKCU:\Software\Policies\Microsoft\Office\Common\ClientTelemetry\DisableTelemetry = 1`<br>`registry HKCU:\Software\Policies\Microsoft\Office\Common\ClientTelemetry\SendTelemetry = 3` |
| **Intel: turn off its reporting service** - Graphics and cooling are untouched. | `service dptftcs set to Disabled` |
| **Visual Studio Code: stop data sharing** - Your settings file is backed up first. | `VS Code telemetry setting turned off` |
| **Developer tools: stop .NET and PowerShell data sharing** - Harmless if you don't use them. | `environment variable DOTNET_CLI_TELEMETRY_OPTOUT = 1`<br>`environment variable POWERSHELL_TELEMETRY_OPTOUT = 1` |

## Personalize

### Taskbar

| Setting | What it changes |
|---|---|
| **Move the taskbar buttons to the left** - As in earlier versions of Windows. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarAl = 0` |
| **Taskbar search: hide it** - You can still search by pressing the Windows key and typing. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Search\SearchboxTaskbarMode = 0` |
| **Taskbar search: show the icon only** - A small magnifying glass on the taskbar. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Search\SearchboxTaskbarMode = 1` |
| **Taskbar search: show the icon and its label** - The magnifying glass with the word Search. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Search\SearchboxTaskbarMode = 3` |
| **Taskbar search: show the full search box** - The widest of the four. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Search\SearchboxTaskbarMode = 2` |
| **Hide the Task view button** - Win+Tab still shows your windows and desktops. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\ShowTaskViewButton = 0` |
| **Hide the Chat button** - Only on earlier versions of Windows 11. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarMn = 0` |
| **Add End task when you right-click a taskbar app** - Closes a stuck app without opening Task Manager. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings\TaskbarEndTask = 1` |
| **Clicking a taskbar app opens its last window** - Instead of showing a preview of each window. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\LastActiveClick = 1` |
| **Taskbar buttons: always combine them, without labels** - The Windows 11 standard. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarGlomLevel = 0` |
| **Taskbar buttons: combine them only when it is full** - Each window gets its own labelled button until space runs out. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarGlomLevel = 1` |
| **Taskbar buttons: never combine them** - Each window always gets its own labelled button. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarGlomLevel = 2` |
| **Other screens: always combine taskbar buttons** - The Windows 11 standard. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\MMTaskbarGlomLevel = 0` |
| **Other screens: combine taskbar buttons when full** - Labelled buttons until space runs out. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\MMTaskbarGlomLevel = 1` |
| **Other screens: never combine taskbar buttons** - Each window always gets its own labelled button. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\MMTaskbarGlomLevel = 2` |
| **Several screens: show every app on every taskbar** - The Windows 11 standard. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\MMTaskbarMode = 0` |
| **Several screens: apps on main taskbar and their own** - Each app shows on the main screen and its own. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\MMTaskbarMode = 1` |
| **Several screens: apps only on their own screens taskbar** - Each taskbar shows only the windows on that screen. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\MMTaskbarMode = 2` |

### Start & Search

| Setting | What it changes |
|---|---|
| **Remove all pinned apps from Start** - Your current pins are kept in the restore point. | `Start menu pins` |
| **Hide the Recommended section in Start** - Some editions of Windows ignore this, Home and Pro included. | `registry HKCU:\Software\Policies\Microsoft\Windows\Explorer\HideRecommendedSection = 1` |
| **Remove Phone Link from Start** - Phone Link itself keeps working. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Start\Companions\Microsoft.YourPhone_8wekyb3d8bbwe\IsEnabled = 0` |
| **All apps in Start: group them by category** - The Windows 11 standard. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Start\AllAppsViewMode = 0` |
| **All apps in Start: show them as a grid** - An alphabetical grid of icons. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Start\AllAppsViewMode = 1` |
| **All apps in Start: show them as a list** - An alphabetical list, as in earlier versions. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Start\AllAppsViewMode = 2` |
| **Make Windows search use less memory** - Takes effect after a restart. Applies to everyone on this PC. | `registry HKLM:\SYSTEM\CurrentControlSet\Control\FeatureManagement\Overrides\8\1694661260\EnabledState = 1` |

### File Explorer

| Setting | What it changes |
|---|---|
| **File Explorer opens at Home** - The Windows 11 standard. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\LaunchTo = 2` |
| **File Explorer opens at This PC** - Your drives and folders first. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\LaunchTo = 1` |
| **File Explorer opens at Downloads** - Straight to what you downloaded last. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\LaunchTo = 3` |
| **File Explorer opens at OneDrive** - Only useful if you use OneDrive. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\LaunchTo = 4` |
| **Show file name extensions** - So invoice.pdf.exe cant pass for a document. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\HideFileExt = 0` |
| **Show hidden files and folders** - Take care not to delete what Windows hid. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\Hidden = 1` |
| **Hide Gallery in the File Explorer side panel** - Your pictures stay where they are. | `registry HKCU:\Software\Classes\CLSID\{e88865ea-0e1c-4e20-9aa6-edcd0212c87c}\System.IsPinnedToNameSpaceTree = 0` |
| **Hide OneDrive in the File Explorer side panel** - OneDrive keeps syncing; your files stay where they are. | `registry HKCU:\Software\Classes\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}\System.IsPinnedToNameSpaceTree = 0` |
| **Show your usual folders in This PC** - Desktop, Documents, Downloads, Music, Pictures and Videos. | `registry value HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{B4BFCC3A-DB2C-424C-B029-7FE99A87C641}\HideIfEnabled removed`<br>`registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{B4BFCC3A-DB2C-424C-B029-7FE99A87C641}\HiddenByDefault = 0`<br>`registry value HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{d3162b92-9365-467a-956b-92703aca08af}\HideIfEnabled removed`<br>`registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{d3162b92-9365-467a-956b-92703aca08af}\HiddenByDefault = 0`<br>`registry value HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{088e3905-0323-4b02-9826-5d99428e115f}\HideIfEnabled removed`<br>`registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{088e3905-0323-4b02-9826-5d99428e115f}\HiddenByDefault = 0`<br>`registry value HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{3dfdf296-dbec-4fb4-81d1-6a3438bcf4de}\HideIfEnabled removed`<br>`registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{3dfdf296-dbec-4fb4-81d1-6a3438bcf4de}\HiddenByDefault = 0`<br>`registry value HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{24ad3ad4-a569-4530-98e1-ab02f9417aa8}\HideIfEnabled removed`<br>`registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{24ad3ad4-a569-4530-98e1-ab02f9417aa8}\HiddenByDefault = 0`<br>`registry value HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{f86fa3ab-70d2-4fc7-9c99-fcbf05467f3a}\HideIfEnabled removed`<br>`registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{f86fa3ab-70d2-4fc7-9c99-fcbf05467f3a}\HiddenByDefault = 0`<br>`registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{1CF1260C-4DD0-4ebb-811F-33C572699FDE}\HiddenByDefault = 0` |
| **Drive letters: show them before the name** - Such as (C:) Windows. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\ShowDriveLettersFirst = 4` |
| **Drive letters: show them after the name** - The Windows standard, such as Windows (C:). | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\ShowDriveLettersFirst = 0` |
| **Drive letters: only network drives first** - Other drives keep their letter after the name. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\ShowDriveLettersFirst = 1` |
| **Drive letters: hide them** - Drives show by name only. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\ShowDriveLettersFirst = 2` |
| **Hide the 3D Objects folder in This PC** - The folder and anything in it stay where they are. | `registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FolderDescriptions\{31C0DD25-9439-4F12-BF41-7FF4EDA38722}\PropertyBag\ThisPCPolicy = Hide`<br>`registry HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Explorer\FolderDescriptions\{31C0DD25-9439-4F12-BF41-7FF4EDA38722}\PropertyBag\ThisPCPolicy = Hide` |
| **Hide the Music folder in This PC** - The folder and your music stay where they are. | `registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FolderDescriptions\{a0c69a99-21c8-4671-8703-7934162fcf1d}\PropertyBag\ThisPCPolicy = Hide`<br>`registry HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Explorer\FolderDescriptions\{a0c69a99-21c8-4671-8703-7934162fcf1d}\PropertyBag\ThisPCPolicy = Hide` |
| **Remove Include in library from right-click menus** - Libraries themselves keep working. | `registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Shell Extensions\Blocked\{3dad6c5d-2167-4cae-9914-f99e41c12cfa} = ` |
| **Remove Give access to from right-click menus** - Sharing from Settings keeps working. | `registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Shell Extensions\Blocked\{f81e9010-6ea4-11ce-a7ff-00aa003ca9f6} = ` |
| **Remove Share from right-click menus** - Apps can still share from their own menus. | `registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Shell Extensions\Blocked\{e2bf9676-5f8f-435c-97eb-11607a5bedf7} = ` |

### Appearance

| Setting | What it changes |
|---|---|
| **Use dark mode for Windows and apps** - Apps that follow Windows switch too. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize\AppsUseLightTheme = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize\SystemUsesLightTheme = 0` |
| **Turn off see-through effects** - Can make an older PC feel quicker. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize\EnableTransparency = 0` |
| **Desktop pictures from Windows Spotlight, with its shortcut** - The Windows standard. | `registry value HKCU:\Software\Policies\Microsoft\Windows\CloudContent\DisableSpotlightCollectionOnDesktop removed`<br>`registry value HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel\{2cc5ca98-6485-489a-920e-b3e88a6ccce3} removed` |
| **Spotlight desktop pictures, without the desktop shortcut** - The pictures keep changing; the shortcut goes. | `registry value HKCU:\Software\Policies\Microsoft\Windows\CloudContent\DisableSpotlightCollectionOnDesktop removed`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel\{2cc5ca98-6485-489a-920e-b3e88a6ccce3} = 1` |
| **No Windows Spotlight pictures on the desktop** - Your own picture stays; no tips or fun facts. | `registry HKCU:\Software\Policies\Microsoft\Windows\CloudContent\DisableSpotlightCollectionOnDesktop = 1`<br>`registry value HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel\{2cc5ca98-6485-489a-920e-b3e88a6ccce3} removed` |

### Multitasking

| Setting | What it changes |
|---|---|
| **Turn off window snapping** - After you sign out and back in. | `registry HKCU:\Control Panel\Desktop\WindowArrangementActive = 0` |
| **Dont suggest other windows when you snap one** - Snapping still works. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\SnapAssist = 0` |
| **Hide snap layouts on the maximise button** - Win+Z still shows them. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\EnableSnapBar = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\EnableSnapAssistFlyout = 0` |
| **Alt+Tab: show windows only, no browser tabs** - One entry per window. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\MultiTaskingAltTabFilter = 3` |
| **Alt+Tab: show your 3 newest browser tabs** - The Windows standard. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\MultiTaskingAltTabFilter = 2` |
| **Alt+Tab: show your 5 newest browser tabs** - A few more tabs to pick from. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\MultiTaskingAltTabFilter = 1` |
| **Alt+Tab: show your 20 newest browser tabs** - Nearly every open tab. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\MultiTaskingAltTabFilter = 0` |

### System

| Setting | What it changes |
|---|---|
| **Turn off all notifications** - Side effect: no alerts from any app, chat apps included. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications\ToastEnabled = 0` |
| **Turn off mouse acceleration** - The pointer moves the same at any speed. | `registry HKCU:\Control Panel\Mouse\MouseSpeed = 0`<br>`registry HKCU:\Control Panel\Mouse\MouseThreshold1 = 0`<br>`registry HKCU:\Control Panel\Mouse\MouseThreshold2 = 0` |
| **Stop the Sticky Keys pop-up after five Shift presses** - Sticky Keys itself stays in Settings. | `registry HKCU:\Control Panel\Accessibility\StickyKeys\Flags = 506` |
| **Turn off Storage Sense** - Windows stops clearing old files on its own. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy\01 = 0` |
| **Start sign-in apps without waiting** - Side effect: an older PC may feel slow just after sign-in. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize\Startupdelayinmsec = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize\WaitForIdleState = 0` |
| **Turn off fast startup** - Shut down means fully off; starting may take longer. | `registry HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power\HiberbootEnabled = 0` |
| **Skip the lock screen** - Go straight to sign-in when you start or wake. | `registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\Personalization\NoLockScreen = 1` |
| **Disconnect from the network while asleep** - Saves battery. Mail and chat wont sync while asleep. | `registry HKLM:\SOFTWARE\Policies\Microsoft\Power\PowerSettings\f15576e8-98b7-4186-b944-eafa664402d9\ACSettingIndex = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Power\PowerSettings\f15576e8-98b7-4186-b944-eafa664402d9\DCSettingIndex = 0` |
| **Hide the Home page in Settings** - Settings opens at System instead. | `registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer\SettingsPageVisibility = hide:home` |

### Gaming

| Setting | What it changes |
|---|---|
| **Dont open Game Bar with a controllers Xbox button** - The button no longer opens Game Bar. | `registry HKCU:\Software\Microsoft\GameBar\UseNexusForGameBarEnabled = 0` |

### AI & Copilot

| Setting | What it changes |
|---|---|
| **Turn off Copilot in Windows** - Removing the Copilot app itself is on the Apps page. | `registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\ShowCopilotButton = 0`<br>`registry HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot\TurnOffWindowsCopilot = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot\TurnOffWindowsCopilot = 1`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\CopilotPWAPin = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarCompanion = 0`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\ShowCopilotNudges = 0`<br>`registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Shell Extensions\Blocked\{CB3B0003-8088-4EDE-8769-8B354AB2FF8C} = ` |
| **Turn off Recall and Click to Do** - Windows stops saving pictures of your screen. | `registry HKCU:\Software\Policies\Microsoft\Windows\WindowsAI\DisableAIDataAnalysis = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI\DisableAIDataAnalysis = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI\AllowRecallEnablement = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI\TurnOffSavingSnapshots = 1`<br>`registry HKCU:\Software\Policies\Microsoft\Windows\WindowsAI\DisableClickToDo = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI\DisableClickToDo = 1`<br>`registry HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\RecallPin = 0` |
| **Dont start the Windows AI service on its own** - It still starts when an app asks for it. | `service WSAIFabricSvc set to Manual` |
| **Microsoft Edge: turn off Copilot and AI features** - The sidebar, writing help and AI search in history go. | `registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\CopilotCDPPageContext = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\CopilotPageContext = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\HubsSidebarEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\Microsoft365CopilotChatIconEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\EdgeEntraCopilotPageContext = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\EdgeHistoryAISearchEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\ComposeInlineEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\GenAILocalFoundationalModelSettings = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\NewTabPageBingChatEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\BuiltInAIAPIsEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\AIGenThemesEnabled = 0`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Edge\ShareBrowsingHistoryWithCopilotSearchAllowed = 0` |
| **Google Chrome: turn off Gemini and AI features** - Writing help, AI search and AI autofill go. | `registry HKLM:\SOFTWARE\Policies\Google\Chrome\AIModeSettings = 1`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\AutofillPredictionSettings = 2`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\ChromeSuggestionsSettings = 1`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\CreateThemesSettings = 2`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\DevToolsGenAiSettings = 2`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\FindAndFillWithGeminiSettings = 2`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\GeminiSettings = 1`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\GeminiSparkSettings = 1`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\GenAILocalFoundationalModelSettings = 1`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\HelpMeWriteSettings = 2`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\HistorySearchSettings = 2`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\SearchContentSharingSettings = 1`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\SmartTabSharingSettings = 1`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\TabCompareSettings = 2`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\ThirdPartyAiChatSettings = 1`<br>`registry HKLM:\SOFTWARE\Policies\Google\Chrome\VoiceTypingSettings = 2` |
| **Paint: turn off its AI tools** - Image Creator, Cocreator, generative fill and erase go. | `registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint\DisableCocreator = 1`<br>`registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint\DisableGenerativeFill = 1`<br>`registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint\DisableImageCreator = 1`<br>`registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint\DisableGenerativeErase = 1`<br>`registry HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint\DisableRemoveBackground = 1` |
| **Notepad: turn off its AI writing help** - Notepad keeps working as before. | `registry HKLM:\SOFTWARE\Policies\WindowsNotepad\DisableAIFeatures = 1` |

### Windows Update

| Setting | What it changes |
|---|---|
| **Wait for new features instead of getting them first** - Security updates still arrive as usual. | `registry HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings\IsContinuousInnovationOptedIn = 0` |
| **No automatic restart while youre signed in** - Warning: updates wait for your restart, so restart often. | `registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU\NoAutoRebootWithLoggedOnUsers = 1`<br>`registry HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU\AUOptions = 4` |

### Optional features

| Setting | What it changes |
|---|---|
| **Turn on Windows Sandbox** - Pro and higher only. Takes effect after a restart. | `Windows feature Containers-DisposableClientVM set to Enabled` |
| **Turn on Windows Subsystem for Linux** - Takes effect after a restart. Then install a Linux from the Store. | `Windows feature VirtualMachinePlatform set to Enabled`<br>`Windows feature Microsoft-Windows-Subsystem-Linux set to Enabled` |

## Brand software

### NVIDIA

| Setting | What it changes |
|---|---|
| **Stop NVIDIA sending usage data and surveys** -  | `tracking addresses added to the hosts file` |
| **Turn on NVIDIA's own "do not collect" settings** -  | `registry HKLM:\SOFTWARE\NVIDIA Corporation\NvControlPanel2\Client\OptInOrOutPreference = 0`<br>`registry HKLM:\SOFTWARE\NVIDIA Corporation\Global\FTS\EnableRID44231 = 0`<br>`registry HKLM:\SOFTWARE\NVIDIA Corporation\Global\FTS\EnableRID64640 = 0`<br>`registry HKLM:\SOFTWARE\NVIDIA Corporation\Global\FTS\EnableRID66610 = 0` |

### Intel

| Setting | What it changes |
|---|---|
| **Stop Intel's tuning telemetry service** -  | `service dptftcs set to Disabled` |
| **Stop Intel Driver & Support Assistant running in the background** -  | `service DSAService set to Disabled`<br>`service DSAUpdateService set to Disabled` |

### AMD

| Setting | What it changes |
|---|---|
| **Stop AMD sending crash reports** -  | `service AMD Crash Defender Service set to Disabled` |
| **Stop AMD Software opening at sign-in** -  | `scheduled task \StartCN disabled` |

### MSI

| Setting | What it changes |
|---|---|
| **Stop MSI's event reporting service** -  | `service MSI Sendevsvc set to Disabled` |
| **Stop MSI Center checking for updates in the background** -  | `scheduled task \OneDC_Updater disabled` |

### ASUS

| Setting | What it changes |
|---|---|
| **Stop ASUS analysing and diagnosing in the background** -  | `service ASUSSystemAnalysis set to Disabled`<br>`service ASUSSystemDiagnosis set to Disabled` |
| **Stop the ASUS software updater running in the background** -  | `service ASUSSoftwareManager set to Disabled` |

### Dell

| Setting | What it changes |
|---|---|
| **Stop Dell Data Vault collecting information** -  | `service DellDataVault set to Disabled`<br>`service DDVDataCollector set to Disabled`<br>`service DDVCollectorSvcApi set to Disabled` |
| **Stop SupportAssist scanning in the background** -  | `service SupportAssistAgent set to Disabled` |

### HP

| Setting | What it changes |
|---|---|
| **Stop HP Analytics collecting usage data** -  | `service HpTouchpointAnalyticsService set to Disabled` |
| **Stop HP Support Assistant running in the background** -  | `service HPSupportSolutionsFrameworkService set to Disabled` |

### Lenovo

| Setting | What it changes |
|---|---|
| **Stop the Lenovo background controller** -  | `service ImControllerService set to Disabled` |
| **Stop Lenovo Vantage running in the background** -  | `service LenovoVantageService set to Disabled` |

### Acer

| Setting | What it changes |
|---|---|
| **Stop Acer Care Center running in the background** -  | `service ACCSvc set to Disabled` |

