# PewCB.Blanks
This repository contains design files and templates for PewCB blanks. You can order the blanks from the [PewCB website](https://pewcb.com/blanks/).

We provide templates for KiCad and Altium Designer. If you need a template for another PCB design tool, please open an issue to request it.

## Install KiCad templates

Open KiCad 10 or later at least once, then run this from the repository root in PowerShell:

```powershell
.\installKicadTemplates.ps1
```

The installer selects the newest KiCad version folder under your Windows Documents folder
and creates its `template` subfolder if needed. For a custom location, pass
`-TemplatesDirectory 'D:\KiCad\template'`.

The installer replaces existing templates with the same names. In KiCad, open
**File > New Project from Template** and select the **User Templates** tab.

## Install Altium Designer templates

Run this from the repository root in PowerShell:

```powershell
.\installAltiumTemplates.ps1
```

The installer selects the newest `AD<number>\Templates` folder it finds under
Windows Public Documents (`Public Documents\Altium`). To use a custom location
or target a specific Altium version, pass an explicit path:

```powershell
.\installAltiumTemplates.ps1 -TemplatesDirectory 'D:\Altium\Templates'
```

The installer copies the `.PrjPcb` and `.PcbDoc` files side by side. It overwrites
files with matching names and leaves other templates alone.

In Altium Designer, go to **Tools > Preferences > Data Management > Templates**
and set **Template visibility** to **Server & Local** so the installed templates are shown.
Check that **Local Template folder** matches the install destination. Then open
**File > New > Project** and select a PewCB template.
