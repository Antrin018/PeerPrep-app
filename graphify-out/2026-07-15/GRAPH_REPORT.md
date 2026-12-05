# Graph Report - peerprep_app  (2026-07-15)

## Corpus Check
- 73 files · ~57,910 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 898 nodes · 1208 edges · 49 communities (39 shown, 10 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 18 edges (avg confidence: 0.8)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Win32Window
- style_kit.dart
- withdraw.dart
- home.dart
- app_theme.dart
- dock.dart
- motion.dart
- AppDelegate
- print_mark.dart
- tutors.dart
- onboarding.dart
- my_application.cc
- retro_detail.dart
- booked.dart
- dashboard.dart
- shell.dart
- StatelessWidget
- models.dart
- day_selector.dart
- mock_data.dart
- class_detail.dart
- wWinMain
- manifest.json
- requests.dart
- profile.dart
- explore.dart
- theme/app_theme.dart
- package:flutter/material.dart
- ../widgets/style_kit.dart
- MaterialPageRoute
- widget_test.dart
- MainActivity
- PackageDescription
- flutter_export_environment 2.sh
- requests.dart
- MaterialPageRoute
- flutter_export_environment.sh
- String?
- explore.dart
- peerprep_app
- CLAUDE.md
- README.md
- _NotchClipper

## God Nodes (most connected - your core abstractions)
1. `Win32Window` - 22 edges
2. `MessageHandler` - 12 edges
3. `FlutterWindow` - 10 edges
4. `Create` - 10 edges
5. `WndProc` - 10 edges
6. `Product` - 10 edges
7. `MessageHandler` - 9 edges
8. `5. Components` - 8 edges
9. `_MyApplication` - 7 edges
10. `OnCreate` - 7 edges

## Surprising Connections (you probably didn't know these)
- `wWinMain()` --calls--> `CreateAndAttachConsole()`  [INFERRED]
  windows/runner/main.cpp → windows/runner/utils.cpp
- `Win32Window::Win32Window()` --calls--> `Destroy`  [INFERRED]
  windows/runner/win32_window.cpp → windows/runner/win32_window.h
- `my_application_activate()` --calls--> `fl_register_plugins()`  [INFERRED]
  linux/runner/my_application.cc → linux/flutter/generated_plugin_registrant.cc
- `main()` --calls--> `my_application_new()`  [INFERRED]
  linux/runner/main.cc → linux/runner/my_application.cc
- `OnCreate` --calls--> `RegisterPlugins()`  [INFERRED]
  windows/runner/flutter_window.h → windows/flutter/generated_plugin_registrant.cc

## Import Cycles
- None detected.

## Communities (49 total, 10 thin omitted)

### Community 0 - "Win32Window"
Cohesion: 0.06
Nodes (53): PluginRegistry, Point, RECT, Size, unique_ptr, RegisterPlugins(), DartProject, HWND (+45 more)

### Community 1 - "style_kit.dart"
Cohesion: 0.04
Nodes (46): acc, accent, actionLabel, bordered, build, child, children, color (+38 more)

### Community 2 - "withdraw.dart"
Cohesion: 0.04
Nodes (45): bool first,, Color line, nodeFill,, int get, _amount, build, _buyButton, _chip, createState (+37 more)

### Community 3 - "home.dart"
Cohesion: 0.05
Nodes (42): class_detail.dart, Color body, detail,, dart:async, antenna, blink, _byDay, _c, color (+34 more)

### Community 4 - "app_theme.dart"
Cohesion: 0.05
Nodes (38): Color get, ColorScheme, AppTheme, _bgD, _bgL, _blueD, _blueL, border (+30 more)

### Community 5 - "dock.dart"
Cohesion: 0.05
Nodes (39): CustomClipper, dart:ui, bar, _barHeight, _barPath, bite, _blockSize, body (+31 more)

### Community 7 - "AppDelegate"
Cohesion: 0.06
Nodes (26): Any, Cocoa, Flutter, FlutterAppDelegate, FlutterImplicitEngineBridge, FlutterImplicitEngineDelegate, FlutterMacOS, FlutterPluginRegistry (+18 more)

### Community 8 - "print_mark.dart"
Cohesion: 0.05
Nodes (37): CustomPainter, EdgeInsetsGeometry, ImageProvider, _DashPainter, _HatchPainter, _PixelBotPainter, _TrendPainter, _RailPainter (+29 more)

### Community 9 - "tutors.dart"
Cohesion: 0.06
Nodes (35): DateTime, color, createState, _date, dispose, _duration, _durationField, _fieldSelector (+27 more)

### Community 10 - "onboarding.dart"
Cohesion: 0.07
Nodes (30): _aboutStep, _blockButton, _blue, _board, _budget, build, _chipGroup, createState (+22 more)

### Community 11 - "my_application.cc"
Cohesion: 0.09
Nodes (22): FlPluginRegistry, FlView, GApplication, gboolean, gchar, GObject, GtkApplication, fl_register_plugins() (+14 more)

### Community 12 - "retro_detail.dart"
Cohesion: 0.05
Nodes (44): Color?, build, _c, child, color, comma, createState, dispose (+36 more)

### Community 13 - "booked.dart"
Cohesion: 0.05
Nodes (40): int?, int minutes,, int minutes, seatsLeft,, int sessions,, amount, liveInMin, offer, price (+32 more)

### Community 14 - "dashboard.dart"
Cohesion: 0.08
Nodes (24): Color ink, blue,, int curWeek,, _agendaRow, _brightBlue, build, curDay, DashboardScreen, data (+16 more)

### Community 15 - "shell.dart"
Cohesion: 0.10
Nodes (20): dashboard.dart, explore.dart, home.dart, build, createState, StudentShell, _StudentShellState, _tab (+12 more)

### Community 16 - "StatelessWidget"
Cohesion: 0.08
Nodes (26): AiAgentCard, _BalancePill, _BellButton, _LiveClassRow, MottoRule, _ScheduleRow, _UpcomingTimeline, _ChipRow (+18 more)

### Community 18 - "day_selector.dart"
Cohesion: 0.12
Nodes (15): build, data, day, DayChipData, _DayKey, days, DaySelector, eventCount (+7 more)

### Community 19 - "mock_data.dart"
Cohesion: 0.16
Nodes (21): _FingerprintScan, _FingerprintScanState, _Caret, _CaretState, HomeScreen, _HomeScreenState, _PixelBot, _PixelBotState (+13 more)

### Community 20 - "class_detail.dart"
Cohesion: 0.11
Nodes (18): dart:math, avatar, classes, creditBalance, currentDay, currentWeek, genClassId, h (+10 more)

### Community 21 - "wWinMain"
Cohesion: 0.24
Nodes (9): _In_, _In_opt_, vector, wWinMain(), string, wchar_t, CreateAndAttachConsole(), GetCommandLineArguments() (+1 more)

### Community 22 - "manifest.json"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 23 - "requests.dart"
Cohesion: 0.04
Nodes (47): bool get, IconData, accent, _btn, build, _capacity, _cell, controller (+39 more)

### Community 24 - "profile.dart"
Cohesion: 0.25
Nodes (7): ../../data/mock/mock_data.dart, build, isTutor, ProfileScreen, ../../main.dart, shell.dart, ../tutor/shell.dart

### Community 25 - "explore.dart"
Cohesion: 0.29
Nodes (6): ../booked.dart, ClassDetailScreen, listing, ../../widgets/print_mark.dart, ../../widgets/retro_detail.dart, ../../widgets/style_kit.dart

### Community 26 - "theme/app_theme.dart"
Cohesion: 0.25
Nodes (7): _budget, build, createState, _dropdown, _subject, _time, ../theme/app_theme.dart

### Community 27 - "package:flutter/material.dart"
Cohesion: 0.29
Nodes (6): build, main, PeerPrepApp, themeMode, package:flutter/material.dart, screens/onboarding.dart

### Community 28 - "../widgets/style_kit.dart"
Cohesion: 0.12
Nodes (17): host_class.dart, _brightBlue, build, c, _ClassRecordDialog, _classRow, _completedStamp, createState (+9 more)

### Community 29 - "MaterialPageRoute"
Cohesion: 0.29
Nodes (6): ClassListing, build, ClassRow, listing, ../models/models.dart, ../screens/student/class_detail.dart

### Community 30 - "widget_test.dart"
Cohesion: 0.50
Nodes (3): package:flutter_test/flutter_test.dart, package:peerprep_app/main.dart, main

### Community 34 - "requests.dart"
Cohesion: 0.12
Nodes (16): _accept, _accepted, _acceptedBar, _brightBlue, build, createState, _decline, onAccept (+8 more)

### Community 35 - "MaterialPageRoute"
Cohesion: 0.29
Nodes (7): build, build, build, _confirmButton, _hostClass, _upcoming, MaterialPageRoute

### Community 44 - "explore.dart"
Cohesion: 0.22
Nodes (8): build, _day, _DayClasses, ExploreScreen, list, List, ../../widgets/class_card.dart, ../../widgets/motion.dart

### Community 46 - "CLAUDE.md"
Cohesion: 0.05
Nodes (37): Design Context, graphify, 1. Overview, 2. Colors, 3. Typography, 4. Elevation, 5. Components, 6. Do's and Don'ts (+29 more)

## Knowledge Gaps
- **500 isolated node(s):** `flutter_export_environment 2.sh script`, `_rng`, `h`, `studentName`, `creditBalance` (+495 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **10 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `FlutterWindow` connect `Win32Window` to `AppDelegate`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **What connects `flutter_export_environment 2.sh script`, `_rng`, `h` to the rest of the system?**
  _500 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Win32Window` be split into smaller, more focused modules?**
  _Cohesion score 0.0597567424643046 - nodes in this community are weakly interconnected._
- **Should `style_kit.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.0425531914893617 - nodes in this community are weakly interconnected._
- **Should `withdraw.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.04440333024976873 - nodes in this community are weakly interconnected._
- **Should `home.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.046511627906976744 - nodes in this community are weakly interconnected._
- **Should `app_theme.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.05128205128205128 - nodes in this community are weakly interconnected._