Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

$PageTypeOrder = [int[]]@(
    0x00, 0x01, 0x02, 0x03, 0x04, 0x06, 0x07, 0x08,
    0x09, 0x0A, 0x0B, 0x0D, 0x0E, 0x0F, 0x10, 0x11,
    0x12, 0x13, 0x14, 0x15, 0x64, 0x65, 0x66
)

$PageTypes = New-Object 'System.Collections.Generic.Dictionary[int, PSObject]'
$PageTypes[0x00] = [PSCustomObject]@{ Name = "UNALLOCATED_PAGE";      Color = [System.Drawing.Color]::FromArgb(215, 219, 221) }
$PageTypes[0x01] = [PSCustomObject]@{ Name = "DATA_PAGE";             Color = [System.Drawing.Color]::FromArgb(39, 174, 96)   }
$PageTypes[0x02] = [PSCustomObject]@{ Name = "INDEX_PAGE";            Color = [System.Drawing.Color]::FromArgb(30, 136, 229)  }
$PageTypes[0x03] = [PSCustomObject]@{ Name = "TEXT_MIX_PAGE";         Color = [System.Drawing.Color]::FromArgb(142, 68, 173)  }
$PageTypes[0x04] = [PSCustomObject]@{ Name = "TEXT_TREE_PAGE";        Color = [System.Drawing.Color]::FromArgb(216, 27, 96)   }
$PageTypes[0x06] = [PSCustomObject]@{ Name = "WORK_FILE_PAGE";        Color = [System.Drawing.Color]::FromArgb(0, 172, 193)   }
$PageTypes[0x07] = [PSCustomObject]@{ Name = "SORT_PAGE";             Color = [System.Drawing.Color]::FromArgb(253, 216, 53)  }
$PageTypes[0x08] = [PSCustomObject]@{ Name = "GAM_PAGE";              Color = [System.Drawing.Color]::FromArgb(239, 108, 0)   }
$PageTypes[0x09] = [PSCustomObject]@{ Name = "SGAM_PAGE";             Color = [System.Drawing.Color]::FromArgb(121, 85, 72)   }
$PageTypes[0x0A] = [PSCustomObject]@{ Name = "IAM_PAGE";              Color = [System.Drawing.Color]::FromArgb(229, 57, 53)   }
$PageTypes[0x0B] = [PSCustomObject]@{ Name = "PFS_PAGE";              Color = [System.Drawing.Color]::FromArgb(0, 137, 123)   }
$PageTypes[0x0D] = [PSCustomObject]@{ Name = "BOOT_PAGE";             Color = [System.Drawing.Color]::FromArgb(57, 73, 171)   }
$PageTypes[0x0E] = [PSCustomObject]@{ Name = "SYSCONFIG_PAGE";        Color = [System.Drawing.Color]::FromArgb(124, 179, 66)  }
$PageTypes[0x0F] = [PSCustomObject]@{ Name = "FILEHEADER_PAGE";       Color = [System.Drawing.Color]::FromArgb(38, 50, 56)    }
$PageTypes[0x10] = [PSCustomObject]@{ Name = "DIFF_MAP_PAGE";         Color = [System.Drawing.Color]::FromArgb(255, 179, 0)   }
$PageTypes[0x11] = [PSCustomObject]@{ Name = "ML_MAP_PAGE";           Color = [System.Drawing.Color]::FromArgb(103, 58, 183)  }
$PageTypes[0x12] = [PSCustomObject]@{ Name = "DBCC_FORMATTED_PAGE";   Color = [System.Drawing.Color]::FromArgb(144, 164, 174) }
$PageTypes[0x13] = [PSCustomObject]@{ Name = "UNLINKED_REORG_PAGE";   Color = [System.Drawing.Color]::FromArgb(255, 112, 67)  }
$PageTypes[0x14] = [PSCustomObject]@{ Name = "BULK_OPERATION_PAGE";   Color = [System.Drawing.Color]::FromArgb(2, 119, 189)   }
$PageTypes[0x15] = [PSCustomObject]@{ Name = "ENCRYPT_UNALLOC_PAGE";  Color = [System.Drawing.Color]::FromArgb(183, 28, 28)   }
$PageTypes[0x64] = [PSCustomObject]@{ Name = "DUMP_HEADER_PAGE";      Color = [System.Drawing.Color]::FromArgb(171, 71, 188)  }
$PageTypes[0x65] = [PSCustomObject]@{ Name = "DUMP_TRAILER_PAGE";     Color = [System.Drawing.Color]::FromArgb(78, 52, 46)    }
$PageTypes[0x66] = [PSCustomObject]@{ Name = "UNDOFILE_HEADER_PAGE";  Color = [System.Drawing.Color]::FromArgb(158, 157, 36)  }

$DefaultPageType = [PSCustomObject]@{ Name = "UNKNOWN_PAGE"; Color = [System.Drawing.Color]::FromArgb(255, 0, 144) }

$TypeFlagBitMap = New-Object 'System.Collections.Generic.Dictionary[int, string]'
$TypeFlagBitMap[7] = "HAS_COMPRESSION_INFO"

$FlagBitMap = New-Object 'System.Collections.Generic.Dictionary[int, string]'
$FlagBitMap[0]  = "IS_IN_SYSXACT"
$FlagBitMap[1]  = "PG_ALIGNED4"
$FlagBitMap[2]  = "FIXEDLEN_ROW"
$FlagBitMap[3]  = "HAS_FREESLOT"
$FlagBitMap[4]  = "DIRTIED_BY_LC_XACT"
$FlagBitMap[5]  = "ALLOC_NONLOGGED"
$FlagBitMap[6]  = "RestorePending"
$FlagBitMap[7]  = "RestoreBulkPage"
$FlagBitMap[8]  = "TEAR_PROOF"
$FlagBitMap[9]  = "HAS_CHECKSUM"
$FlagBitMap[10] = "ENCRYPTED0"
$FlagBitMap[11] = "ENCRYPTED1"
$FlagBitMap[12] = "ARRAYED"
$FlagBitMap[13] = "VERSION_INFO"
$FlagBitMap[14] = "ADD_BEG"
$FlagBitMap[15] = "ADD_END"

function Get-PageTypeDesc([byte]$pageType) {
    $key = [int]$pageType
    if ($PageTypes.ContainsKey($key)) {
        return $PageTypes[$key].Name
    }
    return "UNKNOWN_PAGE"
}

function Get-PageTypeInfo([byte]$pageType) {
    $key = [int]$pageType
    if ($PageTypes.ContainsKey($key)) {
        return $PageTypes[$key]
    }
    return $DefaultPageType
}

function Get-TypeFlagBitsDesc([byte]$typeFlagBits) {
    $bits = New-Object System.Collections.Generic.List[string]
    for ($i = 0; $i -lt 8; $i++) {
        if (($typeFlagBits -band (1 -shl $i)) -ne 0) {
            if ($TypeFlagBitMap.ContainsKey($i)) {
                $bits.Add($TypeFlagBitMap[$i])
            }
            else {
                $bits.Add("BIT_$i")
            }
        }
    }
    if ($bits.Count -gt 0) { return ($bits -join " | ") }
    return ""
}

function Get-FlagBitsDesc([int16]$flagBits) {
    $bits = New-Object System.Collections.Generic.List[string]
    for ($i = 0; $i -lt 16; $i++) {
        if (([int]$flagBits -band (1 -shl $i)) -ne 0) {
            if ($FlagBitMap.ContainsKey($i)) {
                $bits.Add($FlagBitMap[$i])
            }
            else {
                $bits.Add("BIT_$i")
            }
        }
    }
    if ($bits.Count -gt 0) { return ($bits -join " | ") }
    return ""
}

function Test-HasChecksum([int16]$flagBits)   { return (([int]$flagBits -band (1 -shl 9)) -ne 0) }
function Test-HasTearproof([int16]$flagBits)  { return (([int]$flagBits -band (1 -shl 8)) -ne 0) }
function Test-IsEncrypted([int16]$flagBits)   { return (([int]$flagBits -band 0x0C00) -ne 0) }
function Test-IsCompressed([byte]$typeFlagBits) { return (([int]$typeFlagBits -band 0x80) -ne 0) }

function Get-SortedLegendItems {
    $totalPages = $script:PagesData.Count
    $items = New-Object System.Collections.Generic.List[PSObject]

    foreach ($code in $PageTypeOrder) {
        $cnt = if ($script:TypeCounts.ContainsKey($code)) { [int]$script:TypeCounts[$code] } else { 0 }
        $pct = if ($totalPages -gt 0) { ($cnt / $totalPages) * 100.0 } else { 0.0 }
        $info = $PageTypes[$code]
        $items.Add([PSCustomObject]@{
            Code  = $code
            Name  = $info.Name
            Color = $info.Color
            Count = $cnt
            Pct   = $pct
        })
    }

    foreach ($k in $script:TypeCounts.Keys) {
        if (-not $PageTypes.ContainsKey($k) -and $script:TypeCounts[$k] -gt 0) {
            $cnt = [int]$script:TypeCounts[$k]
            $pct = if ($totalPages -gt 0) { ($cnt / $totalPages) * 100.0 } else { 0.0 }
            $items.Add([PSCustomObject]@{
                Code  = $k
                Name  = $DefaultPageType.Name
                Color = $DefaultPageType.Color
                Count = $cnt
                Pct   = $pct
            })
        }
    }

    return @($items | Sort-Object -Property @{ Expression = { $_.Count }; Descending = $true }, @{ Expression = { $_.Code }; Descending = $false })
}

$script:PagesData = New-Object System.Collections.Generic.List[PSObject]
$script:TypeCounts = New-Object 'System.Collections.Generic.Dictionary[int, int]'
$script:SelectedPageIndex = -1
$script:CellSize = 14
$script:CellGap = 2
$script:ColsPerRow = 32

# --- Form ---
$form = New-Object System.Windows.Forms.Form
$form.Text = "SQL Server MDF/NDF Pages Inspector"
$form.Size = New-Object System.Drawing.Size(1280, 880)
$form.MinimumSize = New-Object System.Drawing.Size(860, 560)
$form.StartPosition = "CenterScreen"
$form.BackColor = [System.Drawing.Color]::FromArgb(245, 246, 250)
$form.Font = New-Object System.Drawing.Font("Segoe UI", 9)

$topPanel = New-Object System.Windows.Forms.Panel
$topPanel.Dock = "Top"
$topPanel.Height = 52
$topPanel.Padding = New-Object System.Windows.Forms.Padding(8)
$topPanel.BackColor = [System.Drawing.Color]::White
$form.Controls.Add($topPanel)

$topLayout = New-Object System.Windows.Forms.TableLayoutPanel
$topLayout.Dock = "Fill"
$topLayout.ColumnCount = 5
$topLayout.RowCount = 1
[void]$topLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::AutoSize)))
[void]$topLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 100)))
[void]$topLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::AutoSize)))
[void]$topLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::AutoSize)))
[void]$topLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::AutoSize)))
[void]$topLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Percent, 100)))
$topPanel.Controls.Add($topLayout)

$lblFile = New-Object System.Windows.Forms.Label
$lblFile.Text = "MDF / NDF File:"
$lblFile.AutoSize = $true
$lblFile.Anchor = [System.Windows.Forms.AnchorStyles]::Left
$lblFile.Margin = New-Object System.Windows.Forms.Padding(4, 0, 8, 0)
$topLayout.Controls.Add($lblFile, 0, 0)

$txtFilePath = New-Object System.Windows.Forms.TextBox
$txtFilePath.Anchor = [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
$txtFilePath.MinimumSize = New-Object System.Drawing.Size(120, 23)
$txtFilePath.ReadOnly = $true
$txtFilePath.Margin = New-Object System.Windows.Forms.Padding(0, 0, 8, 0)
$topLayout.Controls.Add($txtFilePath, 1, 0)

$btnBrowse = New-Object System.Windows.Forms.Button
$btnBrowse.Text = "Browse..."
$btnBrowse.Size = New-Object System.Drawing.Size(88, 27)
$btnBrowse.Anchor = [System.Windows.Forms.AnchorStyles]::Left
$btnBrowse.Margin = New-Object System.Windows.Forms.Padding(0, 0, 6, 0)
$topLayout.Controls.Add($btnBrowse, 2, 0)

$btnScan = New-Object System.Windows.Forms.Button
$btnScan.Text = "Scan Pages"
$btnScan.Size = New-Object System.Drawing.Size(102, 27)
$btnScan.Anchor = [System.Windows.Forms.AnchorStyles]::Left
$btnScan.BackColor = [System.Drawing.Color]::FromArgb(41, 128, 185)
$btnScan.ForeColor = [System.Drawing.Color]::White
$btnScan.FlatStyle = "Flat"
$btnScan.Enabled = $false
$btnScan.Margin = New-Object System.Windows.Forms.Padding(0, 0, 10, 0)
$topLayout.Controls.Add($btnScan, 3, 0)

$lblStatus = New-Object System.Windows.Forms.Label
$lblStatus.Text = "Idle"
$lblStatus.AutoSize = $true
$lblStatus.Anchor = [System.Windows.Forms.AnchorStyles]::Left
$lblStatus.ForeColor = [System.Drawing.Color]::DimGray
$lblStatus.Margin = New-Object System.Windows.Forms.Padding(2, 0, 6, 0)
$topLayout.Controls.Add($lblStatus, 4, 0)

$rightPanel = New-Object System.Windows.Forms.Panel
$rightPanel.Dock = "Right"
$rightPanel.Width = 410
$rightPanel.Padding = New-Object System.Windows.Forms.Padding(10)
$rightPanel.BackColor = [System.Drawing.Color]::FromArgb(245, 246, 250)
$form.Controls.Add($rightPanel)

$grpInspector = New-Object System.Windows.Forms.GroupBox
$grpInspector.Text = "Page Header"
$grpInspector.Dock = "Fill"
$grpInspector.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
$rightPanel.Controls.Add($grpInspector)

$txtInspector = New-Object System.Windows.Forms.RichTextBox
$txtInspector.Dock = "Fill"
$txtInspector.ReadOnly = $true
$txtInspector.BackColor = [System.Drawing.Color]::White
$txtInspector.Font = New-Object System.Drawing.Font("Consolas", 9.5)
$txtInspector.BorderStyle = "None"
$txtInspector.Text = "Select an .mdf or .ndf file, scan its 8KB pages, and click any page square in the grid to view TypeFlagBits (offset 2) and FlagBits (offsets 4-5)."
$grpInspector.Controls.Add($txtInspector)

$leftContainer = New-Object System.Windows.Forms.Panel
$leftContainer.Dock = "Fill"
$leftContainer.Padding = New-Object System.Windows.Forms.Padding(10, 10, 0, 10)
$form.Controls.Add($leftContainer)
$leftContainer.BringToFront()

$bottomPanel = New-Object System.Windows.Forms.GroupBox
$bottomPanel.Text = "Page Type Distribution (%)"
$bottomPanel.Dock = "Bottom"
$bottomPanel.Height = 285
$bottomPanel.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
$leftContainer.Controls.Add($bottomPanel)

$scrollPiePanel = New-Object System.Windows.Forms.Panel
$scrollPiePanel.Dock = "Fill"
$scrollPiePanel.AutoScroll = $true
$scrollPiePanel.BackColor = [System.Drawing.Color]::White
$bottomPanel.Controls.Add($scrollPiePanel)

$picPieChart = New-Object System.Windows.Forms.PictureBox
$picPieChart.Location = New-Object System.Drawing.Point(0, 0)
$picPieChart.Size = New-Object System.Drawing.Size(760, 255)
$picPieChart.BackColor = [System.Drawing.Color]::White
$scrollPiePanel.Controls.Add($picPieChart)

$gridGroup = New-Object System.Windows.Forms.GroupBox
$gridGroup.Text = "8KB Page Grid"
$gridGroup.Dock = "Fill"
$gridGroup.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
$leftContainer.Controls.Add($gridGroup)
$gridGroup.BringToFront()

$scrollPanel = New-Object System.Windows.Forms.Panel
$scrollPanel.Dock = "Fill"
$scrollPanel.AutoScroll = $true
$scrollPanel.BackColor = [System.Drawing.Color]::White
$gridGroup.Controls.Add($scrollPanel)

$picGrid = New-Object System.Windows.Forms.PictureBox
$picGrid.Location = New-Object System.Drawing.Point(0, 0)
$picGrid.Size = New-Object System.Drawing.Size(600, 400)
$picGrid.BackColor = [System.Drawing.Color]::White
$scrollPanel.Controls.Add($picGrid)

function Update-Inspector([int]$pageIndex) {
    if ($pageIndex -lt 0 -or $pageIndex -ge $script:PagesData.Count) { return }

    $p = $script:PagesData[$pageIndex]
    $pageTypeDesc = Get-PageTypeDesc $p.PageType
    $typeFlagDesc = Get-TypeFlagBitsDesc $p.TypeFlagBits
    $flagBitsDesc = Get-FlagBitsDesc $p.FlagBits

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("Page Number : $($p.PageNumber) (0x$($p.PageNumber.ToString('X')))")
    [void]$sb.AppendLine("Byte Offset : $($p.ByteOffset)")
    [void]$sb.AppendLine("--------------------------------------------------")
    [void]$sb.AppendLine("Offset 1 - PageType")
    [void]$sb.AppendLine("  Byte      : 0x$($p.PageType.ToString('X2')) ($($p.PageType))")
    [void]$sb.AppendLine("  Type      : $pageTypeDesc")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("Offset 2 - TypeFlagBits")
    [void]$sb.AppendLine("  Byte      : 0x$($p.TypeFlagBits.ToString('X2')) (Bin: $([Convert]::ToString($p.TypeFlagBits, 2).PadLeft(8, '0')))")
    [void]$sb.AppendLine("  Summary   : $(if ($typeFlagDesc) { $typeFlagDesc } else { '(none)' })")
    [void]$sb.AppendLine("  Set Bits  :")
    $anyTypeBit = $false
    for ($i = 0; $i -lt 8; $i++) {
        if (($p.TypeFlagBits -band (1 -shl $i)) -ne 0) {
            $anyTypeBit = $true
            $desc = if ($TypeFlagBitMap.ContainsKey($i)) { $TypeFlagBitMap[$i] } else { "BIT_$i" }
            [void]$sb.AppendLine("    Bit $i (0x$((1 -shl $i).ToString('X2'))): $desc")
        }
    }
    if (-not $anyTypeBit) { [void]$sb.AppendLine("    (no bits set)") }

    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("Offsets 4-5 - FlagBits (Int16 Little-Endian)")
    $uFlagBits = [uint16]([int]$p.FlagBits -band 0xFFFF)
    $hexFlag = $uFlagBits.ToString("X4")
    $binFlag = [Convert]::ToString([int]$uFlagBits, 2).PadLeft(16, "0")
    [void]$sb.AppendLine("  Int16/Hex : $($p.FlagBits) / 0x$hexFlag (Bin: $binFlag)")
    [void]$sb.AppendLine("  Summary   : $(if ($flagBitsDesc) { $flagBitsDesc } else { '(none)' })")
    [void]$sb.AppendLine("  Set Bits  :")
    $anyFlagBit = $false
    for ($i = 0; $i -lt 16; $i++) {
        if (([int]$p.FlagBits -band (1 -shl $i)) -ne 0) {
            $anyFlagBit = $true
            $desc = if ($FlagBitMap.ContainsKey($i)) { $FlagBitMap[$i] } else { "BIT_$i" }
            [void]$sb.AppendLine("    Bit $i (0x$((1 -shl $i).ToString('X4'))): $desc")
        }
    }
    if (-not $anyFlagBit) { [void]$sb.AppendLine("    (no bits set)") }

    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("--------------------------------------------------")
    [void]$sb.AppendLine("Page Status:")
    [void]$sb.AppendLine("  HasChecksum  : $(Test-HasChecksum $p.FlagBits)")
    [void]$sb.AppendLine("  HasTearproof : $(Test-HasTearproof $p.FlagBits)")
    [void]$sb.AppendLine("  IsEncrypted  : $(Test-IsEncrypted $p.FlagBits)")
    [void]$sb.AppendLine("  IsCompressed : $(Test-IsCompressed $p.TypeFlagBits)")

    $txtInspector.Text = $sb.ToString()
}

function Resize-GridCanvas {
    if ($script:PagesData.Count -eq 0) { return }

    $step = $script:CellSize + $script:CellGap
    $availWidth = [Math]::Max(200, $scrollPanel.ClientSize.Width - 25)
    $script:ColsPerRow = [Math]::Max(1, [Math]::Floor($availWidth / $step))

    $totalRows = [Math]::Ceiling($script:PagesData.Count / $script:ColsPerRow)
    $reqWidth = ($script:ColsPerRow * $step) + 10
    $reqHeight = ($totalRows * $step) + 10

    $picGrid.Size = New-Object System.Drawing.Size($reqWidth, $reqHeight)
    $picGrid.Invalidate()
}

function Resize-PieCanvas {
    $availHeight = [Math]::Max(220, $scrollPiePanel.ClientSize.Height - 8)
    $rowsPerCol = [Math]::Max(1, [Math]::Floor(($availHeight - 24) / 18))

    $totalEntries = (Get-SortedLegendItems).Count
    $colsNeeded = [Math]::Max(1, [Math]::Ceiling($totalEntries / $rowsPerCol))
    $diameter = [Math]::Min($availHeight - 24, 175)
    if ($diameter -lt 60) { $diameter = 60 }

    $reqWidth = $diameter + 55 + ($colsNeeded * 285) + 20
    $reqHeight = [Math]::Max($availHeight, ($rowsPerCol * 18) + 28)

    $picPieChart.Size = New-Object System.Drawing.Size($reqWidth, $reqHeight)
    $picPieChart.Invalidate()
}

$btnBrowse.Add_Click({
    $ofd = New-Object System.Windows.Forms.OpenFileDialog
    $ofd.Filter = "SQL Server Data Files (*.mdf;*.ndf)|*.mdf;*.ndf|All Files (*.*)|*.*"
    $ofd.Title = "Select MDF or NDF File"
    if ($ofd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $txtFilePath.Text = $ofd.FileName
        $btnScan.Enabled = $true
        $lblStatus.Text = "Ready to scan"
    }
})

$btnScan.Add_Click({
    $path = $txtFilePath.Text
    if (-not (Test-Path -LiteralPath $path)) {
        [System.Windows.Forms.MessageBox]::Show("File not found.", "Error", "OK", "Error")
        return
    }

    $btnScan.Enabled = $false
    $btnBrowse.Enabled = $false
    $lblStatus.Text = "Scanning..."
    $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
    [System.Windows.Forms.Application]::DoEvents()

    try {
        $script:PagesData = New-Object System.Collections.Generic.List[PSObject]
        $script:TypeCounts = New-Object 'System.Collections.Generic.Dictionary[int, int]'
        $script:SelectedPageIndex = -1

        $fs = [System.IO.File]::Open($path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
        $buffer = New-Object byte[] 8192
        $pageNum = 0

        while ($true) {
            $read = $fs.Read($buffer, 0, 8192)
            if ($read -lt 6) { break }

            $pageType     = $buffer[1]
            $typeFlagBits = $buffer[2]
            $flagBits     = [BitConverter]::ToInt16($buffer, 4)

            $script:PagesData.Add([PSCustomObject]@{
                PageNumber   = $pageNum
                ByteOffset   = [int64]$pageNum * 8192
                PageType     = $pageType
                TypeFlagBits = $typeFlagBits
                FlagBits     = $flagBits
            })

            $tKey = [int]$pageType
            if (-not $script:TypeCounts.ContainsKey($tKey)) {
                $script:TypeCounts[$tKey] = 0
            }
            $script:TypeCounts[$tKey]++

            $pageNum++
            if ($read -lt 8192) { break }
        }
        $fs.Close()

        $gridGroup.Text = "8KB Page Grid (Total Pages: $($script:PagesData.Count))"
        $lblStatus.Text = "$($script:PagesData.Count) pages"

        Resize-GridCanvas
        Resize-PieCanvas

        if ($script:PagesData.Count -gt 0) {
            $script:SelectedPageIndex = 0
            Update-Inspector 0
        }
    }
    catch {
        [System.Windows.Forms.MessageBox]::Show("Failed to scan file: $($_.Exception.Message)", "Error", "OK", "Error")
        $lblStatus.Text = "Error"
    }
    finally {
        $form.Cursor = [System.Windows.Forms.Cursors]::Default
        $btnScan.Enabled = $true
        $btnBrowse.Enabled = $true
    }
})

$scrollPanel.Add_Resize({ Resize-GridCanvas })
$scrollPiePanel.Add_Resize({ Resize-PieCanvas })

$picGrid.Add_Paint({
    param($sender, $e)
    $g = $e.Graphics
    $g.Clear([System.Drawing.Color]::White)

    if ($script:PagesData.Count -eq 0) { return }

    $step = $script:CellSize + $script:CellGap
    $clip = $e.ClipRectangle

    $firstRow = [Math]::Max(0, [Math]::Floor(($clip.Top - 5) / $step))
    $lastRow  = [Math]::Min([Math]::Ceiling($script:PagesData.Count / $script:ColsPerRow), [Math]::Ceiling(($clip.Bottom - 5) / $step))

    $brushCache = New-Object 'System.Collections.Generic.Dictionary[int, System.Drawing.SolidBrush]'
    $borderPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(190, 190, 190), 1)
    $selectPen = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)

    for ($r = $firstRow; $r -lt $lastRow; $r++) {
        for ($c = 0; $c -lt $script:ColsPerRow; $c++) {
            $idx = ($r * $script:ColsPerRow) + $c
            if ($idx -ge $script:PagesData.Count) { break }

            $pType = [int]$script:PagesData[$idx].PageType
            if (-not $brushCache.ContainsKey($pType)) {
                $info = Get-PageTypeInfo ([byte]$pType)
                $brushCache[$pType] = New-Object System.Drawing.SolidBrush($info.Color)
            }

            $x = 5 + ($c * $step)
            $y = 5 + ($r * $step)

            $g.FillRectangle($brushCache[$pType], $x, $y, $script:CellSize, $script:CellSize)
            $g.DrawRectangle($borderPen, $x, $y, $script:CellSize, $script:CellSize)

            if ($idx -eq $script:SelectedPageIndex) {
                $g.DrawRectangle($selectPen, $x - 1, $y - 1, $script:CellSize + 2, $script:CellSize + 2)
            }
        }
    }

    foreach ($b in $brushCache.Values) { $b.Dispose() }
    $borderPen.Dispose()
    $selectPen.Dispose()
})

$picGrid.Add_MouseClick({
    param($sender, $e)
    if ($script:PagesData.Count -eq 0) { return }

    $step = $script:CellSize + $script:CellGap
    $col = [Math]::Floor(($e.X - 5) / $step)
    $row = [Math]::Floor(($e.Y - 5) / $step)

    if ($col -ge 0 -and $col -lt $script:ColsPerRow -and $row -ge 0) {
        $idx = ($row * $script:ColsPerRow) + $col
        if ($idx -ge 0 -and $idx -lt $script:PagesData.Count) {
            $script:SelectedPageIndex = $idx
            Update-Inspector $idx
            $picGrid.Invalidate()
        }
    }
})

$picPieChart.Add_Paint({
    param($sender, $e)
    $g = $e.Graphics
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.Clear([System.Drawing.Color]::White)

    $totalPages = $script:PagesData.Count
    if ($totalPages -eq 0) {
        $font = New-Object System.Drawing.Font("Segoe UI", 10)
        $g.DrawString("Scan a file to view PageType distribution.", $font, [System.Drawing.Brushes]::Gray, 20, 20)
        $font.Dispose()
        return
    }

    $diameter = [Math]::Min($picPieChart.Height - 28, 175)
    if ($diameter -lt 60) { $diameter = 60 }

    $pieRect = New-Object System.Drawing.Rectangle(20, 14, $diameter, $diameter)
    $startAngle = 0.0
    $outlinePen = New-Object System.Drawing.Pen([System.Drawing.Color]::White, 1.5)

    $legendItems = Get-SortedLegendItems

    foreach ($item in $legendItems) {
        if ($item.Count -le 0) { continue }

        $sweepAngle = [float](($item.Count / $totalPages) * 360.0)
        $brush = New-Object System.Drawing.SolidBrush($item.Color)

        if ($sweepAngle -gt 0) {
            $g.FillPie($brush, $pieRect, $startAngle, $sweepAngle)
            $g.DrawPie($outlinePen, $pieRect, $startAngle, $sweepAngle)
        }

        $startAngle += $sweepAngle
        $brush.Dispose()
    }

    $legendX = $diameter + 50
    $legendY = 12
    $maxLegendBottom = $picPieChart.Height - 12
    $legendFont = New-Object System.Drawing.Font("Segoe UI", 8.5)
    $mutedBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::DimGray)

    foreach ($item in $legendItems) {
        if ($legendY + 16 -gt $maxLegendBottom) {
            $legendY = 12
            $legendX += 285
        }

        $brush = New-Object System.Drawing.SolidBrush($item.Color)
        $g.FillRectangle($brush, $legendX, $legendY + 2, 12, 12)
        $g.DrawRectangle([System.Drawing.Pens]::DimGray, $legendX, $legendY + 2, 12, 12)

        $labelText = "{0} (0x{1:X2}): {2:N2}% ({3})" -f $item.Name, $item.Code, $item.Pct, $item.Count
        $textBrush = if ($item.Count -gt 0) { [System.Drawing.Brushes]::Black } else { $mutedBrush }
        $g.DrawString($labelText, $legendFont, $textBrush, $legendX + 18, $legendY)

        $legendY += 18
        $brush.Dispose()
    }

    $legendFont.Dispose()
    $mutedBrush.Dispose()
    $outlinePen.Dispose()
})

[void]$form.ShowDialog()