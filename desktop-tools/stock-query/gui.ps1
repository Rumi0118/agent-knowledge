$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$LogFile = Join-Path $ScriptDir "gui.log"
"$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  gui started, PID=$PID" | Out-File -FilePath $LogFile -Append -Encoding UTF8

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

try {

$FetchScript = Join-Path $ScriptDir "fetch-stock-data.ps1"
$ReportsDir  = Join-Path $ScriptDir "reports"
if (-not (Test-Path $ReportsDir)) { New-Item -ItemType Directory -Force -Path $ReportsDir | Out-Null }

[xml]$Xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="stock-query" Width="580" SizeToContent="Height" MinHeight="260" MaxHeight="700" WindowStartupLocation="CenterScreen">
    <Grid Margin="16">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
        </Grid.RowDefinitions>

        <TextBlock Grid.Row="0" Text="台股查詢 — TWSE 資料 + ChatGPT 分析" FontSize="18" FontWeight="Bold" Margin="0,0,0,12"/>

        <StackPanel Grid.Row="1" Orientation="Horizontal" Margin="0,0,0,8">
            <TextBlock Text="代號或名稱：" VerticalAlignment="Center" Width="100"/>
            <TextBox x:Name="CodeInput" Width="180" Height="24" VerticalContentAlignment="Center"/>
            <TextBlock Text="（例：2330 或 東方風能）" Foreground="Gray" VerticalAlignment="Center" Margin="8,0,0,0"/>
        </StackPanel>

        <StackPanel Grid.Row="2" Orientation="Horizontal" Margin="0,0,0,8">
            <TextBlock Text="同業代號：" VerticalAlignment="Center" Width="100"/>
            <TextBox x:Name="PeerInput" Width="180" Height="24" VerticalContentAlignment="Center"/>
            <TextBlock Text="（選填，逗號分隔，例：9958,2072）" Foreground="Gray" VerticalAlignment="Center" Margin="8,0,0,0"/>
        </StackPanel>

        <StackPanel Grid.Row="3" Orientation="Horizontal" Margin="0,4,0,12">
            <Button x:Name="QueryButton" Content="查詢 + ChatGPT 分析" Width="180" Height="30" FontWeight="Bold"/>
            <Button x:Name="OpenReportsButton" Content="開啟 reports 資料夾" Width="160" Height="30" Margin="12,0,0,0"/>
        </StackPanel>

        <TextBlock x:Name="StatusText" Grid.Row="4" Foreground="Gray" Margin="0,0,0,8" TextWrapping="Wrap" FontSize="13"
                   Text="準備就緒。按「查詢 + ChatGPT 分析」開始；首次呼叫 ChatGPT 約 30-60 秒。"/>

        <ScrollViewer Grid.Row="5" VerticalScrollBarVisibility="Auto" MaxHeight="240">
            <StackPanel x:Name="ResultPanel"/>
        </ScrollViewer>
    </Grid>
</Window>
"@

$Reader = New-Object System.Xml.XmlNodeReader $Xaml
$Window = [Windows.Markup.XamlReader]::Load($Reader)

$CodeInput         = $Window.FindName("CodeInput")
$PeerInput         = $Window.FindName("PeerInput")
$QueryButton       = $Window.FindName("QueryButton")
$OpenReportsButton = $Window.FindName("OpenReportsButton")
$StatusText        = $Window.FindName("StatusText")
$ResultPanel       = $Window.FindName("ResultPanel")

function Set-Status([string]$msg, [string]$color = "Gray") {
    $StatusText.Text = $msg
    $StatusText.Foreground = $color
    $Window.Dispatcher.Invoke([action]{}, [Windows.Threading.DispatcherPriority]::Render) | Out-Null
    "$(Get-Date -Format 'HH:mm:ss')  $msg" | Out-File -FilePath $LogFile -Append -Encoding UTF8
}

function Add-Card([string]$text, [string]$bg = "#F1EFE8", [string]$fg = "#444441", [bool]$bold = $false) {
    $border = New-Object System.Windows.Controls.Border
    $border.Background = [System.Windows.Media.BrushConverter]::new().ConvertFrom($bg)
    $border.CornerRadius = "8"
    $border.Padding = "10"
    $border.Margin = "0,0,0,6"

    $tb = New-Object System.Windows.Controls.TextBlock
    $tb.Text = $text
    $tb.FontSize = "13"
    $tb.TextWrapping = "Wrap"
    $tb.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFrom($fg)
    if ($bold) { $tb.FontWeight = "Bold" }
    $border.Child = $tb
    $ResultPanel.Children.Add($border) | Out-Null
}

function Invoke-StockQuery {
    $ResultPanel.Children.Clear()
    $code = $CodeInput.Text.Trim()
    if (-not $code) {
        Set-Status "請先輸入代號或名稱。" "#B00000"
        return
    }
    $peers = $PeerInput.Text.Trim()

    $QueryButton.IsEnabled = $false
    $OpenReportsButton.IsEnabled = $false
    try {
        $tmpOut = Join-Path $env:TEMP "stock-query-gui-$(Get-Random -Maximum 999999)"
        New-Item -ItemType Directory -Force -Path $tmpOut | Out-Null

        # Step 1: resolve name to code if input is not all digits
        $resolvedCode = $code
        if ($code -notmatch '^\d+$') {
            Set-Status "找代號中（公司簡稱模糊比對）..."
            $nameResult = & powershell.exe -File $FetchScript -Name $code -OutDir $tmpOut 2>&1 | Out-String
            try {
                $parsed = $nameResult | ConvertFrom-Json
                if (-not $parsed.found) {
                    Set-Status "查無符合「$code」的公司。" "#B00000"
                    return
                }
                $matchList = @($parsed.matches)
                if ($matchList.Count -gt 1) {
                    $listText = ($matchList | ForEach-Object { "$($_.code) $($_.name)" }) -join "`n"
                    Add-Card "符合多筆，請改用代號：`n$listText" "#FAEEDA" "#633806"
                    Set-Status "多筆符合，請改用代號重新查詢。" "#633806"
                    return
                }
                $resolvedCode = $matchList[0].code
                Add-Card "找到代號：$resolvedCode $($matchList[0].name)" "#E6F1FB" "#0C447C"
            } catch {
                Set-Status "代號解析失敗：$($_.Exception.Message)" "#B00000"
                return
            }
        }

        # Step 2: fetch + ChatGPT
        Set-Status "抓證交所 API + 呼叫 ChatGPT（首次冷啟動 30-60 秒）..."
        $psArgs = @('-File', $FetchScript, '-Code', $resolvedCode, '-OutDir', $tmpOut, '-AskChatGPT')
        if ($peers) {
            $peerList = ($peers -split '[,\s]+') | Where-Object { $_ }
            if ($peerList.Count -gt 0) {
                $psArgs += '-PeerCodes'
                $psArgs += ($peerList -join ',')
            }
        }
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        $null = & powershell.exe @psArgs 2>&1
        $sw.Stop()
        $exit = $LASTEXITCODE

        if ($exit -ne 0) {
            Set-Status "fetch-stock-data.ps1 exit $exit。可能是 ChatGPT cold-start，請重試一次。" "#B00000"
            return
        }

        # Step 3: read summary + show brief card
        $summaryPath = Join-Path $tmpOut "summary_$resolvedCode.json"
        if (Test-Path $summaryPath) {
            try {
                $summary = Get-Content $summaryPath -Raw -Encoding UTF8 | ConvertFrom-Json
                $wkChg = if ($null -ne $summary.weeklyChangePercent) { "$([math]::Round($summary.weeklyChangePercent, 2))%" } else { "—" }
                $mkChg = if ($null -ne $summary.marketWeeklyChangePercent) { "$([math]::Round($summary.marketWeeklyChangePercent, 2))%" } else { "—" }
                $rel   = if ($null -ne $summary.relativeToMarket) { "$([math]::Round($summary.relativeToMarket, 2))%" } else { "—" }
                $summaryText = "本週漲跌：$wkChg    大盤：$mkChg    相對強弱：$rel"
                Add-Card $summaryText "#E6F1FB" "#0C447C" $true

                if ($summary.exDividendInfo -and $summary.exDividendInfo.hasRecentExDividend) {
                    $exi = $summary.exDividendInfo
                    Add-Card ("除權息：$($exi.status) $($exi.exDate) ($($exi.type))") "#FAEEDA" "#633806"
                }
                if ($summary.institutionalSummary) {
                    $ins = $summary.institutionalSummary
                    Add-Card ("三大法人本週：$($ins.netDirection) / 主導 $($ins.dominantInvestor) / 與股價方向一致=$($ins.alignedWithPriceDirection)") "#F1EFE8" "#444441"
                }
                $flagCount = @($summary.newDataQualityFlags).Count
                if ($flagCount -gt 0) {
                    Add-Card ("⚠ 資料品質提醒：$flagCount 筆新 flag（詳見報告內 markdown）") "#FCEBEB" "#791F1F"
                }
            } catch {
                Add-Card "summary.json 解析失敗：$($_.Exception.Message)" "#FCEBEB" "#791F1F"
            }
        }

        # Step 4: copy skeleton to reports/
        $skeleton = Join-Path $tmpOut "report_skeleton_$resolvedCode.md"
        if (-not (Test-Path $skeleton)) {
            Set-Status "找不到 skeleton 檔：$skeleton" "#B00000"
            return
        }
        $dateStr = Get-Date -Format "yyyyMMdd"
        $finalName = "$resolvedCode`_$dateStr.md"
        $finalPath = Join-Path $ReportsDir $finalName
        Copy-Item $skeleton $finalPath -Force

        # Step 5: open in default editor
        Start-Process $finalPath
        Set-Status "已存檔：$finalPath（耗時 $([math]::Round($sw.Elapsed.TotalSeconds, 1)) 秒），已用預設編輯器開啟。" "#0C447C"
    } finally {
        $QueryButton.IsEnabled = $true
        $OpenReportsButton.IsEnabled = $true
    }
}

$QueryButton.Add_Click({ Invoke-StockQuery })
$CodeInput.Add_KeyDown({ if ($_.Key -eq "Return") { Invoke-StockQuery } })
$PeerInput.Add_KeyDown({ if ($_.Key -eq "Return") { Invoke-StockQuery } })
$OpenReportsButton.Add_Click({ Start-Process $ReportsDir })

$Window.Add_Loaded({ $CodeInput.Focus() | Out-Null })

$null = $Window.ShowDialog()

} catch {
    "$(Get-Date -Format 'HH:mm:ss')  FATAL: $($_.Exception.Message)`n$($_.ScriptStackTrace)" | Out-File -FilePath $LogFile -Append -Encoding UTF8
    [System.Windows.MessageBox]::Show("Fatal error: $($_.Exception.Message)`nSee gui.log for details.", "stock-query gui") | Out-Null
}
