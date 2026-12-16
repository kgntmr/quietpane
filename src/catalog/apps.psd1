# Built-in / pre-installed apps offered in the "Remove bloat apps" tab.
# Only apps that are actually installed are shown. Anything matching the protected list in the
# module (Store, Camera, Photos, Calculator, Notepad, Paint, Snipping Tool, Terminal, codecs,
# runtimes, driver control panels...) is never offered, even if added here by mistake.
#
# Name        Appx package name (wildcards allowed)
# Recommended $true = ticked by "Select recommended"
# Removed apps can be reinstalled from the Microsoft Store.

@{
    Items = @(
        @{ Name = 'Microsoft.BingNews';                  Title = 'Microsoft News';                     Recommended = $true;  Description = 'News feed app.' }
        @{ Name = 'Microsoft.BingWeather';               Title = 'Weather';                            Recommended = $false; Description = 'Weather app. Keep it if you use it.' }
        @{ Name = 'Microsoft.BingSearch';                Title = 'Bing Search';                        Recommended = $true;  Description = 'Bing search integration app.' }
        @{ Name = 'Microsoft.GetHelp';                   Title = 'Get Help';                           Recommended = $false; Description = 'Microsoft support chat app. Some Windows 11 troubleshooters need it.' }
        @{ Name = 'Microsoft.Getstarted';                Title = 'Tips';                               Recommended = $true;  Description = 'Windows tips app.' }
        @{ Name = 'Microsoft.MicrosoftSolitaireCollection'; Title = 'Solitaire Collection';            Recommended = $true;  Description = 'Ad-supported card games.' }
        @{ Name = 'Microsoft.People';                    Title = 'People';                             Recommended = $true;  Description = 'Legacy contacts app.' }
        @{ Name = 'Microsoft.WindowsFeedbackHub';        Title = 'Feedback Hub';                       Recommended = $true;  Description = 'Sends feedback and diagnostics to Microsoft.' }
        @{ Name = 'Microsoft.549981C3F5F10';             Title = 'Cortana';                            Recommended = $true;  Description = 'Discontinued voice assistant.' }
        @{ Name = 'Microsoft.Copilot';                   Title = 'Copilot app';                        Recommended = $false; Description = 'Microsoft''s AI assistant. Keep it if you use it.' }
        @{ Name = 'Microsoft.MicrosoftOfficeHub';        Title = 'Microsoft 365 (Office) hub';         Recommended = $true;  Description = 'Launcher/ad for Microsoft 365 subscriptions. Does not remove installed Office apps.' }
        @{ Name = 'Microsoft.PowerAutomateDesktop';      Title = 'Power Automate';                     Recommended = $true;  Description = 'Automation tool most home users never open.' }
        @{ Name = 'Clipchamp.Clipchamp';                 Title = 'Clipchamp';                          Recommended = $true;  Description = 'Video editor (online account based).' }
        @{ Name = 'MicrosoftTeams';                      Title = 'Teams (old consumer chat)';          Recommended = $true;  Description = 'Legacy "Chat" Teams for home users.' }
        @{ Name = 'MSTeams';                             Title = 'Microsoft Teams';                    Recommended = $false; Description = 'Keep it if you use Teams for school or work.' }
        @{ Name = '7EE7776C.LinkedInforWindows';         Title = 'LinkedIn';                           Recommended = $true;  Description = 'Web wrapper for linkedin.com.' }
        @{ Name = 'Microsoft.WindowsMaps';               Title = 'Maps';                               Recommended = $true;  Description = 'Windows Maps app.' }
        @{ Name = 'Microsoft.ZuneVideo';                 Title = 'Films & TV';                         Recommended = $true;  Description = 'Legacy video store/player. Media Player and VLC are unaffected.' }
        @{ Name = 'Microsoft.MicrosoftJournal';          Title = 'Journal';                            Recommended = $true;  Description = 'Pen note-taking app.' }
        @{ Name = 'Microsoft.Windows.DevHome';           Title = 'Dev Home';                           Recommended = $true;  Description = 'Discontinued developer dashboard.' }
        @{ Name = 'Microsoft.Todos';                     Title = 'Microsoft To Do';                    Recommended = $false; Description = 'Keep it if you use To Do.' }
        @{ Name = 'Microsoft.OutlookForWindows';         Title = 'Outlook (new)';                      Recommended = $false; Description = 'Keep it if you use it for email.' }
        @{ Name = 'Microsoft.YourPhone';                 Title = 'Phone Link';                         Recommended = $false; Description = 'Keep it if you connect your phone to the PC.' }
        @{ Name = 'MicrosoftWindows.CrossDevice';        Title = 'Cross-Device experience host';       Recommended = $false; Description = 'Companion of Phone Link.' }
        @{ Name = 'MicrosoftWindows.Client.WebExperience'; Title = 'Widgets board';                    Recommended = $true;  Description = 'News/weather widgets panel (runs in the background).' }
        @{ Name = 'Microsoft.StartExperiencesApp';       Title = 'Start menu feed';                    Recommended = $true;  Description = 'Feeds promotions/news into Start (runs in the background).' }
        @{ Name = 'Microsoft.WidgetsPlatformRuntime';    Title = 'Widgets runtime';                    Recommended = $false; Description = 'Only useful if you keep Widgets. Remove it after removing the Widgets board.' }
        @{ Name = 'Microsoft.Edge.GameAssist';           Title = 'Edge Game Assist';                   Recommended = $true;  Description = 'In-game browser overlay.' }
        @{ Name = 'Microsoft.GamingApp';                 Title = 'Xbox app';                           Recommended = $false; Description = 'Needed for Game Pass / Microsoft Store PC games.' }
        @{ Name = 'Microsoft.XboxGamingOverlay';         Title = 'Xbox Game Bar';                      Recommended = $false; Description = 'Win+G overlay. After removing it, also tick "Turn off Game DVR" in the Privacy tab.' }
        @{ Name = 'Microsoft.XboxGameOverlay';           Title = 'Xbox Game Overlay';                  Recommended = $false; Description = 'Part of Game Bar.' }
        @{ Name = 'Microsoft.XboxSpeechToTextOverlay';   Title = 'Xbox speech-to-text overlay';        Recommended = $false; Description = 'Party-chat captions overlay. Hard to put back once removed.' }
        @{ Name = 'Microsoft.Xbox.TCUI';                 Title = 'Xbox TCUI';                          Recommended = $false; Description = 'Xbox profile cards and invitations. Some Microsoft Store games need it.' }
        @{ Name = 'Microsoft.XboxIdentityProvider';      Title = 'Xbox Identity Provider';             Recommended = $false; Description = 'Needed for Xbox sign-in in games like Minecraft or Forza.' }
        @{ Name = 'Microsoft.OneDriveSync';              Title = 'OneDrive (Store component)';         Recommended = $false; Description = 'Keep it if you use OneDrive. Make sure all files are synced before removing.' }
        @{ Name = 'King.com.CandyCrushSaga';             Title = 'Candy Crush Saga';                   Recommended = $true;  Description = 'Promoted game installed by Windows.' }
        @{ Name = 'King.com.CandyCrushSodaSaga';         Title = 'Candy Crush Soda Saga';              Recommended = $true;  Description = 'Promoted game installed by Windows.' }
        @{ Name = 'BytedancePte.Ltd.TikTok';             Title = 'TikTok';                             Recommended = $true;  Description = 'Promoted app installed by Windows.' }
        @{ Name = 'Facebook.Facebook';                   Title = 'Facebook';                           Recommended = $false; Description = 'Promoted app. Keep it if you use it.' }
        @{ Name = 'AmazonVideo.PrimeVideo';              Title = 'Prime Video';                        Recommended = $false; Description = 'Promoted app. Keep it if you use it.' }
        @{ Name = 'Disney.37853FC22B2CE';                Title = 'Disney+';                            Recommended = $false; Description = 'Promoted app. Keep it if you use it.' }

        # ---------------------------------------------------------------- from Win11Debloats list (Raphire, MIT)
        # Ticked by "Select recommended" where Win11Debloat ticks them by default. A name without a publisher
        # part matches any publisher, as Win11Debloat does.
        @{ Name = 'Microsoft.3DBuilder';                         Title = '3D Builder';                          Recommended = $true;  Description = 'Basic 3D modeling software (discontinued).' }
        @{ Name = 'Microsoft.BingFinance';                       Title = 'Money';                               Recommended = $true;  Description = 'Finance news and tracking app from Microsoft.' }
        @{ Name = 'Microsoft.BingFoodAndDrink';                  Title = 'MSN Food & Drink';                    Recommended = $true;  Description = 'Recipes and food news (discontinued).' }
        @{ Name = 'Microsoft.BingHealthAndFitness';              Title = 'MSN Health & Fitness';                Recommended = $true;  Description = 'Health and fitness tracking/news (discontinued).' }
        @{ Name = 'Microsoft.BingSports';                        Title = 'MSN Sports';                          Recommended = $true;  Description = 'Sports news and scores (discontinued).' }
        @{ Name = 'Microsoft.BingTranslator';                    Title = 'Microsoft Translator';                Recommended = $true;  Description = 'Translation app from Microsoft (discontinued).' }
        @{ Name = 'Microsoft.BingTravel';                        Title = 'MSN Travel';                          Recommended = $true;  Description = 'Travel planning and news (discontinued).' }
        @{ Name = 'Microsoft.Windows.AIHub';                     Title = 'Copilot+ AI Hub';                     Recommended = $true;  Description = 'Explore AI features and apps for Copilot+ PCs.' }
        @{ Name = 'Microsoft.PCManager';                         Title = 'PC Manager';                          Recommended = $true;  Description = 'Microsofts clean-up and speed-up tool, often preinstalled.' }
        @{ Name = 'Microsoft.MicrosoftPCManager';                Title = 'PC Manager';                          Recommended = $true;  Description = 'Microsofts clean-up and speed-up tool, often preinstalled.' }
        @{ Name = 'Microsoft.Messaging';                         Title = 'Operator messages';                   Recommended = $true;  Description = 'Receive data-plan and billing SMS on cellular-capable PCs; cannot send messages.' }
        @{ Name = 'Microsoft.Microsoft3DViewer';                 Title = '3D Viewer';                           Recommended = $true;  Description = 'Viewer for 3D models (discontinued).' }
        @{ Name = 'Microsoft.MicrosoftPowerBIForWindows';        Title = 'Power BI';                            Recommended = $true;  Description = 'Business analytics service client (discontinued).' }
        @{ Name = 'Microsoft.MicrosoftStickyNotes';              Title = 'Sticky Notes';                        Recommended = $true;  Description = 'Create desktop notes and sync them across devices.' }
        @{ Name = 'Microsoft.MixedReality.Portal';               Title = 'Mixed Reality Portal';                Recommended = $true;  Description = 'Portal for Windows Mixed Reality headsets (deprecated).' }
        @{ Name = 'Microsoft.NetworkSpeedTest';                  Title = 'Network Speed Test';                  Recommended = $true;  Description = 'Measure download and upload speeds and network latency.' }
        @{ Name = 'Microsoft.Office.OneNote';                    Title = 'OneNote for Windows 10';              Recommended = $true;  Description = 'Digital note-taking app (Universal Windows Platform version; discontinued).' }
        @{ Name = 'Microsoft.Office.Sway';                       Title = 'Sway';                                Recommended = $true;  Description = 'Create and share interactive presentations, reports, and stories.' }
        @{ Name = 'Microsoft.OneConnect';                        Title = 'Mobile Plans';                        Recommended = $true;  Description = 'Choose a mobile data plan for a compatible PC with a supported SIM.' }
        @{ Name = 'Microsoft.Print3D';                           Title = 'Print 3D';                            Recommended = $true;  Description = 'Prepare 3D models for printing (deprecated).' }
        @{ Name = 'Microsoft.SkypeApp';                          Title = 'Skype';                               Recommended = $true;  Description = 'Skype communication app, Universal Windows Platform version (discontinued).' }
        @{ Name = 'Microsoft.WindowsAlarms';                     Title = 'Clock';                               Recommended = $true;  Description = 'App for alarms, timers, stopwatch, and focus sessions.' }
        @{ Name = 'Microsoft.WindowsSoundRecorder';              Title = 'Sound Recorder';                      Recommended = $true;  Description = 'Record and play audio from a microphone.' }
        @{ Name = 'Microsoft.XboxApp';                           Title = 'Xbox Console Companion';              Recommended = $true;  Description = 'Old Xbox Console Companion App (discontinued).' }
        @{ Name = 'MicrosoftCorporationII.MicrosoftFamily';      Title = 'Family';                              Recommended = $true;  Description = 'App for managing family screen time, content filters, and activity reports.' }
        @{ Name = 'MicrosoftCorporationII.QuickAssist';          Title = 'Quick Assist';                        Recommended = $true;  Description = 'Screen sharing and remote control for PC troubleshooting.' }
        @{ Name = '*ACGMediaPlayer';                             Title = 'ACG Player';                          Recommended = $true;  Description = 'Play local audio and video with subtitles and DLNA streaming.' }
        @{ Name = '*ActiproSoftwareLLC';                         Title = 'Actipro apps (Code Writer)';          Recommended = $true;  Description = 'Actipro apps, including the Code Writer text and code editor.' }
        @{ Name = 'AdobeSystemsIncorporated.AdobePhotoshopExpress'; Title = 'Adobe Express Photos';                Recommended = $true;  Description = 'Edit photos, remove objects and backgrounds, and annotate screenshots.' }
        @{ Name = 'Amazon.com.Amazon';                           Title = 'Amazon';                              Recommended = $true;  Description = 'Amazon shopping app.' }
        @{ Name = '*Asphalt8Airborne';                           Title = 'Asphalt 8: Airborne';                 Recommended = $true;  Description = 'Arcade racing with cars, motorcycles, and multiplayer races.' }
        @{ Name = '*AutodeskSketchBook';                         Title = 'Autodesk SketchBook';                 Recommended = $true;  Description = 'Legacy Autodesk drawing and sketching app (discontinued).' }
        @{ Name = '*CaesarsSlotsFreeCasino';                     Title = 'Caesars Casino - Casino Slots Game';  Recommended = $true;  Description = 'Casino slot machine game.' }
        @{ Name = '*COOKINGFEVER';                               Title = 'Cooking Fever';                       Recommended = $true;  Description = 'Cooking and restaurant time-management game.' }
        @{ Name = '*CyberLinkMediaSuiteEssentials';              Title = 'CyberLink Media Suite';               Recommended = $true;  Description = 'Multimedia software suite (often preinstalled by OEMs).' }
        @{ Name = '*DisneyMagicKingdoms';                        Title = 'Disney Magic Kingdoms';               Recommended = $true;  Description = 'Disney theme park building game.' }
        @{ Name = '*DrawboardPDF';                               Title = 'Drawboard PDF';                       Recommended = $true;  Description = 'View, edit, and annotate PDF documents with a pen, touch, or mouse.' }
        @{ Name = '*Duolingo-LearnLanguagesforFree';             Title = 'Duolingo';                            Recommended = $true;  Description = 'Language learning app.' }
        @{ Name = '*FarmVille2CountryEscape';                    Title = 'FarmVille 2: Country Escape';         Recommended = $true;  Description = 'Farming simulation game.' }
        @{ Name = '*Flipboard';                                  Title = 'Flipboard';                           Recommended = $true;  Description = 'News and social network aggregator styled as a magazine.' }
        @{ Name = '*HiddenCity';                                 Title = 'Hidden City: Hidden Object Adventure'; Recommended = $true;  Description = 'Hidden object puzzle adventure game.' }
        @{ Name = 'HULULLC.HULUPLUS';                            Title = 'Hulu';                                Recommended = $true;  Description = 'Hulu streaming service app.' }
        @{ Name = '*iHeartRadio';                                Title = 'iHeart: Radio, Music, Podcasts';      Recommended = $true;  Description = 'Stream live radio, music, and podcasts.' }
        @{ Name = 'Facebook.Instagram';                          Title = 'Instagram';                           Recommended = $true;  Description = 'Instagram social media app.' }
        @{ Name = 'king.com.BubbleWitch3Saga';                   Title = 'Bubble Witch 3 Saga';                 Recommended = $true;  Description = 'Bubble-shooting puzzle game with magical challenges.' }
        @{ Name = '*MarchofEmpires';                             Title = 'March of Empires';                    Recommended = $true;  Description = 'Strategy game.' }
        @{ Name = '4DF9E0F8.Netflix';                            Title = 'Netflix';                             Recommended = $true;  Description = 'Netflix streaming service app.' }
        @{ Name = '*NYTCrossword';                               Title = 'NYT Crossword';                       Recommended = $true;  Description = 'New York Times crossword puzzle app.' }
        @{ Name = '*OneCalendar';                                Title = 'One Calendar';                        Recommended = $true;  Description = 'View and manage calendars from multiple accounts in one place.' }
        @{ Name = '*PandoraMediaInc';                            Title = 'Pandora';                             Recommended = $true;  Description = 'Pandora music streaming app.' }
        @{ Name = '*PhototasticCollage';                         Title = 'Phototastic Collage';                 Recommended = $true;  Description = 'Photo collage creation app.' }
        @{ Name = '*PicsArt-PhotoStudio';                        Title = 'Picsart - Photo Studio';              Recommended = $true;  Description = 'Photo editing and creative app.' }
        @{ Name = '*PolarrPhotoEditorAcademicEdition';           Title = 'Polarr Pro Photo Editor';             Recommended = $true;  Description = 'Edit photos with filters, color adjustments, and selective masks.' }
        @{ Name = 'flaregamesGmbH.RoyalRevolt';                  Title = 'Royal Revolt! / Royal Revolt 2';      Recommended = $true;  Description = 'Lead troops and cast spells to conquer castles in action strategy battles.' }
        @{ Name = 'Sidia.LiveWallpaper';                         Title = 'Samsung Live Wallpaper';              Recommended = $true;  Description = 'Static and animated wallpapers for Samsung Galaxy Books.' }
        @{ Name = '*SlingTV';                                    Title = 'Sling TV';                            Recommended = $true;  Description = 'Live TV streaming service app.' }
        @{ Name = 'SpotifyAB.SpotifyMusic';                      Title = 'Spotify';                             Recommended = $true;  Description = 'Stream music and podcasts and manage playlists.' }
        @{ Name = '*TuneInRadio';                                Title = 'TuneIn Radio';                        Recommended = $true;  Description = 'Stream live radio, sports, news, and podcasts.' }
        @{ Name = '*WinZipUniversal';                            Title = 'WinZip Universal';                    Recommended = $true;  Description = 'File compression and extraction utility (Universal Windows Platform version).' }
        @{ Name = 'Microsoft.M365Companions';                    Title = 'Microsoft 365 Companions';            Recommended = $false; Description = 'Taskbar companions for Microsoft 365 calendars, people, and files (retiring).' }
        @{ Name = 'Microsoft.MSPaint';                           Title = 'Paint 3D';                            Recommended = $false; Description = '3D drawing app (discontinued).' }
        @{ Name = 'MicrosoftCorporationII.Windows365';           Title = 'Windows App';                         Recommended = $false; Description = 'Remote desktop and cloud PC client (replaces the Remote Desktop app).' }
        @{ Name = 'Microsoft.RemoteDesktop';                     Title = 'Remote Desktop';                      Recommended = $false; Description = 'Remote Desktop client app (Microsoft Store version; discontinued).' }
        @{ Name = 'Microsoft.SurfaceHub';                        Title = 'Surface';                             Recommended = $false; Description = 'Surface device settings and support, including smart charging controls on supported models.' }
        @{ Name = 'Microsoft.Whiteboard';                        Title = 'Microsoft Whiteboard';                Recommended = $false; Description = 'Digital collaborative whiteboard app.' }
        @{ Name = 'Microsoft.windowscommunicationsapps';         Title = 'Mail and Calendar';                   Recommended = $false; Description = 'Mail and Calendar app suite (discontinued).' }
        @{ Name = 'Microsoft.ZuneMusic';                         Title = 'Media Player';                        Recommended = $false; Description = 'Play local audio and video files and organize your music library.' }
        @{ Name = 'AD2F1837.OMENCommandCenter';                  Title = 'HP OMEN Gaming Hub';                  Recommended = $false; Description = 'HP gaming hub for performance monitoring and device settings.' }
        @{ Name = 'AcerIncorporated.AcerCareCenterS';            Title = 'Acer Care Center';                    Recommended = $false; Description = 'Acer device information, diagnostics, and maintenance tools.' }
        @{ Name = 'B9ECED6F.ASUSPCAssistant';                    Title = 'MyASUS';                              Recommended = $false; Description = 'ASUS device settings, diagnostics, and support, including battery and fan controls on supported models.' }
        @{ Name = 'B9ECED6F.Glidex';                             Title = 'ASUS GlideX';                         Recommended = $false; Description = 'ASUS app for screen sharing and file transfer between devices.' }
        @{ Name = 'SAMSUNGELECTRONICSCoLtd.SamsungQuickShare';   Title = 'Samsung Quick Share';                 Recommended = $false; Description = 'Samsung app for file sharing between nearby devices.' }
        @{ Name = '9426MICRO-STARINTERNATION.MSICenter';         Title = 'MSI Center';                          Recommended = $false; Description = 'MSI device settings and performance monitoring.' }
        @{ Name = 'SAMSUNGELECTRONICSCO.LTD.PCGallery';          Title = 'Samsung Gallery';                     Recommended = $false; Description = 'Samsung photo and video gallery.' }
        @{ Name = 'SAMSUNGELECTRONICSCoLtd.SamsungFlux';         Title = 'Samsung Flow';                        Recommended = $false; Description = 'Samsung phone-to-PC connectivity, file sharing, and notification syncing.' }
        @{ Name = 'SAMSUNGELECTRONICSCoLtd.SamsungNotes';        Title = 'Samsung Notes';                       Recommended = $false; Description = 'Notes, handwriting, and PDF annotation on supported Galaxy Books.' }
        @{ Name = 'B9ECED6F.ScreenPadMaster';                    Title = 'ASUS ScreenXpert';                    Recommended = $false; Description = 'ASUS window management and ScreenPad controls on supported models.' }
        @{ Name = 'SAMSUNGELECTRONICSCO.LTD.SamsungStudio';      Title = 'Samsung Studio';                      Recommended = $false; Description = 'Samsung video editing app.' }
        @{ Name = 'SAMSUNGELECTRONICSCO.LTD.SamsungScreenRecording'; Title = 'Samsung Screen recorder';             Recommended = $false; Description = 'Record the screen and webcam on supported Galaxy Books.' }
        @{ Name = 'SAMSUNGELECTRONICSCO.LTD.Bixby';              Title = 'Samsung Bixby';                       Recommended = $false; Description = 'Voice commands for apps, files, and settings on supported Galaxy Books.' }
        @{ Name = 'SAMSUNGELECTRONICSCO.LTD.SamsungWelcome';     Title = 'Samsung Galaxy Book Experience';      Recommended = $false; Description = 'Samsung app launcher and feature guides for Galaxy Book.' }
        @{ Name = 'SAMSUNGELECTRONICSCO.LTD.SmartThingsWindows'; Title = 'Samsung SmartThings';                 Recommended = $false; Description = 'Samsung app for connecting, monitoring, and controlling smart home devices.' }
        @{ Name = 'SAMSUNGELECTRONICSCoLtd.MultiControl';        Title = 'Samsung Multi control';               Recommended = $false; Description = 'Samsung keyboard and mouse sharing across compatible Galaxy devices.' }
        @{ Name = 'SAMSUNGELECTRONICSCoLtd.SecondScreen';        Title = 'Samsung Second screen';               Recommended = $false; Description = 'Samsung app for using a compatible Galaxy tablet as an additional PC display.' }
        @{ Name = 'SAMSUNGELECTRONICSCO.LTD.PENUP';              Title = 'Samsung PENUP';                       Recommended = $false; Description = 'Samsung drawing and coloring app.' }
        @{ Name = '9426MICRO-STARINTERNATION.BusinessCenter';    Title = 'MSI Center Pro';                      Recommended = $false; Description = 'MSI device settings, diagnostics, and performance optimization.' }
        @{ Name = 'AcerIncorporated.AcerRegistration';           Title = 'Acer Product Registration';           Recommended = $false; Description = 'Acer product registration app.' }
        @{ Name = 'E0469640.SmartAppearance';                    Title = 'Lenovo Smart Appearance';             Recommended = $false; Description = 'Lenovo camera effects and video call enhancements.' }
        @{ Name = 'LGElectronics.LGMonitorApp';                  Title = 'LG Monitor App Installer';            Recommended = $false; Description = 'Installs compatible LG monitor utilities. Windows Update may reinstall it when an LG monitor is connected.' }
        @{ Name = 'AD2F1837.HPAIExperienceCenter';               Title = 'HP AI Experience Center';             Recommended = $false; Description = 'HP app preinstalled on select HP AI PCs.' }
        @{ Name = 'AD2F1837.HPConnectedMusic';                   Title = 'HP Connected Music';                  Recommended = $false; Description = 'Legacy HP app for local music, iTunes libraries, and streaming services.' }
        @{ Name = 'AD2F1837.HPConnectedPhotopoweredbySnapfish';  Title = 'HP Connected Photo';                  Recommended = $false; Description = 'Legacy HP app for photo syncing, Snapfish sharing, and print orders.' }
        @{ Name = 'AD2F1837.HPDesktopSupportUtilities';          Title = 'HP Desktop Support Utilities';        Recommended = $false; Description = 'Displays the HP PC model, serial number, and BIOS information.' }
        @{ Name = 'AD2F1837.HPEasyClean';                        Title = 'HP Easy Clean';                       Recommended = $false; Description = 'Temporarily disables input devices for cleaning.' }
        @{ Name = 'AD2F1837.HPFileViewer';                       Title = 'HP File Viewer';                      Recommended = $false; Description = 'An HP file viewer.' }
        @{ Name = 'AD2F1837.HPPCHardwareDiagnosticsWindows';     Title = 'HP PC Hardware Diagnostics Windows';  Recommended = $false; Description = 'Tests PC hardware, such as memory and storage, to help diagnose faults.' }
        @{ Name = 'AD2F1837.HPPowerManager';                     Title = 'HP Power Manager';                    Recommended = $false; Description = 'Monitor battery health and manage charging settings on supported HP laptops.' }
        @{ Name = 'AD2F1837.HPPrinterControl';                   Title = 'HP Smart';                            Recommended = $false; Description = 'Print, scan, and manage supported HP printers.' }
        @{ Name = 'AD2F1837.HPPrivacySettings';                  Title = 'HP PC Privacy Settings';              Recommended = $false; Description = 'Manage privacy and data-sharing preferences for HP apps.' }
        @{ Name = 'AD2F1837.HPQuickDrop';                        Title = 'HP QuickDrop';                        Recommended = $false; Description = 'HP OEM software for quick file transfer between devices (discontinued).' }
        @{ Name = 'AD2F1837.HPQuickTouch';                       Title = 'HP QuickTouch';                       Recommended = $false; Description = 'An HP app; HP does not say what it does.' }
        @{ Name = 'AD2F1837.HPRegistration';                     Title = 'HP Registration';                     Recommended = $false; Description = 'HP OEM software for product registration.' }
        @{ Name = 'AD2F1837.HPSupportAssistant';                 Title = 'HP Support Assistant';                Recommended = $false; Description = 'HP OEM software for support, updates, and troubleshooting.' }
        @{ Name = 'AD2F1837.HPSureShieldAI';                     Title = 'HP Sure Shield AI';                   Recommended = $false; Description = 'An HP app; HP does not say what it does.' }
        @{ Name = 'AD2F1837.HPSystemInformation';                Title = 'HP System Information';               Recommended = $false; Description = 'Displays the HP PC model, serial number, and BIOS information.' }
        @{ Name = 'AD2F1837.HPWelcome';                          Title = 'HP Welcome';                          Recommended = $false; Description = 'HP welcome and support app.' }
        @{ Name = 'AD2F1837.HPWorkWell';                         Title = 'HP WorkWell';                         Recommended = $false; Description = 'Break reminders, stretching exercises, and tips for healthier PC use (discontinued).' }
        @{ Name = 'AD2F1837.myHP';                               Title = 'HP';                                  Recommended = $false; Description = 'HP device settings, support, and printer features on supported devices.' }
        @{ Name = 'E046963F.LenovoCompanion';                    Title = 'Lenovo Vantage';                      Recommended = $false; Description = 'Lenovo OEM hub app for device settings, updates, and support.' }
        @{ Name = 'LenovoCompanyLimited.LenovoVantageService';   Title = 'Lenovo Vantage Service';              Recommended = $false; Description = 'Background service component for Lenovo Vantage.' }
        @{ Name = 'DellInc.DellSupportAssistforPCs';             Title = 'Dell SupportAssist';                  Recommended = $false; Description = 'Dell OEM support, diagnostic, and update tool.' }
        @{ Name = 'DellInc.DellMobileConnect';                   Title = 'Dell Mobile Connect';                 Recommended = $false; Description = 'Connect Android phones and iPhones to a Dell PC (discontinued).' }
    )
}
