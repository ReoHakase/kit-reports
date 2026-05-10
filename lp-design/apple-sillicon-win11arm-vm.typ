#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
  subject: "2025年度 プロジェクト実習III",
  title: "(論理設計) Apple Silicon + Windows 11 ARM 仮想マシンでの\n Quartus PrimeとUSB Blaster IIドライバーの導入",
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 (2025年度3年次編入生) 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
)

#set par(first-line-indent: (amount: 1em, all: true))

#figure(
  caption: "ホストマシンの詳細",
  sourcecode[```
                     ..'          ReoHakase@reohakase
                 ,xNMM.           -------------------
               .OMMMMo            OS: macOS 26.0 arm64
               lMM"               Host: MacBook Pro (14-inch, 2024, Three Thunderbolt 4 ports)
     .;loddo:.  .olloddol;.       Kernel: Darwin 25.0.0
   cKMMMMMMMMMMNWMMMMMMMMMM0:     Uptime: 26 days, 21 hours, 47 mins
 .KMMMMMMMMMMMMMMMMMMMMMMMWd.     Packages: 175 (brew), 43 (brew-cask)
 XMMMMMMMMMMMMMMMMMMMMMMMX.       Shell: zsh 5.9
;MMMMMMMMMMMMMMMMMMMMMMMM:        Display (Color LCD): 3600x2338 @ 120 Hz (as 1800x1169) in 14" [Built-in]
:MMMMMMMMMMMMMMMMMMMMMMMM:        DE: Aqua
.MMMMMMMMMMMMMMMMMMMMMMMMX.       WM: Quartz Compositor
 kMMMMMMMMMMMMMMMMMMMMMMMMWd.     WM Theme: Multicolor (Dark)
 'XMMMMMMMMMMMMMMMMMMMMMMMMMMk    Font: .AppleSystemUIFont [System], Helvetica [User]
  'XMMMMMMMMMMMMMMMMMMMMMMMMK.    Cursor: Fill - Black, Outline - White (32px)
    kMMMMMMMMMMMMMMMMMMMMMMd      Terminal: Cursor Helper: terminal pty-host
     ;KMMMMMMMWXXWMMMMMMMk.       CPU: Apple M4 Pro (12) @ 4.51 GHz
       "cooc*"    "*coo'"         GPU: Apple M4 Pro (16) @ 1.58 GHz [Integrated]
                                  Memory: 20.42 GiB / 24.00 GiB (85%)
                                  Swap: 11.63 GiB / 13.00 GiB (89%)
                                  Disk (/): 393.00 GiB / 460.40 GiB (85%) - apfs [Read-only]
                                  Disk (/Volumes/Backdrop): 59.96 MiB / 75.13 MiB (80%) - hfs [External, Read-only]
                                  Disk (/Volumes/WaveForms): 215.43 MiB / 286.09 MiB (75%) - hfs [External, Read-only]
                                  Local IP (en0): 172.20.10.6/28
                                  Battery (bq40z651): 61% (2 hours, 54 mins remaining) [Discharging]
                                  Locale: C.UTF-8
  ```]
)