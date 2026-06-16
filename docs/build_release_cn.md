# Windows 试玩包构建说明

更新日期：2026-06-16

## 构建目标

当前项目已配置 Godot `Windows Desktop` 导出 preset，默认输出到：

```text
builds/windows/balatro2.exe
```

构建产物位于 `builds/`，该目录只用于本机发布包，不提交到 Git。

## 构建命令

```powershell
New-Item -ItemType Directory -Force builds/windows
& 'E:\dev\game_studio\Godot_v4.6.3-stable_mono_win64\Godot_v4.6.3-stable_mono_win64_console.exe' --path 'E:\dev\game_studio\games\balatro-2' --headless --export-release 'Windows Desktop' 'builds/windows/balatro2.exe'
```

## 验收命令

构建前后都应运行：

```powershell
& 'E:\dev\game_studio\Godot_v4.6.3-stable_mono_win64\Godot_v4.6.3-stable_mono_win64_console.exe' --path 'E:\dev\game_studio\games\balatro-2' --headless --script 'res://tests/service_rules_test.gd'
```

```powershell
& 'E:\dev\game_studio\Godot_v4.6.3-stable_mono_win64\Godot_v4.6.3-stable_mono_win64_console.exe' --path 'E:\dev\game_studio\games\balatro-2' --headless --script 'res://tests/smoke_test.gd'
```

## 试玩交付物

把 `builds/windows/` 目录整体打包给试玩者。当前 Windows 导出使用外置 `.pck`，因此 `.exe` 和 `.pck` 需要放在同一个目录。

本机当前生成的 zip：

```text
builds/balatro2-windows-playtest.zip
```

重新打包命令：

```powershell
Compress-Archive -Path builds/windows/* -DestinationPath builds/balatro2-windows-playtest.zip -Force
```
