# Windows customisations shown on the Personalize page. Ported once from Win11Debloat by Raphire
# (MIT licence - see THIRD-PARTY-NOTICES.md) and written the Quietpane way: plain words, honest side
# effects, nothing that downloads, and every change recorded in a restore point for Undo.
#
# Items use the fields and action types described at the top of privacy.psd1, plus:
#   StartPins  (no parameters) - replaces this account's Start layout with the blank one in
#              assets\start\start2.bin; the old layout is copied into the restore point first.
# Items that share a Choice answer one either/or question and may set the same value; no other
# item, here or in another catalog, may change a value an item already changes.

@{
    Items = @(

        # ---------------------------------------------------------------- Taskbar
        @{
            Id          = 'tb.left'
            Group       = 'Taskbar'
            Title       = 'Move the taskbar buttons to the left'
            Short       = 'As in earlier versions of Windows.'
            Description = 'Windows 11 puts the taskbar buttons in the middle. This moves them to the left, next to Start.'
            Recommended = $false
            MinBuild    = 22000
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'TaskbarAl'; Value = 0 }
            )
        }
        @{
            Id          = 'tb.search.hide'
            Group       = 'Taskbar'
            Title       = 'Taskbar search: hide it'
            Short       = 'You can still search by pressing the Windows key and typing.'
            Description = 'How search looks on the taskbar. Only one of these can be picked. You can still search by pressing the Windows key and typing.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'taskbar-search'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search'; Name = 'SearchboxTaskbarMode'; Value = 0 }
            )
        }
        @{
            Id          = 'tb.search.icon'
            Group       = 'Taskbar'
            Title       = 'Taskbar search: show the icon only'
            Short       = 'A small magnifying glass on the taskbar.'
            Description = 'How search looks on the taskbar. Only one of these can be picked. A small magnifying glass on the taskbar.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'taskbar-search'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search'; Name = 'SearchboxTaskbarMode'; Value = 1 }
            )
        }
        @{
            Id          = 'tb.search.label'
            Group       = 'Taskbar'
            Title       = 'Taskbar search: show the icon and its label'
            Short       = 'The magnifying glass with the word Search.'
            Description = 'How search looks on the taskbar. Only one of these can be picked. The magnifying glass with the word Search.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'taskbar-search'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search'; Name = 'SearchboxTaskbarMode'; Value = 3 }
            )
        }
        @{
            Id          = 'tb.search.box'
            Group       = 'Taskbar'
            Title       = 'Taskbar search: show the full search box'
            Short       = 'The widest of the four.'
            Description = 'How search looks on the taskbar. Only one of these can be picked. The widest of the four.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'taskbar-search'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search'; Name = 'SearchboxTaskbarMode'; Value = 2 }
            )
        }
        @{
            Id          = 'tb.taskview'
            Group       = 'Taskbar'
            Title       = 'Hide the Task view button'
            Short       = 'Win+Tab still shows your windows and desktops.'
            Description = 'Removes the Task view button from the taskbar. Pressing Win+Tab still shows all your windows and virtual desktops.'
            Recommended = $false
            MinBuild    = 22000
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'ShowTaskViewButton'; Value = 0 }
            )
        }
        @{
            Id          = 'tb.chat'
            Group       = 'Taskbar'
            Title       = 'Hide the Chat button'
            Short       = 'Only on earlier versions of Windows 11.'
            Description = 'Removes the Chat (Microsoft Teams) button from the taskbar. Newer versions of Windows 11 no longer have it.'
            Recommended = $false
            MaxBuild    = 22621
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'TaskbarMn'; Value = 0 }
            )
        }
        @{
            Id          = 'tb.endtask'
            Group       = 'Taskbar'
            Title       = 'Add End task when you right-click a taskbar app'
            Short       = 'Closes a stuck app without opening Task Manager.'
            Description = 'Adds End task to the menu you get when you right-click an app on the taskbar, so a frozen app can be closed straight away. Unsaved work in that app is lost.'
            Recommended = $false
            MinBuild    = 22631
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings'; Name = 'TaskbarEndTask'; Value = 1 }
            )
        }
        @{
            Id          = 'tb.lastactive'
            Group       = 'Taskbar'
            Title       = 'Clicking a taskbar app opens its last window'
            Short       = 'Instead of showing a preview of each window.'
            Description = 'When an app has several windows open, one click on its taskbar button goes straight back to the one you used last.'
            Recommended = $false
            MinBuild    = 22000
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'LastActiveClick'; Value = 1 }
            )
        }
        @{
            Id          = 'tb.combine.always'
            Group       = 'Taskbar'
            Title       = 'Taskbar buttons: always combine them, without labels'
            Short       = 'The Windows 11 standard.'
            Description = 'How windows of the same app share the taskbar on your main screen. Only one of these can be picked. The Windows 11 standard.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'taskbar-combine'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'TaskbarGlomLevel'; Value = 0 }
            )
        }
        @{
            Id          = 'tb.combine.whenfull'
            Group       = 'Taskbar'
            Title       = 'Taskbar buttons: combine them only when it is full'
            Short       = 'Each window gets its own labelled button until space runs out.'
            Description = 'How windows of the same app share the taskbar on your main screen. Only one of these can be picked. Each window gets its own labelled button until space runs out.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'taskbar-combine'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'TaskbarGlomLevel'; Value = 1 }
            )
        }
        @{
            Id          = 'tb.combine.never'
            Group       = 'Taskbar'
            Title       = 'Taskbar buttons: never combine them'
            Short       = 'Each window always gets its own labelled button.'
            Description = 'How windows of the same app share the taskbar on your main screen. Only one of these can be picked. Each window always gets its own labelled button.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'taskbar-combine'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'TaskbarGlomLevel'; Value = 2 }
            )
        }
        @{
            Id          = 'tb.combineother.always'
            Group       = 'Taskbar'
            Title       = 'Other screens: always combine taskbar buttons'
            Short       = 'The Windows 11 standard.'
            Description = 'The same choice for the taskbar on your other screens. Only one of these can be picked. The Windows 11 standard.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'taskbar-combine-other'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'MMTaskbarGlomLevel'; Value = 0 }
            )
        }
        @{
            Id          = 'tb.combineother.whenfull'
            Group       = 'Taskbar'
            Title       = 'Other screens: combine taskbar buttons when full'
            Short       = 'Labelled buttons until space runs out.'
            Description = 'The same choice for the taskbar on your other screens. Only one of these can be picked. Labelled buttons until space runs out.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'taskbar-combine-other'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'MMTaskbarGlomLevel'; Value = 1 }
            )
        }
        @{
            Id          = 'tb.combineother.never'
            Group       = 'Taskbar'
            Title       = 'Other screens: never combine taskbar buttons'
            Short       = 'Each window always gets its own labelled button.'
            Description = 'The same choice for the taskbar on your other screens. Only one of these can be picked. Each window always gets its own labelled button.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'taskbar-combine-other'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'MMTaskbarGlomLevel'; Value = 2 }
            )
        }
        @{
            Id          = 'tb.screens.all'
            Group       = 'Taskbar'
            Title       = 'Several screens: show every app on every taskbar'
            Short       = 'The Windows 11 standard.'
            Description = 'Where app buttons appear when you use more than one screen. Only one of these can be picked. The Windows 11 standard.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'taskbar-screens'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'MMTaskbarMode'; Value = 0 }
            )
        }
        @{
            Id          = 'tb.screens.mainactive'
            Group       = 'Taskbar'
            Title       = 'Several screens: apps on main taskbar and their own'
            Short       = 'Each app shows on the main screen and its own.'
            Description = 'Where app buttons appear when you use more than one screen. Only one of these can be picked. Each app shows on the main screen and its own.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'taskbar-screens'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'MMTaskbarMode'; Value = 1 }
            )
        }
        @{
            Id          = 'tb.screens.active'
            Group       = 'Taskbar'
            Title       = 'Several screens: apps only on their own screens taskbar'
            Short       = 'Each taskbar shows only the windows on that screen.'
            Description = 'Where app buttons appear when you use more than one screen. Only one of these can be picked. Each taskbar shows only the windows on that screen.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'taskbar-screens'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'MMTaskbarMode'; Value = 2 }
            )
        }

        # ---------------------------------------------------------------- Start & Search
        @{
            Id          = 'start.clearpins'
            Group       = 'Start & Search'
            Title       = 'Remove all pinned apps from Start'
            Short       = 'Your current pins are kept in the restore point.'
            Description = 'Replaces Starts list of pinned apps with an empty one, using the blank layout file from Win11Debloat (assets\start\start2.bin). Your own layout file is copied into the restore point first, so Undo puts your pins back; Explorer then needs to start afresh, or you sign out and back in.'
            Recommended = $false
            MinBuild    = 22621
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'StartPins' }
            )
        }
        @{
            Id          = 'start.recommended'
            Group       = 'Start & Search'
            Title       = 'Hide the Recommended section in Start'
            Short       = 'Some editions of Windows ignore this, Home and Pro included.'
            Description = 'Hides the part of Start that lists recent files, new apps and suggestions. It is a policy, so the matching switch in Settings is locked while it is set. Microsoft only honours it on some editions of Windows; on others nothing changes.'
            Recommended = $false
            MinBuild    = 22621
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\Explorer'; Name = 'HideRecommendedSection'; Value = 1 }
            )
        }
        @{
            Id          = 'start.phonelink'
            Group       = 'Start & Search'
            Title       = 'Remove Phone Link from Start'
            Short       = 'Phone Link itself keeps working.'
            Description = 'Start stops showing your linked phones panel. The Phone Link app still works when you open it.'
            Recommended = $false
            MinBuild    = 22621
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Start\Companions\Microsoft.YourPhone_8wekyb3d8bbwe'; Name = 'IsEnabled'; Value = 0 }
            )
        }
        @{
            Id          = 'start.allapps.category'
            Group       = 'Start & Search'
            Title       = 'All apps in Start: group them by category'
            Short       = 'The Windows 11 standard.'
            Description = 'How the All apps part of Start is laid out. Only one of these can be picked. The Windows 11 standard.'
            Recommended = $false
            MinBuild    = 26200
            Choice      = 'start-allapps'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Start'; Name = 'AllAppsViewMode'; Value = 0 }
            )
        }
        @{
            Id          = 'start.allapps.grid'
            Group       = 'Start & Search'
            Title       = 'All apps in Start: show them as a grid'
            Short       = 'An alphabetical grid of icons.'
            Description = 'How the All apps part of Start is laid out. Only one of these can be picked. An alphabetical grid of icons.'
            Recommended = $false
            MinBuild    = 26200
            Choice      = 'start-allapps'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Start'; Name = 'AllAppsViewMode'; Value = 1 }
            )
        }
        @{
            Id          = 'start.allapps.list'
            Group       = 'Start & Search'
            Title       = 'All apps in Start: show them as a list'
            Short       = 'An alphabetical list, as in earlier versions.'
            Description = 'How the All apps part of Start is laid out. Only one of these can be picked. An alphabetical list, as in earlier versions.'
            Recommended = $false
            MinBuild    = 26200
            Choice      = 'start-allapps'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Start'; Name = 'AllAppsViewMode'; Value = 2 }
            )
        }
        @{
            Id          = 'start.webview'
            Group       = 'Start & Search'
            Title       = 'Make Windows search use less memory'
            Short       = 'Takes effect after a restart. Applies to everyone on this PC.'
            Description = 'Windows search stops using its built-in web view, which saves memory. Search still finds your apps, files and settings. This uses a Windows feature switch Microsoft does not document, so a later update may change what it does. Takes effect after a restart.'
            Recommended = $false
            MinBuild    = 22000
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\FeatureManagement\Overrides\8\1694661260'; Name = 'EnabledState'; Value = 1 }
            )
        }

        # ---------------------------------------------------------------- File Explorer
        @{
            Id          = 'fe.opens.home'
            Group       = 'File Explorer'
            Title       = 'File Explorer opens at Home'
            Short       = 'The Windows 11 standard.'
            Description = 'Where a new File Explorer window starts. Only one of these can be picked. The Windows 11 standard.'
            Recommended = $false
            Choice      = 'explorer-opens'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'LaunchTo'; Value = 2 }
            )
        }
        @{
            Id          = 'fe.opens.thispc'
            Group       = 'File Explorer'
            Title       = 'File Explorer opens at This PC'
            Short       = 'Your drives and folders first.'
            Description = 'Where a new File Explorer window starts. Only one of these can be picked. Your drives and folders first.'
            Recommended = $false
            Choice      = 'explorer-opens'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'LaunchTo'; Value = 1 }
            )
        }
        @{
            Id          = 'fe.opens.downloads'
            Group       = 'File Explorer'
            Title       = 'File Explorer opens at Downloads'
            Short       = 'Straight to what you downloaded last.'
            Description = 'Where a new File Explorer window starts. Only one of these can be picked. Straight to what you downloaded last.'
            Recommended = $false
            Choice      = 'explorer-opens'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'LaunchTo'; Value = 3 }
            )
        }
        @{
            Id          = 'fe.opens.onedrive'
            Group       = 'File Explorer'
            Title       = 'File Explorer opens at OneDrive'
            Short       = 'Only useful if you use OneDrive.'
            Description = 'Where a new File Explorer window starts. Only one of these can be picked. Only useful if you use OneDrive.'
            Recommended = $false
            Choice      = 'explorer-opens'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'LaunchTo'; Value = 4 }
            )
        }
        @{
            Id          = 'fe.extensions'
            Group       = 'File Explorer'
            Title       = 'Show file name extensions'
            Short       = 'So invoice.pdf.exe cant pass for a document.'
            Description = 'File Explorer shows the end of every file name (.pdf, .exe, .docx). This makes it much easier to spot a program pretending to be a document.'
            Recommended = $true
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'HideFileExt'; Value = 0 }
            )
        }
        @{
            Id          = 'fe.hidden'
            Group       = 'File Explorer'
            Title       = 'Show hidden files and folders'
            Short       = 'Take care not to delete what Windows hid.'
            Description = 'File Explorer also shows files and folders Windows normally hides. Windows own protected files stay hidden. Take care not to delete or move what you find.'
            Recommended = $false
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'Hidden'; Value = 1 }
            )
        }
        @{
            Id          = 'fe.gallery'
            Group       = 'File Explorer'
            Title       = 'Hide Gallery in the File Explorer side panel'
            Short       = 'Your pictures stay where they are.'
            Description = 'Removes Gallery from the list on the left of File Explorer. Nothing in your Pictures folder changes.'
            Recommended = $false
            MinBuild    = 22000
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Classes\CLSID\{e88865ea-0e1c-4e20-9aa6-edcd0212c87c}'; Name = 'System.IsPinnedToNameSpaceTree'; Value = 0 }
            )
        }
        @{
            Id          = 'fe.onedrive'
            Group       = 'File Explorer'
            Title       = 'Hide OneDrive in the File Explorer side panel'
            Short       = 'OneDrive keeps syncing; your files stay where they are.'
            Description = 'Removes OneDrive from the list on the left of File Explorer. OneDrive itself keeps running and syncing.'
            Recommended = $false
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Classes\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}'; Name = 'System.IsPinnedToNameSpaceTree'; Value = 0 }
            )
        }
        @{
            Id          = 'fe.thispcfolders'
            Group       = 'File Explorer'
            Title       = 'Show your usual folders in This PC'
            Short       = 'Desktop, Documents, Downloads, Music, Pictures and Videos.'
            Description = 'Puts your Desktop, Documents, Downloads, Music, Pictures and Videos folders back at the top of This PC, as in Windows 10.'
            Recommended = $false
            MinBuild    = 22000
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'RegDelete'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{B4BFCC3A-DB2C-424C-B029-7FE99A87C641}'; Name = 'HideIfEnabled' }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{B4BFCC3A-DB2C-424C-B029-7FE99A87C641}'; Name = 'HiddenByDefault'; Value = 0 }
                @{ Type = 'RegDelete'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{d3162b92-9365-467a-956b-92703aca08af}'; Name = 'HideIfEnabled' }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{d3162b92-9365-467a-956b-92703aca08af}'; Name = 'HiddenByDefault'; Value = 0 }
                @{ Type = 'RegDelete'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{088e3905-0323-4b02-9826-5d99428e115f}'; Name = 'HideIfEnabled' }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{088e3905-0323-4b02-9826-5d99428e115f}'; Name = 'HiddenByDefault'; Value = 0 }
                @{ Type = 'RegDelete'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{3dfdf296-dbec-4fb4-81d1-6a3438bcf4de}'; Name = 'HideIfEnabled' }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{3dfdf296-dbec-4fb4-81d1-6a3438bcf4de}'; Name = 'HiddenByDefault'; Value = 0 }
                @{ Type = 'RegDelete'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{24ad3ad4-a569-4530-98e1-ab02f9417aa8}'; Name = 'HideIfEnabled' }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{24ad3ad4-a569-4530-98e1-ab02f9417aa8}'; Name = 'HiddenByDefault'; Value = 0 }
                @{ Type = 'RegDelete'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{f86fa3ab-70d2-4fc7-9c99-fcbf05467f3a}'; Name = 'HideIfEnabled' }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{f86fa3ab-70d2-4fc7-9c99-fcbf05467f3a}'; Name = 'HiddenByDefault'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\MyComputer\NameSpace\{1CF1260C-4DD0-4ebb-811F-33C572699FDE}'; Name = 'HiddenByDefault'; Value = 0 }
            )
        }
        @{
            Id          = 'fe.letters.first'
            Group       = 'File Explorer'
            Title       = 'Drive letters: show them before the name'
            Short       = 'Such as (C:) Windows.'
            Description = 'Where File Explorer shows drive letters. Only one of these can be picked. Such as (C:) Windows.'
            Recommended = $false
            Choice      = 'drive-letters'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer'; Name = 'ShowDriveLettersFirst'; Value = 4 }
            )
        }
        @{
            Id          = 'fe.letters.last'
            Group       = 'File Explorer'
            Title       = 'Drive letters: show them after the name'
            Short       = 'The Windows standard, such as Windows (C:).'
            Description = 'Where File Explorer shows drive letters. Only one of these can be picked. The Windows standard, such as Windows (C:).'
            Recommended = $false
            Choice      = 'drive-letters'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer'; Name = 'ShowDriveLettersFirst'; Value = 0 }
            )
        }
        @{
            Id          = 'fe.letters.network'
            Group       = 'File Explorer'
            Title       = 'Drive letters: only network drives first'
            Short       = 'Other drives keep their letter after the name.'
            Description = 'Where File Explorer shows drive letters. Only one of these can be picked. Other drives keep their letter after the name.'
            Recommended = $false
            Choice      = 'drive-letters'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer'; Name = 'ShowDriveLettersFirst'; Value = 1 }
            )
        }
        @{
            Id          = 'fe.letters.hide'
            Group       = 'File Explorer'
            Title       = 'Drive letters: hide them'
            Short       = 'Drives show by name only.'
            Description = 'Where File Explorer shows drive letters. Only one of these can be picked. Drives show by name only.'
            Recommended = $false
            Choice      = 'drive-letters'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer'; Name = 'ShowDriveLettersFirst'; Value = 2 }
            )
        }
        @{
            Id          = 'fe.3dobjects'
            Group       = 'File Explorer'
            Title       = 'Hide the 3D Objects folder in This PC'
            Short       = 'The folder and anything in it stay where they are.'
            Description = 'Windows 10 only. Hides 3D Objects from This PC and the side panel. The folder itself is not touched.'
            Recommended = $false
            MaxBuild    = 21999
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FolderDescriptions\{31C0DD25-9439-4F12-BF41-7FF4EDA38722}\PropertyBag'; Name = 'ThisPCPolicy'; Value = 'Hide'; Kind = 'String' }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Explorer\FolderDescriptions\{31C0DD25-9439-4F12-BF41-7FF4EDA38722}\PropertyBag'; Name = 'ThisPCPolicy'; Value = 'Hide'; Kind = 'String' }
            )
        }
        @{
            Id          = 'fe.music'
            Group       = 'File Explorer'
            Title       = 'Hide the Music folder in This PC'
            Short       = 'The folder and your music stay where they are.'
            Description = 'Windows 10 only. Hides Music from This PC and the side panel. The folder and your music are not touched.'
            Recommended = $false
            MaxBuild    = 21999
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FolderDescriptions\{a0c69a99-21c8-4671-8703-7934162fcf1d}\PropertyBag'; Name = 'ThisPCPolicy'; Value = 'Hide'; Kind = 'String' }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Explorer\FolderDescriptions\{a0c69a99-21c8-4671-8703-7934162fcf1d}\PropertyBag'; Name = 'ThisPCPolicy'; Value = 'Hide'; Kind = 'String' }
            )
        }
        @{
            Id          = 'fe.includelibrary'
            Group       = 'File Explorer'
            Title       = 'Remove Include in library from right-click menus'
            Short       = 'Libraries themselves keep working.'
            Description = 'Windows 10 only. Removes Include in library from the menu you get when you right-click a folder.'
            Recommended = $false
            MaxBuild    = 21999
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Shell Extensions\Blocked'; Name = '{3dad6c5d-2167-4cae-9914-f99e41c12cfa}'; Value = ''; Kind = 'String' }
            )
        }
        @{
            Id          = 'fe.giveaccess'
            Group       = 'File Explorer'
            Title       = 'Remove Give access to from right-click menus'
            Short       = 'Sharing from Settings keeps working.'
            Description = 'Windows 10 only. Removes Give access to from the menu you get when you right-click a file or folder. Folders you already share stay shared.'
            Recommended = $false
            MaxBuild    = 21999
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Shell Extensions\Blocked'; Name = '{f81e9010-6ea4-11ce-a7ff-00aa003ca9f6}'; Value = ''; Kind = 'String' }
            )
        }
        @{
            Id          = 'fe.share'
            Group       = 'File Explorer'
            Title       = 'Remove Share from right-click menus'
            Short       = 'Apps can still share from their own menus.'
            Description = 'Windows 10 only. Removes Share from the menu you get when you right-click a file.'
            Recommended = $false
            MaxBuild    = 21999
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Shell Extensions\Blocked'; Name = '{e2bf9676-5f8f-435c-97eb-11607a5bedf7}'; Value = ''; Kind = 'String' }
            )
        }

        # ---------------------------------------------------------------- Appearance
        @{
            Id          = 'look.dark'
            Group       = 'Appearance'
            Title       = 'Use dark mode for Windows and apps'
            Short       = 'Apps that follow Windows switch too.'
            Description = 'Switches Windows itself and the apps that follow its setting to dark colours.'
            Recommended = $false
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Name = 'AppsUseLightTheme'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Name = 'SystemUsesLightTheme'; Value = 0 }
            )
        }
        @{
            Id          = 'look.transparency'
            Group       = 'Appearance'
            Title       = 'Turn off see-through effects'
            Short       = 'Can make an older PC feel quicker.'
            Description = 'Start, the taskbar and windows become solid instead of slightly see-through.'
            Recommended = $false
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Name = 'EnableTransparency'; Value = 0 }
            )
        }
        @{
            Id          = 'look.spotlight.on'
            Group       = 'Appearance'
            Title       = 'Desktop pictures from Windows Spotlight, with its shortcut'
            Short       = 'The Windows standard.'
            Description = 'Allows Windows Spotlight pictures on the desktop, with the Learn about this picture shortcut. Only one of these can be picked.'
            Recommended = $false
            Choice      = 'desktop-spotlight'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'RegDelete'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableSpotlightCollectionOnDesktop' }
                @{ Type = 'RegDelete'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel'; Name = '{2cc5ca98-6485-489a-920e-b3e88a6ccce3}' }
            )
        }
        @{
            Id          = 'look.spotlight.noicon'
            Group       = 'Appearance'
            Title       = 'Spotlight desktop pictures, without the desktop shortcut'
            Short       = 'The pictures keep changing; the shortcut goes.'
            Description = 'Keeps Windows Spotlight pictures on the desktop and hides the Learn about this picture shortcut. Only one of these can be picked.'
            Recommended = $false
            Choice      = 'desktop-spotlight'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'RegDelete'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableSpotlightCollectionOnDesktop' }
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel'; Name = '{2cc5ca98-6485-489a-920e-b3e88a6ccce3}'; Value = 1 }
            )
        }
        @{
            Id          = 'look.spotlight.off'
            Group       = 'Appearance'
            Title       = 'No Windows Spotlight pictures on the desktop'
            Short       = 'Your own picture stays; no tips or fun facts.'
            Description = 'Turns off Windows Spotlight for the desktop, with its tips and fun facts. It is a policy, so the matching choice in Settings is locked while it is set. Only one of these can be picked.'
            Recommended = $false
            Choice      = 'desktop-spotlight'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableSpotlightCollectionOnDesktop'; Value = 1 }
                @{ Type = 'RegDelete'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel'; Name = '{2cc5ca98-6485-489a-920e-b3e88a6ccce3}' }
            )
        }

        # ---------------------------------------------------------------- Multitasking
        @{
            Id          = 'multi.snap'
            Group       = 'Multitasking'
            Title       = 'Turn off window snapping'
            Short       = 'After you sign out and back in.'
            Description = 'Dragging a window to the edge of the screen no longer resizes it. Takes effect after you sign out and back in.'
            Recommended = $false
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Desktop'; Name = 'WindowArrangementActive'; Value = '0'; Kind = 'String' }
            )
        }
        @{
            Id          = 'multi.snapassist'
            Group       = 'Multitasking'
            Title       = 'Dont suggest other windows when you snap one'
            Short       = 'Snapping still works.'
            Description = 'After you snap a window, Windows stops offering your other windows to fill the rest of the screen.'
            Recommended = $false
            MinBuild    = 22000
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'SnapAssist'; Value = 0 }
            )
        }
        @{
            Id          = 'multi.snaplayouts'
            Group       = 'Multitasking'
            Title       = 'Hide snap layouts on the maximise button'
            Short       = 'Win+Z still shows them.'
            Description = 'Pointing at the maximise button, or dragging a window to the top of the screen, no longer shows the snap layouts.'
            Recommended = $false
            MinBuild    = 22000
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'EnableSnapBar'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'EnableSnapAssistFlyout'; Value = 0 }
            )
        }
        @{
            Id          = 'multi.alttab.none'
            Group       = 'Multitasking'
            Title       = 'Alt+Tab: show windows only, no browser tabs'
            Short       = 'One entry per window.'
            Description = 'Whether Alt+Tab and snapping list browser tabs as well as windows. Only one of these can be picked. One entry per window.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'alttab-tabs'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'MultiTaskingAltTabFilter'; Value = 3 }
            )
        }
        @{
            Id          = 'multi.alttab.three'
            Group       = 'Multitasking'
            Title       = 'Alt+Tab: show your 3 newest browser tabs'
            Short       = 'The Windows standard.'
            Description = 'Whether Alt+Tab and snapping list browser tabs as well as windows. Only one of these can be picked. The Windows standard.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'alttab-tabs'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'MultiTaskingAltTabFilter'; Value = 2 }
            )
        }
        @{
            Id          = 'multi.alttab.five'
            Group       = 'Multitasking'
            Title       = 'Alt+Tab: show your 5 newest browser tabs'
            Short       = 'A few more tabs to pick from.'
            Description = 'Whether Alt+Tab and snapping list browser tabs as well as windows. Only one of these can be picked. A few more tabs to pick from.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'alttab-tabs'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'MultiTaskingAltTabFilter'; Value = 1 }
            )
        }
        @{
            Id          = 'multi.alttab.twenty'
            Group       = 'Multitasking'
            Title       = 'Alt+Tab: show your 20 newest browser tabs'
            Short       = 'Nearly every open tab.'
            Description = 'Whether Alt+Tab and snapping list browser tabs as well as windows. Only one of these can be picked. Nearly every open tab.'
            Recommended = $false
            MinBuild    = 22000
            Choice      = 'alttab-tabs'
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'MultiTaskingAltTabFilter'; Value = 0 }
            )
        }

        # ---------------------------------------------------------------- System
        @{
            Id          = 'sys.notifications'
            Group       = 'System'
            Title       = 'Turn off all notifications'
            Short       = 'Side effect: no alerts from any app, chat apps included.'
            Description = 'Windows and every app stop showing notifications, including messages from chat apps and reminders. Side effect: you may miss things you wanted to see. Leave unticked if you rely on them.'
            Recommended = $false
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications'; Name = 'ToastEnabled'; Value = 0 }
            )
        }
        @{
            Id          = 'sys.mouse'
            Group       = 'System'
            Title       = 'Turn off mouse acceleration'
            Short       = 'The pointer moves the same at any speed.'
            Description = 'Turns off Enhance pointer precision, so the pointer moves the same distance however fast you move the mouse. Takes effect after you sign out and back in.'
            Recommended = $false
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Mouse'; Name = 'MouseSpeed'; Value = '0'; Kind = 'String' }
                @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Mouse'; Name = 'MouseThreshold1'; Value = '0'; Kind = 'String' }
                @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Mouse'; Name = 'MouseThreshold2'; Value = '0'; Kind = 'String' }
            )
        }
        @{
            Id          = 'sys.stickykeys'
            Group       = 'System'
            Title       = 'Stop the Sticky Keys pop-up after five Shift presses'
            Short       = 'Sticky Keys itself stays in Settings.'
            Description = 'Pressing Shift five times no longer opens the Sticky Keys question. You can still turn Sticky Keys on in Settings. Takes effect after you sign out and back in.'
            Recommended = $false
            MinBuild    = 26100
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Accessibility\StickyKeys'; Name = 'Flags'; Value = '506'; Kind = 'String' }
            )
        }
        @{
            Id          = 'sys.storagesense'
            Group       = 'System'
            Title       = 'Turn off Storage Sense'
            Short       = 'Windows stops clearing old files on its own.'
            Description = 'Storage Sense deletes temporary files, empties the Recycle Bin and can clear old files in Downloads by itself. With it off, nothing is removed unless you ask.'
            Recommended = $false
            MinBuild    = 22000
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy'; Name = '01'; Value = 0 }
            )
        }
        @{
            Id          = 'sys.startupdelay'
            Group       = 'System'
            Title       = 'Start sign-in apps without waiting'
            Short       = 'Side effect: an older PC may feel slow just after sign-in.'
            Description = 'Windows normally waits a little before starting the apps that open when you sign in. Without the wait they start sooner. Side effect: an older PC may feel slow for a while after you sign in.'
            Recommended = $false
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize'; Name = 'Startupdelayinmsec'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize'; Name = 'WaitForIdleState'; Value = 0 }
            )
        }
        @{
            Id          = 'sys.faststartup'
            Group       = 'System'
            Title       = 'Turn off fast startup'
            Short       = 'Shut down means fully off; starting may take longer.'
            Description = 'Fast startup keeps part of Windows saved to disk when you shut down. Turning it off makes Shut down a full shutdown, which can fix some problems with updates and dual-boot. Starting up may take a little longer.'
            Recommended = $false
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power'; Name = 'HiberbootEnabled'; Value = 0 }
            )
        }
        @{
            Id          = 'sys.lockscreen'
            Group       = 'System'
            Title       = 'Skip the lock screen'
            Short       = 'Go straight to sign-in when you start or wake.'
            Description = 'The picture screen before sign-in is skipped. Your password or PIN is still asked for. It is a policy, so the matching settings are locked while it is set.'
            Recommended = $false
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Personalization'; Name = 'NoLockScreen'; Value = 1 }
            )
        }
        @{
            Id          = 'sys.standbynet'
            Group       = 'System'
            Title       = 'Disconnect from the network while asleep'
            Short       = 'Saves battery. Mail and chat wont sync while asleep.'
            Description = 'On PCs with Modern Standby, Windows stays online while asleep. This turns that off, which saves battery. Side effect: mail, chat and updates wait until you wake the PC.'
            Recommended = $false
            MinBuild    = 22000
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Power\PowerSettings\f15576e8-98b7-4186-b944-eafa664402d9'; Name = 'ACSettingIndex'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Power\PowerSettings\f15576e8-98b7-4186-b944-eafa664402d9'; Name = 'DCSettingIndex'; Value = 0 }
            )
        }
        @{
            Id          = 'sys.settingshome'
            Group       = 'System'
            Title       = 'Hide the Home page in Settings'
            Short       = 'Settings opens at System instead.'
            Description = 'Settings no longer opens on its Home page with its cards and offers. If another program already hides pages in Settings, its list is replaced; Undo puts it back.'
            Recommended = $false
            MinBuild    = 22000
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'SettingsPageVisibility'; Value = 'hide:home'; Kind = 'String' }
            )
        }

        # ---------------------------------------------------------------- Gaming
        @{
            Id          = 'game.controller'
            Group       = 'Gaming'
            Title       = 'Dont open Game Bar with a controllers Xbox button'
            Short       = 'The button no longer opens Game Bar.'
            Description = 'Pressing the Xbox button on a game controller no longer opens Game Bar. Game Bar recording has its own setting on the Privacy page.'
            Recommended = $false
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\GameBar'; Name = 'UseNexusForGameBarEnabled'; Value = 0 }
            )
        }

        # ---------------------------------------------------------------- AI & Copilot
        @{
            Id          = 'ai.copilot'
            Group       = 'AI & Copilot'
            Title       = 'Turn off Copilot in Windows'
            Short       = 'Removing the Copilot app itself is on the Apps page.'
            Description = 'Hides Copilots taskbar button, its key and its suggestions, and removes Ask Copilot from right-click menus. It is a policy, so the matching settings are locked while it is set. The Copilot app can be removed on the Apps page.'
            Recommended = $false
            MinBuild    = 22621
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'ShowCopilotButton'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot'; Name = 'TurnOffWindowsCopilot'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot'; Name = 'TurnOffWindowsCopilot'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'CopilotPWAPin'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'TaskbarCompanion'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'ShowCopilotNudges'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Shell Extensions\Blocked'; Name = '{CB3B0003-8088-4EDE-8769-8B354AB2FF8C}'; Value = ''; Kind = 'String' }
            )
        }
        @{
            Id          = 'ai.recall'
            Group       = 'AI & Copilot'
            Title       = 'Turn off Recall and Click to Do'
            Short       = 'Windows stops saving pictures of your screen.'
            Description = 'Recall saves snapshots of your screen so you can search what you saw; Click to Do acts on what is on screen. Both are turned off and Recall is kept from being set up. It is a policy, so the matching settings are locked while it is set.'
            Recommended = $true
            MinBuild    = 22621
            RestartsExplorer = $true
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\WindowsAI'; Name = 'DisableAIDataAnalysis'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI'; Name = 'DisableAIDataAnalysis'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI'; Name = 'AllowRecallEnablement'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI'; Name = 'TurnOffSavingSnapshots'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\WindowsAI'; Name = 'DisableClickToDo'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI'; Name = 'DisableClickToDo'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'RecallPin'; Value = 0 }
            )
        }
        @{
            Id          = 'ai.service'
            Group       = 'AI & Copilot'
            Title       = 'Dont start the Windows AI service on its own'
            Short       = 'It still starts when an app asks for it.'
            Description = 'The Windows AI service (WSAIFabricSvc) is set to start only when something needs it, instead of every time Windows starts.'
            Recommended = $false
            MinBuild    = 22621
            Actions     = @(
                @{ Type = 'Service'; Name = 'WSAIFabricSvc'; StartType = 'Manual' }
            )
        }
        @{
            Id          = 'ai.edge'
            Group       = 'AI & Copilot'
            Title       = 'Microsoft Edge: turn off Copilot and AI features'
            Short       = 'The sidebar, writing help and AI search in history go.'
            Description = 'Edges Copilot sidebar, writing help, AI search in your history, AI themes and its built-in AI models are turned off, and Copilot stops reading the page you are on. Edge may show "Managed by your organization" - that only means a policy is set.'
            Recommended = $false
            MinBuild    = 22621
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'CopilotCDPPageContext'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'CopilotPageContext'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'HubsSidebarEnabled'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'Microsoft365CopilotChatIconEnabled'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'EdgeEntraCopilotPageContext'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'EdgeHistoryAISearchEnabled'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'ComposeInlineEnabled'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'GenAILocalFoundationalModelSettings'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'NewTabPageBingChatEnabled'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'BuiltInAIAPIsEnabled'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'AIGenThemesEnabled'; Value = 0 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'ShareBrowsingHistoryWithCopilotSearchAllowed'; Value = 0 }
            )
        }
        @{
            Id          = 'ai.chrome'
            Group       = 'AI & Copilot'
            Title       = 'Google Chrome: turn off Gemini and AI features'
            Short       = 'Writing help, AI search and AI autofill go.'
            Description = 'Chromes Gemini, AI mode, writing help, AI history search, tab compare, AI themes, AI autofill and its local AI model are turned off. Chrome may show "Managed by your organization" - that only means a policy is set.'
            Recommended = $false
            MinBuild    = 22621
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'AIModeSettings'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'AutofillPredictionSettings'; Value = 2 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'ChromeSuggestionsSettings'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'CreateThemesSettings'; Value = 2 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'DevToolsGenAiSettings'; Value = 2 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'FindAndFillWithGeminiSettings'; Value = 2 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'GeminiSettings'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'GeminiSparkSettings'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'GenAILocalFoundationalModelSettings'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'HelpMeWriteSettings'; Value = 2 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'HistorySearchSettings'; Value = 2 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'SearchContentSharingSettings'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'SmartTabSharingSettings'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'TabCompareSettings'; Value = 2 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'ThirdPartyAiChatSettings'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'VoiceTypingSettings'; Value = 2 }
            )
        }
        @{
            Id          = 'ai.paint'
            Group       = 'AI & Copilot'
            Title       = 'Paint: turn off its AI tools'
            Short       = 'Image Creator, Cocreator, generative fill and erase go.'
            Description = 'Paints Image Creator, Cocreator, generative fill, generative erase and background removal are turned off.'
            Recommended = $false
            MinBuild    = 22621
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint'; Name = 'DisableCocreator'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint'; Name = 'DisableGenerativeFill'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint'; Name = 'DisableImageCreator'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint'; Name = 'DisableGenerativeErase'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint'; Name = 'DisableRemoveBackground'; Value = 1 }
            )
        }
        @{
            Id          = 'ai.notepad'
            Group       = 'AI & Copilot'
            Title       = 'Notepad: turn off its AI writing help'
            Short       = 'Notepad keeps working as before.'
            Description = 'Notepads rewrite, summarise and other AI writing features are turned off.'
            Recommended = $false
            MinBuild    = 22621
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\WindowsNotepad'; Name = 'DisableAIFeatures'; Value = 1 }
            )
        }

        # ---------------------------------------------------------------- Windows Update
        @{
            Id          = 'wu.notfirst'
            Group       = 'Windows Update'
            Title       = 'Wait for new features instead of getting them first'
            Short       = 'Security updates still arrive as usual.'
            Description = 'Turns off Get the latest updates as soon as theyre available. New features and fixes that arent about security reach this PC a little later, once others have had them. Security updates are not delayed.'
            Recommended = $false
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings'; Name = 'IsContinuousInnovationOptedIn'; Value = 0 }
            )
        }
        @{
            Id          = 'wu.norestart'
            Group       = 'Windows Update'
            Title       = 'No automatic restart while youre signed in'
            Short       = 'Warning: updates wait for your restart, so restart often.'
            Description = 'Windows wont restart by itself to finish an update while you are signed in. Warning: an update that is waiting for a restart does not protect you yet, so restart when Windows asks. Windows may still restart once an updates deadline passes. This also sets Windows Update to download updates and install them on a schedule, and as a policy it locks those settings while it is set.'
            Recommended = $false
            Actions     = @(
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'; Name = 'NoAutoRebootWithLoggedOnUsers'; Value = 1 }
                @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'; Name = 'AUOptions'; Value = 4 }
            )
        }

        # ---------------------------------------------------------------- Optional features
        @{
            Id          = 'feat.sandbox'
            Group       = 'Optional features'
            Title       = 'Turn on Windows Sandbox'
            Short       = 'Pro and higher only. Takes effect after a restart.'
            Description = 'A throwaway copy of Windows for trying a program safely: everything in it is wiped when you close it. Needs Windows Pro, Enterprise or Education and virtualisation switched on in the PCs firmware. Nothing is downloaded: if Windows would need to fetch parts of it, Quietpane says so and stops. Takes effect after a restart.'
            Recommended = $false
            MinBuild    = 22483
            Actions     = @(
                @{ Type = 'WindowsFeature'; Name = 'Containers-DisposableClientVM'; State = 'Enabled' }
            )
        }
        @{
            Id          = 'feat.wsl'
            Group       = 'Optional features'
            Title       = 'Turn on Windows Subsystem for Linux'
            Short       = 'Takes effect after a restart. Then install a Linux from the Store.'
            Description = 'Runs Linux tools and programs right on Windows. Also turns on the virtual machine platform it needs. Nothing is downloaded: if Windows would need to fetch parts of it, Quietpane says so and stops. Takes effect after a restart; then install a Linux, such as Ubuntu, from the Microsoft Store.'
            Recommended = $false
            MinBuild    = 22000
            Actions     = @(
                @{ Type = 'WindowsFeature'; Name = 'VirtualMachinePlatform'; State = 'Enabled' }
                @{ Type = 'WindowsFeature'; Name = 'Microsoft-Windows-Subsystem-Linux'; State = 'Enabled' }
            )
        }
    )
}
