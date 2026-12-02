INCLUDE i18n_ids.inc
; =============================================================================
; =============================================================================

GUTTER_WIDTH                EQU 72
CODE_PAD_X                  EQU 10
STATUSBAR_HEIGHT            EQU 26
MAX_PATH_CHARS              EQU 260
MAX_HL_LINE_LEN             EQU 2048
MAX_LINE_SPANS              EQU 1024
MAX_UNDO_STEPS              EQU 64

LANG_PLAIN                  EQU 0
LANG_JSON                   EQU 1
LANG_XML                    EQU 2           ; XML / XAML / CSPROJ / CONFIG / SVG
LANG_HTML                   EQU 3           ; HTML / Vue 3 / Blazor / Razor
LANG_CSHARP                 EQU 4           ; C# (.cs)
LANG_PYTHON                 EQU 5           ; Python (.py)
LANG_JS                     EQU 6           ; JS / TS / JSX / TSX
LANG_SQL                    EQU 7           ; SQL
LANG_CSS                    EQU 8           ; CSS / SCSS / LESS
LANG_JAVA                   EQU 9           ; Java (.java)
LANG_C                      EQU 10          ; C (.c / .h)
LANG_CPP                    EQU 11          ; C++ (.cpp / .cc / .cxx / .hpp / .hxx)
LANG_RUST                   EQU 12          ; Rust (.rs)
LANG_MARKDOWN               EQU 13          ; Markdown (.md)

ENC_UTF8                    EQU 0
ENC_UTF8_BOM                EQU 1           ; UTF-8 (BOM)
ENC_GBK                     EQU 2
ENC_UTF16_LE                EQU 3           ; UTF-16 LE (BOM)

CLR_DEFAULT                 EQU 0031291Eh
CLR_KEYWORD                 EQU 00D84F1Dh
CLR_STRING                  EQU 002B7A16h
CLR_COMMENT                 EQU 008B7464h
CLR_NUMBER                  EQU 000C58C2h
CLR_TAG                     EQU 00481DB9h
CLR_ATTR                    EQU 009E5603h

HL_SPAN STRUCT
    startCol                DWORD ?
    spanLen                 DWORD ?
    colorRef                DWORD ?
HL_SPAN ENDS

VIS_ROW STRUCT
    logicalLine             DWORD ?
    startOff                DWORD ?
    charLen                 DWORD ?
VIS_ROW ENDS

UNDO_ENTRY STRUCT
    pos                     DWORD ?
    delLen                  DWORD ?
    insLen                  DWORD ?
    _pad0                   DWORD ?
    pDelBuf                 QWORD ?
    pInsBuf                 QWORD ?
UNDO_ENTRY ENDS

EDITOR_STATE STRUCT
    hInstance               QWORD ?
    hWndMain                QWORD ?
    hWndFindDlg             QWORD ?
    hMenuMain               QWORD ?

    hMemDC                  QWORD ?
    hMemBmp                 QWORD ?
    hOldBmp                 QWORD ?
    memW                    DWORD ?
    memH                    DWORD ?

    curLogFont              LOGFONTW <>
    _padLf                  DWORD ?
    hFontCode               QWORD ?
    hFontUI                 QWORD ?
    hBrushBg                QWORD ?
    hBrushGutter            QWORD ?
    hBrushStatus            QWORD ?
    hBrushCurLine           QWORD ?
    hBrushSel               QWORD ?
    hBrushCaret             QWORD ?
    hPenBorder              QWORD ?
    hPenGuide               QWORD ?

    charW                   DWORD ?
    cjkCharW                DWORD ?
    lineH                   DWORD ?
    clientW                 DWORD ?
    clientH                 DWORD ?

    pDocBuf                 QWORD ?
    docLen                  DWORD ?
    docCap                  DWORD ?
    pLineOffs               QWORD ?
    pFoldState              QWORD ?
    pFoldCount              QWORD ?
    pVisRows                QWORD ?
    visRowCap               DWORD ?
    totalVisRows            DWORD ?
    lineCap                 DWORD ?
    totalLines              DWORD ?
    maxLineCols             DWORD ?

    scrollY                 DWORD ?
    scrollX                 DWORD ?
    caretPos                DWORD ?
    selAnchor               DWORD ?
    curLine                 DWORD ?
    curCol                  DWORD ?
    isDragging              DWORD ?
    caretVisible            DWORD ?
    hasFocus                DWORD ?
    caretPxX                SDWORD ?
    caretPxY                SDWORD ?
    findBarVisible          DWORD ?
    findBarExpanded         DWORD ?
    caretFoundInPaint       DWORD ?
    hBtnToggleRepl          QWORD ?
    undoCount               DWORD ?
    redoCount               DWORD ?
    inUndoRedo              DWORD ?
    _padUndo                DWORD ?
    hWndFindBar             QWORD ?
    hEdtFind                QWORD ?
    hEdtReplace             QWORD ?
    hChkCase                QWORD ?
    hChkRegex               QWORD ?

    wordWrap                DWORD ?
    enableFolding           DWORD ?
    showGuides              DWORD ?
    tabWidth                DWORD ?
    themeId                 DWORD ?
    clrBg                   DWORD ?
    clrGutterBg             DWORD ?
    clrStatusBg             DWORD ?
    clrCurLineBg            DWORD ?
    clrSelBg                DWORD ?
    clrCaret                DWORD ?
    clrBorder               DWORD ?
    clrLineNum              DWORD ?
    clrLineNumAct           DWORD ?
    clrStatusTxt            DWORD ?
    clrDefaultTxt           DWORD ?
    langId                  DWORD ?
    encodingId              DWORD ?
    isDirty                 DWORD ?

    findMatchCase           DWORD ?
    findUseRegex            DWORD ?
    szFindText              WORD 256 DUP(?)
    szReplaceText           WORD 256 DUP(?)

    szFilePath              WORD MAX_PATH_CHARS DUP(?)

    mdPreviewMode           DWORD ?
    uiLang                  DWORD ?
    winW                    DWORD ?
    winH                    DWORD ?
    assocMask               DWORD ?
    mdLangBtnLeft           DWORD ?
    mdLangBtnRight          DWORD ?
    mdPrevBtnLeft           DWORD ?
    mdPrevBtnRight          DWORD ?
    _padMd0                 DWORD ?
    hFontMdH1               QWORD ?
    hFontMdH2               QWORD ?
    hFontMdH3               QWORD ?
    hFontMdBold             QWORD ?
    hFontMdBody             QWORD ?
    hFontMdLink             QWORD ?
EDITOR_STATE ENDS

EXTERNDEF g_Ed:EDITOR_STATE

; regex_engine.asm
EXTERNDEF Mem_Zero:PROC
EXTERNDEF Regex_SearchW:PROC                ; (rcx=pTextW, edx=textLen, r8=pPatW, r9d=startPos, [rsp+20h]=flags, [rsp+28h]=pOutLen) -> eax=matchPos or -1

; syntax_hl.asm
EXTERNDEF Syntax_DetectLangFromPath:PROC    ; (rcx=pPathW) -> eax=langId
EXTERNDEF Syntax_GetLangNameW:PROC          ; (ecx=langId) -> rax=pNameW
EXTERNDEF Syntax_TokenizeLineW:PROC         ; (rcx=pLineW, edx=lineLen, r8d=langId, r9=pSpansOut, [rsp+20h]=maxSpans) -> eax=spanCount

; formatter.asm
EXTERNDEF Format_DocumentW:PROC             ; (rcx=pSrcW, edx=langId, r8d=minifyJson) -> rax=pNewW (VirtualAlloc) or 0

; md_preview.asm
EXTERNDEF MD_PaintPreview:PROC              ; (rcx=hdc, edx=clientW, r8d=viewH)
EXTERNDEF MD_CleanupFonts:PROC              ; ()
EXTERNDEF MD_HitTestToc:PROC                ; (ecx=clickX, edx=clickY) -> eax=lineIdx or -1
EXTERNDEF MD_PreviewLBtnDown:PROC           ; (ecx=x, edx=y) -> eax=1 handled
EXTERNDEF MD_PreviewMouseMove:PROC          ; (ecx=x, edx=y) -> eax=1 redraw
EXTERNDEF MD_PreviewLBtnUp:PROC             ; ()
EXTERNDEF MD_CopySelection:PROC             ; () -> eax=1 copied
EXTERNDEF MD_GetCursorType:PROC             ; (ecx=x, edx=y) -> eax: 0=IBEAM, 1=HAND, 2=ARROW
EXTERNDEF MD_CalcMaxScrollY:PROC            ; (ecx=clientW, edx=viewH) -> eax=maxScrollY
EXTERNDEF MD_PreviewWheel:PROC              ; (ecx=x, edx=y, r8d=delta) -> eax=1 handled
EXTERNDEF MD_PreviewKeyDown:PROC            ; (ecx=vk) -> eax=1 handled
EXTERNDEF UI_GetStr:PROC                    ; (ecx=strId) -> rax=pStrW
EXTERNDEF Assoc_RegisterAll:PROC
EXTERNDEF Assoc_UnregisterAll:PROC
EXTERNDEF Assoc_ApplyMask:PROC
EXTERNDEF MD_ResetState:PROC
