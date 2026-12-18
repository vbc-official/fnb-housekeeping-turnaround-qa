<#
.SYNOPSIS
PowerShell runner for standalone skill repository fnb-housekeeping-turnaround-qa.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/fnb-housekeeping-turnaround-qa'
)

$ErrorActionPreference = 'Stop'
$SkillId = '314'
$SkillSlug = 'fnb-housekeeping-turnaround-qa'
$RepoUrl = 'https://github.com/vbc-official/fnb-housekeeping-turnaround-qa.git'

$RequiredInputs = @(
    @{ Field = 'Số lượng & diện tích phòng'; Detail = 'Số lượng phòng theo từng hạng (Studio, 1PN, 2PN, Suite), diện tích trung bình và số giường mỗi phòng.' },
    @{ Field = 'Giờ Check-out & Check-in chuẩn'; Detail = 'Khung giờ trả phòng (thường 12h00) và nhận phòng (thường 14h00) để tính quỹ thời gian quay vòng cao điểm.' },
    @{ Field = 'Định mức đồ vải (Linen Par)'; Detail = 'Tỷ lệ bộ ga gối khăn dự phòng hiện có (chuẩn 3 Par: 1 trong phòng, 1 ở xưởng giặt, 1 trong kho) và quy trình giặt ủi.' },
    @{ Field = 'Danh mục hóa chất & dụng cụ'; Detail = 'Các loại dung dịch tẩy rửa kính, sàn, toilet, khử mùi, máy hút bụi và xe đẩy buồng phòng (Trolley).' }
)
$Checklist = @(
    'Tài liệu SOP Quy trình dọn phòng 7 bước kèm sơ đồ di chuyển theo chiều kim đồng hồ.',
    'Bảng chấm điểm kiểm tra chất lượng phòng (Room Inspection Checklist 25 điểm) dành cho Giám sát.',
    'Quy định mã hóa màu khăn lau, an toàn hóa chất và quy trình xử lý đồ thất lạc Lost & Found.',
    'Kế hoạch định biên nhân sự buồng phòng theo công suất và lịch Deep Cleaning hằng quý.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Chuẩn hóa quy trình dọn phòng (Housekeeping) và kiểm tra chất lượng buồng'
            Category = 'F&B, Nhà hàng, Khách sạn & Du lịch'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
