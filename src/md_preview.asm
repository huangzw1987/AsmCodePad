; =============================================================================
; =============================================================================

INCLUDE win64_defs.inc
INCLUDE editor_state.inc

MD_COPY_BTN STRUCT
    left        DWORD ?
    top         DWORD ?
    right       DWORD ?
    bottom      DWORD ?
    startLine   DWORD ?
    endLine     DWORD ?
    saveLeft    DWORD ?
    saveRight   DWORD ?
MD_COPY_BTN ENDS

MD_HIT_RUN STRUCT
    docOff      DWORD ?
    charLen     DWORD ?
    leftX       DWORD ?
    topY        DWORD ?
    rightX      DWORD ?
    bottomY     DWORD ?
    hFont       QWORD ?
MD_HIT_RUN ENDS

MD_TOC_ITEM STRUCT
    lineIdx     DWORD ?
    level       DWORD ?
    hasChild    DWORD ?
    collapsed   DWORD ?
MD_TOC_ITEM ENDS

MD_CODE_BOX STRUCT
    left        DWORD ?
    top         DWORD ?
    right       DWORD ?
    bottom      DWORD ?
    startLine   DWORD ?
    totalCode   DWORD ?
MD_CODE_BOX ENDS

MD_CODE_SCROLL STRUCT
    startLine   DWORD ?
    scrollOff   DWORD ?
MD_CODE_SCROLL ENDS

MAX_CODE_VIS_LINES EQU 26

.const
szMdFontUI      WORD 'M','i','c','r','o','s','o','f','t',' ','Y','a','H','e','i',' ','U','I',0
szMdBullet      WORD 2022h, ' ', 0
szMdChkOn       WORD 2611h, ' ', 0
szMdChkOff      WORD 2610h, ' ', 0
szMdChevOpen    WORD 25E2h, 0
szMdChevClosed  WORD 25B7h, 0
szMdPlus        WORD 229Eh, 0
szMdMinus       WORD 229Fh, 0
szMdTocTitle    WORD 076EEh, 05F55h, 05927h, 07EB2h, 00000h
szMdCodeDef     WORD 'c','o','d','e',0
szMdCopy        WORD 0590Dh, 05236h, 00000h
szMdCopied      WORD 2713h, ' ', 05DF2h, 0590Dh, 05236h, 00000h
szMdSave        WORD 04FDDh, 05B58h, 00000h
szMdSaved       WORD 2713h, ' ', 05DF2h, 04FDDh, 05B58h, 00000h
szMdSaveFilter  WORD 06240h, 06709h, 06587h, 04EF6h, ' ','(','*','.','*',')',0,'*','.','*',0,0
szMdSnipPrefix  WORD 's','n','i','p','p','e','t','.',0
szMdDocEnd      WORD 2014h, ' ', 06587h, 06863h, 07ED3h, 0675Fh, ' ', 2014h, 00000h
szMdTocTitleEn  WORD 'O','u','t','l','i','n','e',0
szMdCopyEn      WORD 'C','o','p','y',0
szMdCopiedEn    WORD 2713h, ' ', 'C','o','p','i','e','d',0
szMdSaveEn      WORD 'S','a','v','e',0
szMdSavedEn     WORD 2713h, ' ', 'S','a','v','e','d',0
szMdDocEndEn    WORD 2014h, ' ', 'E','n','d',' ','o','f',' ','D','o','c','u','m','e','n','t',' ', 2014h, 0

.data
g_TocSelectedLine SDWORD -1
g_LastCopiedLine  SDWORD -1
g_LastSavedLine   SDWORD -1
g_ActiveCodeLine  SDWORD -1
g_ActiveCodeTotal DWORD 0
g_CodeSbDragging  DWORD 0
g_CodeSbDragIdx   DWORD 0
g_MdDragging      DWORD 0
g_TocUserWidth    DWORD 220
g_TocResizing     DWORD 0
g_TocSbDragging   DWORD 0
g_TocViewH        DWORD 0

.data?
g_hDcBrush      QWORD ?
g_TocVisible    DWORD ?
g_TocWidth      DWORD ?
g_TocCount      DWORD ?
g_TocLines      DWORD 128 DUP(?)
g_TocTopY       DWORD 128 DUP(?)
g_TocChevX      DWORD 128 DUP(?)
g_TocHasCh      DWORD 128 DUP(?)
g_RawTocCount   DWORD ?
g_RawToc        MD_TOC_ITEM 256 DUP(<>)
g_VisTocCount   DWORD ?
g_VisToc        MD_TOC_ITEM 256 DUP(<>)
g_FoldCount     DWORD ?
g_FoldLines     DWORD 64 DUP(?)
g_HtmlRowBuf    WORD 1024 DUP(?)

g_CopyBtnCount  DWORD ?
g_CopyBtns      MD_COPY_BTN 32 DUP(<>)

g_HitRunCount   DWORD ?
g_HitRuns       MD_HIT_RUN 512 DUP(<>)

g_TableRowParity DWORD ?
g_TocScrollY    DWORD ?
g_TocTotalItems DWORD ?
g_TocVisItems   DWORD ?
g_CodeBoxCount  DWORD ?
g_CodeBoxes     MD_CODE_BOX 16 DUP(<>)
g_CodeScrCount  DWORD ?
g_CodeScrolls   MD_CODE_SCROLL 16 DUP(<>)

.code

; =============================================================================
; =============================================================================
MD_EnsureFonts PROC FRAME
    sub     rsp, 78h                        ; 8 + 78h = 80h (16B aligned)
    .allocstack 78h
    .endprolog

    cmp     g_hDcBrush, 0
    jne     @@chk_f
    mov     ecx, DC_BRUSH
    call    GetStockObject
    mov     g_hDcBrush, rax
@@chk_f:
    cmp     g_Ed.hFontMdBody, 0
    jne     @@done

    ; H1: 26px Bold
    mov     ecx, -26
    xor     edx, edx
    xor     r8d, r8d
    xor     r9d, r9d
    mov     DWORD PTR [rsp + 20h], 700
    mov     DWORD PTR [rsp + 28h], 0
    mov     DWORD PTR [rsp + 30h], 0
    mov     DWORD PTR [rsp + 38h], 0
    mov     DWORD PTR [rsp + 40h], 1
    mov     DWORD PTR [rsp + 48h], 0
    mov     DWORD PTR [rsp + 50h], 0
    mov     DWORD PTR [rsp + 58h], 5
    mov     DWORD PTR [rsp + 60h], 0
    lea     rax, szMdFontUI
    mov     QWORD PTR [rsp + 68h], rax
    call    CreateFontW
    mov     g_Ed.hFontMdH1, rax

    ; H2: 21px Bold
    mov     ecx, -21
    xor     edx, edx
    xor     r8d, r8d
    xor     r9d, r9d
    mov     DWORD PTR [rsp + 20h], 700
    mov     DWORD PTR [rsp + 28h], 0
    mov     DWORD PTR [rsp + 30h], 0
    mov     DWORD PTR [rsp + 38h], 0
    mov     DWORD PTR [rsp + 40h], 1
    mov     DWORD PTR [rsp + 48h], 0
    mov     DWORD PTR [rsp + 50h], 0
    mov     DWORD PTR [rsp + 58h], 5
    mov     DWORD PTR [rsp + 60h], 0
    lea     rax, szMdFontUI
    mov     QWORD PTR [rsp + 68h], rax
    call    CreateFontW
    mov     g_Ed.hFontMdH2, rax

    ; H3: 17px Bold
    mov     ecx, -17
    xor     edx, edx
    xor     r8d, r8d
    xor     r9d, r9d
    mov     DWORD PTR [rsp + 20h], 700
    mov     DWORD PTR [rsp + 28h], 0
    mov     DWORD PTR [rsp + 30h], 0
    mov     DWORD PTR [rsp + 38h], 0
    mov     DWORD PTR [rsp + 40h], 1
    mov     DWORD PTR [rsp + 48h], 0
    mov     DWORD PTR [rsp + 50h], 0
    mov     DWORD PTR [rsp + 58h], 5
    mov     DWORD PTR [rsp + 60h], 0
    lea     rax, szMdFontUI
    mov     QWORD PTR [rsp + 68h], rax
    call    CreateFontW
    mov     g_Ed.hFontMdH3, rax

    ; Bold: 15px Bold
    mov     ecx, -15
    xor     edx, edx
    xor     r8d, r8d
    xor     r9d, r9d
    mov     DWORD PTR [rsp + 20h], 700
    mov     DWORD PTR [rsp + 28h], 0
    mov     DWORD PTR [rsp + 30h], 0
    mov     DWORD PTR [rsp + 38h], 0
    mov     DWORD PTR [rsp + 40h], 1
    mov     DWORD PTR [rsp + 48h], 0
    mov     DWORD PTR [rsp + 50h], 0
    mov     DWORD PTR [rsp + 58h], 5
    mov     DWORD PTR [rsp + 60h], 0
    lea     rax, szMdFontUI
    mov     QWORD PTR [rsp + 68h], rax
    call    CreateFontW
    mov     g_Ed.hFontMdBold, rax

    ; Body: 15px Regular
    mov     ecx, -15
    xor     edx, edx
    xor     r8d, r8d
    xor     r9d, r9d
    mov     DWORD PTR [rsp + 20h], 400
    mov     DWORD PTR [rsp + 28h], 0
    mov     DWORD PTR [rsp + 30h], 0
    mov     DWORD PTR [rsp + 38h], 0
    mov     DWORD PTR [rsp + 40h], 1
    mov     DWORD PTR [rsp + 48h], 0
    mov     DWORD PTR [rsp + 50h], 0
    mov     DWORD PTR [rsp + 58h], 5
    mov     DWORD PTR [rsp + 60h], 0
    lea     rax, szMdFontUI
    mov     QWORD PTR [rsp + 68h], rax
    call    CreateFontW
    mov     g_Ed.hFontMdBody, rax

    ; Link: 15px Underline
    mov     ecx, -15
    xor     edx, edx
    xor     r8d, r8d
    xor     r9d, r9d
    mov     DWORD PTR [rsp + 20h], 400
    mov     DWORD PTR [rsp + 28h], 0
    mov     DWORD PTR [rsp + 30h], 1
    mov     DWORD PTR [rsp + 38h], 0
    mov     DWORD PTR [rsp + 40h], 1
    mov     DWORD PTR [rsp + 48h], 0
    mov     DWORD PTR [rsp + 50h], 0
    mov     DWORD PTR [rsp + 58h], 5
    mov     DWORD PTR [rsp + 60h], 0
    lea     rax, szMdFontUI
    mov     QWORD PTR [rsp + 68h], rax
    call    CreateFontW
    mov     g_Ed.hFontMdLink, rax

@@done:
    add     rsp, 78h
    ret
MD_EnsureFonts ENDP

; =============================================================================
; MD_CleanupFonts()
; =============================================================================
MD_CleanupFonts PROC FRAME
    sub     rsp, 28h
    .allocstack 28h
    .endprolog
    mov     rcx, g_Ed.hFontMdH1
    test    rcx, rcx
    jz      @@c2
    call    DeleteObject
    mov     g_Ed.hFontMdH1, 0
@@c2:
    mov     rcx, g_Ed.hFontMdH2
    test    rcx, rcx
    jz      @@c3
    call    DeleteObject
    mov     g_Ed.hFontMdH2, 0
@@c3:
    mov     rcx, g_Ed.hFontMdH3
    test    rcx, rcx
    jz      @@c4
    call    DeleteObject
    mov     g_Ed.hFontMdH3, 0
@@c4:
    mov     rcx, g_Ed.hFontMdBold
    test    rcx, rcx
    jz      @@c5
    call    DeleteObject
    mov     g_Ed.hFontMdBold, 0
@@c5:
    mov     rcx, g_Ed.hFontMdBody
    test    rcx, rcx
    jz      @@c6
    call    DeleteObject
    mov     g_Ed.hFontMdBody, 0
@@c6:
    mov     rcx, g_Ed.hFontMdLink
    test    rcx, rcx
    jz      @@done
    call    DeleteObject
    mov     g_Ed.hFontMdLink, 0
@@done:
    add     rsp, 28h
    ret
MD_CleanupFonts ENDP

; =============================================================================
; =============================================================================
MD_GetLine PROC
    mov     r8, g_Ed.pLineOffs
    mov     r9, g_Ed.pDocBuf
    mov     r10d, DWORD PTR [r8 + rcx*4]
    lea     eax, [ecx + 1]
    cmp     eax, g_Ed.totalLines
    jge     @@last_ln
    mov     edx, DWORD PTR [r8 + rax*4]
    dec     edx
    jmp     @@calc_len
@@last_ln:
    mov     edx, g_Ed.docLen
@@calc_len:
    sub     edx, r10d
    jns     @@len_ok
    xor     edx, edx
@@len_ok:
    lea     rax, [r9 + r10*2]
    ret
MD_GetLine ENDP

; =============================================================================
; =============================================================================
MD_IsFenceLine PROC
    xor     eax, eax
@@sp:
    cmp     eax, edx
    jge     @@no
    movzx   r8d, WORD PTR [rcx + rax*2]
    cmp     r8d, ' '
    je      @@inc
    cmp     r8d, 9
    jne     @@chk
@@inc:
    inc     eax
    jmp     @@sp
@@chk:
    lea     r9d, [eax + 2]
    cmp     r9d, edx
    jge     @@no
    cmp     r8d, '`'
    je      @@v3
    cmp     r8d, '~'
    jne     @@no
@@v3:
    cmp     WORD PTR [rcx + rax*2 + 2], r8w
    jne     @@no
    cmp     WORD PTR [rcx + rax*2 + 4], r8w
    jne     @@no
    ret
@@no:
    mov     eax, -1
    ret
MD_IsFenceLine ENDP

; =============================================================================
; =============================================================================
MD_FillRectColor PROC FRAME
    push    rsi
    .pushreg rsi
    sub     rsp, 40h                        ; 8 + 8 + 40h = 50h (16B aligned)
    .allocstack 40h
    .endprolog

    mov     rsi, rcx
    mov     DWORD PTR [rsp + 20h], edx
    mov     DWORD PTR [rsp + 24h], r8d
    mov     DWORD PTR [rsp + 28h], r9d
    mov     eax, DWORD PTR [rsp + 40h + 8 + 8 + 20h]
    mov     DWORD PTR [rsp + 2Ch], eax
    mov     edx, DWORD PTR [rsp + 40h + 8 + 8 + 28h]
    call    SetDCBrushColor
    mov     rcx, rsi
    lea     rdx, [rsp + 20h]
    mov     r8, g_hDcBrush
    call    FillRect

    add     rsp, 40h
    pop     rsi
    ret
MD_FillRectColor ENDP

; =============================================================================
; =============================================================================
MD_RecordRunAndDrawSel PROC FRAME
    push    rbx
    .pushreg rbx
    push    rbp
    .pushreg rbp
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    push    r12
    .pushreg r12
    push    r13
    .pushreg r13
    sub     rsp, 58h                        ; 8 + 48 + 58h = 90h (16B aligned)
    .allocstack 58h
    .endprolog

    ; [rsp+0B0h]=topY, [rsp+0B8h]=rightX, [rsp+0C0h]=bottomY, [rsp+0C8h]=hFont
    mov     rsi, rcx                        ; hdc
    mov     ebx, edx                        ; docOff
    mov     ebp, r8d                        ; charLen
    mov     r12d, r9d                       ; leftX

    test    ebp, ebp
    jle     @@done

    mov     eax, g_HitRunCount
    cmp     eax, 512
    jge     @@chk_sel
    imul    r10d, eax, SIZEOF MD_HIT_RUN
    lea     r11, g_HitRuns
    mov     DWORD PTR [r11 + r10 + MD_HIT_RUN.docOff], ebx
    mov     DWORD PTR [r11 + r10 + MD_HIT_RUN.charLen], ebp
    mov     DWORD PTR [r11 + r10 + MD_HIT_RUN.leftX], r12d
    mov     ecx, DWORD PTR [rsp + 0B0h]
    mov     DWORD PTR [r11 + r10 + MD_HIT_RUN.topY], ecx
    mov     ecx, DWORD PTR [rsp + 0B8h]
    mov     DWORD PTR [r11 + r10 + MD_HIT_RUN.rightX], ecx
    mov     ecx, DWORD PTR [rsp + 0C0h]
    mov     DWORD PTR [r11 + r10 + MD_HIT_RUN.bottomY], ecx
    mov     rax, QWORD PTR [rsp + 0C8h]
    mov     QWORD PTR [r11 + r10 + MD_HIT_RUN.hFont], rax
    inc     g_HitRunCount

@@chk_sel:
    mov     eax, g_Ed.caretPos
    mov     edx, g_Ed.selAnchor
    cmp     eax, edx
    je      @@done
    jl      @@ord
    xchg    eax, edx                        ; eax = selS, edx = selE
@@ord:
    ; ovS = max(ebx, selS), ovE = min(ebx + ebp, selE)
    cmp     eax, ebx
    jge     @@s_ok
    mov     eax, ebx
@@s_ok:
    lea     ecx, [ebx + ebp]
    cmp     edx, ecx
    jle     @@e_ok
    mov     edx, ecx
@@e_ok:
    cmp     eax, edx
    jge     @@done

    mov     r13d, eax                       ; ovS
    sub     r13d, ebx                       ; preChars = ovS - docOff
    sub     edx, eax
    mov     edi, edx                        ; selChars = ovE - ovS

    mov     DWORD PTR [rsp + 38h], 0
    test    r13d, r13d
    jle     @@meas_sel
    mov     rax, g_Ed.pDocBuf
    lea     rdx, [rax + rbx*2]
    mov     rcx, rsi
    mov     r8d, r13d
    lea     r9, [rsp + 40h]
    call    GetTextExtentPoint32W
    mov     eax, DWORD PTR [rsp + 40h]
    mov     DWORD PTR [rsp + 38h], eax

@@meas_sel:
    mov     rax, g_Ed.pDocBuf
    lea     ecx, [ebx + r13d]
    lea     rdx, [rax + rcx*2]
    mov     rcx, rsi
    mov     r8d, edi
    lea     r9, [rsp + 40h]
    call    GetTextExtentPoint32W
    mov     eax, DWORD PTR [rsp + 40h]      ; selW
    test    eax, eax
    jle     @@done

    mov     ecx, r12d
    add     ecx, DWORD PTR [rsp + 38h]
    mov     DWORD PTR [rsp + 20h], ecx
    mov     edx, DWORD PTR [rsp + 0B0h]
    mov     DWORD PTR [rsp + 24h], edx
    add     ecx, eax
    mov     DWORD PTR [rsp + 28h], ecx
    mov     edx, DWORD PTR [rsp + 0C0h]
    mov     DWORD PTR [rsp + 2Ch], edx
    mov     rcx, rsi
    lea     rdx, [rsp + 20h]
    mov     r8, g_Ed.hBrushSel
    call    FillRect

@@done:
    add     rsp, 58h
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
MD_RecordRunAndDrawSel ENDP

; =============================================================================
; MD_CopyLinesToClipboard(ecx=startLine, edx=endLine) -> eax=1/0
; =============================================================================
MD_CopyLinesToClipboard PROC FRAME
    push    rbx
    .pushreg rbx
    push    rbp
    .pushreg rbp
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    push    r12
    .pushreg r12
    push    r13
    .pushreg r13
    sub     rsp, 28h
    .allocstack 28h
    .endprolog

    cmp     ecx, edx
    jle     @@ord_ok
    xchg    ecx, edx
@@ord_ok:
    test    ecx, ecx
    jns     @@s_ok
    xor     ecx, ecx
@@s_ok:
    mov     eax, g_Ed.totalLines
    dec     eax
    cmp     edx, eax
    jle     @@e_ok
    mov     edx, eax
@@e_ok:
    cmp     ecx, edx
    jg      @@fail
    mov     r12d, ecx
    mov     r13d, edx

    xor     ebx, ebx
    mov     esi, r12d
@@cnt_lp:
    cmp     esi, r13d
    jg      @@alloc_cb
    mov     ecx, esi
    call    MD_GetLine
    add     ebx, edx
    cmp     esi, r13d
    jge     @@cnt_nx
    add     ebx, 2
@@cnt_nx:
    inc     esi
    jmp     @@cnt_lp

@@alloc_cb:
    mov     rcx, g_Ed.hWndMain
    call    OpenClipboard
    test    eax, eax
    jz      @@fail
    call    EmptyClipboard

    mov     ecx, GMEM_MOVEABLE
    lea     edx, [ebx + 1]
    shl     edx, 1
    call    GlobalAlloc
    test    rax, rax
    jz      @@close_fail
    mov     rbp, rax

    mov     rcx, rbp
    call    GlobalLock
    test    rax, rax
    jz      @@close_fail
    mov     rdi, rax

    mov     esi, r12d
@@cp_lp:
    cmp     esi, r13d
    jg      @@cp_done
    mov     ecx, esi
    call    MD_GetLine
    xor     ecx, ecx
@@cp_ch:
    cmp     ecx, edx
    jge     @@cp_nl
    movzx   r8d, WORD PTR [rax + rcx*2]
    mov     WORD PTR [rdi], r8w
    add     rdi, 2
    inc     ecx
    jmp     @@cp_ch
@@cp_nl:
    cmp     esi, r13d
    jge     @@cp_nx
    mov     WORD PTR [rdi], 13
    mov     WORD PTR [rdi + 2], 10
    add     rdi, 4
@@cp_nx:
    inc     esi
    jmp     @@cp_lp

@@cp_done:
    mov     WORD PTR [rdi], 0
    mov     rcx, rbp
    call    GlobalUnlock
    mov     ecx, CF_UNICODETEXT
    mov     rdx, rbp
    call    SetClipboardData
    call    CloseClipboard
    mov     eax, 1
    jmp     @@exit

@@close_fail:
    call    CloseClipboard
@@fail:
    xor     eax, eax
@@exit:
    add     rsp, 28h
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
MD_CopyLinesToClipboard ENDP

; =============================================================================
; =============================================================================
MD_CopySelection PROC
    xor     eax, eax
    ret
MD_CopySelection ENDP

; =============================================================================
; =============================================================================
MD_HitTestChar PROC FRAME
    push    rbx
    .pushreg rbx
    push    rbp
    .pushreg rbp
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    push    r12
    .pushreg r12
    push    r13
    .pushreg r13
    push    r14
    .pushreg r14
    push    r15
    .pushreg r15
    sub     rsp, 48h                        ; 8 + 64 + 48h = 90h (16B aligned)
    .allocstack 48h
    .endprolog

    mov     r12d, ecx                       ; clickX
    mov     r13d, edx                       ; clickY
    mov     r14d, g_HitRunCount
    test    r14d, r14d
    jle     @@none

    lea     rsi, g_HitRuns
    mov     ebx, -1                         ; bestIdx
    mov     ebp, 7FFFFFFFh                  ; bestDist
    xor     ecx, ecx
@@find_lp:
    cmp     ecx, r14d
    jge     @@found_run
    imul    r10d, ecx, SIZEOF MD_HIT_RUN
    mov     eax, DWORD PTR [rsi + r10 + MD_HIT_RUN.topY]
    mov     edx, DWORD PTR [rsi + r10 + MD_HIT_RUN.bottomY]
    xor     r8d, r8d
    cmp     r13d, eax
    jl      @@dy_above
    cmp     r13d, edx
    jl      @@dy_ok
    mov     r8d, r13d
    sub     r8d, edx
    inc     r8d
    jmp     @@dy_ok
@@dy_above:
    mov     r8d, eax
    sub     r8d, r13d
@@dy_ok:
    mov     eax, DWORD PTR [rsi + r10 + MD_HIT_RUN.leftX]
    mov     edx, DWORD PTR [rsi + r10 + MD_HIT_RUN.rightX]
    xor     r9d, r9d
    cmp     r12d, eax
    jl      @@dx_left
    cmp     r12d, edx
    jle     @@dx_ok
    mov     r9d, r12d
    sub     r9d, edx
    jmp     @@dx_ok
@@dx_left:
    mov     r9d, eax
    sub     r9d, r12d
@@dx_ok:
    shl     r8d, 12
    add     r8d, r9d
    cmp     r8d, ebp
    jge     @@fnx
    mov     ebp, r8d
    mov     ebx, ecx
@@fnx:
    inc     ecx
    jmp     @@find_lp

@@found_run:
    test    ebx, ebx
    js      @@none

    imul    r10d, ebx, SIZEOF MD_HIT_RUN
    mov     r14d, DWORD PTR [rsi + r10 + MD_HIT_RUN.docOff]
    mov     r15d, DWORD PTR [rsi + r10 + MD_HIT_RUN.charLen]
    mov     eax, DWORD PTR [rsi + r10 + MD_HIT_RUN.leftX]
    cmp     r12d, eax
    jle     @@ret_start
    mov     edx, DWORD PTR [rsi + r10 + MD_HIT_RUN.rightX]
    cmp     r12d, edx
    jge     @@ret_end

    sub     r12d, eax                       ; relX
    mov     rdi, g_Ed.hMemDC
    test    rdi, rdi
    jz      @@ret_start
    mov     rcx, rdi
    mov     rdx, QWORD PTR [rsi + r10 + MD_HIT_RUN.hFont]
    call    SelectObject
    mov     QWORD PTR [rsp + 30h], rax      ; oldFont

    xor     ebx, ebx                        ; lo = 0
    mov     ebp, r15d                       ; hi = charLen
    mov     rax, g_Ed.pDocBuf
    lea     rsi, [rax + r14*2]              ; pRunTextW
@@bs_ch:
    cmp     ebx, ebp
    jge     @@bs_done
    lea     r8d, [ebx + ebp + 1]
    shr     r8d, 1                          ; mid
    mov     DWORD PTR [rsp + 38h], r8d
    mov     rcx, rdi
    mov     rdx, rsi
    lea     r9, [rsp + 20h]                 ; SIZE
    call    GetTextExtentPoint32W
    mov     eax, DWORD PTR [rsp + 20h]      ; midW
    mov     r8d, DWORD PTR [rsp + 38h]
    cmp     eax, r12d
    jg      @@bs_l
    mov     ebx, r8d
    jmp     @@bs_ch
@@bs_l:
    lea     ebp, [r8d - 1]
    jmp     @@bs_ch

@@bs_done:
    mov     rcx, rdi
    mov     rdx, QWORD PTR [rsp + 30h]
    call    SelectObject
    lea     eax, [r14d + ebx]
    jmp     @@exit

@@ret_start:
    mov     eax, r14d
    jmp     @@exit
@@ret_end:
    lea     eax, [r14d + r15d]
    jmp     @@exit
@@none:
    mov     eax, -1
@@exit:
    add     rsp, 48h
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
MD_HitTestChar ENDP

; =============================================================================
; MD_HitTestToc(ecx=clickX, edx=clickY) -> eax=lineIdx or -1
; =============================================================================

; =============================================================================
; MD_ResetState() - Reset TOC fold/scroll state when loading a new document
; =============================================================================
MD_ResetState PROC
    mov     g_FoldCount, 0
    mov     g_TocScrollY, 0
    mov     g_TocSelectedLine, -1
    mov     g_LastCopiedLine, -1
    mov     g_LastSavedLine, -1
    ret
MD_ResetState ENDP

; =============================================================================
; MD_IsLineCollapsed(ecx=lineIdx) -> eax=1 if collapsed, 0 otherwise
; =============================================================================
MD_IsLineCollapsed PROC
    mov     r8d, g_FoldCount
    xor     r9d, r9d
    lea     r10, g_FoldLines
@@lp:
    cmp     r9d, r8d
    jge     @@no
    cmp     DWORD PTR [r10 + r9*4], ecx
    je      @@yes
    inc     r9d
    jmp     @@lp
@@yes:
    mov     eax, 1
    ret
@@no:
    xor     eax, eax
    ret
MD_IsLineCollapsed ENDP

; =============================================================================
; MD_ToggleLineCollapse(ecx=lineIdx)
; =============================================================================
MD_ToggleLineCollapse PROC
    mov     r8d, g_FoldCount
    xor     r9d, r9d
    lea     r10, g_FoldLines
@@find:
    cmp     r9d, r8d
    jge     @@add_it
    cmp     DWORD PTR [r10 + r9*4], ecx
    je      @@rm_it
    inc     r9d
    jmp     @@find
@@rm_it:
    dec     r8d
    mov     eax, DWORD PTR [r10 + r8*4]
    mov     DWORD PTR [r10 + r9*4], eax
    mov     g_FoldCount, r8d
    ret
@@add_it:
    cmp     r8d, 64
    jge     @@done
    mov     DWORD PTR [r10 + r8*4], ecx
    inc     g_FoldCount
@@done:
    ret
MD_ToggleLineCollapse ENDP

; =============================================================================
; MD_BuildTocData() -> eax = g_VisTocCount (0 means document has NO headings!)
; =============================================================================
MD_BuildTocData PROC FRAME
    push    rbx
    .pushreg rbx
    push    rbp
    .pushreg rbp
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    push    r12
    .pushreg r12
    push    r13
    .pushreg r13
    sub     rsp, 28h
    .allocstack 28h
    .endprolog

    xor     ebx, ebx                        ; lineIdx
    xor     ebp, ebp                        ; inFence
    xor     r12d, r12d                      ; rawCount
    lea     r13, g_RawToc

@@scan:
    cmp     ebx, g_Ed.totalLines
    jge     @@raw_done
    cmp     r12d, 256
    jge     @@raw_done
    mov     ecx, ebx
    call    MD_GetLine                      ; rax=pLineW, edx=lineLen
    mov     rsi, rax
    mov     edi, edx
    mov     rcx, rsi
    call    MD_IsFenceLine
    test    eax, eax
    js      @@chk_h
    xor     ebp, 1
    jmp     @@nx_l
@@chk_h:
    test    ebp, ebp
    jnz     @@nx_l
    cmp     edi, 2
    jl      @@nx_l
    cmp     WORD PTR [rsi], '#'
    jne     @@nx_l
    xor     ecx, ecx
@@hc:
    cmp     ecx, edi
    jge     @@nx_l
    cmp     ecx, 3
    jge     @@hsp
    cmp     WORD PTR [rsi + rcx*2], '#'
    jne     @@hsp
    inc     ecx
    jmp     @@hc
@@hsp:
    cmp     ecx, edi
    jge     @@nx_l
    cmp     WORD PTR [rsi + rcx*2], ' '
    jne     @@nx_l
    mov     eax, r12d
    shl     eax, 4                          ; * 16 (SIZEOF MD_TOC_ITEM)
    mov     DWORD PTR [r13 + rax + MD_TOC_ITEM.lineIdx], ebx
    mov     DWORD PTR [r13 + rax + MD_TOC_ITEM.level], ecx
    mov     DWORD PTR [r13 + rax + MD_TOC_ITEM.hasChild], 0
    mov     DWORD PTR [r13 + rax + MD_TOC_ITEM.collapsed], 0
    inc     r12d
@@nx_l:
    inc     ebx
    jmp     @@scan

@@raw_done:
    mov     g_RawTocCount, r12d
    mov     g_VisTocCount, 0
    test    r12d, r12d
    jz      @@ret_cnt

    ; Compute hasChild & filter visible TOC items according to collapsed parents
    xor     ebx, ebx                        ; i = 0..rawCount-1
    xor     ebp, ebp                        ; visCount
    mov     edi, 99                         ; hideBelowLevel (99 = not hiding)
    lea     rsi, g_VisToc

@@flt_lp:
    cmp     ebx, r12d
    jge     @@flt_done
    mov     eax, ebx
    shl     eax, 4
    mov     ecx, DWORD PTR [r13 + rax + MD_TOC_ITEM.level]
    ; Check if next raw item has deeper level -> hasChild = 1
    xor     edx, edx
    lea     r8d, [ebx + 1]
    cmp     r8d, r12d
    jge     @@hc_set
    mov     r9d, r8d
    shl     r9d, 4
    cmp     DWORD PTR [r13 + r9 + MD_TOC_ITEM.level], ecx
    jle     @@hc_set
    mov     edx, 1
@@hc_set:
    mov     DWORD PTR [r13 + rax + MD_TOC_ITEM.hasChild], edx

    ; If hidden under a collapsed ancestor, skip
    cmp     ecx, edi
    jg      @@flt_nx
    mov     edi, 99                         ; back to visible level

    ; Copy to g_VisToc[ebp]
    mov     r8d, ebp
    shl     r8d, 4
    mov     r9d, DWORD PTR [r13 + rax + MD_TOC_ITEM.lineIdx]
    mov     DWORD PTR [rsi + r8 + MD_TOC_ITEM.lineIdx], r9d
    mov     DWORD PTR [rsi + r8 + MD_TOC_ITEM.level], ecx
    mov     DWORD PTR [rsi + r8 + MD_TOC_ITEM.hasChild], edx
    ; Check if this item itself is collapsed (only meaningful if hasChild != 0)
    xor     r10d, r10d
    test    edx, edx
    jz      @@col_set
    mov     ecx, r9d
    call    MD_IsLineCollapsed
    mov     r10d, eax
    test    eax, eax
    jz      @@col_set
    mov     eax, ebx
    shl     eax, 4
    mov     edi, DWORD PTR [r13 + rax + MD_TOC_ITEM.level] ; hide children deeper than this level
@@col_set:
    mov     r8d, ebp
    shl     r8d, 4
    mov     DWORD PTR [rsi + r8 + MD_TOC_ITEM.collapsed], r10d
    inc     ebp
@@flt_nx:
    inc     ebx
    jmp     @@flt_lp

@@flt_done:
    mov     g_VisTocCount, ebp
@@ret_cnt:
    mov     eax, g_VisTocCount
    add     rsp, 28h
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
MD_BuildTocData ENDP


; =============================================================================
; MD_ExpandAllToc() / MD_CollapseAllToc()
; =============================================================================

; =============================================================================
; MD_ScrollTocByY(edx=mouseY) - Map Y on TOC scrollbar track to g_TocScrollY
; =============================================================================
MD_ScrollTocByY PROC
    mov     r8d, g_TocTotalItems
    sub     r8d, g_TocVisItems
    jle     @@done
    mov     eax, edx
    sub     eax, 44
    jns     @@y_pos
    xor     eax, eax
@@y_pos:
    mov     ecx, g_TocViewH
    sub     ecx, 48
    cmp     ecx, 20
    jge     @@h_ok
    mov     ecx, 20
@@h_ok:
    cmp     eax, ecx
    jle     @@y_cl
    mov     eax, ecx
@@y_cl:
    imul    eax, r8d
    xor     edx, edx
    div     ecx
    mov     g_TocScrollY, eax
@@done:
    ret
MD_ScrollTocByY ENDP

MD_ExpandAllToc PROC
    mov     g_FoldCount, 0
    mov     g_TocScrollY, 0
    ret
MD_ExpandAllToc ENDP

MD_CollapseAllToc PROC
    mov     g_FoldCount, 0
    mov     g_TocScrollY, 0
    mov     r8d, g_RawTocCount
    xor     ecx, ecx
    lea     r9, g_RawToc
    lea     r10, g_FoldLines
@@lp:
    cmp     ecx, r8d
    jge     @@done
    cmp     g_FoldCount, 64
    jge     @@done
    mov     eax, ecx
    shl     eax, 4
    cmp     DWORD PTR [r9 + rax + MD_TOC_ITEM.hasChild], 0
    je      @@nx
    mov     edx, DWORD PTR [r9 + rax + MD_TOC_ITEM.lineIdx]
    mov     r11d, g_FoldCount
    mov     DWORD PTR [r10 + r11*4], edx
    inc     g_FoldCount
@@nx:
    inc     ecx
    jmp     @@lp
@@done:
    ret
MD_CollapseAllToc ENDP

; =============================================================================
; MD_IsHtmlTableStart(rcx=pLineW, edx=lineLen) -> eax=1 if line starts with "<table"
; =============================================================================
MD_IsHtmlTableStart PROC
    xor     r8d, r8d
@@sp:
    cmp     r8d, edx
    jge     @@no
    movzx   eax, WORD PTR [rcx + r8*2]
    cmp     eax, ' '
    je      @@inc
    cmp     eax, 9
    jne     @@chk
@@inc:
    inc     r8d
    jmp     @@sp
@@chk:
    lea     r9d, [r8d + 3]
    cmp     r9d, edx
    jg      @@no
    cmp     WORD PTR [rcx + r8*2], '<'
    jne     @@no
    inc     r8d
    cmp     WORD PTR [rcx + r8*2], '/'
    jne     @@t_c
    inc     r8d
    lea     r9d, [r8d + 2]
    cmp     r9d, edx
    jg      @@no
@@t_c:
    movzx   eax, WORD PTR [rcx + r8*2]
    or      eax, 20h
    cmp     eax, 't'
    jne     @@no
    movzx   eax, WORD PTR [rcx + r8*2 + 2]
    or      eax, 20h
    ; Match <table, <tr, <td, <th, <tbody, <thead (and closing variants)
    cmp     eax, 'a'
    je      @@chk_ble
    cmp     eax, 'r'
    je      @@yes
    cmp     eax, 'd'
    je      @@yes
    cmp     eax, 'h'
    je      @@yes
    cmp     eax, 'b'
    je      @@yes
    jmp     @@no
@@chk_ble:
    lea     r9d, [r8d + 5]
    cmp     r9d, edx
    jg      @@no
    movzx   eax, WORD PTR [rcx + r8*2 + 4]
    or      eax, 20h
    cmp     eax, 'b'
    jne     @@no
@@yes:
    mov     eax, 1
    ret
@@no:
    xor     eax, eax
    ret
MD_IsHtmlTableStart ENDP

; =============================================================================
; MD_RenderHtmlTable - Parse embedded HTML <table>...</table> and draw via MD_DrawTableRow!
; Args: rcx=hdc, edx=startLine, r8d=leftX, r9d=rightX
; Stack args: [20h]=curY, [28h]=viewH, [30h]=hdrBg, [38h]=zebraBg, [40h]=mainBg, [48h]=borderClr, [50h]=txtClr
; Returns: eax=newCurY, edx=endLineIdx (last line of </table>)
; =============================================================================
; =============================================================================
; MD_ParseSpanAttr(rcx=pTagStartW, edx=tagLen, r8d=targetFirstChar 'r'/'c') -> eax=span (>=1, default 1)
; Parses rowspan="N" or colspan="N" inside a <td>/<th> opening tag.
; =============================================================================
MD_ParseSpanAttr PROC
    xor     r9d, r9d
@@lp:
    lea     eax, [r9d + 8]
    cmp     eax, edx
    jg      @@def1
    movzx   eax, WORD PTR [rcx + r9*2]
    or      eax, 20h
    cmp     eax, r8d
    jne     @@nx
    ; Check "owspan" (for 'r') or "olspan" (for 'c')
    movzx   eax, WORD PTR [rcx + r9*2 + 2]
    or      eax, 20h
    cmp     eax, 'o'
    jne     @@nx
    movzx   eax, WORD PTR [rcx + r9*2 + 6]
    or      eax, 20h
    cmp     eax, 's'
    jne     @@nx
    movzx   eax, WORD PTR [rcx + r9*2 + 8]
    or      eax, 20h
    cmp     eax, 'p'
    jne     @@nx
    movzx   eax, WORD PTR [rcx + r9*2 + 10]
    or      eax, 20h
    cmp     eax, 'a'
    jne     @@nx
    movzx   eax, WORD PTR [rcx + r9*2 + 12]
    or      eax, 20h
    cmp     eax, 'n'
    jne     @@nx
    ; Advance past '=' and optional spaces/quotes
    add     r9d, 7
@@sk:
    cmp     r9d, edx
    jge     @@def1
    movzx   eax, WORD PTR [rcx + r9*2]
    cmp     eax, '='
    je      @@sk_inc
    cmp     eax, ' '
    je      @@sk_inc
    cmp     eax, 22h
    je      @@sk_inc
    cmp     eax, 27h
    je      @@sk_inc
    jmp     @@parse_num
@@sk_inc:
    inc     r9d
    jmp     @@sk
@@parse_num:
    xor     eax, eax
@@pn_lp:
    cmp     r9d, edx
    jge     @@pn_done
    movzx   r10d, WORD PTR [rcx + r9*2]
    cmp     r10d, '0'
    jb      @@pn_done
    cmp     r10d, '9'
    ja      @@pn_done
    sub     r10d, '0'
    imul    eax, 10
    add     eax, r10d
    inc     r9d
    jmp     @@pn_lp
@@pn_done:
    cmp     eax, 1
    jge     @@ret_v
@@def1:
    mov     eax, 1
@@ret_v:
    ret
@@nx:
    inc     r9d
    jmp     @@lp
MD_ParseSpanAttr ENDP

; =============================================================================
; MD_RenderHtmlTable - Full HTML <table> renderer with rowspan & colspan column alignment!
; =============================================================================
MD_RenderHtmlTable PROC FRAME
    push    rbx
    .pushreg rbx
    push    rbp
    .pushreg rbp
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    push    r12
    .pushreg r12
    push    r13
    .pushreg r13
    push    r14
    .pushreg r14
    push    r15
    .pushreg r15
    sub     rsp, 0D8h                       ; 8 + 64 + D8h = 0x120 (16B aligned)
    .allocstack 0D8h
    .endprolog

    ; Stack arg base = rsp + 0x120:
    ; [140h]=curY, [148h]=viewH, [150h]=hdrBg, [158h]=zebraBg, [160h]=mainBg, [168h]=borderClr, [170h]=txtClr
    ; Locals:
    ; [60h]=leftX, [64h]=rightX, [68h]=curY, [6Ch]=inTr, [70h]=inCell, [74h]=isHdr, [78h]=rowLen,
    ; [7Ch]=parity, [80h]=maxScanLine, [84h]=endLine, [88h]=rowDocOff,
    ; [8Ch]=curCol, [90h]=tableCols, [94h]=curColSpan,
    ; [98h..B7h]=rowSpanRem DWORD 8 DUP(0)

    mov     rsi, rcx
    mov     ebx, edx                        ; visStartLine
    mov     DWORD PTR [rsp + 0B8h], edx     ; save visStartLine (only draw rows at ebx >= visStartLine!)
    mov     DWORD PTR [rsp + 60h], r8d
    mov     DWORD PTR [rsp + 64h], r9d

    ; Scan backward up to 1500 lines to find the true <table> opening line so rowspan/colspan state is 100% exact!
    mov     ecx, edx
    mov     eax, edx
    sub     eax, 1500
    jns     @@bw_min_ok
    xor     eax, eax
@@bw_min_ok:
    mov     DWORD PTR [rsp + 0BCh], eax     ; minBackLine
@@bw_lp:
    cmp     ecx, DWORD PTR [rsp + 0BCh]
    jl      @@bw_done
    mov     DWORD PTR [rsp + 0C0h], ecx
    call    MD_GetLine                      ; rax=pLineW, edx=lineLen
    mov     ecx, DWORD PTR [rsp + 0C0h]
    ; Skip leading spaces/tabs
    xor     r10d, r10d
@@bw_sp:
    cmp     r10d, edx
    jge     @@bw_nx
    movzx   r11d, WORD PTR [rax + r10*2]
    cmp     r11d, ' '
    je      @@bw_spi
    cmp     r11d, 9
    jne     @@bw_chk
@@bw_spi:
    inc     r10d
    jmp     @@bw_sp
@@bw_chk:
    lea     r11d, [r10d + 6]
    cmp     r11d, edx
    jg      @@bw_nx
    cmp     WORD PTR [rax + r10*2], '<'
    jne     @@bw_nx
    ; Stop if we hit a previous </table> before reaching our own <table>
    cmp     WORD PTR [rax + r10*2 + 2], '/'
    jne     @@bw_chk_open
    cmp     ecx, DWORD PTR [rsp + 0B8h]
    je      @@bw_nx
    movzx   r11d, WORD PTR [rax + r10*2 + 4]
    or      r11d, 20h
    cmp     r11d, 't'
    jne     @@bw_nx
    movzx   r11d, WORD PTR [rax + r10*2 + 6]
    or      r11d, 20h
    cmp     r11d, 'a'
    je      @@bw_done
    jmp     @@bw_nx
@@bw_chk_open:
    movzx   r11d, WORD PTR [rax + r10*2 + 2]
    or      r11d, 20h
    cmp     r11d, 't'
    jne     @@bw_nx
    movzx   r11d, WORD PTR [rax + r10*2 + 4]
    or      r11d, 20h
    cmp     r11d, 'a'
    jne     @@bw_nx
    movzx   r11d, WORD PTR [rax + r10*2 + 6]
    or      r11d, 20h
    cmp     r11d, 'b'
    jne     @@bw_nx
    mov     ebx, ecx                        ; found true <table> start!
    jmp     @@bw_done
@@bw_nx:
    dec     ecx
    jmp     @@bw_lp
@@bw_done:
    mov     eax, DWORD PTR [rsp + 140h]
    mov     DWORD PTR [rsp + 68h], eax
    mov     DWORD PTR [rsp + 6Ch], 0
    mov     DWORD PTR [rsp + 70h], 0
    mov     DWORD PTR [rsp + 74h], 0
    mov     DWORD PTR [rsp + 78h], 0
    mov     DWORD PTR [rsp + 7Ch], 0
    mov     DWORD PTR [rsp + 8Ch], 0        ; curCol
    mov     DWORD PTR [rsp + 90h], 0        ; tableCols
    mov     DWORD PTR [rsp + 94h], 1        ; curColSpan
    ; Zero rowSpanRem[0..7]
    xor     ecx, ecx
@@zr_rs:
    cmp     ecx, 8
    jge     @@zr_done
    mov     DWORD PTR [rsp + 98h + rcx*4], 0
    inc     ecx
    jmp     @@zr_rs
@@zr_done:
    lea     eax, [ebx + 4000]
    cmp     eax, g_Ed.totalLines
    jle     @@ms_ok
    mov     eax, g_Ed.totalLines
@@ms_ok:
    mov     DWORD PTR [rsp + 80h], eax
    mov     DWORD PTR [rsp + 84h], ebx

@@line_lp:
    cmp     ebx, DWORD PTR [rsp + 80h]
    jge     @@done
    mov     DWORD PTR [rsp + 84h], ebx
    mov     ecx, ebx
    call    MD_GetLine
    mov     rdi, rax
    mov     r12d, edx
    mov     DWORD PTR [rsp + 88h], r10d
    xor     r13d, r13d

@@ch_lp:
    cmp     r13d, r12d
    jge     @@next_line
    movzx   eax, WORD PTR [rdi + r13*2]
    cmp     eax, '<'
    jne     @@not_tag

    inc     r13d
    cmp     r13d, r12d
    jge     @@next_line
    xor     r14d, r14d
    cmp     WORD PTR [rdi + r13*2], '/'
    jne     @@tag_n
    mov     r14d, 1
    inc     r13d
@@tag_n:
    mov     r15d, r13d                      ; tagNameStart
@@tag_end:
    cmp     r13d, r12d
    jge     @@next_line
    cmp     WORD PTR [rdi + r13*2], '>'
    je      @@got_tag
    inc     r13d
    jmp     @@tag_end
@@got_tag:
    mov     ebp, r13d
    sub     ebp, r15d                       ; tagInnerLen (for attribute parsing)
    inc     r13d
    cmp     ebp, 2
    jl      @@ch_lp
    movzx   eax, WORD PTR [rdi + r15*2]
    or      eax, 20h
    cmp     eax, 't'
    jne     @@chk_br
    movzx   edx, WORD PTR [rdi + r15*2 + 2]
    or      edx, 20h

    cmp     edx, 'a'
    jne     @@chk_tr
    test    r14d, r14d
    jz      @@ch_lp
    jmp     @@done

@@chk_tr:
    cmp     edx, 'r'
    jne     @@chk_th_td
    test    r14d, r14d
    jnz     @@close_tr
    ; <tr>: start new row
    mov     DWORD PTR [rsp + 6Ch], 1
    mov     DWORD PTR [rsp + 70h], 0
    mov     DWORD PTR [rsp + 74h], 0
    mov     DWORD PTR [rsp + 8Ch], 0        ; curCol = 0
    lea     r10, g_HtmlRowBuf
    mov     WORD PTR [r10], '|'
    mov     DWORD PTR [rsp + 78h], 1
    jmp     @@ch_lp

@@close_tr:
    ; </tr>: flush any trailing spanned columns up to tableCols so every row aligns!
    mov     ecx, DWORD PTR [rsp + 8Ch]      ; curCol
@@tr_tail:
    cmp     ecx, 8
    jge     @@tr_tail_d
    cmp     DWORD PTR [rsp + 98h + rcx*4], 0
    jg      @@tr_tail_sp
    cmp     ecx, DWORD PTR [rsp + 90h]
    jge     @@tr_tail_d
    jmp     @@tr_tail_pad
@@tr_tail_sp:
    dec     DWORD PTR [rsp + 98h + rcx*4]
@@tr_tail_pad:
    mov     eax, DWORD PTR [rsp + 78h]
    cmp     eax, 1020
    jge     @@tr_tail_nx
    lea     r10, g_HtmlRowBuf
    mov     WORD PTR [r10 + rax*2], '|'
    inc     DWORD PTR [rsp + 78h]
@@tr_tail_nx:
    inc     ecx
    jmp     @@tr_tail
@@tr_tail_d:
    mov     DWORD PTR [rsp + 8Ch], ecx
    cmp     DWORD PTR [rsp + 90h], ecx
    jge     @@tr_tc_ok
    mov     DWORD PTR [rsp + 90h], ecx      ; record max tableCols from header/first row
@@tr_tc_ok:
    mov     DWORD PTR [rsp + 6Ch], 0
    mov     DWORD PTR [rsp + 70h], 0
    mov     r8d, DWORD PTR [rsp + 78h]
    cmp     r8d, 2
    jl      @@ch_lp
    ; If this row is above the visible scrollY, update zebra parity only and skip drawing!
    cmp     ebx, DWORD PTR [rsp + 0B8h]
    jge     @@tr_vis_chk
    cmp     DWORD PTR [rsp + 74h], 0
    jne     @@tr_skip_hdr
    xor     DWORD PTR [rsp + 7Ch], 1
    jmp     @@tr_skip_clr
@@tr_skip_hdr:
    mov     DWORD PTR [rsp + 7Ch], 0
@@tr_skip_clr:
    mov     DWORD PTR [rsp + 78h], 0
    jmp     @@ch_lp
@@tr_vis_chk:
    mov     eax, DWORD PTR [rsp + 68h]
    cmp     eax, DWORD PTR [rsp + 148h]
    jge     @@ch_lp

    mov     eax, DWORD PTR [rsp + 74h]
    mov     DWORD PTR [rsp + 30h], eax
    test    eax, eax
    jz      @@tr_z
    mov     DWORD PTR [rsp + 7Ch], 0
    mov     ecx, DWORD PTR [rsp + 150h]
    jmp     @@tr_bg_ok
@@tr_z:
    mov     ecx, DWORD PTR [rsp + 160h]
    test    DWORD PTR [rsp + 7Ch], 1
    jz      @@tr_zf
    mov     ecx, DWORD PTR [rsp + 158h]
@@tr_zf:
    xor     DWORD PTR [rsp + 7Ch], 1
@@tr_bg_ok:
    mov     eax, DWORD PTR [rsp + 68h]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 64h]
    mov     DWORD PTR [rsp + 28h], eax
    mov     DWORD PTR [rsp + 38h], ecx
    mov     eax, DWORD PTR [rsp + 168h]
    mov     DWORD PTR [rsp + 40h], eax
    mov     eax, DWORD PTR [rsp + 170h]
    mov     DWORD PTR [rsp + 48h], eax
    mov     eax, DWORD PTR [rsp + 88h]
    mov     DWORD PTR [rsp + 50h], eax
    mov     rcx, rsi
    lea     rdx, g_HtmlRowBuf
    mov     r9d, DWORD PTR [rsp + 60h]
    call    MD_DrawTableRow
    mov     DWORD PTR [rsp + 68h], eax
    mov     DWORD PTR [rsp + 78h], 0
    jmp     @@ch_lp

@@chk_th_td:
    cmp     edx, 'h'
    je      @@is_cell
    cmp     edx, 'd'
    jne     @@ch_lp
@@is_cell:
    test    r14d, r14d
    jnz     @@close_cell
    cmp     edx, 'h'
    jne     @@open_c
    mov     DWORD PTR [rsp + 74h], 1
@@open_c:
    cmp     DWORD PTR [rsp + 6Ch], 0
    jne     @@oc_in_tr
    mov     DWORD PTR [rsp + 6Ch], 1
    mov     DWORD PTR [rsp + 8Ch], 0
    lea     r10, g_HtmlRowBuf
    mov     WORD PTR [r10], '|'
    mov     DWORD PTR [rsp + 78h], 1
@@oc_in_tr:
    ; Skip any columns occupied by rowspan from rows above -> emit empty "|" placeholders!
    mov     ecx, DWORD PTR [rsp + 8Ch]
@@oc_skip_rs:
    cmp     ecx, 8
    jge     @@oc_rs_done
    cmp     DWORD PTR [rsp + 98h + rcx*4], 0
    jle     @@oc_rs_done
    dec     DWORD PTR [rsp + 98h + rcx*4]
    mov     eax, DWORD PTR [rsp + 78h]
    cmp     eax, 1020
    jge     @@oc_rs_nx
    lea     r10, g_HtmlRowBuf
    mov     WORD PTR [r10 + rax*2], '|'
    inc     DWORD PTR [rsp + 78h]
@@oc_rs_nx:
    inc     ecx
    jmp     @@oc_skip_rs
@@oc_rs_done:
    mov     DWORD PTR [rsp + 8Ch], ecx

    ; Parse colspan & rowspan on this <td>/<th> tag
    lea     rcx, [rdi + r15*2]
    mov     edx, ebp
    mov     r8d, 'c'
    call    MD_ParseSpanAttr                ; eax = colSpan (>=1)
    cmp     eax, 8
    jle     @@cs_ok
    mov     eax, 8
@@cs_ok:
    mov     DWORD PTR [rsp + 94h], eax      ; curColSpan

    lea     rcx, [rdi + r15*2]
    mov     edx, ebp
    mov     r8d, 'r'
    call    MD_ParseSpanAttr                ; eax = rowSpan (>=1)
    cmp     eax, 1
    jle     @@rs_done
    dec     eax                             ; remaining rows below this row
    mov     ecx, DWORD PTR [rsp + 8Ch]      ; startCol
    mov     edx, DWORD PTR [rsp + 94h]      ; colSpan
@@rs_mark:
    test    edx, edx
    jle     @@rs_done
    cmp     ecx, 8
    jge     @@rs_done
    mov     DWORD PTR [rsp + 98h + rcx*4], eax
    inc     ecx
    dec     edx
    jmp     @@rs_mark
@@rs_done:
    mov     DWORD PTR [rsp + 70h], 1
    jmp     @@ch_lp

@@close_cell:
    mov     DWORD PTR [rsp + 70h], 0
    ; Emit curColSpan '|' delimiters to keep grid columns aligned!
    mov     ecx, DWORD PTR [rsp + 94h]
    cmp     ecx, 1
    jge     @@cc_lp
    mov     ecx, 1
@@cc_lp:
    test    ecx, ecx
    jle     @@cc_done
    mov     eax, DWORD PTR [rsp + 78h]
    cmp     eax, 1020
    jge     @@cc_nx
    lea     r10, g_HtmlRowBuf
    mov     WORD PTR [r10 + rax*2], '|'
    inc     DWORD PTR [rsp + 78h]
@@cc_nx:
    inc     DWORD PTR [rsp + 8Ch]
    dec     ecx
    jmp     @@cc_lp
@@cc_done:
    mov     DWORD PTR [rsp + 94h], 1
    jmp     @@ch_lp

@@chk_br:
    cmp     DWORD PTR [rsp + 70h], 0
    je      @@ch_lp
    cmp     eax, 'b'
    jne     @@ch_lp
    movzx   edx, WORD PTR [rdi + r15*2 + 2]
    or      edx, 20h
    cmp     edx, 'r'
    jne     @@ch_lp
    ; Preserve <br> into g_HtmlRowBuf so MD_DrawRichLine renders a real line break!
    mov     eax, DWORD PTR [rsp + 78h]
    cmp     eax, 1016
    jge     @@ch_lp
    lea     r10, g_HtmlRowBuf
    mov     WORD PTR [r10 + rax*2 + 0], '<'
    mov     WORD PTR [r10 + rax*2 + 2], 'b'
    mov     WORD PTR [r10 + rax*2 + 4], 'r'
    mov     WORD PTR [r10 + rax*2 + 6], '>'
    add     DWORD PTR [rsp + 78h], 4
    jmp     @@ch_lp

@@not_tag:
    inc     r13d
    cmp     DWORD PTR [rsp + 70h], 0
    je      @@ch_lp
    cmp     eax, '|'
    jne     @@cp_ch
    mov     eax, '/'
@@cp_ch:
    mov     ecx, DWORD PTR [rsp + 78h]
    cmp     ecx, 1020
    jge     @@ch_lp
    lea     r10, g_HtmlRowBuf
    mov     WORD PTR [r10 + rcx*2], ax
    inc     DWORD PTR [rsp + 78h]
    jmp     @@ch_lp

@@next_line:
    inc     ebx
    jmp     @@line_lp

@@done:
    mov     eax, DWORD PTR [rsp + 68h]
    mov     edx, DWORD PTR [rsp + 84h]
    add     rsp, 0D8h
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
MD_RenderHtmlTable ENDP

MD_HitTestToc PROC
    cmp     g_TocVisible, 0
    je      @@ht_none
    cmp     ecx, g_TocWidth
    jge     @@ht_none
    mov     r8d, g_TocCount
    test    r8d, r8d
    jle     @@ht_none
    xor     r9d, r9d
    lea     r10, g_TocTopY
    lea     r11, g_TocLines
@@ht_lp:
    cmp     r9d, r8d
    jge     @@ht_none
    mov     eax, DWORD PTR [r10 + r9*4]
    cmp     edx, eax
    jl      @@ht_nx
    add     eax, 26
    cmp     edx, eax
    jge     @@ht_nx
    ; Hit item r9d: check if clickX is on fold chevron [0 .. g_TocChevX[r9d]] when hasChild != 0
    xor     edx, edx                        ; edx = isChevron (0)
    lea     r10, g_TocHasCh
    cmp     DWORD PTR [r10 + r9*4], 0
    je      @@ht_ret
    lea     r10, g_TocChevX
    cmp     ecx, DWORD PTR [r10 + r9*4]
    jg      @@ht_ret
    mov     edx, 1
@@ht_ret:
    mov     eax, DWORD PTR [r11 + r9*4]
    ret
@@ht_nx:
    inc     r9d
    jmp     @@ht_lp
@@ht_none:
    mov     eax, -1
    xor     edx, edx
    ret
MD_HitTestToc ENDP

; =============================================================================
; =============================================================================
MD_GetCursorType PROC
    cmp     g_TocVisible, 0
    je      @@chk_cp
    mov     eax, g_TocWidth
    sub     eax, 3
    cmp     ecx, eax
    jl      @@gct_in_toc
    add     eax, 7
    cmp     ecx, eax
    jg      @@chk_cp
    mov     eax, 3
    ret
@@gct_in_toc:
    cmp     ecx, g_TocWidth
    jge     @@chk_cp
    ; Check [+] / [-] TOC header buttons (y = 14..34, x = g_TocWidth-52..g_TocWidth-8)
    cmp     edx, 14
    jl      @@gct_ht_toc
    cmp     edx, 34
    jg      @@gct_ht_toc
    mov     eax, g_TocWidth
    sub     eax, 54
    cmp     ecx, eax
    jl      @@gct_ht_toc
    mov     eax, g_TocWidth
    sub     eax, 8
    cmp     ecx, eax
    jg      @@gct_ht_toc
    mov     eax, 1                          ; HAND cursor on [+]/[-]
    ret
@@gct_ht_toc:
    ; If TOC has scrollbar and mouse is on scrollbar strip [g_TocWidth-14 .. g_TocWidth-4, y>=44], show ARROW
    mov     eax, g_TocTotalItems
    cmp     eax, g_TocVisItems
    jle     @@gct_ht_go
    cmp     edx, 44
    jl      @@gct_ht_go
    mov     eax, g_TocWidth
    sub     eax, 14
    cmp     ecx, eax
    jl      @@gct_ht_go
    mov     eax, 2
    ret
@@gct_ht_go:
    call    MD_HitTestToc
    test    eax, eax
    js      @@ret_arrow
    mov     eax, 1                          ; HAND
    ret
@@ret_arrow:
    mov     eax, 2                          ; ARROW
    ret

@@chk_cp:
    mov     r8d, g_CopyBtnCount
    test    r8d, r8d
    jle     @@ret_ibeam
    xor     r9d, r9d
    lea     r10, g_CopyBtns
@@cp_lp:
    cmp     r9d, r8d
    jge     @@chk_cbsb
    imul    r11d, r9d, SIZEOF MD_COPY_BTN
    cmp     edx, DWORD PTR [r10 + r11 + MD_COPY_BTN.top]
    jl      @@cp_nx
    cmp     edx, DWORD PTR [r10 + r11 + MD_COPY_BTN.bottom]
    jg      @@cp_nx
    cmp     ecx, DWORD PTR [r10 + r11 + MD_COPY_BTN.left]
    jl      @@cp_chk_sv
    cmp     ecx, DWORD PTR [r10 + r11 + MD_COPY_BTN.right]
    jle     @@ret_hand
@@cp_chk_sv:
    cmp     ecx, DWORD PTR [r10 + r11 + MD_COPY_BTN.saveLeft]
    jl      @@cp_nx
    cmp     ecx, DWORD PTR [r10 + r11 + MD_COPY_BTN.saveRight]
    jle     @@ret_hand
@@cp_nx:
    inc     r9d
    jmp     @@cp_lp
@@chk_cbsb:
    mov     r8d, g_CodeBoxCount
    xor     r9d, r9d
    lea     r10, g_CodeBoxes
@@cbsb_lp:
    cmp     r9d, r8d
    jge     @@ret_ibeam
    imul    r11d, r9d, SIZEOF MD_CODE_BOX
    mov     eax, DWORD PTR [r10 + r11 + MD_CODE_BOX.right]
    sub     eax, 14
    cmp     ecx, eax
    jl      @@cbsb_nx
    cmp     ecx, DWORD PTR [r10 + r11 + MD_CODE_BOX.right]
    jg      @@cbsb_nx
    cmp     edx, DWORD PTR [r10 + r11 + MD_CODE_BOX.top]
    jl      @@cbsb_nx
    cmp     edx, DWORD PTR [r10 + r11 + MD_CODE_BOX.bottom]
    jg      @@cbsb_nx
    mov     eax, 2                          ; ARROW on scrollbar
    ret
@@cbsb_nx:
    inc     r9d
    jmp     @@cbsb_lp
@@ret_hand:
    mov     eax, 1
    ret

@@ret_ibeam:
    xor     eax, eax                        ; IBEAM
    ret
MD_GetCursorType ENDP

; =============================================================================
; =============================================================================
MD_PreviewLBtnDown PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    sub     rsp, 28h
    .allocstack 28h
    .endprolog

    mov     ebx, ecx
    mov     esi, edx

    cmp     g_TocVisible, 0
    je      @@chk_toc_hit
    mov     eax, g_TocWidth
    sub     eax, 3
    cmp     ebx, eax
    jl      @@chk_toc_hit
    add     eax, 7
    cmp     ebx, eax
    jg      @@chk_toc_hit
    mov     g_TocResizing, 1
    mov     rcx, g_Ed.hWndMain
    call    SetCapture
    mov     eax, 1
    jmp     @@exit

@@chk_toc_hit:
    cmp     g_TocVisible, 0
    je      @@chk_copy
    cmp     ebx, g_TocWidth
    jge     @@chk_copy
    cmp     esi, 14
    jl      @@do_ht_toc
    cmp     esi, 34
    jg      @@do_ht_toc
    mov     eax, g_TocWidth
    sub     eax, 54
    cmp     ebx, eax
    jl      @@do_ht_toc
    add     eax, 20
    cmp     ebx, eax
    jg      @@chk_toc_minus
    call    MD_ExpandAllToc
    mov     eax, 1
    jmp     @@exit
@@chk_toc_minus:
    mov     eax, g_TocWidth
    sub     eax, 29
    cmp     ebx, eax
    jl      @@do_ht_toc
    add     eax, 20
    cmp     ebx, eax
    jg      @@do_ht_toc
    call    MD_CollapseAllToc
    mov     eax, 1
    jmp     @@exit
@@do_ht_toc:
    ; Check click on TOC scrollbar strip [g_TocWidth-14 .. g_TocWidth-4, y>=44]
    mov     eax, g_TocTotalItems
    cmp     eax, g_TocVisItems
    jle     @@do_ht_go
    cmp     esi, 44
    jl      @@do_ht_go
    mov     eax, g_TocWidth
    sub     eax, 14
    cmp     ebx, eax
    jl      @@do_ht_go
    mov     g_TocSbDragging, 1
    mov     edx, esi
    call    MD_ScrollTocByY
    mov     rcx, g_Ed.hWndMain
    call    SetCapture
    mov     eax, 1
    jmp     @@exit
@@do_ht_go:
    call    MD_HitTestToc                   ; eax=lineIdx or -1, edx=isChevron
    test    eax, eax
    js      @@chk_copy
    test    edx, edx
    jz      @@toc_jump
    mov     ecx, eax
    call    MD_ToggleLineCollapse
    mov     eax, 1
    jmp     @@exit
@@toc_jump:
    mov     g_TocSelectedLine, eax
    mov     g_Ed.scrollY, eax
    mov     eax, g_Ed.caretPos
    mov     g_Ed.selAnchor, eax
    mov     eax, 2
    jmp     @@exit

@@chk_copy:
    mov     r8d, g_CopyBtnCount
    test    r8d, r8d
    jle     @@chk_cbsb_clk
    xor     ecx, ecx
    lea     r9, g_CopyBtns
@@cp_lp:
    cmp     ecx, r8d
    jge     @@chk_cbsb_clk
    imul    r10d, ecx, SIZEOF MD_COPY_BTN
    cmp     esi, DWORD PTR [r9 + r10 + MD_COPY_BTN.top]
    jl      @@cp_nx
    cmp     esi, DWORD PTR [r9 + r10 + MD_COPY_BTN.bottom]
    jg      @@cp_nx
    cmp     ebx, DWORD PTR [r9 + r10 + MD_COPY_BTN.left]
    jl      @@cp_chk_save
    cmp     ebx, DWORD PTR [r9 + r10 + MD_COPY_BTN.right]
    jg      @@cp_chk_save
    mov     eax, DWORD PTR [r9 + r10 + MD_COPY_BTN.startLine]
    mov     g_LastCopiedLine, eax
    lea     ecx, [eax + 1]
    mov     edx, DWORD PTR [r9 + r10 + MD_COPY_BTN.endLine]
    dec     edx
    call    MD_CopyLinesToClipboard
    mov     eax, 1
    jmp     @@exit
@@cp_chk_save:
    cmp     ebx, DWORD PTR [r9 + r10 + MD_COPY_BTN.saveLeft]
    jl      @@cp_nx
    cmp     ebx, DWORD PTR [r9 + r10 + MD_COPY_BTN.saveRight]
    jg      @@cp_nx
    mov     ecx, DWORD PTR [r9 + r10 + MD_COPY_BTN.startLine]
    mov     edx, DWORD PTR [r9 + r10 + MD_COPY_BTN.endLine]
    mov     r11d, ecx
    call    MD_SaveCodeBlockToFile
    test    eax, eax
    jz      @@sv_done
    mov     g_LastSavedLine, r11d
@@sv_done:
    mov     eax, 1
    jmp     @@exit
@@cp_nx:
    inc     ecx
    jmp     @@cp_lp

@@chk_cbsb_clk:
    mov     g_ActiveCodeLine, -1
    mov     r8d, g_CodeBoxCount
    xor     ecx, ecx
    lea     r9, g_CodeBoxes
@@cbs_lp:
    cmp     ecx, r8d
    jge     @@chk_sel
    imul    r10d, ecx, SIZEOF MD_CODE_BOX
    cmp     ebx, DWORD PTR [r9 + r10 + MD_CODE_BOX.left]
    jl      @@cbs_nx
    cmp     ebx, DWORD PTR [r9 + r10 + MD_CODE_BOX.right]
    jg      @@cbs_nx
    cmp     esi, DWORD PTR [r9 + r10 + MD_CODE_BOX.top]
    jl      @@cbs_nx
    cmp     esi, DWORD PTR [r9 + r10 + MD_CODE_BOX.bottom]
    jg      @@cbs_nx
    mov     eax, DWORD PTR [r9 + r10 + MD_CODE_BOX.startLine]
    mov     g_ActiveCodeLine, eax
    mov     eax, DWORD PTR [r9 + r10 + MD_CODE_BOX.totalCode]
    mov     g_ActiveCodeTotal, eax
    mov     eax, DWORD PTR [r9 + r10 + MD_CODE_BOX.right]
    sub     eax, 14
    cmp     ebx, eax
    jl      @@chk_sel
    mov     g_CodeSbDragging, 1
    mov     g_CodeSbDragIdx, ecx
    mov     edx, esi
    call    MD_ScrollCodeBoxByY
    mov     rcx, g_Ed.hWndMain
    call    SetCapture
    mov     eax, 1
    jmp     @@exit
@@cbs_nx:
    inc     ecx
    jmp     @@cbs_lp

@@chk_sel:
    mov     g_LastCopiedLine, -1
    cmp     g_TocVisible, 0
    je      @@sel_go
    cmp     ebx, g_TocWidth
    jl      @@sel_clr
@@sel_go:
    mov     ecx, ebx
    mov     edx, esi
    call    MD_HitTestChar
    test    eax, eax
    js      @@sel_clr
    mov     g_Ed.selAnchor, eax
    mov     g_Ed.caretPos, eax
    mov     g_MdDragging, 1
    mov     rcx, g_Ed.hWndMain
    call    SetCapture
    mov     eax, 1
    jmp     @@exit

@@sel_clr:
    mov     eax, g_Ed.caretPos
    mov     g_Ed.selAnchor, eax
    mov     g_MdDragging, 0
    mov     eax, 1

@@exit:
    add     rsp, 28h
    pop     rsi
    pop     rbx
    ret
MD_PreviewLBtnDown ENDP

; =============================================================================
; MD_PreviewMouseMove(ecx=x, edx=y) -> eax=1 if selection changed
; =============================================================================
MD_PreviewMouseMove PROC FRAME
    sub     rsp, 28h
    .allocstack 28h
    .endprolog
    cmp     g_TocSbDragging, 0
    je      @@chk_tr_dr
    call    MD_ScrollTocByY
    mov     eax, 1
    jmp     @@exit
@@chk_tr_dr:
    cmp     g_TocResizing, 0
    je      @@chk_csb_dr
    mov     eax, ecx
    cmp     eax, 140
    jge     @@tr_min_ok
    mov     eax, 140
@@tr_min_ok:
    mov     edx, g_Ed.clientW
    sub     edx, 260
    cmp     edx, 520
    jle     @@tr_m1
    mov     edx, 520
@@tr_m1:
    cmp     edx, 140
    jge     @@tr_m2
    mov     edx, 140
@@tr_m2:
    cmp     eax, edx
    jle     @@tr_set
    mov     eax, edx
@@tr_set:
    cmp     eax, g_TocUserWidth
    je      @@no
    mov     g_TocUserWidth, eax
    mov     eax, 2
    jmp     @@exit
@@chk_csb_dr:
    cmp     g_CodeSbDragging, 0
    je      @@chk_txt_drag
    mov     ecx, g_CodeSbDragIdx
    call    MD_ScrollCodeBoxByY
    mov     eax, 1
    jmp     @@exit
@@chk_txt_drag:
    cmp     g_MdDragging, 0
    je      @@no
    call    MD_HitTestChar
    test    eax, eax
    js      @@no
    cmp     eax, g_Ed.caretPos
    je      @@no
    mov     g_Ed.caretPos, eax
    mov     eax, 1
    jmp     @@exit
@@no:
    xor     eax, eax
@@exit:
    add     rsp, 28h
    ret
MD_PreviewMouseMove ENDP

; =============================================================================
; MD_PreviewLBtnUp()
; =============================================================================
MD_PreviewLBtnUp PROC FRAME
    sub     rsp, 28h
    .allocstack 28h
    .endprolog
    cmp     g_TocSbDragging, 0
    jne     @@rel_cap
    cmp     g_TocResizing, 0
    jne     @@rel_cap
    cmp     g_CodeSbDragging, 0
    jne     @@rel_cap
    cmp     g_MdDragging, 0
    je      @@done
@@rel_cap:
    mov     g_TocSbDragging, 0
    mov     g_TocResizing, 0
    mov     g_CodeSbDragging, 0
    mov     g_MdDragging, 0
    call    ReleaseCapture
    mov     rcx, g_Ed.hWndMain
    xor     edx, edx
    xor     r8d, r8d
    call    InvalidateRect
@@done:
    add     rsp, 28h
    ret
MD_PreviewLBtnUp ENDP


; =============================================================================
; =============================================================================
MD_GetCodeScroll PROC
    mov     r8d, g_CodeScrCount
    xor     r9d, r9d
    lea     r10, g_CodeScrolls
@@lp:
    cmp     r9d, r8d
    jge     @@ret0
    cmp     DWORD PTR [r10 + r9*8 + MD_CODE_SCROLL.startLine], ecx
    je      @@hit
    inc     r9d
    jmp     @@lp
@@hit:
    mov     eax, DWORD PTR [r10 + r9*8 + MD_CODE_SCROLL.scrollOff]
    ret
@@ret0:
    xor     eax, eax
    ret
MD_GetCodeScroll ENDP

; =============================================================================
; =============================================================================
MD_SetCodeScroll PROC
    mov     r8d, g_CodeScrCount
    xor     r9d, r9d
    lea     r10, g_CodeScrolls
@@lp:
    cmp     r9d, r8d
    jge     @@add_new
    cmp     DWORD PTR [r10 + r9*8 + MD_CODE_SCROLL.startLine], ecx
    je      @@set_it
    inc     r9d
    jmp     @@lp
@@set_it:
    mov     DWORD PTR [r10 + r9*8 + MD_CODE_SCROLL.scrollOff], edx
    ret
@@add_new:
    cmp     r8d, 16
    jge     @@done
    mov     DWORD PTR [r10 + r8*8 + MD_CODE_SCROLL.startLine], ecx
    mov     DWORD PTR [r10 + r8*8 + MD_CODE_SCROLL.scrollOff], edx
    inc     g_CodeScrCount
@@done:
    ret
MD_SetCodeScroll ENDP

; =============================================================================
; =============================================================================
MD_PreviewWheel PROC
    cmp     g_TocVisible, 0
    je      @@ret0
    cmp     ecx, g_TocWidth
    jge     @@ret0
    mov     eax, g_TocTotalItems
    sub     eax, g_TocVisItems
    jle     @@ret0
    mov     r9d, eax
    mov     eax, g_TocScrollY
    test    r8d, r8d
    js      @@toc_dn
    sub     eax, 3
    jns     @@toc_set
    xor     eax, eax
    jmp     @@toc_set
@@toc_dn:
    add     eax, 3
    cmp     eax, r9d
    jle     @@toc_set
    mov     eax, r9d
@@toc_set:
    mov     g_TocScrollY, eax
    mov     eax, 1
    ret
@@ret0:
    xor     eax, eax
    ret
MD_PreviewWheel ENDP

; =============================================================================
; MD_SaveCodeBlockToFile(ecx=fenceStartLine, edx=fenceEndLine) -> eax=1 saved, 0 canceled/fail
; =============================================================================
MD_SaveCodeBlockToFile PROC FRAME
    push    rbx
    .pushreg rbx
    push    rbp
    .pushreg rbp
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    push    r12
    .pushreg r12
    push    r13
    .pushreg r13
    push    r14
    .pushreg r14
    push    r15
    .pushreg r15
    sub     rsp, 328h                       ; 8 + 64 + 328h = 0x370 (16B aligned)
    .allocstack 328h
    .endprolog

    ; [rsp+20h..BFh] OPENFILENAMEW (152 bytes)
    ; [rsp+0C0h..2BFh] szPath WORD 256 DUP(?)
    ; [rsp+2C0h..2FFh] szDefExt WORD 32 DUP(?)
    mov     r12d, ecx                       ; fenceStartLine
    mov     r13d, edx                       ; fenceEndLine

    lea     rcx, [rsp + 20h]
    mov     edx, SIZEOF OPENFILENAMEW
    call    Mem_Zero

    lea     rcx, [rsp + 0C0h]
    lea     rdx, szMdSnipPrefix
    call    lstrcpyW

    lea     rdi, [rsp + 2C0h]
    mov     WORD PTR [rdi + 0], 't'
    mov     WORD PTR [rdi + 2], 'x'
    mov     WORD PTR [rdi + 4], 't'
    mov     WORD PTR [rdi + 6], 0

    mov     ecx, r12d
    call    MD_GetLine                      ; rax=pLineW, edx=lineLen
    mov     rsi, rax
    mov     ebx, edx
    mov     rcx, rsi
    call    MD_IsFenceLine                  ; eax = fenceOff
    test    eax, eax
    js      @@ext_ready
    add     eax, 3
@@sk_sp:
    cmp     eax, ebx
    jge     @@ext_ready
    cmp     WORD PTR [rsi + rax*2], ' '
    jne     @@got_lang
    inc     eax
    jmp     @@sk_sp
@@got_lang:
    mov     ecx, ebx
    sub     ecx, eax                        ; remLen
    test    ecx, ecx
    jle     @@ext_ready
    lea     rsi, [rsi + rax*2]              ; pLangW
    xor     edx, edx
@@cp_lg:
    cmp     edx, ecx
    jge     @@lg_end
    cmp     edx, 12
    jge     @@lg_end
    movzx   r8d, WORD PTR [rsi + rdx*2]
    cmp     r8d, ' '
    jle     @@lg_end
    cmp     r8d, 'A'
    jb      @@lg_s
    cmp     r8d, 'Z'
    ja      @@lg_s
    or      r8d, 20h
@@lg_s:
    mov     WORD PTR [rsp + 2E0h + rdx*2], r8w
    inc     edx
    jmp     @@cp_lg
@@lg_end:
    mov     WORD PTR [rsp + 2E0h + rdx*2], 0
    test    edx, edx
    jz      @@ext_ready
    movzx   eax, WORD PTR [rsp + 2E0h]
    cmp     edx, 10
    jne     @@chk_js
    cmp     eax, 't'
    jne     @@use_raw_lg
    mov     WORD PTR [rdi + 0], 't'
    mov     WORD PTR [rdi + 2], 's'
    mov     WORD PTR [rdi + 4], 0
    jmp     @@ext_ready
@@chk_js:
    cmp     edx, 10
    je      @@use_raw_lg
    cmp     edx, 6
    jne     @@chk_sh
    cmp     eax, 'p'
    jne     @@chk_cs
    mov     WORD PTR [rdi + 0], 'p'
    mov     WORD PTR [rdi + 2], 'y'
    mov     WORD PTR [rdi + 4], 0
    jmp     @@ext_ready
@@chk_cs:
    cmp     eax, 'c'
    jne     @@use_raw_lg
    cmp     WORD PTR [rsp + 2E2h], 's'
    jne     @@use_raw_lg
    mov     WORD PTR [rdi + 0], 'c'
    mov     WORD PTR [rdi + 2], 's'
    mov     WORD PTR [rdi + 4], 0
    jmp     @@ext_ready
@@chk_sh:
    cmp     edx, 4
    jne     @@use_raw_lg
    cmp     eax, 'b'
    jne     @@use_raw_lg
    cmp     WORD PTR [rsp + 2E2h], 'a'
    jne     @@use_raw_lg
    mov     WORD PTR [rdi + 0], 's'
    mov     WORD PTR [rdi + 2], 'h'
    mov     WORD PTR [rdi + 4], 0
    jmp     @@ext_ready
@@use_raw_lg:
    cmp     edx, 6
    jg      @@ext_ready
    lea     rcx, [rsp + 2C0h]
    lea     rdx, [rsp + 2E0h]
    call    lstrcpyW

@@ext_ready:
    lea     rcx, [rsp + 0C0h]
    lea     rdx, [rsp + 2C0h]
    call    lstrcatW

    mov     DWORD PTR [rsp + 20h + OPENFILENAMEW.lStructSize], SIZEOF OPENFILENAMEW
    mov     rax, g_Ed.hWndMain
    mov     QWORD PTR [rsp + 20h + OPENFILENAMEW.hwndOwner], rax
    lea     rax, szMdSaveFilter
    mov     QWORD PTR [rsp + 20h + OPENFILENAMEW.lpstrFilter], rax
    lea     rax, [rsp + 0C0h]
    mov     QWORD PTR [rsp + 20h + OPENFILENAMEW.lpstrFile], rax
    mov     DWORD PTR [rsp + 20h + OPENFILENAMEW.nMaxFile], 256
    lea     rax, [rsp + 2C0h]
    mov     QWORD PTR [rsp + 20h + OPENFILENAMEW.lpstrDefExt], rax
    mov     DWORD PTR [rsp + 20h + OPENFILENAMEW.Flags], OFN_PATHMUSTEXIST OR OFN_OVERWRITEPROMPT OR OFN_EXPLORER

    lea     rcx, [rsp + 20h]
    call    GetSaveFileNameW
    test    eax, eax
    jz      @@ret_zero

    inc     r12d
    dec     r13d
    cmp     r12d, r13d
    jg      @@ret_zero

    xor     ebx, ebx                        ; totalChars
    mov     esi, r12d
@@sc_cnt:
    cmp     esi, r13d
    jg      @@sc_alloc
    mov     ecx, esi
    call    MD_GetLine
    add     ebx, edx
    cmp     esi, r13d
    jge     @@sc_cnx
    add     ebx, 2
@@sc_cnx:
    inc     esi
    jmp     @@sc_cnt

@@sc_alloc:
    xor     ecx, ecx
    lea     edx, [ebx + 2]
    shl     edx, 1
    mov     r8d, MEM_COMMIT OR MEM_RESERVE
    mov     r9d, PAGE_READWRITE
    call    VirtualAlloc
    test    rax, rax
    jz      @@ret_zero
    mov     r14, rax                        ; pWBuf
    mov     rdi, rax

    mov     esi, r12d
@@sc_cp:
    cmp     esi, r13d
    jg      @@sc_u8
    mov     ecx, esi
    call    MD_GetLine
    xor     ecx, ecx
@@sc_ch:
    cmp     ecx, edx
    jge     @@sc_nl
    movzx   r8d, WORD PTR [rax + rcx*2]
    mov     WORD PTR [rdi], r8w
    add     rdi, 2
    inc     ecx
    jmp     @@sc_ch
@@sc_nl:
    cmp     esi, r13d
    jge     @@sc_nx
    mov     WORD PTR [rdi], 13
    mov     WORD PTR [rdi + 2], 10
    add     rdi, 4
@@sc_nx:
    inc     esi
    jmp     @@sc_cp

@@sc_u8:
    mov     WORD PTR [rdi], 0
    ; UTF-16 -> UTF-8
    mov     ecx, CP_UTF8
    xor     edx, edx
    mov     r8, r14
    mov     r9d, ebx
    mov     QWORD PTR [rsp + 20h], 0
    mov     DWORD PTR [rsp + 28h], 0
    mov     QWORD PTR [rsp + 30h], 0
    mov     QWORD PTR [rsp + 38h], 0
    call    WideCharToMultiByte
    mov     ebp, eax                        ; u8Bytes
    test    ebp, ebp
    jle     @@free_w

    xor     ecx, ecx
    lea     edx, [ebp + 4]
    mov     r8d, MEM_COMMIT OR MEM_RESERVE
    mov     r9d, PAGE_READWRITE
    call    VirtualAlloc
    test    rax, rax
    jz      @@free_w
    mov     r15, rax                        ; pU8Buf

    mov     ecx, CP_UTF8
    xor     edx, edx
    mov     r8, r14
    mov     r9d, ebx
    mov     QWORD PTR [rsp + 20h], r15
    mov     DWORD PTR [rsp + 28h], ebp
    mov     QWORD PTR [rsp + 30h], 0
    mov     QWORD PTR [rsp + 38h], 0
    call    WideCharToMultiByte

    lea     rcx, [rsp + 0C0h]
    mov     edx, GENERIC_WRITE
    xor     r8d, r8d
    xor     r9d, r9d
    mov     DWORD PTR [rsp + 20h], CREATE_ALWAYS
    mov     DWORD PTR [rsp + 28h], 80h      ; FILE_ATTRIBUTE_NORMAL
    mov     QWORD PTR [rsp + 30h], 0
    call    CreateFileW
    cmp     rax, -1
    je      @@free_u8
    mov     rbx, rax                        ; hFile
    mov     rcx, rbx
    mov     rdx, r15
    mov     r8d, ebp
    lea     r9, [rsp + 300h]
    mov     QWORD PTR [rsp + 20h], 0
    call    WriteFile
    mov     rcx, rbx
    call    CloseHandle

    mov     rcx, r15
    xor     edx, edx
    mov     r8d, MEM_RELEASE
    call    VirtualFree
    mov     rcx, r14
    xor     edx, edx
    mov     r8d, MEM_RELEASE
    call    VirtualFree
    mov     eax, 1
    jmp     @@exit

@@free_u8:
    mov     rcx, r15
    xor     edx, edx
    mov     r8d, MEM_RELEASE
    call    VirtualFree
@@free_w:
    mov     rcx, r14
    xor     edx, edx
    mov     r8d, MEM_RELEASE
    call    VirtualFree
@@ret_zero:
    xor     eax, eax
@@exit:
    add     rsp, 328h
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
MD_SaveCodeBlockToFile ENDP

; =============================================================================
; =============================================================================
MD_ScrollCodeBoxByY PROC
    imul    r10d, ecx, SIZEOF MD_CODE_BOX
    lea     r11, g_CodeBoxes
    mov     eax, edx
    sub     eax, DWORD PTR [r11 + r10 + MD_CODE_BOX.top]
    jns     @@y_pos
    xor     eax, eax
@@y_pos:
    mov     r8d, DWORD PTR [r11 + r10 + MD_CODE_BOX.bottom]
    sub     r8d, DWORD PTR [r11 + r10 + MD_CODE_BOX.top]
    cmp     r8d, 20
    jge     @@h_ok
    mov     r8d, 20
@@h_ok:
    cmp     eax, r8d
    jle     @@y_cl
    mov     eax, r8d
@@y_cl:
    mov     r9d, DWORD PTR [r11 + r10 + MD_CODE_BOX.totalCode]
    sub     r9d, MAX_CODE_VIS_LINES
    jle     @@done
    imul    eax, r9d
    xor     edx, edx
    div     r8d
    mov     ecx, DWORD PTR [r11 + r10 + MD_CODE_BOX.startLine]
    mov     edx, eax
    mov     g_ActiveCodeLine, ecx
    mov     eax, DWORD PTR [r11 + r10 + MD_CODE_BOX.totalCode]
    mov     g_ActiveCodeTotal, eax
    call    MD_SetCodeScroll
@@done:
    ret
MD_ScrollCodeBoxByY ENDP

; =============================================================================
; =============================================================================
MD_PreviewKeyDown PROC
    xor     eax, eax
    ret
MD_PreviewKeyDown ENDP

; =============================================================================
; =============================================================================
MD_DrawRichLine PROC FRAME
    push    rbx
    .pushreg rbx
    push    rbp
    .pushreg rbp
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    push    r12
    .pushreg r12
    push    r13
    .pushreg r13
    push    r14
    .pushreg r14
    push    r15
    .pushreg r15
    sub     rsp, 98h                        ; 8 + 64 + 98h = 0xE0 (16B aligned)
    .allocstack 98h
    .endprolog

    ; [100h]=curY, [108h]=rightX, [110h]=rowH, [118h]=baseFont, [120h]=baseColor, [128h]=baseDocOff
    ;           [78h]=inBold, [80h]=activeFont (baseFont or hFontMdBold)
    mov     rsi, rcx
    mov     rdi, rdx
    mov     r12d, r8d
    mov     r13d, r9d
    mov     r14d, r9d
    mov     r15d, DWORD PTR [rsp + 100h]

    mov     DWORD PTR [rsp + 78h], 0        ; inBold = 0
    mov     rax, QWORD PTR [rsp + 118h]
    mov     QWORD PTR [rsp + 80h], rax      ; activeFont = baseFont

    mov     rcx, rsi
    mov     rdx, rax
    call    SelectObject
    mov     QWORD PTR [rsp + 58h], rax

    xor     ebx, ebx

@@rl_loop:
    cmp     ebx, r12d
    jge     @@rl_done

    movzx   eax, WORD PTR [rdi + rbx*2]

    cmp     eax, '*'
    jne     @@rl_chk_code
    lea     ecx, [ebx + 1]
    cmp     ecx, r12d
    jge     @@rl_plain_one
    cmp     WORD PTR [rdi + rbx*2 + 2], '*'
    jne     @@rl_plain_one
    cmp     DWORD PTR [rsp + 78h], 0
    jne     @@rl_bold_off
    lea     ecx, [ebx + 2]
@@rl_b_find:
    lea     edx, [ecx + 1]
    cmp     edx, r12d
    jge     @@rl_plain_one
    cmp     WORD PTR [rdi + rcx*2], '*'
    jne     @@rl_b_fnx
    cmp     WORD PTR [rdi + rcx*2 + 2], '*'
    je      @@rl_bold_on
@@rl_b_fnx:
    inc     ecx
    jmp     @@rl_b_find
@@rl_bold_on:
    mov     DWORD PTR [rsp + 78h], 1
    mov     rax, g_Ed.hFontMdBold
    mov     QWORD PTR [rsp + 80h], rax
    mov     rcx, rsi
    mov     rdx, rax
    call    SelectObject
    add     ebx, 2
    jmp     @@rl_loop
@@rl_bold_off:
    mov     DWORD PTR [rsp + 78h], 0
    mov     rax, QWORD PTR [rsp + 118h]
    mov     QWORD PTR [rsp + 80h], rax
    mov     rcx, rsi
    mov     rdx, rax
    call    SelectObject
    add     ebx, 2
    jmp     @@rl_loop

@@rl_chk_code:
    cmp     eax, '`'
    jne     @@rl_chk_link
    lea     ecx, [ebx + 1]
@@rl_ic_scan:
    cmp     ecx, r12d
    jge     @@rl_plain_one
    cmp     WORD PTR [rdi + rcx*2], '`'
    je      @@rl_ic_found
    inc     ecx
    jmp     @@rl_ic_scan
@@rl_ic_found:
    mov     ebp, ecx
    sub     ebp, ebx
    dec     ebp                             ; innerLen
    test    ebp, ebp
    jle     @@rl_ic_skip_empty
    mov     rcx, rsi
    mov     rdx, g_Ed.hFontCode
    call    SelectObject
    inc     ebx

@@rl_ic_chunk:
    test    ebp, ebp
    jle     @@rl_ic_end
    mov     eax, DWORD PTR [rsp + 108h]     ; rightX
    sub     eax, r14d
    sub     eax, 8
    cmp     eax, 28
    jge     @@rl_ic_fit
    mov     r14d, r13d
    add     r15d, DWORD PTR [rsp + 110h]
    mov     eax, DWORD PTR [rsp + 108h]
    sub     eax, r14d
    sub     eax, 8
    cmp     eax, 20
    jge     @@rl_ic_fit
    mov     eax, 20
@@rl_ic_fit:
    mov     DWORD PTR [rsp + 74h], eax      ; availW
    mov     ecx, ebp
    cmp     ecx, 80
    jle     @@rl_ic_try
    mov     ecx, 80
@@rl_ic_try:
    mov     DWORD PTR [rsp + 6Ch], ecx
    mov     rcx, rsi
    lea     rdx, [rdi + rbx*2]
    mov     r8d, DWORD PTR [rsp + 6Ch]
    lea     r9, [rsp + 60h]
    call    GetTextExtentPoint32W
    mov     eax, DWORD PTR [rsp + 60h]
    cmp     eax, DWORD PTR [rsp + 74h]
    jle     @@rl_ic_emit
    mov     ecx, DWORD PTR [rsp + 6Ch]
    cmp     ecx, 1
    jle     @@rl_ic_emit
    mov     eax, DWORD PTR [rsp + 6Ch]
    imul    eax, DWORD PTR [rsp + 74h]
    xor     edx, edx
    mov     ecx, DWORD PTR [rsp + 60h]
    test    ecx, ecx
    jle     @@rl_ic_one
    div     ecx
    cmp     eax, DWORD PTR [rsp + 6Ch]
    jl      @@rl_ic_chk1
    mov     eax, DWORD PTR [rsp + 6Ch]
    dec     eax
@@rl_ic_chk1:
    cmp     eax, 1
    jge     @@rl_ic_set
@@rl_ic_one:
    mov     eax, 1
@@rl_ic_set:
    mov     ecx, eax
    jmp     @@rl_ic_try

@@rl_ic_emit:
    add     eax, 8                          ; pillW = segW + 8
    mov     DWORD PTR [rsp + 68h], eax
    mov     eax, 00FFF2EEh
    cmp     g_Ed.themeId, 1
    jne     @@rl_ic_bg2
    mov     eax, 00554133h
    jmp     @@rl_ic_bg_ok
@@rl_ic_bg2:
    cmp     g_Ed.themeId, 2
    jne     @@rl_ic_bg_ok
    mov     eax, 00C8DFE8h
@@rl_ic_bg_ok:
    mov     rcx, rsi
    mov     edx, r14d
    lea     r8d, [r15d + 1]
    mov     r9d, r14d
    add     r9d, DWORD PTR [rsp + 68h]
    mov     r10d, r15d
    add     r10d, DWORD PTR [rsp + 110h]
    sub     r10d, 3
    mov     DWORD PTR [rsp + 20h], r10d
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor

    mov     edx, DWORD PTR [rsp + 128h]
    add     edx, ebx
    mov     rcx, rsi
    mov     r8d, DWORD PTR [rsp + 6Ch]
    lea     r9d, [r14d + 4]
    mov     DWORD PTR [rsp + 20h], r15d
    mov     eax, r14d
    add     eax, DWORD PTR [rsp + 68h]
    sub     eax, 4
    mov     DWORD PTR [rsp + 28h], eax
    mov     eax, r15d
    add     eax, DWORD PTR [rsp + 110h]
    mov     DWORD PTR [rsp + 30h], eax
    mov     rax, g_Ed.hFontCode
    mov     QWORD PTR [rsp + 38h], rax
    call    MD_RecordRunAndDrawSel

    mov     edx, 001C1CB9h
    cmp     g_Ed.themeId, 1
    jne     @@rl_ic_fg_ok
    mov     edx, 00A5A5FCh
@@rl_ic_fg_ok:
    mov     rcx, rsi
    call    SetTextColor
    mov     rcx, rsi
    lea     edx, [r14d + 4]
    lea     r8d, [r15d + 2]
    lea     r9, [rdi + rbx*2]
    mov     eax, DWORD PTR [rsp + 6Ch]
    mov     DWORD PTR [rsp + 20h], eax
    call    TextOutW

    mov     eax, DWORD PTR [rsp + 6Ch]
    add     ebx, eax
    sub     ebp, eax
    add     r14d, DWORD PTR [rsp + 68h]
    add     r14d, 3
    test    ebp, ebp
    jle     @@rl_ic_end
    mov     r14d, r13d
    add     r15d, DWORD PTR [rsp + 110h]
    jmp     @@rl_ic_chunk

@@rl_ic_end:
    inc     ebx
    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 80h]
    call    SelectObject
    jmp     @@rl_loop
@@rl_ic_skip_empty:
    add     ebx, 2
    jmp     @@rl_loop

@@rl_chk_link:
    ; Check <br> / <br/> / <br /> -> real line break inside paragraphs & table cells!
    cmp     eax, '<'
    jne     @@rl_chk_lb
    lea     ecx, [ebx + 3]
    cmp     ecx, r12d
    jge     @@rl_plain_one
    movzx   edx, WORD PTR [rdi + rbx*2 + 2]
    or      edx, 20h
    cmp     edx, 'b'
    jne     @@rl_plain_one
    movzx   edx, WORD PTR [rdi + rbx*2 + 4]
    or      edx, 20h
    cmp     edx, 'r'
    jne     @@rl_plain_one
    lea     ecx, [ebx + 3]
@@rl_br_end:
    cmp     ecx, r12d
    jge     @@rl_plain_one
    movzx   edx, WORD PTR [rdi + rcx*2]
    cmp     edx, '>'
    je      @@rl_br_hit
    cmp     edx, '/'
    je      @@rl_br_nx
    cmp     edx, ' '
    je      @@rl_br_nx
    jmp     @@rl_plain_one
@@rl_br_nx:
    inc     ecx
    jmp     @@rl_br_end
@@rl_br_hit:
    lea     ebx, [ecx + 1]
    mov     r14d, r13d
    add     r15d, DWORD PTR [rsp + 110h]
    jmp     @@rl_loop

@@rl_chk_lb:
    cmp     eax, '['
    jne     @@rl_plain
    lea     ecx, [ebx + 1]
@@rl_lk_rb:
    cmp     ecx, r12d
    jge     @@rl_plain_one
    cmp     WORD PTR [rdi + rcx*2], ']'
    je      @@rl_lk_got_rb
    inc     ecx
    jmp     @@rl_lk_rb
@@rl_lk_got_rb:
    lea     edx, [ecx + 1]
    cmp     edx, r12d
    jge     @@rl_plain_one
    cmp     WORD PTR [rdi + rdx*2], '('
    jne     @@rl_plain_one
    mov     ebp, ecx
    sub     ebp, ebx
    dec     ebp
    inc     edx
@@rl_lk_rp:
    cmp     edx, r12d
    jge     @@rl_plain_one
    cmp     WORD PTR [rdi + rdx*2], ')'
    je      @@rl_lk_found
    inc     edx
    jmp     @@rl_lk_rp
@@rl_lk_found:
    mov     DWORD PTR [rsp + 70h], edx
    test    ebp, ebp
    jle     @@rl_lk_adv
    mov     rcx, rsi
    mov     rdx, g_Ed.hFontMdLink
    call    SelectObject
    mov     rcx, rsi
    lea     rdx, [rdi + rbx*2 + 2]
    mov     r8d, ebp
    lea     r9, [rsp + 60h]
    call    GetTextExtentPoint32W
    mov     eax, DWORD PTR [rsp + 60h]
    lea     ecx, [r14d + eax]
    cmp     ecx, DWORD PTR [rsp + 108h]
    jle     @@rl_lk_pos_ok
    cmp     r14d, r13d
    je      @@rl_lk_pos_ok
    mov     r14d, r13d
    add     r15d, DWORD PTR [rsp + 110h]
@@rl_lk_pos_ok:
    mov     DWORD PTR [rsp + 68h], eax

    mov     edx, DWORD PTR [rsp + 128h]
    add     edx, ebx
    inc     edx
    mov     rcx, rsi
    mov     r8d, ebp
    mov     r9d, r14d
    mov     DWORD PTR [rsp + 20h], r15d
    mov     eax, r14d
    add     eax, DWORD PTR [rsp + 68h]
    mov     DWORD PTR [rsp + 28h], eax
    mov     eax, r15d
    add     eax, DWORD PTR [rsp + 110h]
    mov     DWORD PTR [rsp + 30h], eax
    mov     rax, g_Ed.hFontMdLink
    mov     QWORD PTR [rsp + 38h], rax
    call    MD_RecordRunAndDrawSel

    mov     edx, 00EB6325h
    cmp     g_Ed.themeId, 1
    jne     @@rl_lk_c_ok
    mov     edx, 00FAA560h
@@rl_lk_c_ok:
    mov     rcx, rsi
    call    SetTextColor
    mov     rcx, rsi
    mov     edx, r14d
    mov     r8d, r15d
    lea     r9, [rdi + rbx*2 + 2]
    mov     DWORD PTR [rsp + 20h], ebp
    call    TextOutW
    add     r14d, DWORD PTR [rsp + 68h]
    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 80h]
    call    SelectObject
@@rl_lk_adv:
    mov     ebx, DWORD PTR [rsp + 70h]
    inc     ebx
    jmp     @@rl_loop

@@rl_plain_one:
    mov     ebp, 1
    jmp     @@rl_draw_plain
@@rl_plain:
    mov     ecx, ebx
    inc     ecx
@@rl_pl_scan:
    cmp     ecx, r12d
    jge     @@rl_pl_got
    movzx   eax, WORD PTR [rdi + rcx*2]
    cmp     eax, '`'
    je      @@rl_pl_got
    cmp     eax, '*'
    je      @@rl_pl_got
    cmp     eax, '['
    je      @@rl_pl_got
    cmp     eax, '<'
    je      @@rl_pl_got
    inc     ecx
    jmp     @@rl_pl_scan
@@rl_pl_got:
    mov     ebp, ecx
    sub     ebp, ebx

@@rl_draw_plain:
@@rl_dp_chunk:
    test    ebp, ebp
    jle     @@rl_loop
    mov     eax, DWORD PTR [rsp + 108h]
    sub     eax, r14d
    cmp     eax, 24
    jge     @@rl_dp_fit
    mov     r14d, r13d
    add     r15d, DWORD PTR [rsp + 110h]
    mov     eax, DWORD PTR [rsp + 108h]
    sub     eax, r14d
@@rl_dp_fit:
    mov     DWORD PTR [rsp + 74h], eax
    mov     ecx, ebp
    cmp     ecx, 80
    jle     @@rl_dp_try
    mov     ecx, 80
@@rl_dp_try:
    mov     DWORD PTR [rsp + 6Ch], ecx
    mov     rcx, rsi
    lea     rdx, [rdi + rbx*2]
    mov     r8d, DWORD PTR [rsp + 6Ch]
    lea     r9, [rsp + 60h]
    call    GetTextExtentPoint32W
    mov     eax, DWORD PTR [rsp + 60h]
    cmp     eax, DWORD PTR [rsp + 74h]
    jle     @@rl_dp_emit
    mov     ecx, DWORD PTR [rsp + 6Ch]
    cmp     ecx, 1
    jle     @@rl_dp_emit
    mov     eax, DWORD PTR [rsp + 6Ch]
    imul    eax, DWORD PTR [rsp + 74h]
    xor     edx, edx
    mov     ecx, DWORD PTR [rsp + 60h]
    test    ecx, ecx
    jle     @@rl_dp_one
    div     ecx
    cmp     eax, DWORD PTR [rsp + 6Ch]
    jl      @@rl_dp_chk1
    mov     eax, DWORD PTR [rsp + 6Ch]
    dec     eax
@@rl_dp_chk1:
    cmp     eax, 1
    jge     @@rl_dp_set
@@rl_dp_one:
    mov     eax, 1
@@rl_dp_set:
    mov     ecx, eax
    jmp     @@rl_dp_try

@@rl_dp_emit:
    mov     DWORD PTR [rsp + 68h], eax

    mov     edx, DWORD PTR [rsp + 128h]
    add     edx, ebx
    mov     rcx, rsi
    mov     r8d, DWORD PTR [rsp + 6Ch]
    mov     r9d, r14d
    mov     DWORD PTR [rsp + 20h], r15d
    mov     eax, r14d
    add     eax, DWORD PTR [rsp + 68h]
    mov     DWORD PTR [rsp + 28h], eax
    mov     eax, r15d
    add     eax, DWORD PTR [rsp + 110h]
    mov     DWORD PTR [rsp + 30h], eax
    mov     rax, QWORD PTR [rsp + 80h]
    mov     QWORD PTR [rsp + 38h], rax
    call    MD_RecordRunAndDrawSel

    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 120h]
    call    SetTextColor
    mov     rcx, rsi
    mov     edx, r14d
    mov     r8d, r15d
    lea     r9, [rdi + rbx*2]
    mov     eax, DWORD PTR [rsp + 6Ch]
    mov     DWORD PTR [rsp + 20h], eax
    call    TextOutW
    mov     eax, DWORD PTR [rsp + 6Ch]
    add     ebx, eax
    sub     ebp, eax
    add     r14d, DWORD PTR [rsp + 68h]
    test    ebp, ebp
    jle     @@rl_loop
    mov     r14d, r13d
    add     r15d, DWORD PTR [rsp + 110h]
    jmp     @@rl_dp_chunk

@@rl_done:
    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 58h]
    call    SelectObject
    mov     eax, r15d
    add     eax, DWORD PTR [rsp + 110h]
    add     rsp, 98h
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
MD_DrawRichLine ENDP

; =============================================================================
; MD_IsTableSepLine(ecx=lineIdx) -> eax=1 if |---|---| separator
; =============================================================================
MD_IsTableSepLine PROC
    cmp     ecx, g_Ed.totalLines
    jge     @@no
    call    MD_GetLine
    cmp     edx, 3
    jl      @@no
    cmp     WORD PTR [rax], '|'
    jne     @@no
    xor     ecx, ecx
    xor     r8d, r8d
@@lp:
    cmp     ecx, edx
    jge     @@chk
    movzx   r9d, WORD PTR [rax + rcx*2]
    cmp     r9d, '-'
    je      @@dash
    cmp     r9d, '|'
    je      @@ok
    cmp     r9d, ':'
    je      @@ok
    cmp     r9d, ' '
    je      @@ok
    cmp     r9d, 9
    je      @@ok
    jmp     @@no
@@dash:
    inc     r8d
@@ok:
    inc     ecx
    jmp     @@lp
@@chk:
    cmp     r8d, 2
    jl      @@no
    mov     eax, 1
    ret
@@no:
    xor     eax, eax
    ret
MD_IsTableSepLine ENDP

; =============================================================================
; MD_CalcMaxScrollY(ecx=clientW, edx=viewH) -> eax=maxScrollY
; =============================================================================
MD_CalcMaxScrollY PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    push    r12
    .pushreg r12
    push    r13
    .pushreg r13
    push    r14
    .pushreg r14
    push    r15
    .pushreg r15
    sub     rsp, 20h                        ; 8 + 56 + 20h = 60h (16B aligned)
    .allocstack 20h
    .endprolog

    mov     eax, g_Ed.totalLines
    cmp     eax, 1
    jle     @@ret_zero

    xor     r10d, r10d
    cmp     ecx, 640
    jl      @@cw_no_toc
    mov     r14d, ecx
    mov     r15d, edx
    call    MD_BuildTocData
    mov     ecx, r14d
    mov     edx, r15d
    test    eax, eax
    jz      @@cw_no_toc
    mov     r10d, g_TocUserWidth
    mov     eax, ecx
    sub     eax, 260
    cmp     r10d, eax
    jle     @@cw_no_toc
    mov     r10d, eax
@@cw_no_toc:
    mov     r12d, ecx
    sub     r12d, r10d
    sub     r12d, 56
    cmp     r12d, 840
    jle     @@cw_chk_min
    mov     r12d, 840
@@cw_chk_min:
    cmp     r12d, 160
    jge     @@cw_ok
    mov     r12d, 160
@@cw_ok:
    mov     r13d, edx
    sub     r13d, 68
    cmp     r13d, 40
    jge     @@bh_ok
    mov     r13d, 40
@@bh_ok:
    xor     r14d, r14d                      ; accH = 0
    mov     ebx, g_Ed.totalLines
    dec     ebx                             ; i = totalLines - 1
    mov     r15d, ebx                       ; bestTop = lastLine

@@rev_lp:
    test    ebx, ebx
    js      @@ret_zero
    mov     ecx, ebx
    call    MD_GetLine                      ; rax=pLineW, edx=lineLen
    mov     rsi, rax
    mov     edi, edx                        ; lineLen

    test    edi, edi
    jnz     @@not_emp
    mov     eax, 12
    jmp     @@add_h
@@not_emp:
    mov     rcx, rsi
    mov     edx, edi
    call    MD_IsFenceLine
    test    eax, eax
    js      @@not_fc
    mov     eax, 28
    jmp     @@add_h
@@not_fc:
    cmp     WORD PTR [rsi], '#'
    jne     @@not_hd
    mov     eax, 44
    jmp     @@add_h
@@not_hd:
    cmp     WORD PTR [rsi], '|'
    jne     @@est_para
    mov     ecx, ebx
    call    MD_IsTableSepLine
    test    eax, eax
    jnz     @@zero_h
    xor     ecx, ecx
    xor     r8d, r8d                        ; estPx
@@tb_px:
    cmp     ecx, edi
    jge     @@tb_px_d
    movzx   eax, WORD PTR [rsi + rcx*2]
    cmp     eax, 128
    jae     @@tb_w
    add     r8d, 9
    jmp     @@tb_nx
@@tb_w:
    add     r8d, 16
@@tb_nx:
    inc     ecx
    jmp     @@tb_px
@@tb_px_d:
    mov     eax, r8d
    add     eax, r12d
    dec     eax
    xor     edx, edx
    div     r12d
    test    eax, eax
    jnz     @@tb_l_ok
    mov     eax, 1
@@tb_l_ok:
    imul    eax, 24
    add     eax, 12
    cmp     eax, 34
    jge     @@add_h
    mov     eax, 34
    jmp     @@add_h
@@zero_h:
    xor     eax, eax
    jmp     @@add_h

@@est_para:
    xor     ecx, ecx
    xor     r8d, r8d
@@p_px:
    cmp     ecx, edi
    jge     @@p_px_d
    movzx   eax, WORD PTR [rsi + rcx*2]
    cmp     eax, '`'
    je      @@p_bt
    cmp     eax, 128
    jae     @@p_w
    add     r8d, 9
    jmp     @@p_nx
@@p_bt:
    add     r8d, 6
    jmp     @@p_nx
@@p_w:
    add     r8d, 16
@@p_nx:
    inc     ecx
    jmp     @@p_px
@@p_px_d:
    mov     eax, r8d
    add     eax, r12d
    dec     eax
    xor     edx, edx
    div     r12d
    test    eax, eax
    jnz     @@p_l_ok
    mov     eax, 1
@@p_l_ok:
    imul    eax, 24
    cmp     WORD PTR [rsi], '>'
    jne     @@add_h
    add     eax, 4

@@add_h:
    add     r14d, eax
    cmp     r14d, r13d
    jg      @@done_ret
    mov     r15d, ebx
    dec     ebx
    jmp     @@rev_lp

@@done_ret:
    mov     eax, r15d
    jmp     @@exit
@@ret_zero:
    xor     eax, eax
@@exit:
    add     rsp, 20h
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbx
    ret
MD_CalcMaxScrollY ENDP

; =============================================================================
; =============================================================================
MD_DrawTableRow PROC FRAME
    push    rbx
    .pushreg rbx
    push    rbp
    .pushreg rbp
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    push    r12
    .pushreg r12
    push    r13
    .pushreg r13
    push    r14
    .pushreg r14
    push    r15
    .pushreg r15
    sub     rsp, 0E8h                       ; 8 + 64 + E8h = 0x130 (16B aligned)
    .allocstack 0E8h
    .endprolog

    ; [150h]=curY, [158h]=rightX, [160h]=isHeader, [168h]=bgClr, [170h]=borderClr, [178h]=txtClr, [180h]=lineDocOff
    ; [50h..6Fh] cellStart[8], [70h..8Fh] cellLen[8]
    ; [90h]=colW, [94h]=cellLeft, [98h]=estRowH, [9Ch]=maxEndY, [0A0h]=curFont, [0A8h]=oldFont, [0B0h..B7h]=SIZE

    mov     rsi, rcx
    mov     rdi, rdx
    mov     r12d, r8d
    mov     r13d, r9d
    mov     r14d, DWORD PTR [rsp + 150h]    ; curY
    mov     r15d, DWORD PTR [rsp + 158h]    ; rightX

    xor     ebp, ebp
    xor     ebx, ebx
    cmp     r12d, 0
    jle     @@tb_done_min
    cmp     WORD PTR [rdi], '|'
    jne     @@tb_col_lp
    inc     ebx
@@tb_col_lp:
    cmp     ebx, r12d
    jge     @@tb_parsed
    cmp     ebp, 8
    jge     @@tb_parsed
    mov     ecx, ebx
@@tb_find_bar:
    cmp     ebx, r12d
    jge     @@tb_got_seg
    cmp     WORD PTR [rdi + rbx*2], '|'
    je      @@tb_got_seg
    inc     ebx
    jmp     @@tb_find_bar
@@tb_got_seg:
    mov     edx, ebx
    cmp     ebx, r12d
    jl      @@tb_trim
    cmp     ecx, edx
    je      @@tb_parsed
@@tb_trim:
@@tb_tl:
    cmp     ecx, edx
    jge     @@tb_tr
    cmp     WORD PTR [rdi + rcx*2], ' '
    jne     @@tb_tr
    inc     ecx
    jmp     @@tb_tl
@@tb_tr:
    cmp     edx, ecx
    jle     @@tb_store
    cmp     WORD PTR [rdi + rdx*2 - 2], ' '
    jne     @@tb_store
    dec     edx
    jmp     @@tb_tr
@@tb_store:
    sub     edx, ecx
    mov     DWORD PTR [rsp + 50h + rbp*4], ecx
    mov     DWORD PTR [rsp + 70h + rbp*4], edx
    inc     ebp
    cmp     ebx, r12d
    jge     @@tb_parsed
    inc     ebx
    jmp     @@tb_col_lp

@@tb_parsed:
    test    ebp, ebp
    jz      @@tb_done_min

    mov     eax, r15d
    sub     eax, r13d
    xor     edx, edx
    div     ebp
    mov     DWORD PTR [rsp + 90h], eax      ; colW

    mov     rdx, g_Ed.hFontMdBody
    cmp     DWORD PTR [rsp + 160h], 0
    je      @@tb_f_ok
    mov     rdx, g_Ed.hFontMdBold
@@tb_f_ok:
    mov     QWORD PTR [rsp + 0A0h], rdx     ; curFont
    mov     rcx, rsi
    call    SelectObject
    mov     QWORD PTR [rsp + 0A8h], rax     ; oldFont

    mov     DWORD PTR [rsp + 98h], 34       ; estRowH >= 34
    mov     r11d, DWORD PTR [rsp + 90h]
    sub     r11d, 20                        ; innerW
    cmp     r11d, 32
    jge     @@tb_iw_ok
    mov     r11d, 32
@@tb_iw_ok:
    mov     DWORD PTR [rsp + 0B8h], r11d    ; save innerW
    xor     ebx, ebx
@@tb_est_lp:
    cmp     ebx, ebp
    jge     @@tb_est_done
    mov     r8d, DWORD PTR [rsp + 70h + rbx*4]
    test    r8d, r8d
    jle     @@tb_est_nx
    mov     eax, DWORD PTR [rsp + 50h + rbx*4]
    lea     rdx, [rdi + rax*2]
    mov     rcx, rsi
    lea     r9, [rsp + 0B0h]
    call    GetTextExtentPoint32W
    mov     eax, DWORD PTR [rsp + 0B0h]     ; exact measured cellTextW
    mov     ecx, DWORD PTR [rsp + 0B8h]     ; innerW
    ; Add +1 line for each <br> inside this cell, and only wrap if textW > innerW
    add     eax, ecx
    dec     eax
    xor     edx, edx
    div     ecx                             ; base estLines
    ; Count '<' (approx <br> count) in cell
    mov     r9d, DWORD PTR [rsp + 50h + rbx*4]
    mov     r10d, DWORD PTR [rsp + 70h + rbx*4]
    xor     r11d, r11d
@@tb_cnt_br:
    cmp     r11d, r10d
    jge     @@tb_br_d
    lea     ecx, [r9d + r11d]
    cmp     WORD PTR [rdi + rcx*2], '<'
    jne     @@tb_br_nx
    inc     eax
@@tb_br_nx:
    inc     r11d
    jmp     @@tb_cnt_br
@@tb_br_d:
    cmp     eax, 1
    jle     @@tb_est_nx
    imul    eax, 22
    add     eax, 16
    cmp     eax, DWORD PTR [rsp + 98h]
    jle     @@tb_est_nx
    mov     DWORD PTR [rsp + 98h], eax
@@tb_est_nx:
    inc     ebx
    jmp     @@tb_est_lp

@@tb_est_done:
    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 0A8h]
    call    SelectObject

    mov     rcx, rsi
    mov     edx, r13d
    mov     r8d, r14d
    mov     r9d, r15d
    mov     eax, r14d
    add     eax, DWORD PTR [rsp + 98h]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 168h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor

    mov     eax, r14d
    add     eax, DWORD PTR [rsp + 98h]
    mov     DWORD PTR [rsp + 9Ch], eax      ; maxEndY = curY + estRowH
    xor     ebx, ebx
@@tb_drw_lp:
    cmp     ebx, ebp
    jge     @@tb_borders
    mov     r8d, DWORD PTR [rsp + 70h + rbx*4]
    test    r8d, r8d
    jle     @@tb_nx_col

    mov     eax, ebx
    imul    eax, DWORD PTR [rsp + 90h]
    add     eax, r13d
    mov     DWORD PTR [rsp + 94h], eax      ; cellLeft

    mov     ecx, DWORD PTR [rsp + 180h]     ; lineDocOff
    add     ecx, DWORD PTR [rsp + 50h + rbx*4]
    mov     DWORD PTR [rsp + 48h], ecx      ; baseDocOff
    mov     edx, DWORD PTR [rsp + 50h + rbx*4]
    lea     rdx, [rdi + rdx*2]              ; pCellTextW
    mov     rcx, rsi                        ; hdc
    lea     r9d, [eax + 10]                 ; leftX = cellLeft + 10
    lea     r10d, [r14d + 7]                ; startY = curY + 7
    mov     DWORD PTR [rsp + 20h], r10d
    add     eax, DWORD PTR [rsp + 90h]
    sub     eax, 10                         ; rightX = cellLeft + colW - 10
    mov     DWORD PTR [rsp + 28h], eax
    mov     DWORD PTR [rsp + 30h], 22       ; cell rowH = 22
    mov     rax, QWORD PTR [rsp + 0A0h]
    mov     QWORD PTR [rsp + 38h], rax      ; baseFont
    mov     eax, DWORD PTR [rsp + 178h]
    mov     DWORD PTR [rsp + 40h], eax      ; baseColor
    call    MD_DrawRichLine                 ; eax = endY
    add     eax, 5
    cmp     eax, DWORD PTR [rsp + 9Ch]
    jle     @@tb_nx_col
    mov     DWORD PTR [rsp + 9Ch], eax

@@tb_nx_col:
    inc     ebx
    jmp     @@tb_drw_lp

@@tb_borders:
    cmp     DWORD PTR [rsp + 160h], 0
    je      @@tb_bot_line
    mov     rcx, rsi
    mov     edx, r13d
    mov     r8d, r14d
    mov     r9d, r15d
    lea     eax, [r14d + 1]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 170h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor

@@tb_bot_line:
    mov     eax, DWORD PTR [rsp + 9Ch]      ; finalBottomY
    mov     r8d, eax
    dec     r8d
    cmp     DWORD PTR [rsp + 160h], 0
    je      @@tb_bl_go
    dec     r8d
@@tb_bl_go:
    mov     rcx, rsi
    mov     edx, r13d
    mov     r9d, r15d
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 170h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor

    xor     ebx, ebx
@@tb_vbar_lp:
    cmp     ebx, ebp
    jge     @@tb_right_bar
    mov     eax, ebx
    imul    eax, DWORD PTR [rsp + 90h]
    add     eax, r13d
    mov     rcx, rsi
    mov     edx, eax
    mov     r8d, r14d
    lea     r9d, [eax + 1]
    mov     eax, DWORD PTR [rsp + 9Ch]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 170h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor
    inc     ebx
    jmp     @@tb_vbar_lp

@@tb_right_bar:
    mov     rcx, rsi
    lea     edx, [r15d - 1]
    mov     r8d, r14d
    mov     r9d, r15d
    mov     eax, DWORD PTR [rsp + 9Ch]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 170h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor

    mov     eax, DWORD PTR [rsp + 9Ch]
    jmp     @@tb_exit

@@tb_done_min:
    lea     eax, [r14d + 34]
@@tb_exit:
    add     rsp, 0E8h
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
MD_DrawTableRow ENDP

; =============================================================================
; MD_PaintPreview(rcx=hdc, edx=clientW, r8d=viewH)
; =============================================================================
MD_PaintPreview PROC FRAME
    push    rbx
    .pushreg rbx
    push    rbp
    .pushreg rbp
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    push    r12
    .pushreg r12
    push    r13
    .pushreg r13
    push    r14
    .pushreg r14
    push    r15
    .pushreg r15
    sub     rsp, 0C8h                       ; 8 + 64 + C8h = 0x110 (16B aligned)
    .allocstack 0C8h
    .endprolog

    mov     rsi, rcx
    mov     DWORD PTR [rsp + 0ACh], edx      ; clientW
    mov     DWORD PTR [rsp + 0B0h], r8d      ; viewH

    call    MD_EnsureFonts
    mov     g_CopyBtnCount, 0
    mov     g_CodeBoxCount, 0
    mov     g_HitRunCount, 0
    mov     g_TableRowParity, 0

    mov     DWORD PTR [rsp + 60h], 0
    mov     DWORD PTR [rsp + 64h], 0
    mov     eax, DWORD PTR [rsp + 0ACh]
    mov     DWORD PTR [rsp + 68h], eax
    mov     eax, DWORD PTR [rsp + 0B0h]
    mov     DWORD PTR [rsp + 6Ch], eax
    mov     rcx, rsi
    lea     rdx, [rsp + 60h]
    mov     r8, g_Ed.hBrushBg
    call    FillRect

    mov     rcx, rsi
    mov     edx, TRANSPARENT
    call    SetBkMode

    mov     g_TocVisible, 0
    mov     g_TocWidth, 0
    mov     g_TocCount, 0
    xor     r10d, r10d
    cmp     DWORD PTR [rsp + 0ACh], 640
    jl      @@no_toc_area
    call    MD_BuildTocData
    test    eax, eax
    jz      @@no_toc_area
    mov     g_TocVisible, 1
    mov     r10d, g_TocUserWidth
    mov     eax, DWORD PTR [rsp + 0ACh]
    sub     eax, 260
    cmp     r10d, eax
    jle     @@tw_ok
    mov     r10d, eax
@@tw_ok:
    cmp     r10d, 140
    jge     @@tw_ok2
    mov     r10d, 140
@@tw_ok2:
    mov     g_TocWidth, r10d
@@no_toc_area:
    mov     eax, DWORD PTR [rsp + 0ACh]
    sub     eax, r10d
    sub     eax, 56
    cmp     eax, 840
    jle     @@cw_narrow
    mov     r12d, DWORD PTR [rsp + 0ACh]
    sub     r12d, r10d
    sub     r12d, 840
    shr     r12d, 1
    add     r12d, r10d
    lea     r13d, [r12d + 840]
    jmp     @@cw_ok
@@cw_narrow:
    lea     r12d, [r10d + 24]
    mov     r13d, DWORD PTR [rsp + 0ACh]
    sub     r13d, 24
    cmp     r13d, 120
    jge     @@cw_ok
    mov     r13d, 120
@@cw_ok:

    cmp     g_Ed.themeId, 1
    je      @@th_dark
    cmp     g_Ed.themeId, 2
    je      @@th_warm
    mov     DWORD PTR [rsp + 70h], 003B291Eh
    mov     DWORD PTR [rsp + 74h], 002A170Fh
    mov     DWORD PTR [rsp + 78h], 00EB6325h
    mov     DWORD PTR [rsp + 7Ch], 00FEF6EFh
    mov     DWORD PTR [rsp + 80h], 00FCFAF8h
    mov     DWORD PTR [rsp + 84h], 00EAE2D8h
    mov     DWORD PTR [rsp + 90h], 00F0E8E2h
    mov     DWORD PTR [rsp + 94h], 00FCFAF8h
    mov     DWORD PTR [rsp + 98h], 00FFFFFFh
    jmp     @@th_ok
@@th_dark:
    mov     DWORD PTR [rsp + 70h], 00F0E8E2h
    mov     DWORD PTR [rsp + 74h], 00FCFAF8h
    mov     DWORD PTR [rsp + 78h], 00F8BD38h
    mov     DWORD PTR [rsp + 7Ch], 005F3A1Eh
    mov     DWORD PTR [rsp + 80h], 00262626h
    mov     DWORD PTR [rsp + 84h], 004F453Bh
    mov     DWORD PTR [rsp + 90h], 00333333h
    mov     DWORD PTR [rsp + 94h], 002B2723h
    mov     DWORD PTR [rsp + 98h], 001E1E1Eh
    jmp     @@th_ok
@@th_warm:
    mov     DWORD PTR [rsp + 70h], 0026313Bh
    mov     DWORD PTR [rsp + 74h], 0010181Fh
    mov     DWORD PTR [rsp + 78h], 000953B4h
    mov     DWORD PTR [rsp + 7Ch], 00C8DFE8h
    mov     DWORD PTR [rsp + 80h], 00D8EBF2h
    mov     DWORD PTR [rsp + 84h], 00B8CECEh
    mov     DWORD PTR [rsp + 90h], 00C4D8E4h
    mov     DWORD PTR [rsp + 94h], 00DFECF4h
    mov     DWORD PTR [rsp + 98h], 00ECF6FAh
@@th_ok:

    cmp     g_TocVisible, 0
    je      @@toc_done

    mov     rcx, rsi
    xor     edx, edx
    xor     r8d, r8d
    mov     r9d, g_TocWidth
    mov     eax, DWORD PTR [rsp + 0B0h]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 80h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor

    mov     r9d, g_TocWidth
    mov     edx, r9d
    dec     edx
    mov     ecx, DWORD PTR [rsp + 84h]
    cmp     g_TocResizing, 0
    je      @@toc_sp_drw
    dec     edx
    mov     ecx, DWORD PTR [rsp + 78h]
@@toc_sp_drw:
    mov     DWORD PTR [rsp + 28h], ecx
    mov     eax, DWORD PTR [rsp + 0B0h]
    mov     DWORD PTR [rsp + 20h], eax
    mov     rcx, rsi
    xor     r8d, r8d
    call    MD_FillRectColor

    mov     rcx, rsi
    mov     rdx, g_Ed.hFontMdBold
    call    SelectObject
    mov     QWORD PTR [rsp + 58h], rax
    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 74h]
    call    SetTextColor
    mov     DWORD PTR [rsp + 60h], 14
    mov     DWORD PTR [rsp + 64h], 12
    mov     eax, g_TocWidth
    sub     eax, 10
    mov     DWORD PTR [rsp + 68h], eax
    mov     DWORD PTR [rsp + 6Ch], 36
    mov     eax, g_TocWidth
    sub     eax, 58                         ; leave room for [+] [-] buttons
    mov     DWORD PTR [rsp + 68h], eax
    mov     ecx, STR_MD_TOC
    call    UI_GetStr
    mov     rcx, rsi
    mov     rdx, rax
    mov     r8d, -1
    lea     r9, [rsp + 60h]
    mov     DWORD PTR [rsp + 20h], DT_LEFT OR DT_VCENTER OR DT_SINGLELINE OR DT_END_ELLIPSIS
    call    DrawTextW

    ; Draw [+] (Expand All) and [-] (Collapse All) compact buttons in TOC header
    mov     rcx, rsi
    mov     rdx, g_Ed.hFontUI
    call    SelectObject

    ; [⊞] Expand All button with subtle 1px border: [g_TocWidth - 54 .. g_TocWidth - 32, 13 .. 35]
    mov     rcx, rsi
    mov     rdx, g_Ed.hFontMdBody
    call    SelectObject

    mov     eax, g_TocWidth
    sub     eax, 54
    mov     DWORD PTR [rsp + 60h], eax
    mov     DWORD PTR [rsp + 64h], 13
    add     eax, 22
    mov     DWORD PTR [rsp + 68h], eax
    mov     DWORD PTR [rsp + 6Ch], 35
    ; Outer 1px border
    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 60h]
    mov     r8d, 13
    mov     r9d, DWORD PTR [rsp + 68h]
    mov     DWORD PTR [rsp + 20h], 35
    mov     eax, DWORD PTR [rsp + 84h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor
    ; Inner fill
    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 60h]
    inc     edx
    mov     r8d, 14
    mov     r9d, DWORD PTR [rsp + 68h]
    dec     r9d
    mov     DWORD PTR [rsp + 20h], 34
    mov     eax, DWORD PTR [rsp + 98h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor
    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 70h]
    call    SetTextColor
    mov     rcx, rsi
    lea     rdx, szMdPlus
    mov     r8d, 1
    lea     r9, [rsp + 60h]
    mov     DWORD PTR [rsp + 20h], DT_CENTER OR DT_VCENTER OR DT_SINGLELINE
    call    DrawTextW

    ; [⊟] Collapse All button with subtle 1px border: [g_TocWidth - 29 .. g_TocWidth - 7, 13 .. 35]
    mov     eax, g_TocWidth
    sub     eax, 29
    mov     DWORD PTR [rsp + 60h], eax
    mov     DWORD PTR [rsp + 64h], 13
    add     eax, 22
    mov     DWORD PTR [rsp + 68h], eax
    mov     DWORD PTR [rsp + 6Ch], 35
    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 60h]
    mov     r8d, 13
    mov     r9d, DWORD PTR [rsp + 68h]
    mov     DWORD PTR [rsp + 20h], 35
    mov     eax, DWORD PTR [rsp + 84h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor
    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 60h]
    inc     edx
    mov     r8d, 14
    mov     r9d, DWORD PTR [rsp + 68h]
    dec     r9d
    mov     DWORD PTR [rsp + 20h], 34
    mov     eax, DWORD PTR [rsp + 98h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor
    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 70h]
    call    SetTextColor
    mov     rcx, rsi
    lea     rdx, szMdMinus
    mov     r8d, 1
    lea     r9, [rsp + 60h]
    mov     DWORD PTR [rsp + 20h], DT_CENTER OR DT_VCENTER OR DT_SINGLELINE
    call    DrawTextW

    mov     DWORD PTR [rsp + 9Ch], -1
    mov     eax, g_TocSelectedLine
    test    eax, eax
    js      @@toc_find_act
    mov     ecx, eax
    sub     ecx, g_Ed.scrollY
    cmp     ecx, -3
    jl      @@toc_find_act
    cmp     ecx, 40
    jg      @@toc_find_act
    mov     DWORD PTR [rsp + 9Ch], eax
    jmp     @@toc_draw_all
@@toc_find_act:
    xor     ebx, ebx
    xor     ebp, ebp
@@tfa_lp:
    cmp     ebx, g_Ed.totalLines
    jge     @@toc_draw_all
    mov     ecx, g_Ed.scrollY
    add     ecx, 2
    cmp     ebx, ecx
    jg      @@toc_draw_all
    mov     ecx, ebx
    call    MD_GetLine
    mov     rcx, rax
    call    MD_IsFenceLine
    test    eax, eax
    js      @@tfa_h
    xor     ebp, 1
    jmp     @@tfa_nx
@@tfa_h:
    test    ebp, ebp
    jnz     @@tfa_nx
    mov     ecx, ebx
    call    MD_GetLine
    cmp     edx, 2
    jl      @@tfa_nx
    cmp     WORD PTR [rax], '#'
    jne     @@tfa_nx
    mov     DWORD PTR [rsp + 9Ch], ebx
@@tfa_nx:
    inc     ebx
    jmp     @@tfa_lp

@@toc_draw_all:
    mov     eax, DWORD PTR [rsp + 0B0h]
    sub     eax, 48
    jns     @@tvi_ok
    xor     eax, eax
@@tvi_ok:
    xor     edx, edx
    mov     ecx, 26
    div     ecx
    test    eax, eax
    jnz     @@tvi_set
    mov     eax, 1
@@tvi_set:
    mov     g_TocVisItems, eax
    mov     eax, g_VisTocCount
    mov     DWORD PTR [rsp + 0B4h], eax
    ; Clamp g_TocScrollY if collapsing shrank visible TOC list
    mov     ecx, eax
    sub     ecx, g_TocVisItems
    jns     @@ts_cl
    xor     ecx, ecx
@@ts_cl:
    cmp     g_TocScrollY, ecx
    jle     @@ts_ok
    mov     g_TocScrollY, ecx
@@ts_ok:

    mov     ebp, g_TocScrollY               ; visIdx
    mov     r15d, 44                        ; tocY
    xor     r14d, r14d                      ; drawnCount
@@toc_scan:
    cmp     ebp, g_VisTocCount
    jge     @@toc_end_scan
    cmp     r14d, 128
    jge     @@toc_end_scan
    lea     eax, [r15d + 26]
    cmp     eax, DWORD PTR [rsp + 0B0h]
    jg      @@toc_end_scan

    mov     eax, ebp
    shl     eax, 4
    lea     r10, g_VisToc
    mov     ebx, DWORD PTR [r10 + rax + MD_TOC_ITEM.lineIdx]
    mov     ecx, DWORD PTR [r10 + rax + MD_TOC_ITEM.level]
    mov     DWORD PTR [rsp + 88h], ecx      ; level 1..3
    mov     edx, DWORD PTR [r10 + rax + MD_TOC_ITEM.hasChild]
    mov     DWORD PTR [rsp + 0A4h], edx     ; hasChild
    mov     edx, DWORD PTR [r10 + rax + MD_TOC_ITEM.collapsed]
    mov     DWORD PTR [rsp + 0A8h], edx     ; collapsed

    ; Get heading text after "### "
    mov     ecx, ebx
    call    MD_GetLine                      ; rax=pLineW, edx=lineLen
    mov     ecx, DWORD PTR [rsp + 88h]
    inc     ecx
    sub     edx, ecx
    mov     DWORD PTR [rsp + 8Ch], edx      ; textLen
    lea     rdi, [rax + rcx*2]              ; title ptr

    ; Record hit-test metadata for item r14d
    lea     r10, g_TocLines
    mov     DWORD PTR [r10 + r14*4], ebx
    lea     r10, g_TocTopY
    mov     DWORD PTR [r10 + r14*4], r15d
    lea     r10, g_TocHasCh
    mov     eax, DWORD PTR [rsp + 0A4h]
    mov     DWORD PTR [r10 + r14*4], eax
    mov     eax, DWORD PTR [rsp + 88h]
    dec     eax
    imul    eax, 12
    add     eax, 22                         ; chevron right edge = 22 + (lvl-1)*12
    lea     r10, g_TocChevX
    mov     DWORD PTR [r10 + r14*4], eax
    inc     r14d

    ; Active highlight
    cmp     ebx, DWORD PTR [rsp + 9Ch]
    jne     @@toc_norm_item
    mov     rcx, rsi
    mov     edx, 6
    mov     r8d, r15d
    mov     r9d, g_TocWidth
    sub     r9d, 8
    lea     eax, [r15d + 24]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 7Ch]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor

    mov     rcx, rsi
    mov     edx, 6
    lea     r8d, [r15d + 2]
    mov     r9d, 9
    lea     eax, [r15d + 22]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 78h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor

    mov     rcx, rsi
    mov     rdx, g_Ed.hFontMdBold
    call    SelectObject
    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 78h]
    call    SetTextColor
    jmp     @@toc_emit_txt

@@toc_norm_item:
    mov     rcx, rsi
    mov     rdx, g_Ed.hFontUI
    call    SelectObject
    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 70h]
    call    SetTextColor

@@toc_emit_txt:
    ; Draw fold chevron (▾ / ▸) if hasChild != 0
    cmp     DWORD PTR [rsp + 0A4h], 0
    je      @@toc_drw_lbl
    mov     eax, DWORD PTR [rsp + 88h]
    dec     eax
    imul    eax, 12
    add     eax, 10
    mov     DWORD PTR [rsp + 60h], eax
    mov     DWORD PTR [rsp + 64h], r15d
    add     eax, 14
    mov     DWORD PTR [rsp + 68h], eax
    lea     eax, [r15d + 24]
    mov     DWORD PTR [rsp + 6Ch], eax
    lea     rdx, szMdChevOpen
    cmp     DWORD PTR [rsp + 0A8h], 0
    je      @@toc_ch_go
    lea     rdx, szMdChevClosed
@@toc_ch_go:
    mov     rcx, rsi
    mov     r8d, 1
    lea     r9, [rsp + 60h]
    mov     DWORD PTR [rsp + 20h], DT_CENTER OR DT_VCENTER OR DT_SINGLELINE
    call    DrawTextW

@@toc_drw_lbl:
    mov     eax, DWORD PTR [rsp + 88h]
    dec     eax
    imul    eax, 12
    add     eax, 24                         ; text left offset leaving room for chevron
    mov     DWORD PTR [rsp + 60h], eax
    mov     DWORD PTR [rsp + 64h], r15d
    mov     eax, g_TocWidth
    sub     eax, 18
    mov     DWORD PTR [rsp + 68h], eax
    lea     eax, [r15d + 24]
    mov     DWORD PTR [rsp + 6Ch], eax
    mov     rcx, rsi
    mov     rdx, rdi
    mov     r8d, DWORD PTR [rsp + 8Ch]
    lea     r9, [rsp + 60h]
    mov     DWORD PTR [rsp + 20h], DT_LEFT OR DT_VCENTER OR DT_SINGLELINE OR DT_END_ELLIPSIS
    call    DrawTextW
    add     r15d, 26
    inc     ebp
    jmp     @@toc_scan

@@toc_end_scan:
    mov     g_TocCount, r14d
    mov     eax, DWORD PTR [rsp + 0B4h]
    mov     g_TocTotalItems, eax
    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 58h]
    call    SelectObject
    mov     eax, g_TocTotalItems
    cmp     eax, g_TocVisItems
    jle     @@toc_done
    mov     ecx, DWORD PTR [rsp + 0B0h]
    sub     ecx, 48                         ; trackH
    cmp     ecx, 40
    jl      @@toc_done
    ; thumbH = max(24, trackH * vis / total)
    mov     eax, ecx
    imul    eax, g_TocVisItems
    xor     edx, edx
    div     g_TocTotalItems
    cmp     eax, 24
    jge     @@tt_h_ok
    mov     eax, 24
@@tt_h_ok:
    mov     r10d, eax                       ; thumbH
    ; thumbY = 44 + (trackH - thumbH) * g_TocScrollY / (total - vis)
    mov     eax, ecx
    sub     eax, r10d
    imul    eax, g_TocScrollY
    mov     r11d, g_TocTotalItems
    sub     r11d, g_TocVisItems
    xor     edx, edx
    div     r11d
    add     eax, 44                         ; thumbTop
    mov     DWORD PTR [rsp + 0A8h], eax     ; save thumbTop
    mov     DWORD PTR [rsp + 0A4h], r10d    ; save thumbH
    mov     eax, DWORD PTR [rsp + 0B0h]
    mov     g_TocViewH, eax
    ; Subtle track [g_TocWidth-13 .. g_TocWidth-5]
    mov     rcx, rsi
    mov     edx, g_TocWidth
    sub     edx, 13
    mov     r8d, 44
    mov     r9d, g_TocWidth
    sub     r9d, 5
    mov     eax, DWORD PTR [rsp + 0B0h]
    sub     eax, 4
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 90h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor
    ; Clickable/draggable thumb [g_TocWidth-12 .. g_TocWidth-6]
    mov     rcx, rsi
    mov     edx, g_TocWidth
    sub     edx, 12
    mov     r8d, DWORD PTR [rsp + 0A8h]
    mov     r9d, g_TocWidth
    sub     r9d, 6
    mov     eax, r8d
    add     eax, DWORD PTR [rsp + 0A4h]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, 00B8A394h
    cmp     g_Ed.themeId, 1
    jne     @@tsb_c_ok
    mov     eax, 00695547h
@@tsb_c_ok:
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor
@@toc_done:

    xor     ebp, ebp
    mov     ebx, g_Ed.scrollY
    cmp     ebx, g_Ed.totalLines
    jl      @@sy_ok
    mov     ebx, g_Ed.totalLines
    dec     ebx
    jns     @@sy_ok
    xor     ebx, ebx
@@sy_ok:
    xor     r14d, r14d
    mov     r15d, ebx
    cmp     r15d, 4000
    jle     @@pre_lp
    mov     r14d, r15d
    sub     r14d, 4000
@@pre_lp:
    cmp     r14d, r15d
    jge     @@pre_done
    mov     ecx, r14d
    call    MD_GetLine
    mov     rcx, rax
    call    MD_IsFenceLine
    test    eax, eax
    js      @@pre_nx
    xor     ebp, 1
@@pre_nx:
    inc     r14d
    jmp     @@pre_lp
@@pre_done:

    mov     r15d, 18
@@ln_lp:
    cmp     ebx, g_Ed.totalLines
    jge     @@draw_doc_end
    cmp     r15d, DWORD PTR [rsp + 0B0h]
    jge     @@done

    mov     ecx, ebx
    call    MD_GetLine                      ; rax=pLineW, edx=lineLen, r10d=docStartOff
    mov     rdi, rax
    mov     r14d, edx
    mov     DWORD PTR [rsp + 0A0h], r10d    ; lineDocOff

    test    r14d, r14d
    jnz     @@not_emp_ln
    test    ebp, ebp
    jnz     @@in_code_chk
    jmp     @@empty_ln
@@not_emp_ln:
    cmp     WORD PTR [rdi], '|'
    je      @@chk_fence
    mov     g_TableRowParity, 0
    jmp     @@chk_fence

@@empty_ln:
    mov     g_TableRowParity, 0
    add     r15d, 12
    jmp     @@next_ln

@@chk_fence:
    mov     rcx, rdi
    mov     edx, r14d
    call    MD_IsFenceLine                  ; eax = fenceStartOff or -1
    test    eax, eax
    js      @@in_code_chk
    mov     DWORD PTR [rsp + 0A8h], eax     ; fenceOff
    xor     ebp, 1
    test    ebp, ebp
    jz      @@fence_close

    add     r15d, 4
    mov     rcx, rsi
    mov     edx, r12d
    mov     r8d, r15d
    mov     r9d, r13d
    lea     eax, [r15d + 28]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 90h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor

    mov     rcx, rsi
    mov     rdx, g_Ed.hFontUI
    call    SelectObject
    mov     QWORD PTR [rsp + 58h], rax
    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 70h]
    call    SetTextColor

    mov     ecx, DWORD PTR [rsp + 0A8h]
    add     ecx, 3
    lea     rdx, szMdCodeDef
    mov     r8d, -1
    cmp     ecx, r14d
    jge     @@fc_lang_drw
    lea     rdx, [rdi + rcx*2]
    mov     r8d, r14d
    sub     r8d, ecx
@@fc_lang_drw:
    lea     eax, [r12d + 12]
    mov     DWORD PTR [rsp + 60h], eax
    mov     DWORD PTR [rsp + 64h], r15d
    lea     eax, [r13d - 80]
    mov     DWORD PTR [rsp + 68h], eax
    lea     eax, [r15d + 28]
    mov     DWORD PTR [rsp + 6Ch], eax
    mov     rcx, rsi
    lea     r9, [rsp + 60h]
    mov     DWORD PTR [rsp + 20h], DT_LEFT OR DT_VCENTER OR DT_SINGLELINE
    call    DrawTextW

    lea     eax, [r13d - 130]
    mov     DWORD PTR [rsp + 60h], eax
    lea     eax, [r15d + 4]
    mov     DWORD PTR [rsp + 64h], eax
    lea     eax, [r13d - 72]
    mov     DWORD PTR [rsp + 68h], eax
    lea     eax, [r15d + 24]
    mov     DWORD PTR [rsp + 6Ch], eax

    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 60h]
    mov     r8d, DWORD PTR [rsp + 64h]
    mov     r9d, DWORD PTR [rsp + 68h]
    mov     eax, DWORD PTR [rsp + 6Ch]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 7Ch]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor

    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 78h]
    call    SetTextColor
    mov     ecx, STR_MD_SAVE
    cmp     ebx, g_LastSavedLine
    jne     @@fc_sv_txt
    mov     ecx, STR_MD_SAVED
@@fc_sv_txt:
    call    UI_GetStr
    mov     rdx, rax
    mov     rcx, rsi
    mov     r8d, -1
    lea     r9, [rsp + 60h]
    mov     DWORD PTR [rsp + 20h], DT_CENTER OR DT_VCENTER OR DT_SINGLELINE
    call    DrawTextW

    lea     eax, [r13d - 66]
    mov     DWORD PTR [rsp + 60h], eax
    lea     eax, [r15d + 4]
    mov     DWORD PTR [rsp + 64h], eax
    lea     eax, [r13d - 8]
    mov     DWORD PTR [rsp + 68h], eax
    lea     eax, [r15d + 24]
    mov     DWORD PTR [rsp + 6Ch], eax

    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 60h]
    mov     r8d, DWORD PTR [rsp + 64h]
    mov     r9d, DWORD PTR [rsp + 68h]
    mov     eax, DWORD PTR [rsp + 6Ch]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 7Ch]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor

    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 78h]
    call    SetTextColor
    mov     ecx, STR_MD_COPY
    cmp     ebx, g_LastCopiedLine
    jne     @@fc_btn_txt
    mov     ecx, STR_MD_COPIED
@@fc_btn_txt:
    call    UI_GetStr
    mov     rdx, rax
    mov     rcx, rsi
    mov     r8d, -1
    lea     r9, [rsp + 60h]
    mov     DWORD PTR [rsp + 20h], DT_CENTER OR DT_VCENTER OR DT_SINGLELINE
    call    DrawTextW

    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 58h]
    call    SelectObject

    mov     eax, g_CopyBtnCount
    cmp     eax, 32
    jge     @@fc_adv
    mov     ecx, ebx
    inc     ecx
@@fc_find_end:
    cmp     ecx, g_Ed.totalLines
    jge     @@fc_got_end
    mov     DWORD PTR [rsp + 0A4h], ecx
    call    MD_GetLine
    mov     rcx, rax
    call    MD_IsFenceLine
    mov     ecx, DWORD PTR [rsp + 0A4h]
    test    eax, eax
    jns     @@fc_got_end
    inc     ecx
    jmp     @@fc_find_end
@@fc_got_end:
    mov     eax, g_CopyBtnCount
    imul    r10d, eax, SIZEOF MD_COPY_BTN
    lea     r11, g_CopyBtns
    mov     edx, DWORD PTR [rsp + 60h]
    mov     DWORD PTR [r11 + r10 + MD_COPY_BTN.left], edx
    mov     edx, DWORD PTR [rsp + 64h]
    mov     DWORD PTR [r11 + r10 + MD_COPY_BTN.top], edx
    mov     edx, DWORD PTR [rsp + 68h]
    mov     DWORD PTR [r11 + r10 + MD_COPY_BTN.right], edx
    mov     edx, DWORD PTR [rsp + 6Ch]
    mov     DWORD PTR [r11 + r10 + MD_COPY_BTN.bottom], edx
    mov     DWORD PTR [r11 + r10 + MD_COPY_BTN.startLine], ebx
    mov     DWORD PTR [r11 + r10 + MD_COPY_BTN.endLine], ecx
    lea     edx, [r13d - 130]
    mov     DWORD PTR [r11 + r10 + MD_COPY_BTN.saveLeft], edx
    lea     edx, [r13d - 72]
    mov     DWORD PTR [r11 + r10 + MD_COPY_BTN.saveRight], edx
    inc     g_CopyBtnCount
@@fc_adv:
    add     r15d, 28
    jmp     @@next_ln

@@fence_close:
    mov     rcx, rsi
    mov     edx, r12d
    mov     r8d, r15d
    mov     r9d, r13d
    lea     eax, [r15d + 1]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 84h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor
    add     r15d, 10
    jmp     @@next_ln

@@in_code_chk:
    test    ebp, ebp
    jz      @@chk_hr
    mov     rcx, rsi
    mov     edx, r12d
    mov     r8d, r15d
    mov     r9d, r13d
    lea     eax, [r15d + 22]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 80h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor

    mov     rcx, rsi
    mov     edx, r12d
    mov     r8d, r15d
    lea     r9d, [r12d + 3]
    lea     eax, [r15d + 22]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 84h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor

    mov     rcx, rsi
    mov     rdx, g_Ed.hFontCode
    call    SelectObject
    mov     QWORD PTR [rsp + 58h], rax

    test    r14d, r14d
    jle     @@ic_skip_txt
    mov     rcx, rsi
    mov     rdx, rdi
    mov     r8d, r14d
    lea     r9, [rsp + 60h]
    call    GetTextExtentPoint32W
    mov     eax, DWORD PTR [rsp + 60h]
    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 0A0h]
    mov     r8d, r14d
    lea     r9d, [r12d + 14]
    mov     DWORD PTR [rsp + 20h], r15d
    lea     eax, [r12d + eax + 14]
    mov     DWORD PTR [rsp + 28h], eax
    lea     eax, [r15d + 22]
    mov     DWORD PTR [rsp + 30h], eax
    mov     rax, g_Ed.hFontCode
    mov     QWORD PTR [rsp + 38h], rax
    call    MD_RecordRunAndDrawSel

    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 70h]
    call    SetTextColor
    mov     rcx, rsi
    lea     edx, [r12d + 14]
    lea     r8d, [r15d + 2]
    mov     r9, rdi
    mov     DWORD PTR [rsp + 20h], r14d
    call    TextOutW
@@ic_skip_txt:
    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 58h]
    call    SelectObject
    add     r15d, 22
    jmp     @@next_ln

@@chk_hr:
    cmp     r14d, 3
    jl      @@chk_heading
    movzx   eax, WORD PTR [rdi]
    cmp     eax, '-'
    je      @@hr_v
    cmp     eax, '*'
    je      @@hr_v
    cmp     eax, '_'
    jne     @@chk_heading
@@hr_v:
    cmp     WORD PTR [rdi + 2], ax
    jne     @@chk_heading
    cmp     WORD PTR [rdi + 4], ax
    jne     @@chk_heading
    mov     rcx, rsi
    mov     edx, r12d
    lea     r8d, [r15d + 10]
    mov     r9d, r13d
    lea     eax, [r15d + 11]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 84h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor
    add     r15d, 22
    jmp     @@next_ln

@@chk_heading:
    cmp     WORD PTR [rdi], '#'
    jne     @@chk_quote
    xor     ecx, ecx
@@hd_cnt:
    cmp     ecx, r14d
    jge     @@chk_quote
    cmp     ecx, 6
    jge     @@hd_sp
    cmp     WORD PTR [rdi + rcx*2], '#'
    jne     @@hd_sp
    inc     ecx
    jmp     @@hd_cnt
@@hd_sp:
    cmp     ecx, r14d
    jge     @@chk_quote
    cmp     WORD PTR [rdi + rcx*2], ' '
    jne     @@chk_quote
    mov     DWORD PTR [rsp + 88h], ecx
    inc     ecx
    mov     eax, DWORD PTR [rsp + 0A0h]
    add     eax, ecx
    mov     DWORD PTR [rsp + 48h], eax      ; baseDocOff
    lea     rdx, [rdi + rcx*2]
    mov     r8d, r14d
    sub     r8d, ecx
    mov     eax, DWORD PTR [rsp + 88h]
    mov     r10, g_Ed.hFontMdH1
    mov     r11d, 36
    cmp     eax, 1
    je      @@hd_draw
    mov     r10, g_Ed.hFontMdH2
    mov     r11d, 30
    cmp     eax, 2
    je      @@hd_draw
    mov     r10, g_Ed.hFontMdH3
    mov     r11d, 26
@@hd_draw:
    add     r15d, 6
    mov     rcx, rsi
    mov     r9d, r12d
    mov     DWORD PTR [rsp + 20h], r15d
    mov     DWORD PTR [rsp + 28h], r13d
    mov     DWORD PTR [rsp + 30h], r11d
    mov     QWORD PTR [rsp + 38h], r10
    mov     eax, DWORD PTR [rsp + 74h]
    mov     DWORD PTR [rsp + 40h], eax
    call    MD_DrawRichLine
    mov     r15d, eax
    cmp     DWORD PTR [rsp + 88h], 2
    jg      @@hd_pad
    mov     rcx, rsi
    mov     edx, r12d
    lea     r8d, [r15d + 1]
    mov     r9d, r13d
    lea     eax, [r15d + 2]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 84h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor
    add     r15d, 8
@@hd_pad:
    add     r15d, 4
    jmp     @@next_ln

@@chk_quote:
    cmp     WORD PTR [rdi], '>'
    jne     @@chk_table
    mov     rcx, rsi
    mov     edx, r12d
    mov     r8d, r15d
    mov     r9d, r13d
    lea     eax, [r15d + 26]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 7Ch]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor

    mov     rcx, rsi
    mov     edx, r12d
    mov     r8d, r15d
    lea     r9d, [r12d + 4]
    lea     eax, [r15d + 26]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 78h]
    mov     DWORD PTR [rsp + 28h], eax
    call    MD_FillRectColor

    mov     eax, 1
    cmp     r14d, 2
    jl      @@qt_s_ok
    cmp     WORD PTR [rdi + 2], ' '
    jne     @@qt_s_ok
    mov     eax, 2
@@qt_s_ok:
    mov     ecx, DWORD PTR [rsp + 0A0h]
    add     ecx, eax
    mov     DWORD PTR [rsp + 48h], ecx      ; baseDocOff
    mov     rcx, rsi
    lea     rdx, [rdi + rax*2]
    mov     r8d, r14d
    sub     r8d, eax
    lea     r9d, [r12d + 14]
    lea     eax, [r15d + 3]
    mov     DWORD PTR [rsp + 20h], eax
    mov     DWORD PTR [rsp + 28h], r13d
    mov     DWORD PTR [rsp + 30h], 24
    mov     rax, g_Ed.hFontMdBody
    mov     QWORD PTR [rsp + 38h], rax
    mov     eax, DWORD PTR [rsp + 70h]
    mov     DWORD PTR [rsp + 40h], eax
    call    MD_DrawRichLine
    mov     r15d, eax
    add     r15d, 2
    jmp     @@next_ln

@@chk_table:
    ; Check embedded HTML <table>...</table> first!
    mov     rcx, rdi
    mov     edx, r14d
    call    MD_IsHtmlTableStart
    test    eax, eax
    jz      @@chk_md_pipe_tbl
    mov     DWORD PTR [rsp + 20h], r15d     ; curY
    mov     eax, DWORD PTR [rsp + 0B0h]
    mov     DWORD PTR [rsp + 28h], eax      ; viewH
    mov     eax, DWORD PTR [rsp + 7Ch]
    mov     DWORD PTR [rsp + 30h], eax      ; hdrBg
    mov     eax, DWORD PTR [rsp + 94h]
    mov     DWORD PTR [rsp + 38h], eax      ; zebraBg
    mov     eax, DWORD PTR [rsp + 98h]
    mov     DWORD PTR [rsp + 40h], eax      ; mainBg
    mov     eax, DWORD PTR [rsp + 84h]
    mov     DWORD PTR [rsp + 48h], eax      ; borderClr
    mov     eax, DWORD PTR [rsp + 70h]
    mov     DWORD PTR [rsp + 50h], eax      ; txtClr
    mov     rcx, rsi
    mov     edx, ebx
    mov     r8d, r12d
    mov     r9d, r13d
    call    MD_RenderHtmlTable              ; eax=newCurY, edx=endLineIdx
    mov     r15d, eax
    mov     ebx, edx
    add     r15d, 6
    jmp     @@next_ln

@@chk_md_pipe_tbl:
    cmp     WORD PTR [rdi], '|'
    jne     @@chk_list
    mov     ecx, ebx
    call    MD_IsTableSepLine
    test    eax, eax
    jnz     @@next_ln
    lea     ecx, [ebx + 1]
    call    MD_IsTableSepLine
    mov     DWORD PTR [rsp + 30h], eax
    test    eax, eax
    jz      @@tbl_zebra
    mov     g_TableRowParity, 0
    mov     ecx, DWORD PTR [rsp + 7Ch]
    jmp     @@tbl_bg_ok
@@tbl_zebra:
    mov     ecx, DWORD PTR [rsp + 98h]
    test    g_TableRowParity, 1
    jz      @@tbl_z_flip
    mov     ecx, DWORD PTR [rsp + 94h]
@@tbl_z_flip:
    xor     g_TableRowParity, 1
@@tbl_bg_ok:
    mov     DWORD PTR [rsp + 20h], r15d
    mov     DWORD PTR [rsp + 28h], r13d
    mov     DWORD PTR [rsp + 38h], ecx
    mov     eax, DWORD PTR [rsp + 84h]
    mov     DWORD PTR [rsp + 40h], eax
    mov     eax, DWORD PTR [rsp + 70h]
    mov     DWORD PTR [rsp + 48h], eax
    mov     eax, DWORD PTR [rsp + 0A0h]
    mov     DWORD PTR [rsp + 50h], eax      ; 7th stack arg: lineDocOff Use stack arg slot? Let's check!
    ; Note: MD_DrawTableRow expects 7th stack arg at [rsp+50h], so save clientW/viewH at [rsp+0ACh/0B0h] instead!
    ; We pass lineDocOff via [rsp+50h] after restoring clientW from [rsp+0ACh] — handled cleanly below!
    mov     rcx, rsi
    mov     rdx, rdi
    mov     r8d, r14d
    mov     r9d, r12d
    call    MD_DrawTableRow
    mov     r15d, eax
    jmp     @@next_ln

@@chk_list:
    xor     ecx, ecx
@@ls_sp:
    cmp     ecx, r14d
    jge     @@draw_para
    cmp     WORD PTR [rdi + rcx*2], ' '
    jne     @@ls_chk
    inc     ecx
    jmp     @@ls_sp
@@ls_chk:
    lea     edx, [ecx + 1]
    cmp     edx, r14d
    jge     @@draw_para
    movzx   eax, WORD PTR [rdi + rcx*2]
    cmp     eax, '-'
    je      @@ls_sp2
    cmp     eax, '*'
    je      @@ls_sp2
    cmp     eax, '+'
    jne     @@draw_para
@@ls_sp2:
    cmp     WORD PTR [rdi + rcx*2 + 2], ' '
    jne     @@draw_para
    mov     eax, ecx
    shr     eax, 1
    imul    eax, 14
    add     eax, 14
    mov     DWORD PTR [rsp + 88h], eax
    lea     edx, [ecx + 2]
    lea     r10, szMdBullet
    mov     r11d, DWORD PTR [rsp + 78h]

    lea     eax, [edx + 3]
    cmp     eax, r14d
    jg      @@ls_emit
    cmp     WORD PTR [rdi + rdx*2], '['
    jne     @@ls_emit
    cmp     WORD PTR [rdi + rdx*2 + 4], ']'
    jne     @@ls_emit
    movzx   eax, WORD PTR [rdi + rdx*2 + 2]
    cmp     eax, ' '
    je      @@ls_chk_off
    or      eax, 20h
    cmp     eax, 'x'
    jne     @@ls_emit
    lea     r10, szMdChkOn
    add     edx, 4
    jmp     @@ls_emit
@@ls_chk_off:
    lea     r10, szMdChkOff
    add     edx, 4

@@ls_emit:
    mov     DWORD PTR [rsp + 8Ch], edx
    mov     rcx, rsi
    mov     rdx, g_Ed.hFontMdBody
    call    SelectObject
    mov     QWORD PTR [rsp + 58h], rax
    mov     rcx, rsi
    mov     edx, r11d
    call    SetTextColor
    mov     rcx, rsi
    mov     edx, r12d
    add     edx, DWORD PTR [rsp + 88h]
    mov     r8d, r15d
    mov     r9, r10
    mov     DWORD PTR [rsp + 20h], 2
    call    TextOutW
    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 58h]
    call    SelectObject

    mov     eax, DWORD PTR [rsp + 8Ch]
    cmp     eax, r14d
    jg      @@ls_empty
    mov     ecx, DWORD PTR [rsp + 0A0h]
    add     ecx, eax
    mov     DWORD PTR [rsp + 48h], ecx      ; baseDocOff
    mov     rcx, rsi
    lea     rdx, [rdi + rax*2]
    mov     r8d, r14d
    sub     r8d, eax
    mov     r9d, r12d
    add     r9d, DWORD PTR [rsp + 88h]
    add     r9d, 18
    mov     DWORD PTR [rsp + 20h], r15d
    mov     DWORD PTR [rsp + 28h], r13d
    mov     DWORD PTR [rsp + 30h], 24
    mov     rax, g_Ed.hFontMdBody
    mov     QWORD PTR [rsp + 38h], rax
    mov     eax, DWORD PTR [rsp + 70h]
    mov     DWORD PTR [rsp + 40h], eax
    call    MD_DrawRichLine
    mov     r15d, eax
    jmp     @@next_ln
@@ls_empty:
    add     r15d, 24
    jmp     @@next_ln

@@draw_para:
    mov     eax, DWORD PTR [rsp + 0A0h]
    mov     DWORD PTR [rsp + 48h], eax      ; baseDocOff
    mov     rcx, rsi
    mov     rdx, rdi
    mov     r8d, r14d
    mov     r9d, r12d
    mov     DWORD PTR [rsp + 20h], r15d
    mov     DWORD PTR [rsp + 28h], r13d
    mov     DWORD PTR [rsp + 30h], 24
    mov     rax, g_Ed.hFontMdBody
    mov     QWORD PTR [rsp + 38h], rax
    mov     eax, DWORD PTR [rsp + 70h]
    mov     DWORD PTR [rsp + 40h], eax
    call    MD_DrawRichLine
    mov     r15d, eax

@@next_ln:
    inc     ebx
    jmp     @@ln_lp

@@draw_doc_end:
    add     r15d, 14
    cmp     r15d, DWORD PTR [rsp + 0B0h]
    jge     @@done
    mov     rcx, rsi
    mov     rdx, g_Ed.hFontUI
    call    SelectObject
    mov     QWORD PTR [rsp + 58h], rax
    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 84h]
    call    SetTextColor
    mov     DWORD PTR [rsp + 60h], r12d
    mov     DWORD PTR [rsp + 64h], r15d
    mov     DWORD PTR [rsp + 68h], r13d
    lea     eax, [r15d + 22]
    mov     DWORD PTR [rsp + 6Ch], eax
    mov     ecx, STR_MD_END
    call    UI_GetStr
    mov     rcx, rsi
    mov     rdx, rax
    mov     r8d, -1
    lea     r9, [rsp + 60h]
    mov     DWORD PTR [rsp + 20h], DT_CENTER OR DT_VCENTER OR DT_SINGLELINE
    call    DrawTextW
    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 58h]
    call    SelectObject

@@done:
    add     rsp, 0C8h
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
MD_PaintPreview ENDP

PUBLIC MD_PaintPreview
PUBLIC MD_ResetState
PUBLIC MD_CleanupFonts
PUBLIC MD_HitTestToc
PUBLIC MD_GetCursorType
PUBLIC MD_PreviewLBtnDown
PUBLIC MD_PreviewMouseMove
PUBLIC MD_PreviewLBtnUp
PUBLIC MD_CopySelection
PUBLIC MD_CalcMaxScrollY
PUBLIC MD_PreviewWheel
PUBLIC MD_PreviewKeyDown

END
