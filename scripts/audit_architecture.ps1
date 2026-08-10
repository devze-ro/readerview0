param([string]$RepoRoot = (Split-Path -Parent $PSScriptRoot))

$ErrorActionPreference = "Stop"
$RepoRoot = (Resolve-Path -LiteralPath $RepoRoot).Path
$Code = Join-Path $RepoRoot "code"
$Failures = [System.Collections.Generic.List[string]]::new()
$Required = @(
  "code\readerview0_version.h",
  "code\readerview0.h",
  "code\readerview0.c",
  "code\readerview0_sources.manifest",
  "code\reader_view\reader_view.h",
  "code\reader_view\reader_view.c",
  "code\reader_view\reader_view_debug.h",
  "code\reader_view\reader_view_debug.c"
)
foreach ($relative in $Required) {
  if (!(Test-Path -LiteralPath (Join-Path $RepoRoot $relative) -PathType Leaf)) {
    $Failures.Add("missing required package file: $relative")
  }
}

$Unity = Join-Path $Code "readerview0.c"
if (Test-Path -LiteralPath $Unity) {
  $UnityText = [System.IO.File]::ReadAllText($Unity)
  $Count = ([regex]::Matches($UnityText, 'reader_view/reader_view\.c')).Count
  if ($Count -ne 1) { $Failures.Add("readerview0.c must include reader_view.c exactly once") }
  $DebugCount = ([regex]::Matches($UnityText, 'reader_view/reader_view_debug\.c')).Count
  if ($DebugCount -ne 1) { $Failures.Add("readerview0.c must include reader_view_debug.c exactly once") }
  if ($UnityText -match 'ui0\.c') { $Failures.Add("readerview0.c must not embed UI0") }
}

$Header = Join-Path $Code "readerview0.h"
if (Test-Path -LiteralPath $Header) {
  $HeaderText = [System.IO.File]::ReadAllText($Header)
  foreach ($requiredText in @('#include "ui0.h"', 'UI0_API_VERSION != READERVIEW0_UI0_REQUIRED_API_VERSION')) {
    if (!$HeaderText.Contains($requiredText)) { $Failures.Add("readerview0.h missing: $requiredText") }
  }
}

$VersionHeader = Join-Path $Code "readerview0_version.h"
if (Test-Path -LiteralPath $VersionHeader) {
  $VersionHeaderText = [System.IO.File]::ReadAllText($VersionHeader)
  foreach ($requiredText in @(
    '#define READERVIEW0_API_VERSION 4',
    '#define READERVIEW0_VERSION_STRING "0.4.0-dev"'
  )) {
    if (!$VersionHeaderText.Contains($requiredText)) { $Failures.Add("readerview0_version.h missing API 4 metadata: $requiredText") }
  }
}

$ReaderViewHeader = Join-Path $Code "reader_view\reader_view.h"
if (Test-Path -LiteralPath $ReaderViewHeader) {
  $ReaderViewHeaderText = [System.IO.File]::ReadAllText($ReaderViewHeader)
  foreach ($requiredText in @(
    'READER_VIEW_REFERENCE_TOP_CHROME_HEIGHT',
    'READER_VIEW_REFERENCE_FOOTER_HEIGHT',
    'ReaderViewText chrome_title',
    'UI0Rect page_surface_rect',
    'UI0Rect content_rect',
    'ReaderViewContentGeometryStyle',
    'ReaderViewContentGeometry',
    'reader_view_default_content_geometry_style',
    'reader_view_resolve_content_geometry',
    'ReaderViewFeature_DirectPageNumber',
    'ReaderViewPopup_DirectPageNumber',
    'ReaderViewDirectPageValidation',
    'UI0TextInputFrameInput direct_page_text',
    'ReaderViewSemanticControl_DirectPageTrigger',
    'READER_VIEW_DIRECT_PAGE_DRAFT_CAP = 21',
    'READER_VIEW_API3_TEXT_INPUT_CAP = 1',
    'READER_VIEW_TEXT_INPUT_CAP = 2',
    'UI0TextInputRecord text_input_records[READER_VIEW_API3_TEXT_INPUT_CAP]',
    'UI0TextInputRecord api4_text_input_records[READER_VIEW_TEXT_INPUT_CAP]',
    'ReaderViewFrameError_TextCapacity'
  )) {
    if (!$ReaderViewHeaderText.Contains($requiredText)) { $Failures.Add("reader_view.h missing current API surface: $requiredText") }
  }
}

$ReaderViewSource = Join-Path $Code "reader_view\reader_view.c"
if (Test-Path -LiteralPath $ReaderViewSource) {
  $ReaderViewSourceText = [System.IO.File]::ReadAllText($ReaderViewSource)
  foreach ($requiredText in @(
    'offsetof(ReaderViewFrameStorage, text_area_records)',
    'offsetof(ReaderViewFrameStorage, api4_text_input_records)',
    'RV_FROZEN_API3_TEXT_INPUT_OFFSET 523840u',
    'RV_FROZEN_API3_TEXT_INPUT_OFFSET 518720u',
    'RV_FROZEN_API3_TEXT_AREA_OFFSET 524024u',
    'RV_FROZEN_API3_TEXT_AREA_OFFSET 518904u',
    'RV_FROZEN_API3_FRAME_STORAGE_SIZE 655808u',
    'RV_FROZEN_API3_FRAME_STORAGE_SIZE 639168u',
    'RV_FROZEN_API3_LABELS_SIZE 1008u',
    'RV_FROZEN_API3_LABELS_SIZE 504u',
    'RV_FROZEN_API3_STATE_SIZE 15216u',
    'RV_FROZEN_API3_STATE_SIZE 15196u',
    'RV_FROZEN_API3_INPUT_SIZE 208u',
    'RV_FROZEN_API3_INPUT_SIZE 176u',
    'RV_FROZEN_API3_PROJECTION_LABELS_OFFSET 104u',
    'RV_FROZEN_API3_PROJECTION_LABELS_OFFSET 64u',
    'RV_FROZEN_API3_PROJECTION_PROGRESS_OFFSET 1112u',
    'RV_FROZEN_API3_PROJECTION_PROGRESS_OFFSET 568u',
    'RV_FROZEN_API3_PROJECTION_SELECTION_OFFSET 1544u',
    'RV_FROZEN_API3_PROJECTION_SELECTION_OFFSET 864u',
    'RV_FROZEN_API3_PROJECTION_SIZE 1680u',
    'RV_FROZEN_API3_PROJECTION_SIZE 960u',
    'RV_API4_PROJECTION_LABEL_GROWTH (5u * sizeof(ReaderViewText))',
    'offsetof(ReaderViewProjection, progress)',
    'offsetof(ReaderViewProjection, settings)',
    'offsetof(ReaderViewProjection, toc)',
    'offsetof(ReaderViewProjection, find)',
    'offsetof(ReaderViewProjection, right)',
    'offsetof(ReaderViewProjection, selection)',
    'ReaderViewPopup_RightFilter == 6',
    'ReaderViewFeature_Export == (1ull << 13)',
    'ReaderViewAction_CancelNote == 31',
    'ReaderViewSemanticControl_RightActionDelete == 34',
    'ReaderViewFrameError_InvalidAttachment == (1u << 12)',
    'pointer_selection_mutable',
    'storage->api4_text_input_records'
  )) {
    if (!$ReaderViewSourceText.Contains($requiredText)) { $Failures.Add("reader_view.c missing API 3/4 ABI guard: $requiredText") }
  }
  if ($ReaderViewSourceText -match '(?:ctx->storage|storage)->text_input_records') {
    $Failures.Add("reader_view.c must use the appended API 4 text-input records at runtime")
  }
}

$Manifest = Join-Path $Code "readerview0_sources.manifest"
if (Test-Path -LiteralPath $Manifest) {
  $ManifestText = [System.IO.File]::ReadAllText($Manifest)
  foreach ($requiredText in @("api_version=4", "feature=direct_page_number", "source=reader_view/reader_view.c", "diagnostic_source=reader_view/reader_view_debug.c", "external_source=ui0/code/ui0.c")) {
    if (!$ManifestText.Contains($requiredText)) { $Failures.Add("source manifest missing: $requiredText") }
  }
}

$Forbidden = @(
  @{ Pattern = '\b(?:reader0|re10|8vo|ground0)\b'; Message = "forbidden repository dependency" },
  @{ Pattern = '#\s*include\s*[<\"](?:windows|windowsx|commctrl|d2d1|dwrite|wincodec|sqlite3)\.h'; Message = "forbidden platform or database include" },
  @{ Pattern = '\b(?:malloc|calloc|realloc|free|HeapAlloc|CreateWindow|sqlite3_)\s*\('; Message = "forbidden allocation/platform/persistence call" },
  @{ Pattern = '\b(?:callback|provider_table|vtable|event_bus|dependency_injection)\b'; Message = "forbidden indirection framework" }
)
Get-ChildItem -LiteralPath (Join-Path $Code "reader_view") -File -Recurse | Where-Object {
  $_.Extension -eq ".c" -or $_.Extension -eq ".h"
} | ForEach-Object {
  $path = $_.FullName
  $relative = $path.Substring($RepoRoot.Length).TrimStart('\')
  $line = 0
  Get-Content -LiteralPath $path | ForEach-Object {
    $line += 1
    foreach ($rule in $Forbidden) {
      if ($_ -match $rule.Pattern) { $Failures.Add("${relative}:${line}: $($rule.Message)") }
    }
  }
}

if ($Failures.Count -gt 0) {
  $Failures | ForEach-Object { Write-Error $_ }
  exit 1
}
Write-Host "readerview0 architecture audit: pass"
Write-Host "dependency direction: application -> readerview0 API 4 -> UI0 API 91"
Write-Host "document, persistence, rendering, native accessibility, and product policy: absent"
exit 0
