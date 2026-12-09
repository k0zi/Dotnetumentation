# Third-party notices

Dotnetumentation's own source code is licensed under the MIT license in LICENSE.
The Linux packages (.deb, .rpm) and the Windows installer (`*-setup.exe`) are self-contained builds of the CLI
and the GUI and redistribute the components below. These components keep their own licenses, and the full license texts are in
`licenses/`. Listing them here does not relicense them or imply endorsement.

## Redistributed libraries (self-contained linux-x64 and win-x64 builds)

| Component | Source | License / local copy |
| --- | --- | --- |
| .NET runtime 10.0 and libraries: Microsoft.Extensions.* (DependencyInjection, Logging, Options, Primitives), System.Composition.*, the .NET Framework support assemblies of the MSBuild build host (System.Buffers, System.Collections.Immutable, System.Memory, Microsoft.IO.Redist, …), and on Windows MsQuic (`msquic.dll`, MIT, listed in the runtime notices) | https://github.com/dotnet/runtime | MIT: licenses/DotNetRuntime-MIT.txt; upstream component notices: licenses/DotNetRuntime-THIRD-PARTY-NOTICES.txt |
| .NET Compiler Platform "Roslyn" 5.0.0 (Microsoft.CodeAnalysis.Common, .CSharp, .Workspaces.Common, .CSharp.Workspaces, .Workspaces.MSBuild with its BuildHost) | https://github.com/dotnet/roslyn | MIT: licenses/Roslyn-MIT.txt; upstream component notices: licenses/Roslyn-THIRD-PARTY-NOTICES.txt |
| MSBuild (Microsoft.Build.Framework 17.11.31) | https://github.com/dotnet/msbuild | MIT: licenses/MSBuild-MIT.txt; upstream component notices: licenses/MSBuild-THIRD-PARTY-NOTICES.txt |
| MSBuild Locator (Microsoft.Build.Locator 1.7.8) | https://github.com/microsoft/MSBuildLocator | MIT: licenses/MSBuildLocator-MIT.txt |
| Microsoft.VisualStudio.SolutionPersistence 1.0.52 | https://github.com/microsoft/vs-solutionpersistence | MIT: licenses/SolutionPersistence-MIT.txt; package notices: licenses/SolutionPersistence-NOTICE.txt |
| Microsoft.Data.Sqlite (Microsoft.Data.Sqlite.Core 10.0.13) | https://github.com/dotnet/efcore | MIT: licenses/Microsoft.Data.Sqlite-MIT.txt |
| SQLitePCLRaw 2.1.13 (bundle_e_sqlite3, core, lib.e_sqlite3, provider.e_sqlite3) with the native SQLite library (`libe_sqlite3.so`, `e_sqlite3.dll`) | https://github.com/ericsink/SQLitePCL.raw | Apache-2.0: licenses/Apache-2.0.txt; notices (SQLite is public domain): licenses/SQLitePCLRaw-NOTICE.txt |
| System.CommandLine 2.0.12 | https://github.com/dotnet/command-line-api | MIT: licenses/System.CommandLine-MIT.txt |
| Newtonsoft.Json 13.0.3 | https://github.com/JamesNK/Newtonsoft.Json | MIT: licenses/Newtonsoft.Json-MIT.txt |
| Humanizer (Humanizer.Core 2.14.1), including parts of Inflector and ByteSize | https://github.com/Humanizr/Humanizer | MIT: licenses/Humanizer-MIT.txt |
| Avalonia 12.1.3 (Avalonia, .Desktop, .FreeDesktop, .FreeDesktop.AtSpi, .HarfBuzz, .Native, .Remote.Protocol, .Skia, .Themes.Fluent, .Win32, .X11, .Fonts.Inter) | https://github.com/AvaloniaUI/Avalonia | MIT: licenses/Avalonia-MIT.txt; upstream component notices: licenses/Avalonia-NOTICE.txt |
| Inter font, embedded by Avalonia.Fonts.Inter | https://github.com/rsms/inter | OFL-1.1: licenses/Inter-OFL-1.1.txt (applies to the font, separately from Avalonia's MIT wrapper) |
| SkiaSharp 3.119.4 and HarfBuzzSharp 8.3.1.3 with the native `libSkiaSharp` and `libHarfBuzzSharp` libraries of Linux and Windows (Skia, HarfBuzz and the libraries built into them) | https://github.com/mono/SkiaSharp | MIT: licenses/SkiaSharp-MIT.txt; upstream component notices: licenses/SkiaSharp-THIRD-PARTY-NOTICES.txt |
| ANGLE, Windows only (Avalonia.Angle.Windows.Natives 2.1.27548.20260419, `av_libglesv2.dll`) | https://github.com/AvaloniaUI/angle | BSD-3-Clause: licenses/ANGLE-BSD-3-Clause.txt |
| Tmds.DBus.Protocol 0.94.1 | https://github.com/tmds/Tmds.DBus | MIT: licenses/Tmds.DBus-MIT.txt |
| MicroCom.Runtime 0.11.6 | https://github.com/kekekeks/MicroCom | MIT: licenses/MicroCom-MIT.txt |
| CommunityToolkit.Mvvm 8.4.2 | https://github.com/CommunityToolkit/dotnet | MIT: licenses/CommunityToolkit-MIT.txt; package notices: licenses/CommunityToolkit-THIRD-PARTY-NOTICES.txt |
| Material.Icons 3.0.2 | https://github.com/SKProCH/Material.Icons | Wrapper code, MIT: licenses/Material.Icons-MIT.txt; icon collection (Pictogrammers): licenses/Pictogrammers-LICENSE.txt and licenses/Apache-2.0.txt |
| Material.Icons.Avalonia 3.0.2 | https://github.com/AvaloniaUtils/Material.Icons.Avalonia | MIT: licenses/Material.Icons.Avalonia-MIT.txt |
| KD.Avalonia.Rice 26.10.19 | https://www.nuget.org/packages/KD.Avalonia.Rice | MIT: licenses/KD.Avalonia.Rice-MIT.txt |
| Theme palettes adapted in KD.Avalonia.Rice: Nord (Sven Greb), Solarized (Ethan Schoonover), Dracula (Dracula Theme), Gruvbox (morhetz), Catppuccin | https://github.com/nordtheme/nord, https://github.com/altercation/solarized, https://github.com/dracula/dracula-theme, https://github.com/morhetz/gruvbox, https://github.com/catppuccin/palette | MIT: licenses/Nord-MIT.txt, licenses/Solarized-MIT.txt, licenses/Dracula-MIT.txt, licenses/Gruvbox-MIT.txt, licenses/Catppuccin-MIT.txt |

## Names and artwork

The GUI's theme list names color schemes and Linux distributions (Nord, Solarized, Dracula, Gruvbox,
Catppuccin, Ubuntu, Fedora, openSUSE, Manjaro) only to identify the palette a theme is based on. .NET,
Roslyn, MSBuild, Avalonia, PlantUML and the other names in this file are trademarks or names of their
owners. No affiliation with or endorsement by them is claimed.

The application icon and the README header (`src/Dotnetumentation.App/Assets/icon.png`, `icon.ico`,
`header.png`, and the packaged `packaging/icons/dotnetumentation-256.png` made from the icon) were generated
for this project on 2026-10-20 with OpenAI's image generation (ChatGPT, gpt-image), as recorded in the
Content Credentials (C2PA) metadata of the PNG files. They are not taken from a third party.

## Not redistributed

The following are used only to build or test Dotnetumentation, or are native assets of other platforms, and are
not included in the Linux packages or the Windows installer:
Nerdbank.GitVersioning, Avalonia.BuildServices, Microsoft.CodeAnalysis.Analyzers, Microsoft.NET.Test.Sdk,
Microsoft.CodeCoverage, Microsoft.TestPlatform.ObjectModel, Microsoft.TestPlatform.TestHost, xunit (abstractions,
analyzers, assert, core, extensibility.core, extensibility.execution), xunit.runner.visualstudio,
SkiaSharp.NativeAssets and HarfBuzzSharp.NativeAssets for macOS and WebAssembly.

## Maintenance

When you add copied code or assets, or change the dependencies, record the source, version,
author and license here, and update the license copies in `licenses/`. Before a release, check
the publish output of both platforms (`artifacts/stage/app` after `packaging/build-packages.sh`,
`artifacts/stage-win/app` after `packaging/build-windows-installer.sh`) for new native libraries.
