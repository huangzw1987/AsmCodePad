; =============================================================================
; =============================================================================

INCLUDE win64_defs.inc
INCLUDE editor_state.inc

.const
INCLUDE strings_data.inc
INCLUDE i18n_tables.inc

szXmlAttrTable  BYTE "id|name|class|style|type|value|href|src|xmlns|version|encoding|width|height|key|title|code|text|align|target|rel|placeholder|disabled|checked|selected|readonly|action|method|", 0

DefSaveNameTable QWORD OFFSET szDefNamePlain
                QWORD OFFSET szDefNameJson
                QWORD OFFSET szDefNameXml
                QWORD OFFSET szDefNameHtml
                QWORD OFFSET szDefNameCsharp
                QWORD OFFSET szDefNamePython
                QWORD OFFSET szDefNameJs
                QWORD OFFSET szDefNameSql
                QWORD OFFSET szDefNameCss
                QWORD OFFSET szDefNameJava
                QWORD OFFSET szDefNameC
                QWORD OFFSET szDefNameCpp
                QWORD OFFSET szDefNameRust
                QWORD OFFSET szDefNameMd

DefSaveExtTable QWORD OFFSET szDefExtPlain
                QWORD OFFSET szDefExtJson
                QWORD OFFSET szDefExtXml
                QWORD OFFSET szDefExtHtml
                QWORD OFFSET szDefExtCsharp
                QWORD OFFSET szDefExtPython
                QWORD OFFSET szDefExtJs
                QWORD OFFSET szDefExtSql
                QWORD OFFSET szDefExtCss
                QWORD OFFSET szDefExtJava
                QWORD OFFSET szDefExtC
                QWORD OFFSET szDefExtCpp
                QWORD OFFSET szDefExtRust
                QWORD OFFSET szDefExtMd

EncNameTable    QWORD OFFSET szEncUtf8
                QWORD OFFSET szEncUtf8Bom
                QWORD OFFSET szEncGbk
                QWORD OFFSET szEncUtf16

CLR_BG          EQU 00FFFFFFh
CLR_GUTTER_BG   EQU 00FCF8F8h
CLR_STATUS_BG   EQU 00F9F5F1h
CLR_CURLINE_BG  EQU 00FFF6EFh
CLR_SEL_BG      EQU 00FEDBBFh
CLR_CARET       EQU 00D84F1Dh
CLR_BORDER      EQU 00F0E8E2h
CLR_LINENUM     EQU 008B7464h
CLR_LINENUM_ACT EQU 00D84F1Dh
CLR_STATUS_TXT  EQU 004B3E33h

BOM_UTF8        BYTE 0EFh, 0BBh, 0BFh
BOM_UTF16       BYTE 0FFh, 0FEh
szSpaces4       WORD ' ', ' ', ' ', ' ', 0
szNewline1      WORD 0Ah, 0

.data
ALIGN 4
g_AsciiWidths   DWORD 128 DUP(8)

.data?
g_Ed            EDITOR_STATE <>
g_hPenChevron   QWORD ?
g_TabExpBuf     WORD 4096 DUP(?)
g_SpanBuf       HL_SPAN MAX_LINE_SPANS DUP(<>)
g_UndoStack     UNDO_ENTRY MAX_UNDO_STEPS DUP(<>)
g_RedoStack     UNDO_ENTRY MAX_UNDO_STEPS DUP(<>)

.code

; =============================================================================
; GetEncodingNameW(ecx=encId) -> rax=pNameW
; =============================================================================
GetEncodingNameW PROC
    cmp     ecx, ENC_UTF16_LE
    ja      @@def
    mov     eax, ecx
    lea     rdx, EncNameTable
    mov     rax, QWORD PTR [rdx + rax*8]
    ret
@@def:
    lea     rax, szEncUtf8
    ret
GetEncodingNameW ENDP

; =============================================================================
; =============================================================================
UI_GetStr PROC
    mov     eax, g_Ed.uiLang
    cmp     eax, UI_LANG_COUNT - 1
    jbe     @@ok
    xor     eax, eax
@@ok:
    imul    ecx, UI_LANG_COUNT
    add     ecx, eax
    lea     rdx, g_I18nTable
    mov     rax, QWORD PTR [rdx + rcx*8]
    ret
UI_GetStr ENDP
PUBLIC UI_GetStr


; =============================================================================
; =============================================================================
RedrawNow PROC FRAME
    sub     rsp, 28h
    .allocstack 28h
    .endprolog
    mov     rcx, g_Ed.hWndMain
    test    rcx, rcx
    jz      @@done
    xor     edx, edx
    xor     r8d, r8d
    call    InvalidateRect
@@done:
    add     rsp, 28h
    ret
RedrawNow ENDP

; =============================================================================
; UpdateWindowTitle()
; =============================================================================
UpdateWindowTitle PROC FRAME
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    sub     rsp, 458h                       ; 8+16+458h = 470h (aligned)
    .allocstack 458h
    .endprolog

    lea     rsi, g_Ed.szFilePath
    cmp     WORD PTR [rsi], 0
    jne     @@find_name
    mov     ecx, STR_UNTITLED
    call    UI_GetStr
    mov     rdi, rax
    jmp     @@fmt
@@find_name:
    mov     rdi, rsi
@@scan:
    movzx   eax, WORD PTR [rsi]
    test    eax, eax
    jz      @@fmt
    cmp     eax, '\'
    je      @@upd
    cmp     eax, '/'
    jne     @@nx
@@upd:
    lea     rdi, [rsi + 2]
@@nx:
    add     rsi, 2
    jmp     @@scan
@@fmt:
    lea     rcx, [rsp + 20h]
    lea     rdx, szTitleFmtUni
    cmp     g_Ed.isDirty, 0
    je      @@fmt_go
    lea     rdx, szTitleDirtyFmtUni
@@fmt_go:
    mov     r8, rdi
    call    wsprintfW
    mov     rcx, g_Ed.hWndMain
    lea     rdx, [rsp + 20h]
    call    SetWindowTextW

    add     rsp, 458h
    pop     rdi
    pop     rsi
    ret
UpdateWindowTitle ENDP

; =============================================================================
; UpdateMenuChecks()
; =============================================================================
UpdateMenuChecks PROC FRAME
    push    rbx
    .pushreg rbx
    sub     rsp, 20h
    .allocstack 20h
    .endprolog

    mov     rax, g_Ed.hMenuMain
    test    rax, rax
    jz      @@done

    mov     rcx, g_Ed.hMenuMain
    mov     edx, IDM_EDIT_WRAP
    mov     r8d, MF_UNCHECKED
    cmp     g_Ed.wordWrap, 0
    je      @@set_wchk
    mov     r8d, MF_CHECKED
@@set_wchk:
    call    CheckMenuItem

    xor     ebx, ebx
@@loop:
    cmp     ebx, LANG_MARKDOWN
    ja      @@chk_md_prev
    mov     rcx, g_Ed.hMenuMain
    lea     edx, [ebx + IDM_LANG_PLAIN]
    mov     r8d, MF_UNCHECKED
    cmp     ebx, g_Ed.langId
    jne     @@chk
    mov     r8d, MF_CHECKED
@@chk:
    call    CheckMenuItem
    inc     ebx
    jmp     @@loop
@@chk_md_prev:
    mov     rcx, g_Ed.hMenuMain
    mov     edx, IDM_VIEW_MD_PREVIEW
    mov     r8d, MF_UNCHECKED
    cmp     g_Ed.mdPreviewMode, 0
    je      @@set_mdchk
    mov     r8d, MF_CHECKED
@@set_mdchk:
    call    CheckMenuItem

    xor     ebx, ebx
@@ul_chk_lp:
    cmp     ebx, UI_LANG_COUNT
    jge     @@done
    mov     rcx, g_Ed.hMenuMain
    lea     edx, [ebx + IDM_UILANG_ZH]
    mov     r8d, MF_UNCHECKED
    cmp     ebx, g_Ed.uiLang
    jne     @@ul_chk_go
    mov     r8d, MF_CHECKED
@@ul_chk_go:
    call    CheckMenuItem
    inc     ebx
    jmp     @@ul_chk_lp
@@done:
    add     rsp, 20h
    pop     rbx
    ret
UpdateMenuChecks ENDP

; =============================================================================
; =============================================================================
Doc_Init PROC FRAME
    sub     rsp, 28h
    .allocstack 28h
    .endprolog

    mov     g_Ed.docCap, 131072             ; 128K wchars (256KB)
    xor     ecx, ecx
    mov     edx, 262144
    mov     r8d, MEM_COMMIT OR MEM_RESERVE
    mov     r9d, PAGE_READWRITE
    call    VirtualAlloc
    mov     g_Ed.pDocBuf, rax
    mov     g_Ed.docLen, 0

    mov     g_Ed.lineCap, 65536             ; 64K lines (256KB)
    xor     ecx, ecx
    mov     edx, 262144
    mov     r8d, MEM_COMMIT OR MEM_RESERVE
    mov     r9d, PAGE_READWRITE
    call    VirtualAlloc
    mov     g_Ed.pLineOffs, rax
    mov     DWORD PTR [rax], 0
    mov     g_Ed.totalLines, 1
    mov     g_Ed.maxLineCols, 0
    mov     g_Ed.curLine, 1
    mov     g_Ed.curCol, 1

    add     rsp, 28h
    ret
Doc_Init ENDP

; =============================================================================
; Doc_EnsureCapacity(ecx=neededWchars)
; =============================================================================
Doc_EnsureCapacity PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    sub     rsp, 20h                        ; 8+24+20h = 40h (aligned)
    .allocstack 20h
    .endprolog

    lea     eax, [ecx + 32]
    cmp     eax, g_Ed.docCap
    jbe     @@done

    ; newCap = max(needed + 65536, docCap * 2)
    mov     ebx, g_Ed.docCap
    shl     ebx, 1
    lea     edx, [ecx + 65536]
    cmp     ebx, edx
    jae     @@alloc
    mov     ebx, edx
@@alloc:
    xor     ecx, ecx
    mov     edx, ebx
    shl     edx, 1
    mov     r8d, MEM_COMMIT OR MEM_RESERVE
    mov     r9d, PAGE_READWRITE
    call    VirtualAlloc
    test    rax, rax
    jz      @@done

    mov     rdi, rax
    mov     rsi, g_Ed.pDocBuf
    mov     ecx, g_Ed.docLen
    inc     ecx
    rep     movsw

    mov     rcx, g_Ed.pDocBuf
    mov     g_Ed.pDocBuf, rax
    mov     g_Ed.docCap, ebx
    xor     edx, edx
    mov     r8d, MEM_RELEASE
    call    VirtualFree

@@done:
    add     rsp, 20h
    pop     rdi
    pop     rsi
    pop     rbx
    ret
Doc_EnsureCapacity ENDP

; =============================================================================
; =============================================================================
Doc_RebuildLineIndex PROC FRAME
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
    sub     rsp, 28h                        ; 8+48+28h = 60h (aligned)
    .allocstack 28h
    .endprolog

    mov     rsi, g_Ed.pDocBuf
    mov     r12d, g_Ed.docLen
    mov     rdi, g_Ed.pLineOffs
    mov     DWORD PTR [rdi], 0
    mov     ebx, 1                          ; ebx = lineCount
    xor     ebp, ebp
    xor     r13d, r13d                      ; r13d = maxLinePx
    xor     ecx, ecx                        ; ecx = i

@@scan:
    cmp     ecx, r12d
    jge     @@scan_end
    movzx   eax, WORD PTR [rsi + rcx*2]
    cmp     eax, 0Ah
    je      @@hit_nl
    cmp     eax, 0Dh
    je      @@next_i
    cmp     eax, 09h
    je      @@rli_tab
    cmp     eax, 128
    jae     @@rli_nonasc
    lea     r10, g_AsciiWidths
    mov     r11d, DWORD PTR [r10 + rax*4]
    test    r11d, r11d
    jg      @@rli_add
    mov     r11d, g_Ed.charW
    jmp     @@rli_add
@@rli_tab:
    mov     r11d, g_Ed.tabWidth
    test    r11d, r11d
    jg      @@rli_tw_ok
    mov     r11d, 4
@@rli_tw_ok:
    imul    r11d, g_Ed.charW
    jmp     @@rli_add
@@rli_nonasc:
    cmp     eax, 2E80h
    jae     @@rli_cjk
    cmp     eax, 2014h
    je      @@rli_cjk
    cmp     eax, 2026h
    je      @@rli_cjk
    mov     r11d, g_Ed.charW
    jmp     @@rli_add
@@rli_cjk:
    mov     r11d, g_Ed.cjkCharW
    test    r11d, r11d
    jg      @@rli_add
    mov     r11d, g_Ed.charW
    shl     r11d, 1
@@rli_add:
    add     ebp, r11d
    jmp     @@next_i

@@hit_nl:
    cmp     ebp, r13d
    jle     @@chk_cap
    mov     r13d, ebp

@@chk_cap:
    lea     eax, [ebx + 4]
    cmp     eax, g_Ed.lineCap
    jb      @@push_line

    mov     DWORD PTR [rsp + 20h], ecx      ; save i
    mov     edx, g_Ed.lineCap
    shl     edx, 1
    mov     g_Ed.lineCap, edx
    shl     edx, 2                          ; bytes = lineCap * 4
    xor     ecx, ecx
    mov     r8d, MEM_COMMIT OR MEM_RESERVE
    mov     r9d, PAGE_READWRITE
    call    VirtualAlloc
    test    rax, rax
    jz      @@restore_i_done
    mov     r8, rax
    mov     r9, g_Ed.pLineOffs
    xor     edx, edx
@@cp_lines:
    cmp     edx, ebx
    jge     @@cp_done
    mov     r10d, DWORD PTR [r9 + rdx*4]
    mov     DWORD PTR [r8 + rdx*4], r10d
    inc     edx
    jmp     @@cp_lines
@@cp_done:
    mov     rcx, r9
    mov     g_Ed.pLineOffs, r8
    mov     rdi, r8
    xor     edx, edx
    mov     r8d, MEM_RELEASE
    call    VirtualFree
    mov     ecx, DWORD PTR [rsp + 20h]      ; restore i

@@push_line:
    lea     eax, [ecx + 1]
    mov     DWORD PTR [rdi + rbx*4], eax
    xor     ebp, ebp
    inc     ebx

@@next_i:
    inc     ecx
    jmp     @@scan

@@restore_i_done:
    mov     ecx, DWORD PTR [rsp + 20h]
@@scan_end:
    cmp     ebp, r13d
    jle     @@save_stats
    mov     r13d, ebp
@@save_stats:
    mov     g_Ed.totalLines, ebx
    mov     ecx, g_Ed.charW
    test    ecx, ecx
    jg      @@rli_cw_ok
    mov     ecx, 8
@@rli_cw_ok:
    mov     eax, r13d
    test    eax, eax
    jz      @@rli_set_mc
    add     eax, ecx
    dec     eax
    xor     edx, edx
    div     ecx                             ; ceil(maxLinePx / charW)
@@rli_set_mc:
    mov     g_Ed.maxLineCols, eax
    mov     rcx, g_Ed.pFoldState
    test    rcx, rcx
    jz      @@skip_fz
    mov     edx, 65536
    call    Mem_Zero
@@skip_fz:

    add     rsp, 28h
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
Doc_RebuildLineIndex ENDP

; =============================================================================
; Doc_GetLineSpan(ecx=lineIdx) -> rax=pLineW, edx=lineLen, r8d=lineStartOff
; =============================================================================

; =============================================================================
; =============================================================================
Doc_RebuildVisualRows PROC FRAME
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
    sub     rsp, 48h                        ; 8 + 64 + 48h = 90h (aligned)
    .allocstack 48h
    .endprolog

    cmp     g_Ed.wordWrap, 0
    jne     @@do_wrap
    mov     eax, g_Ed.totalLines
    mov     g_Ed.totalVisRows, eax
    jmp     @@done

@@do_wrap:
    cmp     g_Ed.pVisRows, 0
    jne     @@have_buf
    mov     g_Ed.visRowCap, 65536
    xor     ecx, ecx
    mov     edx, 65536 * SIZEOF VIS_ROW
    mov     r8d, MEM_COMMIT OR MEM_RESERVE
    mov     r9d, PAGE_READWRITE
    call    VirtualAlloc
    mov     g_Ed.pVisRows, rax
@@have_buf:
    mov     rdi, g_Ed.pVisRows
    test    rdi, rdi
    jz      @@done

    mov     r11d, g_Ed.clientW
    sub     r11d, GUTTER_WIDTH + CODE_PAD_X + 12
    cmp     r11d, 80
    jge     @@av_ok
    mov     r11d, 80
@@av_ok:
    mov     DWORD PTR [rsp + 20h], r11d     ; availPx
    xor     r12d, r12d                      ; totalVisRows = 0
    xor     ebx, ebx                        ; logicalLine = 0

@@line_lp:
    cmp     ebx, g_Ed.totalLines
    jge     @@fin_wrap

    cmp     g_Ed.enableFolding, 0
    je      @@not_hid
    mov     rax, g_Ed.pFoldState
    test    rax, rax
    jz      @@not_hid
    cmp     BYTE PTR [rax + rbx], 2
    je      @@next_ln
@@not_hid:
    mov     ecx, ebx
    call    Doc_GetLineSpan                 ; rax=pLineW, edx=lineLen, r8d=lineStartOff
    mov     rsi, rax                        ; pLineW
    mov     r13d, edx                       ; fullLineLen
    xor     r14d, r14d                      ; off = 0

@@chunk_lp:
    mov     eax, g_Ed.visRowCap
    sub     eax, 4
    cmp     r12d, eax
    jge     @@fin_wrap

    mov     edx, r13d
    sub     edx, r14d                       ; remLen
    jle     @@emit_empty
    xor     r9d, r9d                        ; chunkLen = 0
    xor     r10d, r10d                      ; accPx = 0
    mov     r15d, DWORD PTR [rsp + 20h]     ; availPx
@@scan_ch:
    cmp     r9d, edx
    jge     @@emit_chunk
    lea     ecx, [r14d + r9d]
    movzx   eax, WORD PTR [rsi + rcx*2]
    cmp     eax, 09h
    je      @@vr_tab
    cmp     eax, 128
    jae     @@vr_nonasc
    lea     r8, g_AsciiWidths
    mov     ebp, DWORD PTR [r8 + rax*4]
    test    ebp, ebp
    jg      @@w_asc
    mov     ebp, g_Ed.charW
    jmp     @@w_asc
@@vr_tab:
    mov     ebp, g_Ed.tabWidth
    test    ebp, ebp
    jg      @@vr_tw_ok
    mov     ebp, 4
@@vr_tw_ok:
    imul    ebp, g_Ed.charW
    jmp     @@w_asc
@@vr_nonasc:
    cmp     eax, 2E80h
    jae     @@vr_cjk
    cmp     eax, 2014h
    je      @@vr_cjk
    cmp     eax, 2026h
    je      @@vr_cjk
    mov     ebp, g_Ed.charW
    jmp     @@w_asc
@@vr_cjk:
    mov     ebp, g_Ed.cjkCharW
@@w_asc:
    lea     ecx, [r10d + ebp]
    cmp     ecx, r15d
    jg      @@brk_ch
    mov     r10d, ecx
    inc     r9d
    jmp     @@scan_ch
@@brk_ch:
    test    r9d, r9d
    jnz     @@emit_chunk
    mov     r9d, 1
@@emit_chunk:
    mov     eax, r12d
    imul    eax, SIZEOF VIS_ROW
    mov     DWORD PTR [rdi + rax + VIS_ROW.logicalLine], ebx
    mov     DWORD PTR [rdi + rax + VIS_ROW.startOff], r14d
    mov     DWORD PTR [rdi + rax + VIS_ROW.charLen], r9d
    inc     r12d
    add     r14d, r9d
    cmp     r14d, r13d
    jl      @@chunk_lp
    jmp     @@next_ln

@@emit_empty:
    mov     eax, r12d
    imul    eax, SIZEOF VIS_ROW
    mov     DWORD PTR [rdi + rax + VIS_ROW.logicalLine], ebx
    mov     DWORD PTR [rdi + rax + VIS_ROW.startOff], 0
    mov     DWORD PTR [rdi + rax + VIS_ROW.charLen], 0
    inc     r12d

@@next_ln:
    inc     ebx
    jmp     @@line_lp

@@fin_wrap:
    test    r12d, r12d
    jnz     @@tv_ok
    mov     r12d, 1
@@tv_ok:
    mov     g_Ed.totalVisRows, r12d
    mov     g_Ed.scrollX, 0

@@done:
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
Doc_RebuildVisualRows ENDP

Doc_GetLineSpan PROC
    mov     r9, g_Ed.pLineOffs
    mov     r8d, DWORD PTR [r9 + rcx*4]     ; startOff
    lea     eax, [ecx + 1]
    cmp     eax, g_Ed.totalLines
    jge     @@last_line
    mov     edx, DWORD PTR [r9 + rax*4]
    sub     edx, r8d
    dec     edx                             ; exclude '\n'
    jmp     @@calc_ptr
@@last_line:
    mov     edx, g_Ed.docLen
    sub     edx, r8d
@@calc_ptr:
    mov     rax, g_Ed.pDocBuf
    lea     rax, [rax + r8*2]
    ret
Doc_GetLineSpan ENDP

; =============================================================================
; =============================================================================
Doc_PosToLineCol PROC
    mov     r8, g_Ed.pLineOffs
    xor     r9d, r9d                        ; lo = 0
    mov     r10d, g_Ed.totalLines
    dec     r10d                            ; hi = totalLines - 1
@@bsearch:
    cmp     r9d, r10d
    jge     @@bs_done
    lea     eax, [r9d + r10d + 1]
    shr     eax, 1                          ; mid = (lo + hi + 1) / 2
    cmp     DWORD PTR [r8 + rax*4], ecx
    jbe     @@go_right
    lea     r10d, [eax - 1]
    jmp     @@bsearch
@@go_right:
    mov     r9d, eax
    jmp     @@bsearch
@@bs_done:
    mov     eax, r9d                        ; line0
    mov     edx, ecx
    sub     edx, DWORD PTR [r8 + r9*4]      ; col0
    ret
Doc_PosToLineCol ENDP

; =============================================================================
; =============================================================================
UpdateCursorLineCol PROC FRAME
    sub     rsp, 28h
    .allocstack 28h
    .endprolog
    mov     ecx, g_Ed.caretPos
    call    Doc_PosToLineCol
    inc     eax
    inc     edx
    mov     g_Ed.curLine, eax
    mov     g_Ed.curCol, edx
    add     rsp, 28h
    ret
UpdateCursorLineCol ENDP

; =============================================================================
; =============================================================================
UpdateScrollBars PROC FRAME
    sub     rsp, 48h                        ; 8 + 48h = 50h (aligned)
    .allocstack 48h
    .endprolog

    mov     rax, g_Ed.hWndMain
    test    rax, rax
    jz      @@done
    mov     ecx, g_Ed.lineH
    test    ecx, ecx
    jle     @@done

    mov     eax, g_Ed.clientH
    sub     eax, STATUSBAR_HEIGHT
    jns     @@eh_ok
    xor     eax, eax
@@eh_ok:
    xor     edx, edx
    div     ecx                             ; eax = visLines
    test    eax, eax
    jnz     @@vl_ok
    mov     eax, 1
@@vl_ok:
    mov     r8d, eax                        ; r8d = visLines

    cmp     g_Ed.mdPreviewMode, 0
    je      @@usb_norm_v
    cmp     g_Ed.langId, LANG_MARKDOWN
    jne     @@usb_norm_v
    mov     ecx, g_Ed.totalLines
    test    ecx, ecx
    jg      @@usb_md_c
    mov     ecx, 1
@@usb_md_c:
    mov     ecx, g_Ed.clientW
    mov     edx, g_Ed.clientH
    sub     edx, STATUSBAR_HEIGHT
    jns     @@usb_mh_ok
    xor     edx, edx
@@usb_mh_ok:
    call    MD_CalcMaxScrollY               ; eax = exact maxScrollY
    mov     edx, eax                        ; edx = maxScrollY
    mov     ecx, g_Ed.totalLines
    test    ecx, ecx
    jg      @@usb_mc_ok
    mov     ecx, 1
@@usb_mc_ok:
    mov     r8d, ecx
    sub     r8d, edx                        ; nPage = totalLines - maxScrollY
    cmp     r8d, 1
    jge     @@maxy_ok
    mov     r8d, 1
    jmp     @@maxy_ok

@@usb_norm_v:
    mov     ecx, g_Ed.totalLines
    cmp     g_Ed.wordWrap, 0
    je      @@tv_use
    mov     ecx, g_Ed.totalVisRows
    test    ecx, ecx
    jg      @@tv_use
    mov     ecx, 1
@@tv_use:
    mov     edx, ecx
    sub     edx, r8d
    jns     @@maxy_ok
    xor     edx, edx
@@maxy_ok:
    cmp     g_Ed.scrollY, edx
    jle     @@sy_ok
    mov     g_Ed.scrollY, edx
@@sy_ok:
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.cbSize], SIZEOF SCROLLINFO
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.fMask], SIF_RANGE OR SIF_PAGE OR SIF_POS
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.nMin], 0
    mov     eax, ecx
    dec     eax
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.nMax], eax
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.nPage], r8d
    mov     eax, g_Ed.scrollY
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.nPos], eax

    mov     rcx, g_Ed.hWndMain
    mov     edx, SB_VERT
    lea     r8, [rsp + 20h]
    mov     r9d, 1
    call    SetScrollInfo

    cmp     g_Ed.mdPreviewMode, 0
    je      @@hb_chk_ww
    cmp     g_Ed.langId, LANG_MARKDOWN
    je      @@hb_hide
@@hb_chk_ww:
    cmp     g_Ed.wordWrap, 0
    je      @@do_hbar
@@hb_hide:
    mov     g_Ed.scrollX, 0
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.cbSize], SIZEOF SCROLLINFO
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.fMask], SIF_RANGE OR SIF_PAGE OR SIF_POS
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.nMin], 0
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.nMax], 0
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.nPage], 1
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.nPos], 0
    mov     rcx, g_Ed.hWndMain
    mov     edx, SB_HORZ
    lea     r8, [rsp + 20h]
    mov     r9d, 1
    call    SetScrollInfo
    jmp     @@done
@@do_hbar:
    mov     ecx, g_Ed.charW
    test    ecx, ecx
    jle     @@done
    mov     eax, g_Ed.clientW
    sub     eax, GUTTER_WIDTH + CODE_PAD_X
    jns     @@ew_ok
    xor     eax, eax
@@ew_ok:
    xor     edx, edx
    div     ecx                             ; eax = visCols
    test    eax, eax
    jnz     @@vc_ok
    mov     eax, 1
@@vc_ok:
    mov     r8d, eax                        ; r8d = visCols

    mov     edx, g_Ed.maxLineCols
    add     edx, 3
    sub     edx, r8d
    jns     @@maxx_ok
    xor     edx, edx
@@maxx_ok:
    cmp     g_Ed.scrollX, edx
    jle     @@sx_ok
    mov     g_Ed.scrollX, edx
@@sx_ok:
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.cbSize], SIZEOF SCROLLINFO
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.fMask], SIF_RANGE OR SIF_PAGE OR SIF_POS
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.nMin], 0
    mov     eax, g_Ed.maxLineCols
    add     eax, 2
    jns     @@hnmax_ok
    xor     eax, eax
@@hnmax_ok:
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.nMax], eax
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.nPage], r8d
    mov     eax, g_Ed.scrollX
    mov     DWORD PTR [rsp + 20h + SCROLLINFO.nPos], eax

    mov     rcx, g_Ed.hWndMain
    mov     edx, SB_HORZ
    lea     r8, [rsp + 20h]
    mov     r9d, 1
    call    SetScrollInfo

@@done:
    add     rsp, 48h
    ret
UpdateScrollBars ENDP

; =============================================================================
; =============================================================================
EnsureCaretVisible PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    sub     rsp, 28h                        ; 8 + 16 + 28h = 40h (16B aligned)
    .allocstack 28h
    .endprolog

    mov     ecx, g_Ed.lineH
    test    ecx, ecx
    jle     @@done

    mov     eax, g_Ed.clientH
    sub     eax, STATUSBAR_HEIGHT
    xor     edx, edx
    div     ecx
    test    eax, eax
    jnz     @@vl_ok
    mov     eax, 1
@@vl_ok:
    mov     r8d, eax                        ; r8d = visLines

    cmp     g_Ed.wordWrap, 0
    je      @@use_log_line
    mov     r9, g_Ed.pVisRows
    test    r9, r9
    jz      @@use_log_line
    mov     edx, g_Ed.totalVisRows
    test    edx, edx
    jle     @@use_log_line

    mov     ebx, g_Ed.curLine
    dec     ebx                             ; ebx = targetLogLine (0-based)
    mov     esi, g_Ed.curCol
    dec     esi                             ; esi = targetColOff (0-based)
    xor     eax, eax                        ; lo = 0
    dec     edx                             ; hi = totalVisRows - 1
    xor     ecx, ecx                        ; best = 0
@@vr_bs:
    cmp     eax, edx
    jg      @@vr_got
    lea     r10d, [eax + edx]
    shr     r10d, 1                         ; mid = (lo + hi) >> 1
    lea     r11d, [r10d + r10d*2]
    shl     r11d, 2                         ; mid * 12 (SIZEOF VIS_ROW)
    cmp     DWORD PTR [r9 + r11 + VIS_ROW.logicalLine], ebx
    jg      @@vr_hi
    jl      @@vr_lo
    cmp     DWORD PTR [r9 + r11 + VIS_ROW.startOff], esi
    jg      @@vr_hi
@@vr_lo:
    mov     ecx, r10d                       ; best = mid
    lea     eax, [r10d + 1]                 ; lo = mid + 1
    jmp     @@vr_bs
@@vr_hi:
    lea     edx, [r10d - 1]                 ; hi = mid - 1
    jmp     @@vr_bs

@@use_log_line:
    mov     ecx, g_Ed.curLine
    dec     ecx                             ; 0-based logical line
@@vr_got:
    cmp     ecx, g_Ed.scrollY
    jge     @@chk_bot
    mov     g_Ed.scrollY, ecx
    jmp     @@chk_x
@@chk_bot:
    mov     eax, g_Ed.scrollY
    add     eax, r8d
    dec     eax
    cmp     ecx, eax
    jle     @@chk_x
    mov     eax, ecx
    sub     eax, r8d
    inc     eax
    jns     @@set_sy
    xor     eax, eax
@@set_sy:
    mov     g_Ed.scrollY, eax

@@chk_x:
    cmp     g_Ed.wordWrap, 0
    je      @@do_chk_x
    mov     g_Ed.scrollX, 0
    jmp     @@upd
@@do_chk_x:
    mov     ecx, g_Ed.charW
    test    ecx, ecx
    jle     @@upd
    mov     eax, g_Ed.clientW
    sub     eax, GUTTER_WIDTH + CODE_PAD_X
    jns     @@ew_ok
    xor     eax, eax
@@ew_ok:
    xor     edx, edx
    div     ecx
    test    eax, eax
    jnz     @@vc_ok
    mov     eax, 1
@@vc_ok:
    mov     r8d, eax                        ; visCols
    mov     ecx, g_Ed.curCol
    dec     ecx
    cmp     ecx, g_Ed.scrollX
    jge     @@chk_right
    mov     g_Ed.scrollX, ecx
    jmp     @@upd
@@chk_right:
    mov     eax, g_Ed.scrollX
    add     eax, r8d
    sub     eax, 2
    cmp     ecx, eax
    jle     @@upd
    mov     eax, ecx
    sub     eax, r8d
    add     eax, 4
    jns     @@set_sx
    xor     eax, eax
@@set_sx:
    mov     g_Ed.scrollX, eax

@@upd:
    call    UpdateScrollBars
@@done:
    add     rsp, 28h
    pop     rsi
    pop     rbx
    ret
EnsureCaretVisible ENDP

; =============================================================================
; =============================================================================
Doc_SetTextW PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    sub     rsp, 20h                        ; 8+24+20h = 40h (aligned)
    .allocstack 20h
    .endprolog

    mov     rsi, rcx
    mov     ebx, edx
    mov     ecx, ebx
    call    Doc_EnsureCapacity

    mov     rdi, g_Ed.pDocBuf
    xor     ecx, ecx                        ; dstLen = 0
    xor     edx, edx                        ; i = 0
@@norm:
    cmp     edx, ebx
    jge     @@norm_done
    movzx   eax, WORD PTR [rsi + rdx*2]
    cmp     eax, 0Dh
    jne     @@store_ch
    lea     r8d, [edx + 1]
    cmp     r8d, ebx
    jge     @@cr_to_lf
    cmp     WORD PTR [rsi + r8*2], 0Ah
    je      @@skip_ch
@@cr_to_lf:
    mov     eax, 0Ah
@@store_ch:
    mov     WORD PTR [rdi + rcx*2], ax
    inc     ecx
@@skip_ch:
    inc     edx
    jmp     @@norm

@@norm_done:
    mov     WORD PTR [rdi + rcx*2], 0
    mov     g_Ed.docLen, ecx
    mov     g_Ed.caretPos, 0
    mov     g_Ed.selAnchor, 0
    mov     g_Ed.scrollY, 0
    mov     g_Ed.scrollX, 0
    mov     g_Ed.isDirty, 0

    call    Doc_RebuildLineIndex
    call    UpdateCursorLineCol
    call    UpdateScrollBars
    call    RedrawNow

    add     rsp, 20h
    pop     rdi
    pop     rsi
    pop     rbx
    ret
Doc_SetTextW ENDP

; =============================================================================
; Doc_ReplaceRange(ecx=startPos, edx=endPos, r8=pInsW, r9d=insLen)
; =============================================================================
Doc_ReplaceRange PROC FRAME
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
    sub     rsp, 28h                        ; 8+48+28h = 60h (aligned)
    .allocstack 28h
    .endprolog

    cmp     ecx, edx
    jle     @@ord_ok
    xchg    ecx, edx
@@ord_ok:
    mov     ebx, ecx                        ; ebx = startPos
    mov     ebp, edx                        ; ebp = endPos
    mov     r12, r8                         ; r12 = pInsW
    mov     r13d, r9d                       ; r13d = insLen

    cmp     g_Ed.inUndoRedo, 0
    jne     @@skip_undo_push
    mov     ecx, ebx
    mov     edx, ebp
    sub     edx, ebx                        ; delLen
    xor     r8d, r8d
    mov     r9d, r13d
    mov     QWORD PTR [rsp + 20h], r12      ; 5th arg = pInsW
    call    Undo_Push
@@skip_undo_push:

    mov     eax, g_Ed.docLen
    sub     eax, ebp
    add     eax, ebx
    add     eax, r13d
    mov     ecx, eax
    call    Doc_EnsureCapacity

    mov     rdi, g_Ed.pDocBuf
    mov     ecx, g_Ed.docLen
    sub     ecx, ebp                        ; tailLen = docLen - endPos
    inc     ecx

    lea     eax, [ebx + r13d]               ; dstTailOff = startPos + insLen
    cmp     eax, ebp
    je      @@copy_ins
    jb      @@shift_left

    mov     edx, ecx
    dec     edx
@@shr_loop:
    js      @@copy_ins
    lea     r8d, [ebp + edx]
    movzx   r9d, WORD PTR [rdi + r8*2]
    lea     r10d, [eax + edx]
    mov     WORD PTR [rdi + r10*2], r9w
    dec     edx
    jmp     @@shr_loop

@@shift_left:
    xor     edx, edx
@@shl_loop:
    cmp     edx, ecx
    jge     @@copy_ins
    lea     r8d, [ebp + edx]
    movzx   r9d, WORD PTR [rdi + r8*2]
    lea     r10d, [eax + edx]
    mov     WORD PTR [rdi + r10*2], r9w
    inc     edx
    jmp     @@shl_loop

@@copy_ins:
    test    r13d, r13d
    jle     @@upd_len
    xor     edx, edx
@@ins_loop:
    cmp     edx, r13d
    jge     @@upd_len
    movzx   r9d, WORD PTR [r12 + rdx*2]
    lea     r10d, [ebx + edx]
    mov     WORD PTR [rdi + r10*2], r9w
    inc     edx
    jmp     @@ins_loop

@@upd_len:
    mov     eax, g_Ed.docLen
    sub     eax, ebp
    add     eax, ebx
    add     eax, r13d
    mov     g_Ed.docLen, eax
    mov     WORD PTR [rdi + rax*2], 0

    lea     eax, [ebx + r13d]
    mov     g_Ed.caretPos, eax
    mov     g_Ed.selAnchor, eax

    cmp     g_Ed.isDirty, 0
    jne     @@rr_dirty_ok
    mov     g_Ed.isDirty, 1
    call    UpdateWindowTitle
@@rr_dirty_ok:
    call    Doc_RebuildLineIndex
    call    Doc_RebuildVisualRows
    call    UpdateCursorLineCol
    call    EnsureCaretVisible
    call    RedrawNow

    add     rsp, 28h
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
Doc_ReplaceRange ENDP

; =============================================================================
; Doc_HitTestXY(ecx=mouseX, edx=mouseY) -> eax=docPos
; =============================================================================

; =============================================================================
; =============================================================================

; =============================================================================
; =============================================================================

; =============================================================================
; =============================================================================
ApplyTheme PROC FRAME
    sub     rsp, 28h
    .allocstack 28h
    .endprolog

    mov     eax, g_Ed.themeId
    cmp     eax, 1
    je      @@dark
    cmp     eax, 2
    je      @@warm

    mov     g_Ed.clrBg,         00FFFFFFh
    mov     g_Ed.clrGutterBg,   00FCF8F8h
    mov     g_Ed.clrStatusBg,   00F9F5F1h
    mov     g_Ed.clrCurLineBg,  00FFF6EFh
    mov     g_Ed.clrSelBg,      00FEDBBFh
    mov     g_Ed.clrCaret,      00D84F1Dh
    mov     g_Ed.clrBorder,     00F0E8E2h
    mov     g_Ed.clrLineNum,    008B7464h
    mov     g_Ed.clrLineNumAct, 00D84F1Dh
    mov     g_Ed.clrStatusTxt,  004B3E33h
    mov     g_Ed.clrDefaultTxt, 0031291Eh
    jmp     @@rebuild

@@dark:
    mov     g_Ed.clrBg,         001E1E1Eh
    mov     g_Ed.clrGutterBg,   00252526h
    mov     g_Ed.clrStatusBg,   00302D2Dh
    mov     g_Ed.clrCurLineBg,  002D2A28h
    mov     g_Ed.clrSelBg,      00784F26h
    mov     g_Ed.clrCaret,      00FFFFFFh
    mov     g_Ed.clrBorder,     00423E3Eh
    mov     g_Ed.clrLineNum,    00858585h
    mov     g_Ed.clrLineNumAct, 00C6C6C6h
    mov     g_Ed.clrStatusTxt,  00DCDCDCh
    mov     g_Ed.clrDefaultTxt, 00D4D4D4h
    jmp     @@rebuild

@@warm:
    mov     g_Ed.clrBg,         00E8F6FAh
    mov     g_Ed.clrGutterBg,   00DCECF2h
    mov     g_Ed.clrStatusBg,   00D2E4EBh
    mov     g_Ed.clrCurLineBg,  00D8ECDFh
    mov     g_Ed.clrSelBg,      00B5D8C6h
    mov     g_Ed.clrCaret,      003E6B2Ch
    mov     g_Ed.clrBorder,     00C4D7DFh
    mov     g_Ed.clrLineNum,    006E807Ah
    mov     g_Ed.clrLineNumAct, 002B5E1Fh
    mov     g_Ed.clrStatusTxt,  003B483Ch
    mov     g_Ed.clrDefaultTxt, 0029352Ch

@@rebuild:
    cmp     g_Ed.hBrushBg, 0
    je      @@mk_b
    mov     rcx, g_Ed.hBrushBg
    call    DeleteObject
    mov     rcx, g_Ed.hBrushGutter
    call    DeleteObject
    mov     rcx, g_Ed.hBrushStatus
    call    DeleteObject
    mov     rcx, g_Ed.hBrushCurLine
    call    DeleteObject
    mov     rcx, g_Ed.hBrushSel
    call    DeleteObject
    mov     rcx, g_Ed.hBrushCaret
    call    DeleteObject
    mov     rcx, g_Ed.hPenBorder
    call    DeleteObject
    cmp     g_Ed.hPenGuide, 0
    je      @@del_chev
    mov     rcx, g_Ed.hPenGuide
    call    DeleteObject
@@del_chev:
    cmp     g_hPenChevron, 0
    je      @@mk_b
    mov     rcx, g_hPenChevron
    call    DeleteObject

@@mk_b:
    mov     ecx, g_Ed.clrBg
    call    CreateSolidBrush
    mov     g_Ed.hBrushBg, rax
    mov     ecx, g_Ed.clrGutterBg
    call    CreateSolidBrush
    mov     g_Ed.hBrushGutter, rax
    mov     ecx, g_Ed.clrStatusBg
    call    CreateSolidBrush
    mov     g_Ed.hBrushStatus, rax
    mov     ecx, g_Ed.clrCurLineBg
    call    CreateSolidBrush
    mov     g_Ed.hBrushCurLine, rax
    mov     ecx, g_Ed.clrSelBg
    call    CreateSolidBrush
    mov     g_Ed.hBrushSel, rax
    mov     ecx, g_Ed.clrCaret
    call    CreateSolidBrush
    mov     g_Ed.hBrushCaret, rax
    mov     ecx, PS_SOLID
    mov     edx, 1
    mov     r8d, g_Ed.clrBorder
    call    CreatePen
    mov     g_Ed.hPenBorder, rax
    mov     r8d, 00D5CDC6h
    cmp     g_Ed.themeId, 1
    jne     @@pg_w
    mov     r8d, 0063524Bh
    jmp     @@pg_mk
@@pg_w:
    cmp     g_Ed.themeId, 2
    jne     @@pg_mk
    mov     r8d, 00A7B39Eh
@@pg_mk:
    mov     ecx, PS_DOT
    mov     edx, 1
    call    CreatePen
    mov     g_Ed.hPenGuide, rax

    mov     r8d, 0081776Eh
    cmp     g_Ed.themeId, 1
    jne     @@pc_w
    mov     r8d, 00AFA39Ch
    jmp     @@pc_mk
@@pc_w:
    cmp     g_Ed.themeId, 2
    jne     @@pc_mk
    mov     r8d, 007A856Eh
@@pc_mk:
    mov     ecx, PS_SOLID
    mov     edx, 1
    call    CreatePen
    mov     g_hPenChevron, rax

    call    RedrawNow
    add     rsp, 28h
    ret
ApplyTheme ENDP

; =============================================================================
; =============================================================================
Fold_LineHasOpenBrace PROC FRAME
    sub     rsp, 28h
    .allocstack 28h
    .endprolog
    call    Doc_GetLineSpan
    xor     r8d, r8d                        ; idx
    xor     r9d, r9d
    test    edx, edx
    jle     @@no
@@lp:
    cmp     r8d, edx
    jge     @@chk
    movzx   ecx, WORD PTR [rax + r8*2]
    cmp     ecx, '{'
    jne     @@chk_cl
    inc     r9d
    jmp     @@nx
@@chk_cl:
    cmp     ecx, '}'
    jne     @@nx
    dec     r9d
@@nx:
    inc     r8d
    jmp     @@lp
@@chk:
    test    r9d, r9d
    jle     @@no
    mov     eax, 1
    jmp     @@done
@@no:
    xor     eax, eax
@@done:
    add     rsp, 28h
    ret
Fold_LineHasOpenBrace ENDP

Fold_EnsureBuffer PROC FRAME
    sub     rsp, 28h
    .allocstack 28h
    .endprolog
    cmp     g_Ed.pFoldState, 0
    jne     @@done
    xor     ecx, ecx
    mov     edx, 65536
    mov     r8d, MEM_COMMIT OR MEM_RESERVE
    mov     r9d, PAGE_READWRITE
    call    VirtualAlloc
    mov     g_Ed.pFoldState, rax
    xor     ecx, ecx
    mov     edx, 65536 * 4
    mov     r8d, MEM_COMMIT OR MEM_RESERVE
    mov     r9d, PAGE_READWRITE
    call    VirtualAlloc
    mov     g_Ed.pFoldCount, rax
@@done:
    add     rsp, 28h
    ret
Fold_EnsureBuffer ENDP

Fold_ToggleAtLine PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    push    r12
    .pushreg r12
    sub     rsp, 28h
    .allocstack 28h
    .endprolog

    cmp     g_Ed.enableFolding, 0
    je      @@done
    cmp     ecx, g_Ed.totalLines
    jge     @@done
    mov     ebx, ecx
    call    Fold_EnsureBuffer
    mov     rsi, g_Ed.pFoldState
    test    rsi, rsi
    jz      @@done

    cmp     BYTE PTR [rsi + rbx], 1
    je      @@unfold

    mov     ecx, ebx
    call    Fold_LineHasOpenBrace
    test    eax, eax
    jz      @@done

    xor     r12d, r12d
    mov     edi, ebx
@@find_close:
    cmp     edi, g_Ed.totalLines
    jge     @@done
    mov     ecx, edi
    call    Doc_GetLineSpan
    xor     ecx, ecx
@@ch_lp:
    cmp     ecx, edx
    jge     @@nx_ln
    movzx   r8d, WORD PTR [rax + rcx*2]
    cmp     r8d, '{'
    jne     @@chk_rb
    inc     r12d
    jmp     @@nx_ch
@@chk_rb:
    cmp     r8d, '}'
    jne     @@nx_ch
    test    r12d, r12d
    jle     @@nx_ch
    dec     r12d
    test    r12d, r12d
    jz      @@found_end
@@nx_ch:
    inc     ecx
    jmp     @@ch_lp
@@nx_ln:
    inc     edi
    jmp     @@find_close

@@found_end:
    cmp     edi, ebx
    jle     @@done
    mov     BYTE PTR [rsi + rbx], 1
    mov     rax, g_Ed.pFoldCount
    test    rax, rax
    jz      @@f_cnt_ok
    mov     ecx, edi
    sub     ecx, ebx
    mov     DWORD PTR [rax + rbx*4], ecx
@@f_cnt_ok:
    lea     ecx, [ebx + 1]
@@hide_lp:
    cmp     ecx, edi
    jg      @@redraw
    mov     BYTE PTR [rsi + rcx], 2
    inc     ecx
    jmp     @@hide_lp

@@unfold:
    mov     BYTE PTR [rsi + rbx], 0
    lea     ecx, [ebx + 1]
@@show_lp:
    cmp     ecx, g_Ed.totalLines
    jge     @@redraw
    cmp     BYTE PTR [rsi + rcx], 2
    jne     @@redraw
    mov     BYTE PTR [rsi + rcx], 0
    inc     ecx
    jmp     @@show_lp

@@redraw:
    call    Doc_RebuildVisualRows
    call    UpdateScrollBars
    call    RedrawNow
@@done:
    add     rsp, 28h
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbx
    ret
Fold_ToggleAtLine ENDP

; =============================================================================
; =============================================================================
SettingsDlgProc PROC FRAME
    push    rbx
    .pushreg rbx
    sub     rsp, 30h
    .allocstack 30h
    .endprolog

    mov     rbx, rcx
    cmp     edx, WM_INITDIALOG
    je      @@s_init
    cmp     edx, WM_COMMAND
    je      @@s_cmd
    cmp     edx, WM_CLOSE
    je      @@s_cancel
    xor     eax, eax
    jmp     @@done

@@s_init:
    mov     ecx, STR_SET_TITLE
    call    UI_GetStr
    mov     rcx, rbx
    mov     rdx, rax
    call    SetWindowTextW
    mov     ecx, STR_SET_GRP_EDIT
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDC_GRP_EDIT
    mov     r8, rax
    call    SetDlgItemTextW
    mov     ecx, STR_SET_FOLD
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDC_CHK_FOLDING
    mov     r8, rax
    call    SetDlgItemTextW
    mov     ecx, STR_SET_WRAP
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDC_CHK_SETWRAP
    mov     r8, rax
    call    SetDlgItemTextW
    mov     ecx, STR_SET_GUIDES
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDC_CHK_GUIDES
    mov     r8, rax
    call    SetDlgItemTextW
    mov     ecx, STR_SET_GRP_TAB
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDC_GRP_TAB
    mov     r8, rax
    call    SetDlgItemTextW
    mov     ecx, STR_SET_TAB2
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDC_RAD_TAB2
    mov     r8, rax
    call    SetDlgItemTextW
    mov     ecx, STR_SET_TAB4
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDC_RAD_TAB4
    mov     r8, rax
    call    SetDlgItemTextW
    mov     ecx, STR_SET_GRP_THEME
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDC_GRP_THEME
    mov     r8, rax
    call    SetDlgItemTextW
    mov     ecx, STR_SET_TH_LIGHT
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDC_RAD_THEME_LIGHT
    mov     r8, rax
    call    SetDlgItemTextW
    mov     ecx, STR_SET_TH_DARK
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDC_RAD_THEME_DARK
    mov     r8, rax
    call    SetDlgItemTextW
    mov     ecx, STR_SET_TH_WARM
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDC_RAD_THEME_WARM
    mov     r8, rax
    call    SetDlgItemTextW
    mov     ecx, STR_SET_GRP_ASSOC
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDC_GRP_ASSOC
    mov     r8, rax
    call    SetDlgItemTextW
    mov     ecx, STR_SET_BTN_REG
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDC_BTN_REG_ASSOC
    mov     r8, rax
    call    SetDlgItemTextW
    mov     ecx, STR_SET_BTN_UNREG
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDC_BTN_UNREG_ASSOC
    mov     r8, rax
    call    SetDlgItemTextW
    mov     ecx, STR_SET_BTN_FONT
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDC_BTN_SETFONT
    mov     r8, rax
    call    SetDlgItemTextW
    mov     ecx, STR_SET_BTN_OK
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDOK
    mov     r8, rax
    call    SetDlgItemTextW
    mov     ecx, STR_SET_BTN_CANCEL
    call    UI_GetStr
    mov     rcx, rbx
    mov     edx, IDCANCEL
    mov     r8, rax
    call    SetDlgItemTextW

    mov     rcx, rbx
    mov     edx, IDC_CHK_FOLDING
    mov     r8d, g_Ed.enableFolding
    call    CheckDlgButton
    mov     rcx, rbx
    mov     edx, IDC_CHK_SETWRAP
    mov     r8d, g_Ed.wordWrap
    call    CheckDlgButton
    mov     rcx, rbx
    mov     edx, IDC_CHK_GUIDES
    mov     r8d, g_Ed.showGuides
    call    CheckDlgButton

    mov     edx, IDC_RAD_TAB4
    cmp     g_Ed.tabWidth, 2
    jne     @@st_tab
    mov     edx, IDC_RAD_TAB2
@@st_tab:
    mov     rcx, rbx
    mov     r8d, 1
    call    CheckDlgButton

    mov     edx, IDC_RAD_THEME_LIGHT
    cmp     g_Ed.themeId, 1
    jne     @@st_t2
    mov     edx, IDC_RAD_THEME_DARK
    jmp     @@st_tgo
@@st_t2:
    cmp     g_Ed.themeId, 2
    jne     @@st_tgo
    mov     edx, IDC_RAD_THEME_WARM
@@st_tgo:
    mov     rcx, rbx
    mov     r8d, 1
    call    CheckDlgButton

    ; Initialize 6 file association checkboxes from g_Ed.assocMask (default all checked = 3Fh)
    mov     eax, g_Ed.assocMask
    mov     DWORD PTR [rsp + 28h], eax
    mov     edx, IDC_CHK_AS_TXT
    test    DWORD PTR [rsp + 28h], 1
    setnz   r8b
    movzx   r8d, r8b
    mov     rcx, rbx
    call    CheckDlgButton
    mov     edx, IDC_CHK_AS_JSON
    test    DWORD PTR [rsp + 28h], 2
    setnz   r8b
    movzx   r8d, r8b
    mov     rcx, rbx
    call    CheckDlgButton
    mov     edx, IDC_CHK_AS_XML
    test    DWORD PTR [rsp + 28h], 4
    setnz   r8b
    movzx   r8d, r8b
    mov     rcx, rbx
    call    CheckDlgButton
    mov     edx, IDC_CHK_AS_CODE
    test    DWORD PTR [rsp + 28h], 8
    setnz   r8b
    movzx   r8d, r8b
    mov     rcx, rbx
    call    CheckDlgButton
    mov     edx, IDC_CHK_AS_SQL
    test    DWORD PTR [rsp + 28h], 16
    setnz   r8b
    movzx   r8d, r8b
    mov     rcx, rbx
    call    CheckDlgButton
    mov     edx, IDC_CHK_AS_WEB
    test    DWORD PTR [rsp + 28h], 32
    setnz   r8b
    movzx   r8d, r8b
    mov     rcx, rbx
    call    CheckDlgButton

    mov     eax, 1
    jmp     @@done

@@s_cmd:
    movzx   eax, r8w
    cmp     eax, IDC_BTN_SETFONT
    je      @@s_font
    cmp     eax, IDC_BTN_REG_ASSOC
    je      @@s_reg_assoc
    cmp     eax, IDC_BTN_UNREG_ASSOC
    je      @@s_unreg_assoc
    cmp     eax, IDOK
    je      @@s_ok
    cmp     eax, IDCANCEL
    je      @@s_cancel
    xor     eax, eax
    jmp     @@done

@@s_font:
    call    Cmd_ChooseFont
    mov     eax, 1
    jmp     @@done

@@s_reg_assoc:
    mov     DWORD PTR [rsp + 28h], 0
    mov     rcx, rbx
    mov     edx, IDC_CHK_AS_TXT
    call    IsDlgButtonChecked
    cmp     eax, BST_CHECKED
    jne     @@sa_b1
    or      DWORD PTR [rsp + 28h], 1
@@sa_b1:
    mov     rcx, rbx
    mov     edx, IDC_CHK_AS_JSON
    call    IsDlgButtonChecked
    cmp     eax, BST_CHECKED
    jne     @@sa_b2
    or      DWORD PTR [rsp + 28h], 2
@@sa_b2:
    mov     rcx, rbx
    mov     edx, IDC_CHK_AS_XML
    call    IsDlgButtonChecked
    cmp     eax, BST_CHECKED
    jne     @@sa_b3
    or      DWORD PTR [rsp + 28h], 4
@@sa_b3:
    mov     rcx, rbx
    mov     edx, IDC_CHK_AS_CODE
    call    IsDlgButtonChecked
    cmp     eax, BST_CHECKED
    jne     @@sa_b4
    or      DWORD PTR [rsp + 28h], 8
@@sa_b4:
    mov     rcx, rbx
    mov     edx, IDC_CHK_AS_SQL
    call    IsDlgButtonChecked
    cmp     eax, BST_CHECKED
    jne     @@sa_b5
    or      DWORD PTR [rsp + 28h], 16
@@sa_b5:
    mov     rcx, rbx
    mov     edx, IDC_CHK_AS_WEB
    call    IsDlgButtonChecked
    cmp     eax, BST_CHECKED
    jne     @@sa_go
    or      DWORD PTR [rsp + 28h], 32
@@sa_go:
    mov     ecx, DWORD PTR [rsp + 28h]
    mov     g_Ed.assocMask, ecx
    call    Assoc_ApplyMask
    call    Settings_Save
    mov     ecx, STR_ASSOC_REG_OK
    call    UI_GetStr
    mov     QWORD PTR [rsp + 20h], rax
    mov     ecx, STR_SET_TITLE
    call    UI_GetStr
    mov     r8, rax
    mov     rdx, QWORD PTR [rsp + 20h]
    mov     rcx, rbx
    mov     r9d, MB_OK OR MB_ICONINFORMATION
    call    MessageBoxW
    mov     eax, 1
    jmp     @@done

@@s_unreg_assoc:
    mov     g_Ed.assocMask, 0
    call    Assoc_UnregisterAll
    call    Settings_Save
    mov     rcx, rbx
    mov     edx, IDC_CHK_AS_TXT
    xor     r8d, r8d
    call    CheckDlgButton
    mov     rcx, rbx
    mov     edx, IDC_CHK_AS_JSON
    xor     r8d, r8d
    call    CheckDlgButton
    mov     rcx, rbx
    mov     edx, IDC_CHK_AS_XML
    xor     r8d, r8d
    call    CheckDlgButton
    mov     rcx, rbx
    mov     edx, IDC_CHK_AS_CODE
    xor     r8d, r8d
    call    CheckDlgButton
    mov     rcx, rbx
    mov     edx, IDC_CHK_AS_SQL
    xor     r8d, r8d
    call    CheckDlgButton
    mov     rcx, rbx
    mov     edx, IDC_CHK_AS_WEB
    xor     r8d, r8d
    call    CheckDlgButton
    mov     ecx, STR_ASSOC_UNREG_OK
    call    UI_GetStr
    mov     QWORD PTR [rsp + 20h], rax
    mov     ecx, STR_SET_TITLE
    call    UI_GetStr
    mov     r8, rax
    mov     rdx, QWORD PTR [rsp + 20h]
    mov     rcx, rbx
    mov     r9d, MB_OK OR MB_ICONINFORMATION
    call    MessageBoxW
    mov     eax, 1
    jmp     @@done

@@s_ok:
    mov     rcx, rbx
    mov     edx, IDC_CHK_FOLDING
    call    IsDlgButtonChecked
    xor     ecx, ecx
    cmp     eax, BST_CHECKED
    jne     @@set_f
    mov     ecx, 1
@@set_f:
    mov     g_Ed.enableFolding, ecx

    mov     rcx, rbx
    mov     edx, IDC_CHK_SETWRAP
    call    IsDlgButtonChecked
    xor     ecx, ecx
    cmp     eax, BST_CHECKED
    jne     @@set_w
    mov     ecx, 1
@@set_w:
    mov     g_Ed.wordWrap, ecx

    mov     rcx, rbx
    mov     edx, IDC_CHK_GUIDES
    call    IsDlgButtonChecked
    xor     ecx, ecx
    cmp     eax, BST_CHECKED
    jne     @@set_g
    mov     ecx, 1
@@set_g:
    mov     g_Ed.showGuides, ecx

    mov     rcx, rbx
    mov     edx, IDC_RAD_TAB2
    call    IsDlgButtonChecked
    mov     ecx, 4
    cmp     eax, BST_CHECKED
    jne     @@set_tw
    mov     ecx, 2
@@set_tw:
    mov     g_Ed.tabWidth, ecx

    mov     rcx, rbx
    mov     edx, IDC_RAD_THEME_DARK
    call    IsDlgButtonChecked
    cmp     eax, BST_CHECKED
    jne     @@chk_tw
    mov     g_Ed.themeId, 1
    jmp     @@apply_all
@@chk_tw:
    mov     rcx, rbx
    mov     edx, IDC_RAD_THEME_WARM
    call    IsDlgButtonChecked
    cmp     eax, BST_CHECKED
    jne     @@set_tl
    mov     g_Ed.themeId, 2
    jmp     @@apply_all
@@set_tl:
    mov     g_Ed.themeId, 0

@@apply_all:
    call    ApplyTheme
    call    Settings_Save
    call    Doc_RebuildVisualRows
    call    UpdateMenuChecks
    call    UpdateScrollBars
    call    RedrawNow
    mov     rcx, rbx
    mov     edx, IDOK
    call    EndDialog
    mov     eax, 1
    jmp     @@done

@@s_cancel:
    mov     rcx, rbx
    mov     edx, IDCANCEL
    call    EndDialog
    mov     eax, 1

@@done:
    add     rsp, 30h
    pop     rbx
    ret
SettingsDlgProc ENDP

Settings_Save PROC FRAME
    push    rbx
    .pushreg rbx
    sub     rsp, 60h                        ; 8 + 8 + 60h = 70h (aligned)
    .allocstack 60h
    .endprolog

    mov     rcx, HKEY_CURRENT_USER
    lea     rdx, szRegKey
    xor     r8d, r8d
    xor     r9d, r9d
    mov     DWORD PTR [rsp + 20h], 0
    mov     DWORD PTR [rsp + 28h], KEY_WRITE
    mov     QWORD PTR [rsp + 30h], 0
    lea     rax, [rsp + 48h]                ; &hKey
    mov     QWORD PTR [rsp + 38h], rax
    mov     QWORD PTR [rsp + 40h], 0
    call    RegCreateKeyExW
    test    eax, eax
    jnz     @@done
    mov     rbx, QWORD PTR [rsp + 48h]

    lea     rcx, g_Ed.curLogFont.lfFaceName
    call    lstrlenW
    inc     eax
    shl     eax, 1                          ; byte len incl null
    mov     rcx, rbx
    lea     rdx, szRegFontName
    xor     r8d, r8d
    mov     r9d, REG_SZ
    lea     r10, g_Ed.curLogFont.lfFaceName
    mov     QWORD PTR [rsp + 20h], r10
    mov     DWORD PTR [rsp + 28h], eax
    call    RegSetValueExW

    mov     eax, g_Ed.curLogFont.lfHeight
    mov     DWORD PTR [rsp + 50h], eax
    mov     rcx, rbx
    lea     rdx, szRegFontHeight
    xor     r8d, r8d
    mov     r9d, REG_DWORD
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    mov     DWORD PTR [rsp + 28h], 4
    call    RegSetValueExW

    mov     eax, g_Ed.curLogFont.lfWeight
    mov     DWORD PTR [rsp + 50h], eax
    mov     rcx, rbx
    lea     rdx, szRegFontWeight
    xor     r8d, r8d
    mov     r9d, REG_DWORD
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    mov     DWORD PTR [rsp + 28h], 4
    call    RegSetValueExW

    movzx   eax, g_Ed.curLogFont.lfItalic
    mov     DWORD PTR [rsp + 50h], eax
    mov     rcx, rbx
    lea     rdx, szRegFontItalic
    xor     r8d, r8d
    mov     r9d, REG_DWORD
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    mov     DWORD PTR [rsp + 28h], 4
    call    RegSetValueExW

    mov     eax, g_Ed.wordWrap
    mov     DWORD PTR [rsp + 50h], eax
    mov     rcx, rbx
    lea     rdx, szRegWordWrap
    xor     r8d, r8d
    mov     r9d, REG_DWORD
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    mov     DWORD PTR [rsp + 28h], 4
    call    RegSetValueExW

    mov     eax, g_Ed.uiLang
    mov     DWORD PTR [rsp + 50h], eax
    mov     rcx, rbx
    lea     rdx, szRegUiLang
    xor     r8d, r8d
    mov     r9d, REG_DWORD
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    mov     DWORD PTR [rsp + 28h], 4
    call    RegSetValueExW

    mov     eax, g_Ed.winW
    mov     DWORD PTR [rsp + 50h], eax
    mov     rcx, rbx
    lea     rdx, szRegWinW
    xor     r8d, r8d
    mov     r9d, REG_DWORD
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    mov     DWORD PTR [rsp + 28h], 4
    call    RegSetValueExW

    mov     eax, g_Ed.winH
    mov     DWORD PTR [rsp + 50h], eax
    mov     rcx, rbx
    lea     rdx, szRegWinH
    xor     r8d, r8d
    mov     r9d, REG_DWORD
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    mov     DWORD PTR [rsp + 28h], 4
    call    RegSetValueExW

    mov     eax, g_Ed.assocMask
    mov     DWORD PTR [rsp + 50h], eax
    mov     rcx, rbx
    lea     rdx, szRegAssocMask
    xor     r8d, r8d
    mov     r9d, REG_DWORD
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    mov     DWORD PTR [rsp + 28h], 4
    call    RegSetValueExW

    mov     eax, g_Ed.enableFolding
    mov     DWORD PTR [rsp + 50h], eax
    mov     rcx, rbx
    lea     rdx, szRegFolding
    xor     r8d, r8d
    mov     r9d, REG_DWORD
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    mov     DWORD PTR [rsp + 28h], 4
    call    RegSetValueExW

    mov     eax, g_Ed.tabWidth
    mov     DWORD PTR [rsp + 50h], eax
    mov     rcx, rbx
    lea     rdx, szRegTabWidth
    xor     r8d, r8d
    mov     r9d, REG_DWORD
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    mov     DWORD PTR [rsp + 28h], 4
    call    RegSetValueExW

    mov     eax, g_Ed.showGuides
    mov     DWORD PTR [rsp + 50h], eax
    mov     rcx, rbx
    lea     rdx, szRegGuides
    xor     r8d, r8d
    mov     r9d, REG_DWORD
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    mov     DWORD PTR [rsp + 28h], 4
    call    RegSetValueExW

    mov     eax, g_Ed.themeId
    mov     DWORD PTR [rsp + 50h], eax
    mov     rcx, rbx
    lea     rdx, szRegTheme
    xor     r8d, r8d
    mov     r9d, REG_DWORD
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    mov     DWORD PTR [rsp + 28h], 4
    call    RegSetValueExW

    mov     rcx, rbx
    call    RegCloseKey
@@done:
    add     rsp, 60h
    pop     rbx
    ret
Settings_Save ENDP

Settings_Load PROC FRAME
    push    rbx
    .pushreg rbx
    sub     rsp, 60h                        ; 8 + 8 + 60h = 70h (aligned)
    .allocstack 60h
    .endprolog

    mov     rcx, HKEY_CURRENT_USER
    lea     rdx, szRegKey
    xor     r8d, r8d
    mov     r9d, KEY_READ
    lea     rax, [rsp + 48h]                ; &hKey
    mov     QWORD PTR [rsp + 20h], rax
    call    RegOpenKeyExW
    test    eax, eax
    jnz     @@done
    mov     rbx, QWORD PTR [rsp + 48h]

    mov     DWORD PTR [rsp + 54h], 64       ; cbData = 32 wchars
    mov     rcx, rbx
    lea     rdx, szRegFontName
    xor     r8d, r8d
    xor     r9d, r9d
    lea     rax, g_Ed.curLogFont.lfFaceName
    mov     QWORD PTR [rsp + 20h], rax
    lea     rax, [rsp + 54h]
    mov     QWORD PTR [rsp + 28h], rax
    call    RegQueryValueExW

    mov     DWORD PTR [rsp + 54h], 4
    mov     rcx, rbx
    lea     rdx, szRegFontHeight
    xor     r8d, r8d
    xor     r9d, r9d
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    lea     rax, [rsp + 54h]
    mov     QWORD PTR [rsp + 28h], rax
    call    RegQueryValueExW
    test    eax, eax
    jnz     @@rd_wt
    mov     eax, DWORD PTR [rsp + 50h]
    cmp     eax, -60
    jl      @@rd_wt
    cmp     eax, -8
    jg      @@rd_wt
    mov     g_Ed.curLogFont.lfHeight, eax

@@rd_wt:
    mov     DWORD PTR [rsp + 54h], 4
    mov     rcx, rbx
    lea     rdx, szRegFontWeight
    xor     r8d, r8d
    xor     r9d, r9d
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    lea     rax, [rsp + 54h]
    mov     QWORD PTR [rsp + 28h], rax
    call    RegQueryValueExW
    test    eax, eax
    jnz     @@rd_it
    mov     eax, DWORD PTR [rsp + 50h]
    mov     g_Ed.curLogFont.lfWeight, eax

@@rd_it:
    mov     DWORD PTR [rsp + 54h], 4
    mov     rcx, rbx
    lea     rdx, szRegFontItalic
    xor     r8d, r8d
    xor     r9d, r9d
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    lea     rax, [rsp + 54h]
    mov     QWORD PTR [rsp + 28h], rax
    call    RegQueryValueExW
    test    eax, eax
    jnz     @@rd_ww
    mov     al, BYTE PTR [rsp + 50h]
    mov     g_Ed.curLogFont.lfItalic, al

@@rd_ww:
    mov     DWORD PTR [rsp + 54h], 4
    mov     rcx, rbx
    lea     rdx, szRegWordWrap
    xor     r8d, r8d
    xor     r9d, r9d
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    lea     rax, [rsp + 54h]
    mov     QWORD PTR [rsp + 28h], rax
    call    RegQueryValueExW
    test    eax, eax
    jnz     @@close_k
    mov     eax, DWORD PTR [rsp + 50h]
    and     eax, 1
    mov     g_Ed.wordWrap, eax

    mov     DWORD PTR [rsp + 54h], 4
    mov     rcx, rbx
    lea     rdx, szRegUiLang
    xor     r8d, r8d
    xor     r9d, r9d
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    lea     rax, [rsp + 54h]
    mov     QWORD PTR [rsp + 28h], rax
    call    RegQueryValueExW
    test    eax, eax
    jnz     @@sl_ul_skip
    mov     eax, DWORD PTR [rsp + 50h]
    cmp     eax, UI_LANG_COUNT - 1
    jbe     @@sl_ul_ok
    xor     eax, eax
@@sl_ul_ok:
    mov     g_Ed.uiLang, eax
@@sl_ul_skip:
    mov     DWORD PTR [rsp + 54h], 4
    mov     rcx, rbx
    lea     rdx, szRegWinW
    xor     r8d, r8d
    xor     r9d, r9d
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    lea     rax, [rsp + 54h]
    mov     QWORD PTR [rsp + 28h], rax
    call    RegQueryValueExW
    test    eax, eax
    jnz     @@sl_wh_skip
    mov     eax, DWORD PTR [rsp + 50h]
    cmp     eax, 640
    jl      @@sl_wh_skip
    cmp     eax, 3840
    jg      @@sl_wh_skip
    mov     g_Ed.winW, eax
@@sl_wh_skip:
    mov     DWORD PTR [rsp + 54h], 4
    mov     rcx, rbx
    lea     rdx, szRegWinH
    xor     r8d, r8d
    xor     r9d, r9d
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    lea     rax, [rsp + 54h]
    mov     QWORD PTR [rsp + 28h], rax
    call    RegQueryValueExW
    test    eax, eax
    jnz     @@sl_am_skip
    mov     eax, DWORD PTR [rsp + 50h]
    cmp     eax, 460
    jl      @@sl_am_skip
    cmp     eax, 2160
    jg      @@sl_am_skip
    mov     g_Ed.winH, eax
@@sl_am_skip:
    mov     DWORD PTR [rsp + 54h], 4
    mov     rcx, rbx
    lea     rdx, szRegAssocMask
    xor     r8d, r8d
    xor     r9d, r9d
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    lea     rax, [rsp + 54h]
    mov     QWORD PTR [rsp + 28h], rax
    call    RegQueryValueExW
    test    eax, eax
    jnz     @@sl_am_end
    mov     eax, DWORD PTR [rsp + 50h]
    and     eax, 3Fh
    mov     g_Ed.assocMask, eax
@@sl_am_end:

    mov     DWORD PTR [rsp + 54h], 4
    mov     rcx, rbx
    lea     rdx, szRegFolding
    xor     r8d, r8d
    xor     r9d, r9d
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    lea     rax, [rsp + 54h]
    mov     QWORD PTR [rsp + 28h], rax
    call    RegQueryValueExW
    test    eax, eax
    jnz     @@ld_tab
    mov     eax, DWORD PTR [rsp + 50h]
    and     eax, 1
    mov     g_Ed.enableFolding, eax

@@ld_tab:
    mov     DWORD PTR [rsp + 54h], 4
    mov     rcx, rbx
    lea     rdx, szRegTabWidth
    xor     r8d, r8d
    xor     r9d, r9d
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    lea     rax, [rsp + 54h]
    mov     QWORD PTR [rsp + 28h], rax
    call    RegQueryValueExW
    test    eax, eax
    jnz     @@ld_th
    mov     eax, DWORD PTR [rsp + 50h]
    cmp     eax, 2
    je      @@tab_ok
    mov     eax, 4
@@tab_ok:
    mov     g_Ed.tabWidth, eax

@@ld_th:
    mov     DWORD PTR [rsp + 54h], 4
    mov     rcx, rbx
    lea     rdx, szRegTheme
    xor     r8d, r8d
    xor     r9d, r9d
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    lea     rax, [rsp + 54h]
    mov     QWORD PTR [rsp + 28h], rax
    call    RegQueryValueExW
    test    eax, eax
    jnz     @@close_k
    mov     eax, DWORD PTR [rsp + 50h]
    cmp     eax, 2
    ja      @@close_k
    mov     g_Ed.themeId, eax

    mov     DWORD PTR [rsp + 54h], 4
    mov     rcx, rbx
    lea     rdx, szRegGuides
    xor     r8d, r8d
    xor     r9d, r9d
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 20h], rax
    lea     rax, [rsp + 54h]
    mov     QWORD PTR [rsp + 28h], rax
    call    RegQueryValueExW
    test    eax, eax
    jnz     @@close_k
    mov     eax, DWORD PTR [rsp + 50h]
    and     eax, 1
    mov     g_Ed.showGuides, eax

@@close_k:
    mov     rcx, rbx
    call    RegCloseKey
@@done:
    add     rsp, 60h
    pop     rbx
    ret
Settings_Load ENDP

; =============================================================================
; =============================================================================
Undo_FreeEntry PROC FRAME
    push    rbx
    .pushreg rbx
    sub     rsp, 20h
    .allocstack 20h
    .endprolog
    mov     rbx, rcx
    mov     rcx, QWORD PTR [rbx + UNDO_ENTRY.pDelBuf]
    test    rcx, rcx
    jz      @@f_ins
    xor     edx, edx
    mov     r8d, MEM_RELEASE
    call    VirtualFree
    mov     QWORD PTR [rbx + UNDO_ENTRY.pDelBuf], 0
@@f_ins:
    mov     rcx, QWORD PTR [rbx + UNDO_ENTRY.pInsBuf]
    test    rcx, rcx
    jz      @@done
    xor     edx, edx
    mov     r8d, MEM_RELEASE
    call    VirtualFree
    mov     QWORD PTR [rbx + UNDO_ENTRY.pInsBuf], 0
@@done:
    add     rsp, 20h
    pop     rbx
    ret
Undo_FreeEntry ENDP

Undo_ClearRedo PROC FRAME
    push    rbx
    .pushreg rbx
    sub     rsp, 20h
    .allocstack 20h
    .endprolog
    xor     ebx, ebx
@@lp:
    cmp     ebx, g_Ed.redoCount
    jge     @@fin
    mov     eax, ebx
    imul    eax, SIZEOF UNDO_ENTRY
    lea     rcx, g_RedoStack
    add     rcx, rax
    call    Undo_FreeEntry
    inc     ebx
    jmp     @@lp
@@fin:
    mov     g_Ed.redoCount, 0
    add     rsp, 20h
    pop     rbx
    ret
Undo_ClearRedo ENDP

Undo_ClearAll PROC FRAME
    push    rbx
    .pushreg rbx
    sub     rsp, 20h
    .allocstack 20h
    .endprolog
    xor     ebx, ebx
@@lp:
    cmp     ebx, g_Ed.undoCount
    jge     @@fin
    mov     eax, ebx
    imul    eax, SIZEOF UNDO_ENTRY
    lea     rcx, g_UndoStack
    add     rcx, rax
    call    Undo_FreeEntry
    inc     ebx
    jmp     @@lp
@@fin:
    mov     g_Ed.undoCount, 0
    call    Undo_ClearRedo
    add     rsp, 20h
    pop     rbx
    ret
Undo_ClearAll ENDP

; AllocCopyW(rcx=pSrc, edx=wlen) -> rax=pCopy (or 0 if wlen==0)
AllocCopyW PROC FRAME
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    push    rbx
    .pushreg rbx
    sub     rsp, 20h                        ; 8 + 24 + 20h = 40h (aligned)
    .allocstack 20h
    .endprolog
    test    edx, edx
    jle     @@ret0
    mov     rsi, rcx
    mov     ebx, edx
    xor     ecx, ecx
    lea     edx, [rbx + 1]
    shl     edx, 1
    mov     r8d, MEM_COMMIT OR MEM_RESERVE
    mov     r9d, PAGE_READWRITE
    call    VirtualAlloc
    test    rax, rax
    jz      @@done
    mov     rdi, rax
    mov     ecx, ebx
    rep     movsw
    mov     WORD PTR [rdi], 0
    jmp     @@done
@@ret0:
    xor     eax, eax
@@done:
    add     rsp, 20h
    pop     rbx
    pop     rdi
    pop     rsi
    ret
AllocCopyW ENDP

; Undo_Push(ecx=pos, edx=delLen, r8=pDelSrc, r9d=insLen, [rsp+28h]=pInsSrc)
Undo_Push PROC FRAME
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
    sub     rsp, 28h                        ; 8 + 48 + 28h = 60h (aligned)
    .allocstack 28h
    .endprolog

    ; 5th arg at entry [rsp+28h], shifted by 48 + 40 = 88 (58h) -> [rsp + 80h]
    mov     r14, QWORD PTR [rsp + 80h]      ; pInsSrc
    mov     ebx, ecx                        ; pos
    mov     r12d, edx                       ; delLen
    mov     rsi, r8                         ; pDelSrc
    mov     r13d, r9d                       ; insLen

    call    Undo_ClearRedo

    cmp     g_Ed.undoCount, MAX_UNDO_STEPS
    jl      @@push_slot
    lea     rcx, g_UndoStack
    call    Undo_FreeEntry
    lea     rdi, g_UndoStack
    lea     rsi, [rdi + SIZEOF UNDO_ENTRY]
    mov     ecx, (MAX_UNDO_STEPS - 1) * SIZEOF UNDO_ENTRY
    rep     movsb
    dec     g_Ed.undoCount
    mov     rsi, r8                         ; restore pDelSrc (Wait: reload via saved? Save in rbp!)
@@push_slot:
    mov     eax, g_Ed.undoCount
    imul    eax, SIZEOF UNDO_ENTRY
    lea     rdi, g_UndoStack
    add     rdi, rax

    mov     DWORD PTR [rdi + UNDO_ENTRY.pos], ebx
    mov     DWORD PTR [rdi + UNDO_ENTRY.delLen], r12d
    mov     DWORD PTR [rdi + UNDO_ENTRY.insLen], r13d

    mov     rcx, g_Ed.pDocBuf
    lea     rcx, [rcx + rbx*2]
    mov     edx, r12d
    call    AllocCopyW
    mov     QWORD PTR [rdi + UNDO_ENTRY.pDelBuf], rax

    mov     rcx, r14
    mov     edx, r13d
    call    AllocCopyW
    mov     QWORD PTR [rdi + UNDO_ENTRY.pInsBuf], rax

    inc     g_Ed.undoCount

    add     rsp, 28h
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbx
    ret
Undo_Push ENDP

Cmd_Undo PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    sub     rsp, 20h                        ; 8 + 24 + 20h = 40h (aligned)
    .allocstack 20h
    .endprolog

    cmp     g_Ed.undoCount, 0
    jle     @@done
    dec     g_Ed.undoCount
    mov     eax, g_Ed.undoCount
    imul    eax, SIZEOF UNDO_ENTRY
    lea     rsi, g_UndoStack
    add     rsi, rax                        ; rsi = popped undo entry

    cmp     g_Ed.redoCount, MAX_UNDO_STEPS
    jl      @@mv_redo
    lea     rcx, g_RedoStack
    call    Undo_FreeEntry
    lea     rdi, g_RedoStack
    lea     rcx, [rdi + SIZEOF UNDO_ENTRY]
    mov     edx, (MAX_UNDO_STEPS - 1) * SIZEOF UNDO_ENTRY
@@sh_r:
    mov     al, BYTE PTR [rcx]
    mov     BYTE PTR [rdi], al
    inc     rcx
    inc     rdi
    dec     edx
    jnz     @@sh_r
    dec     g_Ed.redoCount
@@mv_redo:
    mov     eax, g_Ed.redoCount
    imul    eax, SIZEOF UNDO_ENTRY
    lea     rdi, g_RedoStack
    add     rdi, rax
    mov     rax, QWORD PTR [rsi]
    mov     QWORD PTR [rdi], rax
    mov     rax, QWORD PTR [rsi + 8]
    mov     QWORD PTR [rdi + 8], rax
    mov     rax, QWORD PTR [rsi + 16]
    mov     QWORD PTR [rdi + 16], rax
    mov     rax, QWORD PTR [rsi + 24]
    mov     QWORD PTR [rdi + 24], rax
    inc     g_Ed.redoCount

    mov     g_Ed.inUndoRedo, 1
    mov     ecx, DWORD PTR [rdi + UNDO_ENTRY.pos]
    mov     edx, ecx
    add     edx, DWORD PTR [rdi + UNDO_ENTRY.insLen]
    mov     r8, QWORD PTR [rdi + UNDO_ENTRY.pDelBuf]
    mov     r9d, DWORD PTR [rdi + UNDO_ENTRY.delLen]
    call    Doc_ReplaceRange
    mov     g_Ed.inUndoRedo, 0

@@done:
    add     rsp, 20h
    pop     rdi
    pop     rsi
    pop     rbx
    ret
Cmd_Undo ENDP

Cmd_Redo PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    sub     rsp, 20h
    .allocstack 20h
    .endprolog

    cmp     g_Ed.redoCount, 0
    jle     @@done
    dec     g_Ed.redoCount
    mov     eax, g_Ed.redoCount
    imul    eax, SIZEOF UNDO_ENTRY
    lea     rsi, g_RedoStack
    add     rsi, rax

    mov     eax, g_Ed.undoCount
    cmp     eax, MAX_UNDO_STEPS
    jge     @@done
    imul    eax, SIZEOF UNDO_ENTRY
    lea     rdi, g_UndoStack
    add     rdi, rax
    mov     rax, QWORD PTR [rsi]
    mov     QWORD PTR [rdi], rax
    mov     rax, QWORD PTR [rsi + 8]
    mov     QWORD PTR [rdi + 8], rax
    mov     rax, QWORD PTR [rsi + 16]
    mov     QWORD PTR [rdi + 16], rax
    mov     rax, QWORD PTR [rsi + 24]
    mov     QWORD PTR [rdi + 24], rax
    inc     g_Ed.undoCount

    mov     g_Ed.inUndoRedo, 1
    mov     ecx, DWORD PTR [rdi + UNDO_ENTRY.pos]
    mov     edx, ecx
    add     edx, DWORD PTR [rdi + UNDO_ENTRY.delLen]
    mov     r8, QWORD PTR [rdi + UNDO_ENTRY.pInsBuf]
    mov     r9d, DWORD PTR [rdi + UNDO_ENTRY.insLen]
    call    Doc_ReplaceRange
    mov     g_Ed.inUndoRedo, 0

@@done:
    add     rsp, 20h
    pop     rdi
    pop     rsi
    pop     rbx
    ret
Cmd_Redo ENDP

; =============================================================================
; =============================================================================
CharClassW PROC
    cmp     cx, ' '
    je      @@ws
    cmp     cx, 09h
    je      @@ws
    cmp     cx, 2E80h
    jae     @@cjk
    cmp     cx, '0'
    jb      @@other
    cmp     cx, '9'
    jbe     @@word
    cmp     cx, 'A'
    jb      @@other
    cmp     cx, 'Z'
    jbe     @@word
    cmp     cx, '_'
    je      @@word
    cmp     cx, 'a'
    jb      @@other
    cmp     cx, 'z'
    jbe     @@word
@@other:
    xor     eax, eax
    ret
@@word:
    mov     eax, 1
    ret
@@cjk:
    mov     eax, 2
    ret
@@ws:
    mov     eax, 3
    ret
CharClassW ENDP

; =============================================================================
; =============================================================================
SelectWordAtPos PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    sub     rsp, 20h                        ; 8 + 24 + 20h = 40h (aligned)
    .allocstack 20h
    .endprolog

    cmp     g_Ed.docLen, 0
    jle     @@done
    cmp     ecx, g_Ed.docLen
    jl      @@pos_ok
    mov     ecx, g_Ed.docLen
    dec     ecx
@@pos_ok:
    mov     rsi, g_Ed.pDocBuf
    mov     ebx, ecx                        ; left = pos
    mov     edi, ecx                        ; right = pos

    movzx   ecx, WORD PTR [rsi + rbx*2]
    cmp     ecx, 0Ah
    je      @@done
    call    CharClassW
    test    eax, eax
    jnz     @@expand
    lea     edi, [ebx + 1]
    jmp     @@apply

@@expand:
    mov     r8d, eax                        ; target class
@@go_l:
    test    ebx, ebx
    jz      @@go_r
    lea     edx, [ebx - 1]
    movzx   ecx, WORD PTR [rsi + rdx*2]
    cmp     ecx, 0Ah
    je      @@go_r
    call    CharClassW
    cmp     eax, r8d
    jne     @@go_r
    dec     ebx
    jmp     @@go_l
@@go_r:
    inc     edi
@@r_lp:
    cmp     edi, g_Ed.docLen
    jge     @@apply
    movzx   ecx, WORD PTR [rsi + rdi*2]
    cmp     ecx, 0Ah
    je      @@apply
    call    CharClassW
    cmp     eax, r8d
    jne     @@apply
    inc     edi
    jmp     @@r_lp

@@apply:
    mov     g_Ed.selAnchor, ebx
    mov     g_Ed.caretPos, edi
    call    UpdateCursorLineCol
    call    RedrawNow

@@done:
    add     rsp, 20h
    pop     rdi
    pop     rsi
    pop     rbx
    ret
SelectWordAtPos ENDP

; =============================================================================
; =============================================================================
ShowContextMenu PROC FRAME
    push    rbx
    .pushreg rbx
    sub     rsp, 40h                        ; 8 + 8 + 40h = 50h (aligned)
    .allocstack 40h
    .endprolog

    mov     DWORD PTR [rsp + 30h], ecx      ; POINT.ptX
    mov     DWORD PTR [rsp + 34h], edx      ; POINT.ptY
    mov     rcx, g_Ed.hWndMain
    lea     rdx, [rsp + 30h]
    call    ClientToScreen

    call    CreatePopupMenu
    mov     rbx, rax

    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_UNDO
    lea     r9, szMiUndo
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_REDO
    lea     r9, szMiRedo
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_SEPARATOR
    xor     r8d, r8d
    xor     r9d, r9d
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_CUT
    lea     r9, szMiCut
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_COPY
    lea     r9, szMiCopy
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_PASTE
    lea     r9, szMiPaste
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_SELALL
    lea     r9, szMiSelAll
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_SEPARATOR
    xor     r8d, r8d
    xor     r9d, r9d
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_FIND
    lea     r9, szMiFind
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_REPLACE
    lea     r9, szMiReplace
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_GOTO
    lea     r9, szMiGoto
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_SEPARATOR
    xor     r8d, r8d
    xor     r9d, r9d
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_FORMAT
    lea     r9, szMiFormatDoc
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    cmp     g_Ed.wordWrap, 0
    je      @@ctx_ww
    or      edx, MF_CHECKED
@@ctx_ww:
    mov     r8d, IDM_EDIT_WRAP
    lea     r9, szMiWrap
    call    AppendMenuW
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_VIEW_MD_PREVIEW
    lea     r9, szMiMdPreview
    call    AppendMenuW

    mov     rcx, rbx
    mov     edx, TPM_RIGHTBUTTON
    mov     r8d, DWORD PTR [rsp + 30h]
    mov     r9d, DWORD PTR [rsp + 34h]
    mov     DWORD PTR [rsp + 20h], 0
    mov     rax, g_Ed.hWndMain
    mov     QWORD PTR [rsp + 28h], rax
    mov     QWORD PTR [rsp + 38h], 0
    call    TrackPopupMenu

    mov     rcx, rbx
    call    DestroyMenu

    add     rsp, 40h
    pop     rbx
    ret
ShowContextMenu ENDP


; =============================================================================
; ExpandTabsW(rcx=pSrcW, edx=srcLen) -> rax=pOutW, edx=outLen
; =============================================================================
ExpandTabsW PROC
    xor     r8d, r8d
@@chk_tab:
    cmp     r8d, edx
    jge     @@no_tab
    cmp     WORD PTR [rcx + r8*2], 09h
    je      @@do_exp
    inc     r8d
    jmp     @@chk_tab
@@no_tab:
    mov     rax, rcx
    ret

@@do_exp:
    lea     r9, g_TabExpBuf
    xor     r8d, r8d                        ; srcIdx
    xor     r10d, r10d                      ; dstIdx
    mov     r11d, g_Ed.tabWidth
    test    r11d, r11d
    jg      @@et_lp
    mov     r11d, 4
@@et_lp:
    cmp     r8d, edx
    jge     @@et_done
    cmp     r10d, 4090
    jge     @@et_done
    movzx   eax, WORD PTR [rcx + r8*2]
    cmp     eax, 09h
    jne     @@et_copy
    mov     eax, r11d
@@et_sp:
    cmp     r10d, 4095
    jge     @@et_nx
    mov     WORD PTR [r9 + r10*2], ' '
    inc     r10d
    dec     eax
    jnz     @@et_sp
    jmp     @@et_nx
@@et_copy:
    mov     WORD PTR [r9 + r10*2], ax
    inc     r10d
@@et_nx:
    inc     r8d
    jmp     @@et_lp
@@et_done:
    mov     WORD PTR [r9 + r10*2], 0
    mov     rax, r9
    mov     edx, r10d
    ret
ExpandTabsW ENDP

MeasureTextPx PROC FRAME
    sub     rsp, 48h                        ; 8 + 48h = 50h (aligned)
    .allocstack 48h
    .endprolog

    test    r8d, r8d
    jle     @@zero
    mov     QWORD PTR [rsp + 38h], rcx      ; save hdc
    mov     rcx, rdx
    mov     edx, r8d
    call    ExpandTabsW                     ; rax=pExpW, edx=expLen
    mov     rcx, QWORD PTR [rsp + 38h]      ; hdc
    mov     r8d, edx                        ; expLen
    mov     rdx, rax                        ; pExpW
    mov     DWORD PTR [rsp + 28h], 0        ; rc.left = 0
    mov     DWORD PTR [rsp + 2Ch], 0        ; rc.top = 0
    mov     DWORD PTR [rsp + 30h], 0        ; rc.right = 0
    mov     DWORD PTR [rsp + 34h], 0        ; rc.bottom = 0
    lea     r9, [rsp + 28h]
    mov     DWORD PTR [rsp + 20h], DT_CALCRECT OR DT_NOPREFIX OR DT_SINGLELINE
    call    DrawTextW
    mov     eax, DWORD PTR [rsp + 30h]      ; rc.right = exact rendered pixel width
    jmp     @@done
@@zero:
    xor     eax, eax
@@done:
    add     rsp, 48h
    ret
MeasureTextPx ENDP

; =============================================================================
; =============================================================================
UpdateImePosition PROC FRAME
    push    rbx
    .pushreg rbx
    sub     rsp, 60h                        ; 8 + 8 + 60h = 70h (aligned)
    .allocstack 60h
    .endprolog

    mov     rcx, g_Ed.hWndMain
    test    rcx, rcx
    jz      @@done
    call    ImmGetContext
    test    rax, rax
    jz      @@done
    mov     rbx, rax                        ; rbx = hImc

    mov     rcx, rbx
    lea     rdx, g_Ed.curLogFont
    call    ImmSetCompositionFontW

    lea     rcx, [rsp + 20h]
    mov     edx, SIZEOF COMPOSITIONFORM
    call    Mem_Zero
    mov     DWORD PTR [rsp + 20h + COMPOSITIONFORM.dwStyle], CFS_POINT
    mov     eax, g_Ed.caretPxX
    mov     DWORD PTR [rsp + 20h + COMPOSITIONFORM.ptCurrentPos.ptX], eax
    mov     eax, g_Ed.caretPxY
    mov     DWORD PTR [rsp + 20h + COMPOSITIONFORM.ptCurrentPos.ptY], eax
    mov     rcx, rbx
    lea     rdx, [rsp + 20h]
    call    ImmSetCompositionWindow

    lea     rcx, [rsp + 20h]
    mov     edx, SIZEOF CANDIDATEFORM
    call    Mem_Zero
    mov     DWORD PTR [rsp + 20h + CANDIDATEFORM.dwIndex], 0
    mov     DWORD PTR [rsp + 20h + CANDIDATEFORM.dwStyle], CFS_CANDIDATEPOS
    mov     eax, g_Ed.caretPxX
    mov     DWORD PTR [rsp + 20h + CANDIDATEFORM.ptCurrentPos.ptX], eax
    mov     eax, g_Ed.caretPxY
    add     eax, g_Ed.lineH
    mov     DWORD PTR [rsp + 20h + CANDIDATEFORM.ptCurrentPos.ptY], eax
    mov     rcx, rbx
    lea     rdx, [rsp + 20h]
    call    ImmSetCandidateWindow

    mov     rcx, g_Ed.hWndMain
    mov     rdx, rbx
    call    ImmReleaseContext

@@done:
    add     rsp, 60h
    pop     rbx
    ret
UpdateImePosition ENDP

; =============================================================================
; =============================================================================
FindBar_Position PROC FRAME
    sub     rsp, 38h                        ; 8 + 38h = 40h (aligned)
    .allocstack 38h
    .endprolog

    mov     rcx, g_Ed.hWndFindBar
    test    rcx, rcx
    jz      @@done
    mov     edx, g_Ed.clientW
    sub     edx, 502
    cmp     edx, GUTTER_WIDTH + 4
    jge     @@x_ok
    mov     edx, GUTTER_WIDTH + 4
@@x_ok:
    mov     eax, 36
    cmp     g_Ed.findBarExpanded, 0
    je      @@h_ok
    mov     eax, 66
@@h_ok:
    mov     r8d, 6                          ; top = 6px
    mov     r9d, 490                        ; width = 490px
    mov     DWORD PTR [rsp + 20h], eax
    mov     DWORD PTR [rsp + 28h], 1
    mov     DWORD PTR [rsp + 30h], eax      ; save height
    call    MoveWindow

    xor     ecx, ecx
    xor     edx, edx
    mov     r8d, 491
    mov     r9d, DWORD PTR [rsp + 30h]
    inc     r9d
    mov     DWORD PTR [rsp + 20h], 14
    mov     DWORD PTR [rsp + 28h], 14
    call    CreateRoundRectRgn
    mov     rcx, g_Ed.hWndFindBar
    mov     rdx, rax
    mov     r8d, 1
    call    SetWindowRgn

    mov     rcx, g_Ed.hBtnToggleRepl
    test    rcx, rcx
    jz      @@done
    lea     rdx, szFbArrowRight
    cmp     g_Ed.findBarExpanded, 0
    je      @@set_arr
    lea     rdx, szFbArrowDown
@@set_arr:
    call    SetWindowTextW
@@done:
    add     rsp, 38h
    ret
FindBar_Position ENDP


; =============================================================================
; =============================================================================
FindBar_EnsureCreated PROC FRAME
    sub     rsp, 108h                       ; 8 + 108h = 110h (16-byte aligned)
    .allocstack 108h
    .endprolog

    cmp     g_Ed.hWndFindBar, 0
    jne     @@done

    lea     rcx, [rsp + 80h]
    mov     edx, SIZEOF WNDCLASSEXW
    call    Mem_Zero
    mov     DWORD PTR [rsp + 80h + WNDCLASSEXW.cbSize], SIZEOF WNDCLASSEXW
    lea     rax, FindBarWndProc
    mov     QWORD PTR [rsp + 80h + WNDCLASSEXW.lpfnWndProc], rax
    mov     rax, g_Ed.hInstance
    mov     QWORD PTR [rsp + 80h + WNDCLASSEXW.hInstance], rax
    lea     rax, szFindBarCls
    mov     QWORD PTR [rsp + 80h + WNDCLASSEXW.lpszClassName], rax
    xor     ecx, ecx
    mov     edx, IDC_ARROW
    call    LoadCursorW
    mov     QWORD PTR [rsp + 80h + WNDCLASSEXW.hCursor], rax
    lea     rcx, [rsp + 80h]
    call    RegisterClassExW

    xor     ecx, ecx
    lea     rdx, szFindBarCls
    xor     r8d, r8d
    mov     r9d, WS_CHILD OR WS_CLIPSIBLINGS
    mov     DWORD PTR [rsp + 20h], 700
    mov     DWORD PTR [rsp + 28h], 6
    mov     DWORD PTR [rsp + 30h], 458
    mov     DWORD PTR [rsp + 38h], 66
    mov     rax, g_Ed.hWndMain
    mov     QWORD PTR [rsp + 40h], rax
    mov     QWORD PTR [rsp + 48h], 0
    mov     rax, g_Ed.hInstance
    mov     QWORD PTR [rsp + 50h], rax
    mov     QWORD PTR [rsp + 58h], 0
    call    CreateWindowExW
    mov     g_Ed.hWndFindBar, rax

    xor     ecx, ecx
    lea     rdx, szClsButton
    lea     r8, szFbArrowRight
    mov     r9d, WS_CHILD OR WS_VISIBLE OR BS_OWNERDRAW
    mov     DWORD PTR [rsp + 20h], 6
    mov     DWORD PTR [rsp + 28h], 7
    mov     DWORD PTR [rsp + 30h], 22
    mov     DWORD PTR [rsp + 38h], 22
    mov     rax, g_Ed.hWndFindBar
    mov     QWORD PTR [rsp + 40h], rax
    mov     QWORD PTR [rsp + 48h], IDC_BTN_TOGGLEREPL
    mov     rax, g_Ed.hInstance
    mov     QWORD PTR [rsp + 50h], rax
    mov     QWORD PTR [rsp + 58h], 0
    call    CreateWindowExW
    mov     g_Ed.hBtnToggleRepl, rax
    mov     rcx, rax
    mov     edx, WM_SETFONT
    mov     r8, g_Ed.hFontUI
    mov     r9d, 1
    call    SendMessageW

    xor     ecx, ecx
    lea     rdx, szClsStatic
    lea     r8, szFbFindLbl
    mov     r9d, WS_CHILD OR WS_VISIBLE
    mov     DWORD PTR [rsp + 20h], 34
    mov     DWORD PTR [rsp + 28h], 10
    mov     DWORD PTR [rsp + 30h], 30
    mov     DWORD PTR [rsp + 38h], 18
    mov     rax, g_Ed.hWndFindBar
    mov     QWORD PTR [rsp + 40h], rax
    mov     QWORD PTR [rsp + 48h], 0
    mov     rax, g_Ed.hInstance
    mov     QWORD PTR [rsp + 50h], rax
    mov     QWORD PTR [rsp + 58h], 0
    call    CreateWindowExW
    mov     rcx, rax
    mov     edx, WM_SETFONT
    mov     r8, g_Ed.hFontUI
    mov     r9d, 1
    call    SendMessageW

    xor     ecx, ecx
    lea     rdx, szClsEdit
    xor     r8d, r8d
    mov     r9d, WS_CHILD OR WS_VISIBLE OR WS_BORDER OR WS_TABSTOP OR ES_AUTOHSCROLL
    mov     DWORD PTR [rsp + 20h], 66
    mov     DWORD PTR [rsp + 28h], 7
    mov     DWORD PTR [rsp + 30h], 224
    mov     DWORD PTR [rsp + 38h], 22
    mov     rax, g_Ed.hWndFindBar
    mov     QWORD PTR [rsp + 40h], rax
    mov     QWORD PTR [rsp + 48h], IDC_EDT_FIND
    mov     rax, g_Ed.hInstance
    mov     QWORD PTR [rsp + 50h], rax
    mov     QWORD PTR [rsp + 58h], 0
    call    CreateWindowExW
    mov     g_Ed.hEdtFind, rax
    mov     rcx, rax
    mov     edx, WM_SETFONT
    mov     r8, g_Ed.hFontUI
    mov     r9d, 1
    call    SendMessageW
    xor     ecx, ecx
    xor     edx, edx
    mov     r8d, 225
    mov     r9d, 23
    mov     DWORD PTR [rsp + 20h], 8
    mov     DWORD PTR [rsp + 28h], 8
    call    CreateRoundRectRgn
    mov     rcx, g_Ed.hEdtFind
    mov     rdx, rax
    mov     r8d, 1
    call    SetWindowRgn

    xor     ecx, ecx
    lea     rdx, szClsButton
    lea     r8, szFbCase
    mov     r9d, WS_CHILD OR WS_VISIBLE OR WS_TABSTOP OR BS_OWNERDRAW
    mov     DWORD PTR [rsp + 20h], 296
    mov     DWORD PTR [rsp + 28h], 7
    mov     DWORD PTR [rsp + 30h], 30
    mov     DWORD PTR [rsp + 38h], 22
    mov     rax, g_Ed.hWndFindBar
    mov     QWORD PTR [rsp + 40h], rax
    mov     QWORD PTR [rsp + 48h], IDC_CHK_CASE
    mov     rax, g_Ed.hInstance
    mov     QWORD PTR [rsp + 50h], rax
    mov     QWORD PTR [rsp + 58h], 0
    call    CreateWindowExW
    mov     g_Ed.hChkCase, rax
    mov     rcx, rax
    mov     edx, WM_SETFONT
    mov     r8, g_Ed.hFontUI
    mov     r9d, 1
    call    SendMessageW

    xor     ecx, ecx
    lea     rdx, szClsButton
    lea     r8, szFbRegex
    mov     r9d, WS_CHILD OR WS_VISIBLE OR WS_TABSTOP OR BS_OWNERDRAW
    mov     DWORD PTR [rsp + 20h], 330
    mov     DWORD PTR [rsp + 28h], 7
    mov     DWORD PTR [rsp + 30h], 30
    mov     DWORD PTR [rsp + 38h], 22
    mov     rax, g_Ed.hWndFindBar
    mov     QWORD PTR [rsp + 40h], rax
    mov     QWORD PTR [rsp + 48h], IDC_CHK_REGEX
    mov     rax, g_Ed.hInstance
    mov     QWORD PTR [rsp + 50h], rax
    mov     QWORD PTR [rsp + 58h], 0
    call    CreateWindowExW
    mov     g_Ed.hChkRegex, rax
    mov     rcx, rax
    mov     edx, WM_SETFONT
    mov     r8, g_Ed.hFontUI
    mov     r9d, 1
    call    SendMessageW

    xor     ecx, ecx
    lea     rdx, szClsButton
    lea     r8, szFbNext
    mov     r9d, WS_CHILD OR WS_VISIBLE OR WS_TABSTOP OR BS_OWNERDRAW
    mov     DWORD PTR [rsp + 20h], 366
    mov     DWORD PTR [rsp + 28h], 7
    mov     DWORD PTR [rsp + 30h], 82
    mov     DWORD PTR [rsp + 38h], 22
    mov     rax, g_Ed.hWndFindBar
    mov     QWORD PTR [rsp + 40h], rax
    mov     QWORD PTR [rsp + 48h], IDC_BTN_FINDNEXT
    mov     rax, g_Ed.hInstance
    mov     QWORD PTR [rsp + 50h], rax
    mov     QWORD PTR [rsp + 58h], 0
    call    CreateWindowExW
    mov     rcx, rax
    mov     edx, WM_SETFONT
    mov     r8, g_Ed.hFontUI
    mov     r9d, 1
    call    SendMessageW

    xor     ecx, ecx
    lea     rdx, szClsButton
    lea     r8, szFbClose
    mov     r9d, WS_CHILD OR WS_VISIBLE OR BS_OWNERDRAW
    mov     DWORD PTR [rsp + 20h], 454
    mov     DWORD PTR [rsp + 28h], 7
    mov     DWORD PTR [rsp + 30h], 26
    mov     DWORD PTR [rsp + 38h], 22
    mov     rax, g_Ed.hWndFindBar
    mov     QWORD PTR [rsp + 40h], rax
    mov     QWORD PTR [rsp + 48h], IDC_BTN_FINDCLOSE
    mov     rax, g_Ed.hInstance
    mov     QWORD PTR [rsp + 50h], rax
    mov     QWORD PTR [rsp + 58h], 0
    call    CreateWindowExW
    mov     rcx, rax
    mov     edx, WM_SETFONT
    mov     r8, g_Ed.hFontUI
    mov     r9d, 1
    call    SendMessageW

    xor     ecx, ecx
    lea     rdx, szClsStatic
    lea     r8, szFbReplLbl
    mov     r9d, WS_CHILD OR WS_VISIBLE
    mov     DWORD PTR [rsp + 20h], 34
    mov     DWORD PTR [rsp + 28h], 39
    mov     DWORD PTR [rsp + 30h], 30
    mov     DWORD PTR [rsp + 38h], 18
    mov     rax, g_Ed.hWndFindBar
    mov     QWORD PTR [rsp + 40h], rax
    mov     QWORD PTR [rsp + 48h], 0
    mov     rax, g_Ed.hInstance
    mov     QWORD PTR [rsp + 50h], rax
    mov     QWORD PTR [rsp + 58h], 0
    call    CreateWindowExW
    mov     rcx, rax
    mov     edx, WM_SETFONT
    mov     r8, g_Ed.hFontUI
    mov     r9d, 1
    call    SendMessageW

    xor     ecx, ecx
    lea     rdx, szClsEdit
    xor     r8d, r8d
    mov     r9d, WS_CHILD OR WS_VISIBLE OR WS_BORDER OR WS_TABSTOP OR ES_AUTOHSCROLL
    mov     DWORD PTR [rsp + 20h], 66
    mov     DWORD PTR [rsp + 28h], 36
    mov     DWORD PTR [rsp + 30h], 224
    mov     DWORD PTR [rsp + 38h], 22
    mov     rax, g_Ed.hWndFindBar
    mov     QWORD PTR [rsp + 40h], rax
    mov     QWORD PTR [rsp + 48h], IDC_EDT_REPLACE
    mov     rax, g_Ed.hInstance
    mov     QWORD PTR [rsp + 50h], rax
    mov     QWORD PTR [rsp + 58h], 0
    call    CreateWindowExW
    mov     g_Ed.hEdtReplace, rax
    mov     rcx, rax
    mov     edx, WM_SETFONT
    mov     r8, g_Ed.hFontUI
    mov     r9d, 1
    call    SendMessageW
    xor     ecx, ecx
    xor     edx, edx
    mov     r8d, 225
    mov     r9d, 23
    mov     DWORD PTR [rsp + 20h], 8
    mov     DWORD PTR [rsp + 28h], 8
    call    CreateRoundRectRgn
    mov     rcx, g_Ed.hEdtReplace
    mov     rdx, rax
    mov     r8d, 1
    call    SetWindowRgn

    xor     ecx, ecx
    lea     rdx, szClsButton
    lea     r8, szFbRepOne
    mov     r9d, WS_CHILD OR WS_VISIBLE OR WS_TABSTOP OR BS_OWNERDRAW
    mov     DWORD PTR [rsp + 20h], 296
    mov     DWORD PTR [rsp + 28h], 36
    mov     DWORD PTR [rsp + 30h], 76
    mov     DWORD PTR [rsp + 38h], 22
    mov     rax, g_Ed.hWndFindBar
    mov     QWORD PTR [rsp + 40h], rax
    mov     QWORD PTR [rsp + 48h], IDC_BTN_REPLACE
    mov     rax, g_Ed.hInstance
    mov     QWORD PTR [rsp + 50h], rax
    mov     QWORD PTR [rsp + 58h], 0
    call    CreateWindowExW
    mov     rcx, rax
    mov     edx, WM_SETFONT
    mov     r8, g_Ed.hFontUI
    mov     r9d, 1
    call    SendMessageW

    xor     ecx, ecx
    lea     rdx, szClsButton
    lea     r8, szFbRepAllFull
    mov     r9d, WS_CHILD OR WS_VISIBLE OR WS_TABSTOP OR BS_OWNERDRAW
    mov     DWORD PTR [rsp + 20h], 378
    mov     DWORD PTR [rsp + 28h], 36
    mov     DWORD PTR [rsp + 30h], 102
    mov     DWORD PTR [rsp + 38h], 22
    mov     rax, g_Ed.hWndFindBar
    mov     QWORD PTR [rsp + 40h], rax
    mov     QWORD PTR [rsp + 48h], IDC_BTN_REPLACEALL
    mov     rax, g_Ed.hInstance
    mov     QWORD PTR [rsp + 50h], rax
    mov     QWORD PTR [rsp + 58h], 0
    call    CreateWindowExW
    mov     rcx, rax
    mov     edx, WM_SETFONT
    mov     r8, g_Ed.hFontUI
    mov     r9d, 1
    call    SendMessageW


@@done:
    add     rsp, 108h
    ret
FindBar_EnsureCreated ENDP

FindBar_Show PROC FRAME
    push    rbx
    .pushreg rbx
    sub     rsp, 20h                        ; 8 + 8 + 20h = 30h (aligned)
    .allocstack 20h
    .endprolog

    mov     ebx, ecx
    test    ebx, ebx
    jz      @@hide_it
    call    FindBar_EnsureCreated
    mov     rcx, g_Ed.hWndFindBar
    test    rcx, rcx
    jz      @@done

    mov     g_Ed.findBarVisible, 1
    xor     eax, eax
    cmp     ebx, 2
    sete    al
    mov     g_Ed.findBarExpanded, eax
    call    FindBar_Position
    mov     rcx, g_Ed.hWndFindBar
    mov     edx, SW_SHOW
    call    ShowWindow
    cmp     ebx, 2
    je      @@foc_rep
    mov     rcx, g_Ed.hEdtFind
    call    SetFocus
    jmp     @@done
@@foc_rep:
    mov     rcx, g_Ed.hEdtFind
    call    SetFocus
    jmp     @@done
@@hide_it:
    mov     g_Ed.findBarVisible, 0
    mov     rcx, g_Ed.hWndFindBar
    test    rcx, rcx
    jz      @@done
    mov     edx, SW_HIDE
    call    ShowWindow
    mov     rcx, g_Ed.hWndMain
    call    SetFocus
@@done:
    add     rsp, 20h
    pop     rbx
    ret
FindBar_Show ENDP

FindBarWndProc PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    sub     rsp, 0B0h                        ; 8 + 24 + 80h = A0h (aligned)
    .allocstack 0B0h
    .endprolog

    mov     rbx, rcx
    mov     esi, edx
    mov     rdi, r8
    mov     QWORD PTR [rsp + 0A0h], r9

    cmp     esi, WM_PAINT
    je      @@fb_paint
    cmp     esi, WM_CTLCOLORSTATIC
    je      @@fb_ctlclr
    cmp     esi, WM_DRAWITEM
    je      @@fb_drawitem
    cmp     esi, WM_COMMAND
    je      @@fb_cmd

    mov     rcx, rbx
    mov     edx, esi
    mov     r8, rdi
    mov     r9, QWORD PTR [rsp + 0A0h]
    call    DefWindowProcW
    jmp     @@done

@@fb_paint:
    mov     rcx, rbx
    lea     rdx, [rsp + 40h]                ; PAINTSTRUCT (72 bytes)
    call    BeginPaint
    mov     rsi, rax                        ; hdc
    mov     rcx, rsi
    mov     rdx, g_Ed.hBrushStatus
    call    SelectObject
    mov     QWORD PTR [rsp + 90h], rax
    mov     rcx, rsi
    mov     rdx, g_Ed.hPenBorder
    call    SelectObject
    mov     rdi, rax

    mov     eax, 36
    cmp     g_Ed.findBarExpanded, 0
    je      @@fbr_h
    mov     eax, 66
@@fbr_h:
    mov     rcx, rsi
    xor     edx, edx
    xor     r8d, r8d
    mov     r9d, 490
    mov     DWORD PTR [rsp + 20h], eax
    mov     DWORD PTR [rsp + 28h], 14
    mov     DWORD PTR [rsp + 30h], 14
    call    RoundRect

    mov     rcx, rsi
    mov     rdx, rdi
    call    SelectObject
    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 90h]
    call    SelectObject
    mov     rcx, rbx
    lea     rdx, [rsp + 40h]
    call    EndPaint
    xor     eax, eax
    jmp     @@done

@@fb_ctlclr:
    mov     rcx, rdi
    mov     edx, TRANSPARENT
    call    SetBkMode
    mov     rax, g_Ed.hBrushStatus
    jmp     @@done

@@fb_drawitem:
    mov     rsi, QWORD PTR [rsp + 0A0h]
    mov     rbx, QWORD PTR [rsi + DRAWITEMSTRUCT.hDC]
    mov     rcx, rbx
    lea     rdx, [rsi + DRAWITEMSTRUCT.rcItem]
    mov     r8, g_Ed.hBrushStatus
    call    FillRect

    mov     eax, DWORD PTR [rsi + DRAWITEMSTRUCT.CtlID]
    xor     edi, edi
    cmp     eax, IDC_CHK_CASE
    jne     @@di_chk_rx
    mov     edi, g_Ed.findMatchCase
    jmp     @@di_chk_sel
@@di_chk_rx:
    cmp     eax, IDC_CHK_REGEX
    jne     @@di_chk_sel
    mov     edi, g_Ed.findUseRegex
@@di_chk_sel:
    test    DWORD PTR [rsi + DRAWITEMSTRUCT.itemState], ODS_SELECTED
    jz      @@di_br
    mov     edi, 1
@@di_br:
    mov     r8, g_Ed.hBrushBg
    test    edi, edi
    jz      @@di_sel_b
    mov     r8, g_Ed.hBrushSel
@@di_sel_b:
    mov     rcx, rbx
    mov     rdx, r8
    call    SelectObject
    mov     QWORD PTR [rsp + 90h], rax
    mov     rcx, rbx
    mov     rdx, g_Ed.hPenBorder
    call    SelectObject
    mov     QWORD PTR [rsp + 98h], rax

    mov     rcx, rbx
    mov     edx, DWORD PTR [rsi + DRAWITEMSTRUCT.rcItem.left]
    mov     r8d, DWORD PTR [rsi + DRAWITEMSTRUCT.rcItem.top]
    mov     r9d, DWORD PTR [rsi + DRAWITEMSTRUCT.rcItem.right]
    mov     eax, DWORD PTR [rsi + DRAWITEMSTRUCT.rcItem.bottom]
    mov     DWORD PTR [rsp + 20h], eax
    mov     DWORD PTR [rsp + 28h], 8
    mov     DWORD PTR [rsp + 30h], 8
    call    RoundRect

    mov     rcx, rbx
    mov     rdx, QWORD PTR [rsp + 98h]
    call    SelectObject
    mov     rcx, rbx
    mov     rdx, QWORD PTR [rsp + 90h]
    call    SelectObject

    mov     rcx, QWORD PTR [rsi + DRAWITEMSTRUCT.hwndItem]
    lea     rdx, [rsp + 40h]
    mov     r8d, 32
    call    GetWindowTextW

    mov     rcx, rbx
    mov     edx, TRANSPARENT
    call    SetBkMode
    mov     rcx, rbx
    mov     edx, g_Ed.clrStatusTxt
    call    SetTextColor
    mov     rcx, rbx
    lea     rdx, [rsp + 40h]
    mov     r8d, -1
    lea     r9, [rsi + DRAWITEMSTRUCT.rcItem]
    mov     DWORD PTR [rsp + 20h], 1 OR DT_VCENTER OR DT_SINGLELINE
    call    DrawTextW

    mov     eax, 1
    jmp     @@done

@@fb_cmd:
    movzx   eax, di
    cmp     eax, IDC_BTN_FINDNEXT
    je      @@do_fn
    cmp     eax, IDC_BTN_REPLACE
    je      @@do_rp
    cmp     eax, IDC_BTN_REPLACEALL
    je      @@do_ra
    cmp     eax, IDC_CHK_CASE
    je      @@do_tcase
    cmp     eax, IDC_CHK_REGEX
    je      @@do_trx
    cmp     eax, IDC_BTN_TOGGLEREPL
    je      @@do_tog
    cmp     eax, IDC_BTN_FINDCLOSE
    je      @@do_cls
    xor     eax, eax
    jmp     @@done

@@do_fn:
    call    SyncFindDlgFields
    mov     ecx, 1
    call    Find_DoNext
    xor     eax, eax
    jmp     @@done
@@do_rp:
    call    SyncFindDlgFields
    call    Find_DoReplaceOne
    xor     eax, eax
    jmp     @@done
@@do_ra:
    call    SyncFindDlgFields
    call    Find_DoReplaceAll
    xor     eax, eax
    jmp     @@done
@@do_tcase:
    xor     g_Ed.findMatchCase, 1
    mov     rcx, g_Ed.hChkCase
    xor     edx, edx
    xor     r8d, r8d
    call    InvalidateRect
    xor     eax, eax
    jmp     @@done
@@do_trx:
    xor     g_Ed.findUseRegex, 1
    mov     rcx, g_Ed.hChkRegex
    xor     edx, edx
    xor     r8d, r8d
    call    InvalidateRect
    xor     eax, eax
    jmp     @@done
@@do_tog:
    xor     g_Ed.findBarExpanded, 1
    call    FindBar_Position
    xor     eax, eax
    jmp     @@done
@@do_cls:
    xor     ecx, ecx
    call    FindBar_Show
    xor     eax, eax

@@done:
    add     rsp, 0B0h
    pop     rdi
    pop     rsi
    pop     rbx
    ret
FindBarWndProc ENDP


; =============================================================================
; =============================================================================
ApplyCodeFont PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    sub     rsp, 78h                        ; 8 + 16 + 78h = 90h (aligned)
    .allocstack 78h
    .endprolog

    lea     rcx, g_Ed.curLogFont
    call    CreateFontIndirectW
    test    rax, rax
    jz      @@done
    mov     rbx, rax

    cmp     g_Ed.hFontCode, 0
    je      @@set_f
    mov     rcx, g_Ed.hFontCode
    call    DeleteObject
@@set_f:
    mov     g_Ed.hFontCode, rbx

    xor     ecx, ecx
    call    GetDC
    mov     rsi, rax
    mov     rcx, rsi
    mov     rdx, rbx
    call    SelectObject
    mov     QWORD PTR [rsp + 20h], rax

    mov     rcx, rsi
    lea     rdx, [rsp + 28h]                ; TEXTMETRICW (60 bytes: 28h..63h)
    call    GetTextMetricsW
    mov     eax, DWORD PTR [rsp + 28h + TEXTMETRICW.tmAveCharWidth]
    test    eax, eax
    jg      @@cw_ok
    mov     eax, 8
@@cw_ok:
    mov     g_Ed.charW, eax
    mov     eax, DWORD PTR [rsp + 28h + TEXTMETRICW.tmHeight]
    add     eax, 4
    test    eax, eax
    jg      @@lh_ok
    mov     eax, 18
@@lh_ok:
    mov     g_Ed.lineH, eax

    mov     rcx, rsi
    lea     rdx, szSampleCjk
    mov     r8d, 1
    call    MeasureTextPx
    test    eax, eax
    jg      @@cjk_ok
    mov     eax, g_Ed.charW
    shl     eax, 1
@@cjk_ok:
    mov     g_Ed.cjkCharW, eax

    mov     rcx, rsi
    xor     edx, edx
    mov     r8d, 127
    lea     r9, g_AsciiWidths
    call    GetCharWidth32W
    test    eax, eax
    jnz     @@aw_ok
    lea     rcx, g_AsciiWidths
    mov     edx, g_Ed.charW
    xor     r8d, r8d
@@aw_fb:
    mov     DWORD PTR [rcx + r8*4], edx
    inc     r8d
    cmp     r8d, 128
    jl      @@aw_fb
@@aw_ok:

    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 20h]
    call    SelectObject
    xor     ecx, ecx
    mov     rdx, rsi
    call    ReleaseDC

    cmp     g_Ed.pDocBuf, 0
    je      @@acf_skip_rli
    cmp     g_Ed.pLineOffs, 0
    je      @@acf_skip_rli
    call    Doc_RebuildLineIndex
@@acf_skip_rli:
    call    Doc_RebuildVisualRows
    call    UpdateScrollBars
    call    RedrawNow

@@done:
    add     rsp, 78h
    pop     rsi
    pop     rbx
    ret
ApplyCodeFont ENDP

; =============================================================================
; =============================================================================
Cmd_ChooseFont PROC FRAME
    sub     rsp, 98h                        ; 8 + 98h = A0h (aligned)
    .allocstack 98h
    .endprolog

    lea     rcx, [rsp + 20h]
    mov     edx, SIZEOF CHOOSEFONT_T
    call    Mem_Zero

    mov     DWORD PTR [rsp + 20h + CHOOSEFONT_T.lStructSize], SIZEOF CHOOSEFONT_T
    mov     rax, g_Ed.hWndMain
    mov     QWORD PTR [rsp + 20h + CHOOSEFONT_T.hwndOwner], rax
    lea     rax, g_Ed.curLogFont
    mov     QWORD PTR [rsp + 20h + CHOOSEFONT_T.lpLogFont], rax
    mov     DWORD PTR [rsp + 20h + CHOOSEFONT_T.Flags], CF_SCREENFONTS OR CF_INITTOLOGFONTSTRUCT

    lea     rcx, [rsp + 20h]
    call    ChooseFontW
    test    eax, eax
    jz      @@done
    call    ApplyCodeFont
    call    Settings_Save

@@done:
    add     rsp, 98h
    ret
Cmd_ChooseFont ENDP

; =============================================================================
; =============================================================================
Cmd_ZoomFont PROC FRAME
    sub     rsp, 28h
    .allocstack 28h
    .endprolog

    test    ecx, ecx
    jnz     @@adj
    mov     g_Ed.curLogFont.lfHeight, -15
    jmp     @@apply
@@adj:
    mov     eax, g_Ed.curLogFont.lfHeight
    add     eax, ecx
    cmp     eax, -9
    jle     @@chk_min
    mov     eax, -9
@@chk_min:
    cmp     eax, -48
    jge     @@set_h
    mov     eax, -48
@@set_h:
    mov     g_Ed.curLogFont.lfHeight, eax
@@apply:
    call    ApplyCodeFont
    call    Settings_Save
    add     rsp, 28h
    ret
Cmd_ZoomFont ENDP

Doc_HitTestXY PROC FRAME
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
    sub     rsp, 30h                        ; 8 + 56 + 30h = 70h (aligned)
    .allocstack 30h
    .endprolog

    ; targetPx = mouseX - (GUTTER_WIDTH + CODE_PAD_X) + scrollX * charW
    mov     eax, g_Ed.scrollX
    imul    eax, g_Ed.charW
    add     eax, ecx
    sub     eax, GUTTER_WIDTH + CODE_PAD_X
    jns     @@tx_ok
    xor     eax, eax
@@tx_ok:
    mov     r12d, eax                       ; r12d = targetPx

    mov     eax, edx
    test    eax, eax
    jns     @@y_ok
    xor     eax, eax
@@y_ok:
    xor     edx, edx
    div     g_Ed.lineH
    add     eax, g_Ed.scrollY
    cmp     g_Ed.wordWrap, 0
    je      @@ht_nowrap
    cmp     eax, g_Ed.totalVisRows
    jl      @@ht_vr_ok
    mov     eax, g_Ed.totalVisRows
    dec     eax
    jns     @@ht_vr_ok
    xor     eax, eax
@@ht_vr_ok:
    mov     r9, g_Ed.pVisRows
    test    r9, r9
    jz      @@ht_nowrap
    imul    eax, SIZEOF VIS_ROW
    mov     ecx, DWORD PTR [r9 + rax + VIS_ROW.logicalLine]
    mov     r10d, DWORD PTR [r9 + rax + VIS_ROW.startOff]
    mov     r11d, DWORD PTR [r9 + rax + VIS_ROW.charLen]
    mov     DWORD PTR [rsp + 28h], r10d
    mov     DWORD PTR [rsp + 2Ch], r11d
    call    Doc_GetLineSpan                 ; rax=pLineW, r8d=lineStartOff
    mov     r10d, DWORD PTR [rsp + 28h]
    lea     rax, [rax + r10*2]
    add     r8d, r10d
    mov     edx, DWORD PTR [rsp + 2Ch]
    jmp     @@ht_have_span
@@ht_nowrap:
    cmp     eax, g_Ed.totalLines
    jl      @@line_ok
    mov     eax, g_Ed.totalLines
    dec     eax
@@line_ok:
    mov     ecx, eax
    call    Doc_GetLineSpan                 ; rax=pLineW, edx=lineLen, r8d=lineStartOff
@@ht_have_span:
    mov     rsi, rax
    mov     r13d, edx                       ; r13d = lineLen
    mov     r14d, r8d                       ; r14d = lineStartOff

    test    r13d, r13d
    jle     @@ret_start
    cmp     r13d, MAX_HL_LINE_LEN
    ja      @@fast_est

    mov     rcx, g_Ed.hWndMain
    call    GetDC
    mov     rdi, rax
    mov     rcx, rdi
    mov     rdx, g_Ed.hFontCode
    call    SelectObject
    mov     QWORD PTR [rsp + 20h], rax

    xor     ebx, ebx                        ; lo = 0
    mov     ebp, r13d                       ; hi = lineLen
@@bs:
    cmp     ebx, ebp
    jge     @@bs_done
    lea     eax, [ebx + ebp + 1]
    shr     eax, 1
    mov     DWORD PTR [rsp + 28h], eax
    mov     rcx, rdi
    mov     rdx, rsi
    mov     r8d, eax
    call    MeasureTextPx
    cmp     eax, r12d
    jg      @@go_left
    mov     ebx, DWORD PTR [rsp + 28h]
    jmp     @@bs
@@go_left:
    mov     ebp, DWORD PTR [rsp + 28h]
    dec     ebp
    jmp     @@bs
@@bs_done:
    mov     rcx, rdi
    mov     rdx, QWORD PTR [rsp + 20h]
    call    SelectObject
    mov     rcx, g_Ed.hWndMain
    mov     rdx, rdi
    call    ReleaseDC
    lea     eax, [r14d + ebx]
    jmp     @@done

@@fast_est:
    mov     eax, r12d
    xor     edx, edx
    div     g_Ed.charW
    cmp     eax, r13d
    jle     @@fe_ok
    mov     eax, r13d
@@fe_ok:
    add     eax, r14d
    jmp     @@done

@@ret_start:
    mov     eax, r14d
@@done:
    add     rsp, 30h
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
Doc_HitTestXY ENDP

; =============================================================================
; =============================================================================
EnsureBackBuffer PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    sub     rsp, 20h
    .allocstack 20h
    .endprolog

    test    ecx, ecx
    jle     @@done
    test    edx, edx
    jle     @@done
    cmp     ecx, g_Ed.memW
    jne     @@recreate
    cmp     edx, g_Ed.memH
    je      @@done

@@recreate:
    mov     ebx, ecx
    mov     esi, edx

    cmp     g_Ed.hMemDC, 0
    je      @@alloc_new
    mov     rcx, g_Ed.hMemDC
    mov     rdx, g_Ed.hOldBmp
    call    SelectObject
    mov     rcx, g_Ed.hMemBmp
    call    DeleteObject
    mov     rcx, g_Ed.hMemDC
    call    DeleteDC
    mov     g_Ed.hMemDC, 0

@@alloc_new:
    mov     rcx, g_Ed.hWndMain
    call    GetDC
    mov     rdi, rax                        ; rdi = hdcScreen

    mov     rcx, rdi
    call    CreateCompatibleDC
    mov     g_Ed.hMemDC, rax

    mov     rcx, rdi
    mov     edx, ebx
    mov     r8d, esi
    call    CreateCompatibleBitmap
    mov     g_Ed.hMemBmp, rax

    mov     rcx, g_Ed.hMemDC
    mov     rdx, g_Ed.hMemBmp
    call    SelectObject
    mov     g_Ed.hOldBmp, rax

    mov     rcx, g_Ed.hWndMain
    mov     rdx, rdi
    call    ReleaseDC

    mov     g_Ed.memW, ebx
    mov     g_Ed.memH, esi

@@done:
    add     rsp, 20h
    pop     rdi
    pop     rsi
    pop     rbx
    ret
EnsureBackBuffer ENDP

; =============================================================================
; =============================================================================
PaintFrame PROC FRAME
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
    ; 8 pushes = 64; +8 ret = 72; sub 348h -> 72 + 840 = 912 (16-byte aligned!)
    sub     rsp, 348h
    .allocstack 348h
    .endprolog

    ; [rsp+40h] hdcScreen (QWORD)
    ; [rsp+48h] editH (DWORD)
    ; [rsp+4Ch] visLines (DWORD)
    ; [rsp+50h] visCols (DWORD)
    ; [rsp+54h] selMin (DWORD)
    ; [rsp+58h] selMax (DWORD)
    ; [rsp+5Ch] curVisRow (DWORD)
    ; [rsp+60h] lineStartOff (DWORD)
    ; [rsp+64h] lineLen (DWORD)
    ; [rsp+68h] pLineW (QWORD)
    ; [rsp+70h] spanCount (DWORD)
    ; [rsp+74h] rowY (DWORD)
    ; [rsp+78h..87h] rcTmp (RECT)
    ; [rsp+90h..28Fh] szBuf (512 bytes)

    mov     QWORD PTR [rsp + 40h], rcx
    mov     ecx, g_Ed.clientW
    mov     edx, g_Ed.clientH
    call    EnsureBackBuffer
    mov     rsi, g_Ed.hMemDC                ; rsi = hMemDC
    test    rsi, rsi
    jz      @@done

    mov     eax, g_Ed.clientH
    sub     eax, STATUSBAR_HEIGHT
    jns     @@eh_ok
    xor     eax, eax
@@eh_ok:
    mov     DWORD PTR [rsp + 48h], eax      ; editH

    mov     DWORD PTR [rsp + 78h], GUTTER_WIDTH
    mov     DWORD PTR [rsp + 7Ch], 0
    mov     ecx, g_Ed.clientW
    mov     DWORD PTR [rsp + 80h], ecx
    mov     DWORD PTR [rsp + 84h], eax
    mov     rcx, rsi
    lea     rdx, [rsp + 78h]
    mov     r8, g_Ed.hBrushBg
    call    FillRect

    cmp     g_Ed.mdPreviewMode, 0
    je      @@pf_code_mode
    cmp     g_Ed.langId, LANG_MARKDOWN
    jne     @@pf_code_mode
    mov     rcx, rsi
    mov     edx, g_Ed.clientW
    mov     r8d, DWORD PTR [rsp + 48h]
    call    MD_PaintPreview
    jmp     @@draw_status

@@pf_code_mode:
    mov     DWORD PTR [rsp + 78h], 0
    mov     DWORD PTR [rsp + 7Ch], 0
    mov     DWORD PTR [rsp + 80h], GUTTER_WIDTH
    mov     eax, DWORD PTR [rsp + 48h]
    mov     DWORD PTR [rsp + 84h], eax
    mov     rcx, rsi
    lea     rdx, [rsp + 78h]
    mov     r8, g_Ed.hBrushGutter
    call    FillRect

    mov     rcx, rsi
    mov     rdx, g_Ed.hPenBorder
    call    SelectObject
    mov     r15, rax
    mov     rcx, rsi
    mov     edx, GUTTER_WIDTH - 1
    xor     r8d, r8d
    xor     r9d, r9d
    call    MoveToEx
    mov     rcx, rsi
    mov     edx, GUTTER_WIDTH - 1
    mov     r8d, DWORD PTR [rsp + 48h]
    call    LineTo
    mov     rcx, rsi
    mov     rdx, r15
    call    SelectObject

    mov     eax, DWORD PTR [rsp + 48h]
    xor     edx, edx
    div     g_Ed.lineH
    inc     eax
    mov     DWORD PTR [rsp + 4Ch], eax      ; visLines

    mov     eax, g_Ed.clientW
    sub     eax, GUTTER_WIDTH + CODE_PAD_X
    jns     @@vw_ok
    xor     eax, eax
@@vw_ok:
    xor     edx, edx
    div     g_Ed.charW
    add     eax, 2
    mov     DWORD PTR [rsp + 50h], eax      ; visCols

    mov     eax, g_Ed.caretPos
    mov     edx, g_Ed.selAnchor
    cmp     eax, edx
    jle     @@sel_ord
    xchg    eax, edx
@@sel_ord:
    mov     DWORD PTR [rsp + 54h], eax      ; selMin
    mov     DWORD PTR [rsp + 58h], edx      ; selMax

    mov     rcx, rsi
    mov     edx, TRANSPARENT
    call    SetBkMode

    mov     eax, g_Ed.scrollY
    mov     DWORD PTR [rsp + 2A0h], eax     ; curLogicalLine
    mov     DWORD PTR [rsp + 2A4h], 0
    mov     eax, g_Ed.clientW
    sub     eax, GUTTER_WIDTH + CODE_PAD_X + 10
    cmp     eax, 80
    jge     @@av_ok
    mov     eax, 80
@@av_ok:
    mov     DWORD PTR [rsp + 2A8h], eax     ; availPx
    mov     g_Ed.caretFoundInPaint, 0
    mov     DWORD PTR [rsp + 5Ch], 0        ; curVisRow = 0

@@row_loop:
    mov     eax, DWORD PTR [rsp + 5Ch]
    cmp     eax, DWORD PTR [rsp + 4Ch]
    jge     @@draw_caret

    cmp     g_Ed.wordWrap, 0
    je      @@skip_folded
    mov     ecx, g_Ed.scrollY
    add     ecx, eax
    cmp     ecx, g_Ed.totalVisRows
    jge     @@draw_caret
    mov     r9, g_Ed.pVisRows
    test    r9, r9
    jz      @@draw_caret
    imul    ecx, SIZEOF VIS_ROW
    mov     ebx, DWORD PTR [r9 + rcx + VIS_ROW.logicalLine]
    mov     edx, DWORD PTR [r9 + rcx + VIS_ROW.startOff]
    mov     r8d, DWORD PTR [r9 + rcx + VIS_ROW.charLen]
    mov     DWORD PTR [rsp + 2A0h], ebx
    mov     DWORD PTR [rsp + 2A4h], edx
    mov     DWORD PTR [rsp + 2B0h], r8d     ; cached chunkLen
    jmp     @@vis_line_ok

@@skip_folded:
    mov     ebx, DWORD PTR [rsp + 2A0h]
    cmp     ebx, g_Ed.totalLines
    jge     @@draw_caret
    cmp     g_Ed.enableFolding, 0
    je      @@vis_line_ok
    mov     r9, g_Ed.pFoldState
    test    r9, r9
    jz      @@vis_line_ok
    cmp     BYTE PTR [r9 + rbx], 2
    jne     @@vis_line_ok
    inc     DWORD PTR [rsp + 2A0h]
    mov     DWORD PTR [rsp + 2A4h], 0
    jmp     @@skip_folded
@@vis_line_ok:
    mov     eax, DWORD PTR [rsp + 5Ch]

    imul    eax, g_Ed.lineH
    mov     DWORD PTR [rsp + 74h], eax      ; rowY

    lea     ecx, [ebx + 1]
    cmp     ecx, g_Ed.curLine
    jne     @@draw_lnum
    mov     DWORD PTR [rsp + 78h], GUTTER_WIDTH
    mov     DWORD PTR [rsp + 7Ch], eax
    mov     edx, g_Ed.clientW
    mov     DWORD PTR [rsp + 80h], edx
    add     eax, g_Ed.lineH
    mov     DWORD PTR [rsp + 84h], eax
    mov     rcx, rsi
    lea     rdx, [rsp + 78h]
    mov     r8, g_Ed.hBrushCurLine
    call    FillRect

@@draw_lnum:
    mov     rcx, rsi
    mov     rdx, g_Ed.hFontUI
    call    SelectObject
    mov     r15, rax

    lea     eax, [ebx + 1]
    mov     edx, g_Ed.clrLineNum
    cmp     eax, g_Ed.curLine
    jne     @@ln_clr
    mov     edx, g_Ed.clrLineNumAct
@@ln_clr:
    mov     rcx, rsi
    call    SetTextColor

    cmp     DWORD PTR [rsp + 2A4h], 0
    jne     @@skip_lnum_text
    lea     rcx, [rsp + 90h]
    lea     rdx, szLineNumFmt
    lea     r8d, [ebx + 1]
    call    wsprintfW

    mov     DWORD PTR [rsp + 78h], 2
    mov     eax, DWORD PTR [rsp + 74h]
    mov     DWORD PTR [rsp + 7Ch], eax
    mov     DWORD PTR [rsp + 80h], GUTTER_WIDTH - 22
    add     eax, g_Ed.lineH
    mov     DWORD PTR [rsp + 84h], eax
    mov     rcx, rsi
    lea     rdx, [rsp + 90h]
    mov     r8d, -1
    lea     r9, [rsp + 78h]
    mov     DWORD PTR [rsp + 20h], DT_RIGHT OR DT_VCENTER OR DT_SINGLELINE
    call    DrawTextW

    cmp     g_Ed.enableFolding, 0
    je      @@skip_lnum_text
    cmp     DWORD PTR [rsp + 2A4h], 0
    jne     @@skip_lnum_text
    xor     r12d, r12d                      ; 0=open [-], 1=closed [+]
    mov     rax, g_Ed.pFoldState
    test    rax, rax
    jz      @@chk_brace_only
    cmp     BYTE PTR [rax + rbx], 1
    jne     @@chk_brace_only
    mov     r12d, 1
    jmp     @@draw_fold_box
@@chk_brace_only:
    mov     ecx, ebx
    call    Fold_LineHasOpenBrace
    test    eax, eax
    jz      @@skip_lnum_text

@@draw_fold_box:
    mov     rcx, rsi
    mov     rdx, g_hPenChevron
    test    rdx, rdx
    jnz     @@fb_pen_ok
    mov     rdx, g_Ed.hPenBorder
@@fb_pen_ok:
    call    SelectObject
    mov     QWORD PTR [rsp + 2C0h], rax

    mov     eax, g_Ed.lineH
    sar     eax, 1
    add     eax, DWORD PTR [rsp + 74h]      ; cy = rowY + lineH / 2
    mov     DWORD PTR [rsp + 2C8h], eax

    test    r12d, r12d
    jnz     @@fb_collapsed

    mov     rcx, rsi
    mov     edx, GUTTER_WIDTH - 13          ; cx - 3
    mov     r8d, eax
    sub     r8d, 2                          ; cy - 2
    xor     r9d, r9d
    call    MoveToEx
    mov     rcx, rsi
    mov     edx, GUTTER_WIDTH - 10          ; cx
    mov     r8d, DWORD PTR [rsp + 2C8h]
    add     r8d, 1                          ; cy + 1
    call    LineTo
    mov     rcx, rsi
    mov     edx, GUTTER_WIDTH - 6
    mov     r8d, DWORD PTR [rsp + 2C8h]
    sub     r8d, 3                          ; cy - 3
    call    LineTo
    jmp     @@fb_rest

@@fb_collapsed:
    mov     rcx, rsi
    mov     edx, GUTTER_WIDTH - 11          ; cx - 1
    mov     r8d, eax
    sub     r8d, 3                          ; cy - 3
    xor     r9d, r9d
    call    MoveToEx
    mov     rcx, rsi
    mov     edx, GUTTER_WIDTH - 8           ; cx + 2
    mov     r8d, DWORD PTR [rsp + 2C8h]     ; cy
    call    LineTo
    mov     rcx, rsi
    mov     edx, GUTTER_WIDTH - 12
    mov     r8d, DWORD PTR [rsp + 2C8h]
    add     r8d, 4                          ; cy + 4
    call    LineTo

@@fb_rest:
    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 2C0h]
    call    SelectObject

@@skip_lnum_text:
    mov     rcx, rsi
    mov     rdx, g_Ed.hFontCode
    call    SelectObject

    mov     ecx, ebx
    call    Doc_GetLineSpan                 ; rax=pLineW, edx=lineLen, r8d=lineStartOff
    mov     DWORD PTR [rsp + 2ACh], edx     ; fullLineLen
    cmp     g_Ed.wordWrap, 0
    je      @@no_wrap_slice

    mov     ecx, DWORD PTR [rsp + 2A4h]     ; precomputed startOff
    lea     rax, [rax + rcx*2]
    add     r8d, ecx
    mov     edx, DWORD PTR [rsp + 2B0h]     ; precomputed chunkLen
@@no_wrap_slice:
    mov     QWORD PTR [rsp + 68h], rax
    mov     DWORD PTR [rsp + 64h], edx
    mov     DWORD PTR [rsp + 60h], r8d

    mov     rcx, rsi
    call    SaveDC
    mov     DWORD PTR [rsp + 88h], eax      ; savedDC

    mov     rcx, rsi
    mov     edx, GUTTER_WIDTH
    xor     r8d, r8d
    mov     r9d, g_Ed.clientW
    mov     eax, DWORD PTR [rsp + 48h]
    mov     DWORD PTR [rsp + 20h], eax
    call    IntersectClipRect

    ; originX = GUTTER_WIDTH + CODE_PAD_X - scrollX * charW
    mov     eax, g_Ed.scrollX
    imul    eax, g_Ed.charW
    mov     r14d, GUTTER_WIDTH + CODE_PAD_X
    sub     r14d, eax

    mov     ecx, DWORD PTR [rsp + 54h]      ; selMin
    mov     r9d, DWORD PTR [rsp + 58h]      ; selMax
    cmp     ecx, r9d
    je      @@draw_guides

    mov     r8d, DWORD PTR [rsp + 60h]      ; lineStartOff
    mov     edx, DWORD PTR [rsp + 64h]      ; lineLen
    lea     r10d, [r8d + edx + 1]
    cmp     r9d, r8d
    jle     @@draw_guides
    cmp     ecx, r10d
    jge     @@draw_guides

    sub     ecx, r8d
    jns     @@sc_ok
    xor     ecx, ecx
@@sc_ok:
    sub     r9d, r8d
    cmp     r9d, edx
    jle     @@ec_ok
    mov     r9d, edx
@@ec_ok:
    mov     edi, ecx                        ; sCol
    mov     ebp, r9d                        ; eCol
    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 68h]
    mov     r8d, edi
    call    MeasureTextPx
    add     eax, r14d
    mov     DWORD PTR [rsp + 78h], eax      ; left

    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 68h]
    mov     r8d, ebp
    call    MeasureTextPx
    add     eax, r14d
    cmp     eax, DWORD PTR [rsp + 78h]
    jne     @@sel_r_ok
    add     eax, g_Ed.charW
@@sel_r_ok:
    mov     DWORD PTR [rsp + 80h], eax      ; right
    mov     eax, DWORD PTR [rsp + 74h]
    mov     DWORD PTR [rsp + 7Ch], eax
    add     eax, g_Ed.lineH
    mov     DWORD PTR [rsp + 84h], eax
    mov     rcx, rsi
    lea     rdx, [rsp + 78h]
    mov     r8, g_Ed.hBrushSel
    call    FillRect

@@draw_guides:
    cmp     g_Ed.showGuides, 0
    je      @@draw_code_line
    cmp     g_Ed.hPenGuide, 0
    je      @@draw_code_line
    cmp     DWORD PTR [rsp + 2A4h], 0
    jne     @@draw_code_line
    mov     r10, QWORD PTR [rsp + 68h]      ; pLineW
    mov     r11d, DWORD PTR [rsp + 64h]     ; lineLen
    xor     ecx, ecx                        ; leadSpaces = 0
    xor     edx, edx                        ; idx = 0
@@ig_cnt:
    cmp     edx, r11d
    jge     @@ig_cnt_done
    movzx   eax, WORD PTR [r10 + rdx*2]
    cmp     eax, ' '
    jne     @@ig_chk_tab
    inc     ecx
    inc     edx
    jmp     @@ig_cnt
@@ig_chk_tab:
    cmp     eax, 09h
    jne     @@ig_cnt_done
    add     ecx, g_Ed.tabWidth
    inc     edx
    jmp     @@ig_cnt
@@ig_cnt_done:
    mov     r8d, g_Ed.tabWidth
    cmp     g_Ed.langId, LANG_JSON
    je      @@ig_s2
    cmp     g_Ed.langId, LANG_XML
    je      @@ig_s2
    cmp     g_Ed.langId, LANG_HTML
    je      @@ig_s2
    jmp     @@ig_s_ok
@@ig_s2:
    mov     r8d, 2
@@ig_s_ok:
    cmp     ecx, r8d
    jl      @@draw_code_line
    mov     DWORD PTR [rsp + 2C8h], ecx     ; leadSpaces
    mov     DWORD PTR [rsp + 2CCh], r8d     ; stepCols

    mov     rcx, rsi
    mov     rdx, g_Ed.hPenGuide
    call    SelectObject
    mov     QWORD PTR [rsp + 2B8h], rax

    mov     edi, DWORD PTR [rsp + 2CCh]
@@ig_draw_lp:
    cmp     edi, DWORD PTR [rsp + 2C8h]
    jg      @@ig_draw_done
    mov     eax, edi
    sub     eax, DWORD PTR [rsp + 2CCh]
    lea     r10, g_AsciiWidths
    mov     ecx, DWORD PTR [r10 + 20h*4]
    test    ecx, ecx
    jg      @@ig_sw_ok
    mov     ecx, g_Ed.charW
@@ig_sw_ok:
    imul    eax, ecx
    add     eax, r14d
    add     eax, 3
    cmp     eax, GUTTER_WIDTH
    jl      @@ig_nx
    cmp     eax, g_Ed.clientW
    jge     @@ig_draw_done
    mov     DWORD PTR [rsp + 2C4h], eax     ; lineX

    mov     rcx, rsi
    mov     edx, eax
    mov     r8d, DWORD PTR [rsp + 74h]
    xor     r9d, r9d
    call    MoveToEx
    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 2C4h]
    mov     r8d, DWORD PTR [rsp + 74h]
    add     r8d, g_Ed.lineH
    call    LineTo
@@ig_nx:
    add     edi, DWORD PTR [rsp + 2CCh]
    jmp     @@ig_draw_lp
@@ig_draw_done:
    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 2B8h]
    call    SelectObject

@@draw_code_line:
    mov     edx, DWORD PTR [rsp + 64h]      ; lineLen
    mov     eax, g_Ed.caretPos
    cmp     eax, DWORD PTR [rsp + 60h]
    jne     @@chk_empty_line
    mov     g_Ed.caretPxX, r14d
    mov     ecx, DWORD PTR [rsp + 74h]
    mov     g_Ed.caretPxY, ecx
    mov     g_Ed.caretFoundInPaint, 1
@@chk_empty_line:
    test    edx, edx
    jle     @@restore_clip

    cmp     g_Ed.langId, LANG_PLAIN
    je      @@fast_plain_line
    cmp     edx, MAX_HL_LINE_LEN
    ja      @@fast_plain_line
    cmp     g_Ed.totalLines, 1
    jne     @@hl_line
    cmp     edx, 512
    ja      @@fast_plain_line

@@hl_line:
    mov     rcx, QWORD PTR [rsp + 68h]
    mov     edx, DWORD PTR [rsp + 64h]
    mov     r8d, g_Ed.langId
    lea     r9, g_SpanBuf
    mov     DWORD PTR [rsp + 20h], MAX_LINE_SPANS
    call    Syntax_TokenizeLineW
    mov     DWORD PTR [rsp + 70h], eax      ; spanCount

    lea     r12, g_SpanBuf
    xor     r13d, r13d                      ; spanIdx
    mov     edi, r14d

@@span_loop:
    cmp     r13d, DWORD PTR [rsp + 70h]
    jge     @@restore_clip
    cmp     edi, g_Ed.clientW
    jge     @@restore_clip

    mov     ecx, DWORD PTR [r12 + HL_SPAN.startCol]
    mov     ebp, DWORD PTR [r12 + HL_SPAN.spanLen]
    mov     rax, QWORD PTR [rsp + 68h]
    lea     rax, [rax + rcx*2]
    mov     QWORD PTR [rsp + 298h], rax     ; pSpanStr

    mov     rcx, rsi
    mov     rdx, rax
    mov     r8d, ebp
    call    MeasureTextPx
    mov     DWORD PTR [rsp + 290h], eax     ; spanPx

    lea     ecx, [edi + eax]
    cmp     ecx, GUTTER_WIDTH
    jl      @@adv_span

    mov     edx, DWORD PTR [r12 + HL_SPAN.colorRef]
    cmp     edx, CLR_DEFAULT
    jne     @@sp_clr_ok
    mov     edx, g_Ed.clrDefaultTxt
@@sp_clr_ok:
    mov     rcx, rsi
    call    SetTextColor

    mov     DWORD PTR [rsp + 78h], edi
    mov     eax, DWORD PTR [rsp + 74h]
    add     eax, 1
    mov     DWORD PTR [rsp + 7Ch], eax
    mov     ecx, g_Ed.clientW
    mov     DWORD PTR [rsp + 80h], ecx
    add     eax, g_Ed.lineH
    mov     DWORD PTR [rsp + 84h], eax
    mov     rcx, QWORD PTR [rsp + 298h]
    mov     edx, ebp
    call    ExpandTabsW                     ; rax=pExpW, edx=expLen
    mov     r8d, edx
    mov     rdx, rax
    mov     rcx, rsi
    lea     r9, [rsp + 78h]
    mov     DWORD PTR [rsp + 20h], DT_LEFT OR DT_NOPREFIX OR DT_SINGLELINE
    call    DrawTextW

@@adv_span:
    mov     eax, g_Ed.caretPos
    sub     eax, DWORD PTR [rsp + 60h]      ; localCaretCol
    js      @@span_next_step
    cmp     eax, DWORD PTR [rsp + 64h]
    jg      @@span_next_step
    mov     ecx, DWORD PTR [r12 + HL_SPAN.startCol]
    cmp     eax, ecx
    jl      @@span_next_step
    lea     edx, [ecx + ebp]                ; spanEnd
    cmp     eax, edx
    jg      @@span_next_step
    sub     eax, ecx                        ; offset inside this span
    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 298h]
    mov     r8d, eax
    call    MeasureTextPx
    add     eax, edi
    mov     g_Ed.caretPxX, eax
    mov     eax, DWORD PTR [rsp + 74h]
    mov     g_Ed.caretPxY, eax
    mov     g_Ed.caretFoundInPaint, 1
@@span_next_step:
    add     edi, DWORD PTR [rsp + 290h]
    add     r12, SIZEOF HL_SPAN
    inc     r13d
    jmp     @@span_loop

@@fast_plain_line:
    mov     r10, QWORD PTR [rsp + 68h]      ; pLineW
    mov     r11d, edx                       ; lineLen
    mov     r8d, g_Ed.scrollX
    imul    r8d, g_Ed.charW                 ; r8d = scrollPx
    xor     edi, edi                        ; edi = startIdx
    xor     r9d, r9d                        ; r9d = accPx
    test    r8d, r8d
    jle     @@fp_got_start
@@fp_skip_lp:
    cmp     edi, r11d
    jge     @@restore_clip
    movzx   eax, WORD PTR [r10 + rdi*2]
    cmp     eax, 09h
    je      @@fp_sk_tab
    cmp     eax, 128
    jae     @@fp_sk_na
    lea     rcx, g_AsciiWidths
    mov     edx, DWORD PTR [rcx + rax*4]
    test    edx, edx
    jg      @@fp_sk_w
    mov     edx, g_Ed.charW
    jmp     @@fp_sk_w
@@fp_sk_tab:
    mov     edx, g_Ed.tabWidth
    test    edx, edx
    jg      @@fp_sk_tw
    mov     edx, 4
@@fp_sk_tw:
    imul    edx, g_Ed.charW
    jmp     @@fp_sk_w
@@fp_sk_na:
    cmp     eax, 2E80h
    jae     @@fp_sk_cjk
    cmp     eax, 2014h
    je      @@fp_sk_cjk
    cmp     eax, 2026h
    je      @@fp_sk_cjk
    mov     edx, g_Ed.charW
    jmp     @@fp_sk_w
@@fp_sk_cjk:
    mov     edx, g_Ed.cjkCharW
@@fp_sk_w:
    lea     ecx, [r9d + edx]
    cmp     ecx, r8d
    jg      @@fp_got_start
    mov     r9d, ecx
    inc     edi
    jmp     @@fp_skip_lp

@@fp_got_start:
    cmp     edi, r11d
    jge     @@restore_clip
    mov     eax, GUTTER_WIDTH + CODE_PAD_X
    add     eax, r9d
    sub     eax, r8d
    mov     DWORD PTR [rsp + 2C4h], eax     ; drawX

    mov     r9d, eax                        ; curX = drawX
    mov     r8d, g_Ed.clientW
    add     r8d, 64                         ; limitX
    mov     ecx, edi                        ; endIdx = startIdx
@@fp_vis_lp:
    cmp     ecx, r11d
    jge     @@fp_vis_done
    cmp     r9d, r8d
    jge     @@fp_vis_done
    movzx   eax, WORD PTR [r10 + rcx*2]
    cmp     eax, 09h
    je      @@fp_vs_tab
    cmp     eax, 128
    jae     @@fp_vs_na
    lea     rdx, g_AsciiWidths
    mov     eax, DWORD PTR [rdx + rax*4]
    test    eax, eax
    jg      @@fp_vs_w
    mov     eax, g_Ed.charW
    jmp     @@fp_vs_w
@@fp_vs_tab:
    mov     eax, g_Ed.tabWidth
    test    eax, eax
    jg      @@fp_vs_tw
    mov     eax, 4
@@fp_vs_tw:
    imul    eax, g_Ed.charW
    jmp     @@fp_vs_w
@@fp_vs_na:
    cmp     eax, 2E80h
    jae     @@fp_vs_cjk
    cmp     eax, 2014h
    je      @@fp_vs_cjk
    cmp     eax, 2026h
    je      @@fp_vs_cjk
    mov     eax, g_Ed.charW
    jmp     @@fp_vs_w
@@fp_vs_cjk:
    mov     eax, g_Ed.cjkCharW
@@fp_vs_w:
    add     r9d, eax
    inc     ecx
    jmp     @@fp_vis_lp

@@fp_vis_done:
    mov     ebp, ecx
    sub     ebp, edi                        ; ebp = drawLen
    test    ebp, ebp
    jle     @@restore_clip

    mov     rcx, rsi
    mov     edx, g_Ed.clrDefaultTxt
    call    SetTextColor

    mov     eax, DWORD PTR [rsp + 2C4h]     ; drawX
    mov     DWORD PTR [rsp + 78h], eax
    mov     eax, DWORD PTR [rsp + 74h]
    add     eax, 1
    mov     DWORD PTR [rsp + 7Ch], eax
    mov     ecx, g_Ed.clientW
    mov     DWORD PTR [rsp + 80h], ecx
    add     eax, g_Ed.lineH
    mov     DWORD PTR [rsp + 84h], eax
    mov     rax, QWORD PTR [rsp + 68h]
    lea     rcx, [rax + rdi*2]
    mov     edx, ebp
    call    ExpandTabsW                     ; rax=pExpW, edx=expLen
    mov     r8d, edx
    mov     rdx, rax
    mov     rcx, rsi
    lea     r9, [rsp + 78h]
    mov     DWORD PTR [rsp + 20h], DT_LEFT OR DT_NOPREFIX OR DT_SINGLELINE
    call    DrawTextW

    mov     eax, g_Ed.caretPos
    sub     eax, DWORD PTR [rsp + 60h]
    js      @@restore_clip
    cmp     eax, DWORD PTR [rsp + 64h]
    jg      @@restore_clip
    sub     eax, edi
    js      @@restore_clip
    cmp     eax, ebp
    jg      @@restore_clip
    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 68h]
    lea     rdx, [rdx + rdi*2]
    mov     r8d, eax
    call    MeasureTextPx
    add     eax, DWORD PTR [rsp + 2C4h]     ; drawX
    mov     g_Ed.caretPxX, eax
    mov     eax, DWORD PTR [rsp + 74h]
    mov     g_Ed.caretPxY, eax
    mov     g_Ed.caretFoundInPaint, 1

    cmp     g_Ed.enableFolding, 0
    je      @@restore_clip
    mov     rax, g_Ed.pFoldState
    test    rax, rax
    jz      @@restore_clip
    cmp     BYTE PTR [rax + rbx], 1
    jne     @@restore_clip

    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 68h]
    mov     r8d, DWORD PTR [rsp + 64h]
    call    MeasureTextPx
    add     eax, r14d
    add     eax, 10
    mov     DWORD PTR [rsp + 2C8h], eax     ; pillLeft

    mov     rax, g_Ed.pFoldCount
    mov     r8d, 1
    test    rax, rax
    jz      @@fmt_pill
    mov     r8d, DWORD PTR [rax + rbx*4]
@@fmt_pill:
    lea     rcx, [rsp + 90h]
    lea     rdx, szFoldPillFmt
    call    wsprintfW

    mov     rcx, rsi
    mov     rdx, g_Ed.hFontUI
    call    SelectObject
    mov     QWORD PTR [rsp + 2B8h], rax

    lea     rcx, [rsp + 90h]
    call    lstrlenW
    mov     r8d, eax
    mov     rcx, rsi
    lea     rdx, [rsp + 90h]
    call    MeasureTextPx
    add     eax, 10                         ; pillWidth
    mov     DWORD PTR [rsp + 2CCh], eax

    mov     rcx, rsi
    mov     rdx, g_Ed.hBrushSel
    call    SelectObject
    mov     QWORD PTR [rsp + 2C0h], rax
    mov     rcx, rsi
    mov     rdx, g_Ed.hPenBorder
    call    SelectObject
    mov     r15, rax

    mov     edx, DWORD PTR [rsp + 2C8h]     ; left
    mov     r8d, DWORD PTR [rsp + 74h]
    add     r8d, 2                          ; top
    mov     r9d, edx
    add     r9d, DWORD PTR [rsp + 2CCh]     ; right
    mov     eax, DWORD PTR [rsp + 74h]
    add     eax, g_Ed.lineH
    sub     eax, 2                          ; bottom
    mov     DWORD PTR [rsp + 78h], edx
    mov     DWORD PTR [rsp + 7Ch], r8d
    mov     DWORD PTR [rsp + 80h], r9d
    mov     DWORD PTR [rsp + 84h], eax
    mov     DWORD PTR [rsp + 20h], eax
    mov     DWORD PTR [rsp + 28h], 8
    mov     DWORD PTR [rsp + 30h], 8
    mov     rcx, rsi
    call    RoundRect

    mov     rcx, rsi
    mov     rdx, r15
    call    SelectObject
    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 2C0h]
    call    SelectObject

    mov     rcx, rsi
    mov     edx, g_Ed.clrLineNumAct
    call    SetTextColor
    mov     rcx, rsi
    lea     rdx, [rsp + 90h]
    mov     r8d, -1
    lea     r9, [rsp + 78h]
    mov     DWORD PTR [rsp + 20h], 1 OR DT_VCENTER OR DT_SINGLELINE
    call    DrawTextW

    mov     rcx, rsi
    mov     rdx, QWORD PTR [rsp + 2B8h]
    call    SelectObject

@@restore_clip:
    mov     rcx, rsi
    mov     edx, DWORD PTR [rsp + 88h]
    call    RestoreDC

@@next_row:
    cmp     g_Ed.wordWrap, 0
    jne     @@inc_vis
    inc     DWORD PTR [rsp + 2A0h]
    mov     DWORD PTR [rsp + 2A4h], 0
@@inc_vis:
    inc     DWORD PTR [rsp + 5Ch]
    jmp     @@row_loop

@@draw_caret:
    cmp     g_Ed.hasFocus, 0
    je      @@draw_status
    cmp     g_Ed.caretFoundInPaint, 0
    je      @@draw_status

    call    UpdateImePosition
    cmp     g_Ed.caretVisible, 0
    je      @@draw_status

    mov     ecx, g_Ed.caretPxX
    mov     r8d, g_Ed.caretPxY
    cmp     ecx, GUTTER_WIDTH
    jl      @@draw_status
    cmp     ecx, g_Ed.clientW
    jge     @@draw_status

    mov     DWORD PTR [rsp + 78h], ecx
    mov     DWORD PTR [rsp + 7Ch], r8d
    add     ecx, 2
    mov     DWORD PTR [rsp + 80h], ecx
    add     r8d, g_Ed.lineH
    mov     DWORD PTR [rsp + 84h], r8d
    mov     rcx, rsi
    lea     rdx, [rsp + 78h]
    mov     r8, g_Ed.hBrushCaret
    call    FillRect

@@draw_status:
    mov     ebx, DWORD PTR [rsp + 48h]      ; topY
    mov     DWORD PTR [rsp + 78h], 0
    mov     DWORD PTR [rsp + 7Ch], ebx
    mov     eax, g_Ed.clientW
    mov     DWORD PTR [rsp + 80h], eax
    mov     eax, g_Ed.clientH
    mov     DWORD PTR [rsp + 84h], eax
    mov     rcx, rsi
    lea     rdx, [rsp + 78h]
    mov     r8, g_Ed.hBrushStatus
    call    FillRect

    mov     rcx, rsi
    mov     rdx, g_Ed.hPenBorder
    call    SelectObject
    mov     r15, rax
    mov     rcx, rsi
    xor     edx, edx
    mov     r8d, ebx
    xor     r9d, r9d
    call    MoveToEx
    mov     rcx, rsi
    mov     edx, g_Ed.clientW
    mov     r8d, ebx
    call    LineTo
    mov     rcx, rsi
    mov     rdx, r15
    call    SelectObject

    mov     ecx, g_Ed.encodingId
    call    GetEncodingNameW
    mov     r12, rax
    mov     ecx, g_Ed.langId
    call    Syntax_GetLangNameW
    mov     r13, rax

    mov     ecx, STR_STATUS_FMT
    call    UI_GetStr
    mov     rdx, rax
    lea     rcx, [rsp + 90h]
    mov     r8d, g_Ed.curLine
    mov     r9d, g_Ed.curCol
    mov     eax, g_Ed.totalLines
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, g_Ed.docLen
    mov     DWORD PTR [rsp + 28h], eax
    mov     QWORD PTR [rsp + 30h], r12
    call    wsprintfW

    mov     rcx, rsi
    mov     rdx, g_Ed.hFontUI
    call    SelectObject
    mov     r15, rax
    mov     rcx, rsi
    mov     edx, g_Ed.clrStatusTxt
    call    SetTextColor

    mov     rcx, rsi
    lea     rdx, [rsp + 90h]
    mov     r8d, -1
    lea     r9, [rsp + 78h]
    mov     DWORD PTR [rsp + 20h], DT_LEFT OR DT_VCENTER OR DT_SINGLELINE
    call    DrawTextW

    lea     rcx, [rsp + 90h]
    lea     rdx, szStatusLangFmt
    mov     r8, r13
    call    wsprintfW
    mov     r14d, eax                       ; langStrLen
    mov     rcx, rsi
    lea     rdx, [rsp + 90h]
    mov     r8d, r14d
    lea     r9, [rsp + 60h]                 ; SIZE (cx, cy)
    call    GetTextExtentPoint32W
    mov     eax, DWORD PTR [rsp + 60h]      ; textW
    add     eax, 16                         ; padding
    mov     ecx, g_Ed.clientW
    sub     ecx, 8                          ; right
    mov     edx, ecx
    sub     edx, eax                        ; left
    mov     g_Ed.mdLangBtnLeft, edx
    mov     g_Ed.mdLangBtnRight, ecx

    mov     DWORD PTR [rsp + 78h], edx
    lea     eax, [ebx + 3]
    mov     DWORD PTR [rsp + 7Ch], eax
    mov     DWORD PTR [rsp + 80h], ecx
    mov     eax, g_Ed.clientH
    sub     eax, 3
    mov     DWORD PTR [rsp + 84h], eax
    mov     rcx, rsi
    lea     rdx, [rsp + 78h]
    mov     r8, g_Ed.hBrushCurLine
    call    FillRect
    mov     rcx, rsi
    mov     edx, CLR_KEYWORD
    cmp     g_Ed.themeId, 1
    jne     @@sb_lc_ok
    mov     edx, 00FAA560h
@@sb_lc_ok:
    call    SetTextColor
    mov     rcx, rsi
    lea     rdx, [rsp + 90h]
    mov     r8d, r14d
    lea     r9, [rsp + 78h]
    mov     DWORD PTR [rsp + 20h], DT_CENTER OR DT_VCENTER OR DT_SINGLELINE
    call    DrawTextW

    mov     g_Ed.mdPrevBtnLeft, 0
    mov     g_Ed.mdPrevBtnRight, 0
    cmp     g_Ed.langId, LANG_MARKDOWN
    jne     @@sb_done_ui
    mov     ecx, g_Ed.mdLangBtnLeft
    sub     ecx, 8                          ; prevRight
    mov     edx, ecx
    sub     edx, 68
    mov     g_Ed.mdPrevBtnLeft, edx
    mov     g_Ed.mdPrevBtnRight, ecx
    mov     DWORD PTR [rsp + 78h], edx
    lea     eax, [ebx + 3]
    mov     DWORD PTR [rsp + 7Ch], eax
    mov     DWORD PTR [rsp + 80h], ecx
    mov     eax, g_Ed.clientH
    sub     eax, 3
    mov     DWORD PTR [rsp + 84h], eax
    mov     rcx, rsi
    lea     rdx, [rsp + 78h]
    mov     r8, g_Ed.hBrushSel
    call    FillRect
    mov     ecx, STR_BTN_PREVIEW
    cmp     g_Ed.mdPreviewMode, 0
    je      @@sb_mp_drw
    mov     ecx, STR_BTN_SOURCE
@@sb_mp_drw:
    call    UI_GetStr
    mov     rdx, rax
    mov     rcx, rsi
    mov     r8d, -1
    lea     r9, [rsp + 78h]
    mov     DWORD PTR [rsp + 20h], DT_CENTER OR DT_VCENTER OR DT_SINGLELINE
    call    DrawTextW

@@sb_done_ui:
    mov     rcx, rsi
    mov     rdx, r15
    call    SelectObject

    mov     rcx, QWORD PTR [rsp + 40h]      ; hdcScreen
    xor     edx, edx
    xor     r8d, r8d
    mov     r9d, g_Ed.clientW
    mov     eax, g_Ed.clientH
    mov     DWORD PTR [rsp + 20h], eax
    mov     QWORD PTR [rsp + 28h], rsi      ; hMemDC
    mov     DWORD PTR [rsp + 30h], 0
    mov     DWORD PTR [rsp + 38h], 0
    mov     DWORD PTR [rsp + 40h], SRCCOPY
    call    BitBlt

@@done:
    add     rsp, 348h
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
PaintFrame ENDP

; =============================================================================
; =============================================================================
Clip_CopySelection PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    sub     rsp, 20h
    .allocstack 20h
    .endprolog

    call    MD_CopySelection
    test    eax, eax
    jnz     @@done
    mov     ebx, g_Ed.caretPos
    mov     esi, g_Ed.selAnchor
    cmp     ebx, esi
    je      @@done
    jl      @@ord
    xchg    ebx, esi
@@ord:
    sub     esi, ebx                        ; esi = selLen

    mov     rcx, g_Ed.hWndMain
    call    OpenClipboard
    test    eax, eax
    jz      @@done
    call    EmptyClipboard

    mov     ecx, GMEM_MOVEABLE
    lea     edx, [esi + 1]
    shl     edx, 1
    call    GlobalAlloc
    test    rax, rax
    jz      @@close_cb
    mov     rdi, rax                        ; rdi = hMem

    mov     rcx, rdi
    call    GlobalLock
    test    rax, rax
    jz      @@close_cb

    mov     r8, g_Ed.pDocBuf
    lea     r8, [r8 + rbx*2]
    xor     ecx, ecx
@@cp:
    cmp     ecx, esi
    jge     @@cp_end
    movzx   edx, WORD PTR [r8 + rcx*2]
    mov     WORD PTR [rax + rcx*2], dx
    inc     ecx
    jmp     @@cp
@@cp_end:
    mov     WORD PTR [rax + rsi*2], 0

    mov     rcx, rdi
    call    GlobalUnlock
    mov     ecx, CF_UNICODETEXT
    mov     rdx, rdi
    call    SetClipboardData
@@close_cb:
    call    CloseClipboard
@@done:
    add     rsp, 20h
    pop     rdi
    pop     rsi
    pop     rbx
    ret
Clip_CopySelection ENDP

Clip_Paste PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    sub     rsp, 20h
    .allocstack 20h
    .endprolog

    mov     rcx, g_Ed.hWndMain
    call    OpenClipboard
    test    eax, eax
    jz      @@done

    mov     ecx, CF_UNICODETEXT
    call    GetClipboardData
    test    rax, rax
    jz      @@close_cb
    mov     rbx, rax

    mov     rcx, rbx
    call    GlobalLock
    test    rax, rax
    jz      @@close_cb
    mov     rsi, rax

    mov     rcx, rsi
    call    lstrlenW
    test    eax, eax
    jle     @@unlock
    mov     edi, eax

    xor     ecx, ecx
    lea     edx, [edi + 4]
    shl     edx, 1
    mov     r8d, MEM_COMMIT OR MEM_RESERVE
    mov     r9d, PAGE_READWRITE
    call    VirtualAlloc
    test    rax, rax
    jz      @@unlock
    mov     r8, rax
    xor     ecx, ecx
    xor     edx, edx
@@norm:
    cmp     edx, edi
    jge     @@norm_end
    movzx   r9d, WORD PTR [rsi + rdx*2]
    cmp     r9d, 0Dh
    je      @@skip
    mov     WORD PTR [r8 + rcx*2], r9w
    inc     ecx
@@skip:
    inc     edx
    jmp     @@norm
@@norm_end:
    mov     WORD PTR [r8 + rcx*2], 0

    mov     r9d, ecx
    mov     ecx, g_Ed.caretPos
    mov     edx, g_Ed.selAnchor
    mov     rdi, r8
    call    Doc_ReplaceRange

    mov     rcx, rdi
    xor     edx, edx
    mov     r8d, MEM_RELEASE
    call    VirtualFree

@@unlock:
    mov     rcx, rbx
    call    GlobalUnlock
@@close_cb:
    call    CloseClipboard
@@done:
    add     rsp, 20h
    pop     rdi
    pop     rsi
    pop     rbx
    ret
Clip_Paste ENDP

; =============================================================================
; =============================================================================
File_LoadWithEncoding PROC FRAME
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
    sub     rsp, 70h                        ; 8+56+70h = B0h (aligned)
    .allocstack 70h
    .endprolog

    mov     QWORD PTR [rsp + 58h], rcx
    mov     DWORD PTR [rsp + 4Ch], edx

    mov     edx, GENERIC_READ
    mov     r8d, FILE_SHARE_READ
    xor     r9d, r9d
    mov     DWORD PTR [rsp + 20h], OPEN_EXISTING
    mov     DWORD PTR [rsp + 28h], FILE_ATTRIBUTE_NORMAL
    mov     QWORD PTR [rsp + 30h], 0
    call    CreateFileW
    cmp     rax, INVALID_HANDLE_VALUE
    je      @@err_open
    mov     r12, rax

    mov     rcx, r12
    lea     rdx, [rsp + 40h]
    call    GetFileSizeEx
    mov     r13, QWORD PTR [rsp + 40h]
    cmp     r13, 67108864
    jbe     @@sz_ok
    mov     r13, 67108864
@@sz_ok:
    xor     ecx, ecx
    lea     edx, [r13 + 4]
    mov     r8d, MEM_COMMIT OR MEM_RESERVE
    mov     r9d, PAGE_READWRITE
    call    VirtualAlloc
    test    rax, rax
    jz      @@close_fail
    mov     r14, rax

    test    r13d, r13d
    jz      @@read_done
    mov     rcx, r12
    mov     rdx, r14
    mov     r8d, r13d
    lea     r9, [rsp + 48h]
    mov     QWORD PTR [rsp + 20h], 0
    call    ReadFile
@@read_done:
    mov     rcx, r12
    call    CloseHandle

    mov     rsi, r14
    mov     ebx, r13d
    mov     eax, DWORD PTR [rsp + 4Ch]
    cmp     eax, -1
    jne     @@explicit_enc

    cmp     ebx, 2
    jb      @@auto_u8
    cmp     BYTE PTR [rsi], 0FFh
    jne     @@chk_u8bom
    cmp     BYTE PTR [rsi + 1], 0FEh
    jne     @@chk_u8bom
    mov     DWORD PTR [rsp + 50h], ENC_UTF16_LE
    add     rsi, 2
    sub     ebx, 2
    jmp     @@dec_u16

@@chk_u8bom:
    cmp     ebx, 3
    jb      @@auto_u8
    cmp     BYTE PTR [rsi], 0EFh
    jne     @@auto_u8
    cmp     BYTE PTR [rsi + 1], 0BBh
    jne     @@auto_u8
    cmp     BYTE PTR [rsi + 2], 0BFh
    jne     @@auto_u8
    mov     DWORD PTR [rsp + 50h], ENC_UTF8_BOM
    add     rsi, 3
    sub     ebx, 3
    mov     ebp, CP_UTF8
    jmp     @@dec_mb

@@auto_u8:
    test    ebx, ebx
    jz      @@empty_u8
    mov     ecx, CP_UTF8
    mov     edx, MB_ERR_INVALID_CHARS
    mov     r8, rsi
    mov     r9d, ebx
    mov     QWORD PTR [rsp + 20h], 0
    mov     DWORD PTR [rsp + 28h], 0
    call    MultiByteToWideChar
    test    eax, eax
    jz      @@fb_gbk
    mov     DWORD PTR [rsp + 50h], ENC_UTF8
    mov     ebp, CP_UTF8
    jmp     @@dec_mb
@@empty_u8:
    mov     DWORD PTR [rsp + 50h], ENC_UTF8
    mov     ebp, CP_UTF8
    jmp     @@dec_mb
@@fb_gbk:
    mov     DWORD PTR [rsp + 50h], ENC_GBK
    mov     ebp, CP_GBK
    jmp     @@dec_mb

@@explicit_enc:
    mov     DWORD PTR [rsp + 50h], eax
    cmp     eax, ENC_UTF16_LE
    je      @@exp_u16
    cmp     eax, ENC_GBK
    je      @@exp_gbk
    cmp     ebx, 3
    jb      @@exp_u8
    cmp     BYTE PTR [rsi], 0EFh
    jne     @@exp_u8
    cmp     BYTE PTR [rsi + 1], 0BBh
    jne     @@exp_u8
    cmp     BYTE PTR [rsi + 2], 0BFh
    jne     @@exp_u8
    add     rsi, 3
    sub     ebx, 3
@@exp_u8:
    mov     ebp, CP_UTF8
    jmp     @@dec_mb
@@exp_gbk:
    mov     ebp, CP_GBK
    jmp     @@dec_mb
@@exp_u16:
    cmp     ebx, 2
    jb      @@dec_u16
    cmp     BYTE PTR [rsi], 0FFh
    jne     @@dec_u16
    cmp     BYTE PTR [rsi + 1], 0FEh
    jne     @@dec_u16
    add     rsi, 2
    sub     ebx, 2

@@dec_u16:
    mov     r12d, ebx
    shr     r12d, 1
    mov     rcx, rsi
    mov     edx, r12d
    call    Doc_SetTextW
    jmp     @@post_load

@@dec_mb:
    test    ebx, ebx
    jnz     @@mb_calc
    lea     rcx, szNewline1 + 2             ; empty ""
    xor     edx, edx
    call    Doc_SetTextW
    jmp     @@post_load

@@mb_calc:
    mov     ecx, ebp
    xor     edx, edx
    mov     r8, rsi
    mov     r9d, ebx
    mov     QWORD PTR [rsp + 20h], 0
    mov     DWORD PTR [rsp + 28h], 0
    call    MultiByteToWideChar
    test    eax, eax
    jz      @@free_raw
    mov     r12d, eax

    xor     ecx, ecx
    lea     edx, [r12 + 4]
    shl     edx, 1
    mov     r8d, MEM_COMMIT OR MEM_RESERVE
    mov     r9d, PAGE_READWRITE
    call    VirtualAlloc
    test    rax, rax
    jz      @@free_raw
    mov     rdi, rax

    mov     ecx, ebp
    xor     edx, edx
    mov     r8, rsi
    mov     r9d, ebx
    mov     QWORD PTR [rsp + 20h], rdi
    mov     DWORD PTR [rsp + 28h], r12d
    call    MultiByteToWideChar
    mov     WORD PTR [rdi + r12*2], 0

    mov     rcx, rdi
    mov     edx, r12d
    call    Doc_SetTextW

    mov     rcx, rdi
    xor     edx, edx
    mov     r8d, MEM_RELEASE
    call    VirtualFree

@@post_load:
    lea     rcx, g_Ed.szFilePath
    mov     rdx, QWORD PTR [rsp + 58h]
    cmp     rcx, rdx
    je      @@same_p
    call    lstrcpyW
@@same_p:
    mov     eax, DWORD PTR [rsp + 50h]
    mov     g_Ed.encodingId, eax
    lea     rcx, g_Ed.szFilePath
    call    Syntax_DetectLangFromPath
    mov     g_Ed.langId, eax
    xor     ecx, ecx
    cmp     eax, LANG_MARKDOWN
    jne     @@fl_set_mdp
    mov     ecx, 1
@@fl_set_mdp:
    mov     g_Ed.mdPreviewMode, ecx

    call    MD_ResetState
    call    Undo_ClearAll
    call    UpdateScrollBars
    call    UpdateWindowTitle
    call    UpdateMenuChecks
    call    RedrawNow

@@free_raw:
    mov     rcx, r14
    xor     edx, edx
    mov     r8d, MEM_RELEASE
    call    VirtualFree
    jmp     @@done

@@close_fail:
    mov     rcx, r12
    call    CloseHandle
@@err_open:
    mov     rcx, g_Ed.hWndMain
    lea     rdx, szMsgErrOpen
    mov     r10, rcx
    mov     r11, rdx
    mov     ecx, STR_APP_TITLE
    call    UI_GetStr
    mov     r8, rax
    mov     rcx, r10
    mov     rdx, r11
    mov     r9d, MB_OK OR MB_ICONERROR
    call    MessageBoxW
@@done:
    add     rsp, 70h
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
File_LoadWithEncoding ENDP

; =============================================================================
; =============================================================================
File_SaveWithEncoding PROC FRAME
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
    sub     rsp, 70h
    .allocstack 70h
    .endprolog

    mov     QWORD PTR [rsp + 50h], rcx
    mov     DWORD PTR [rsp + 58h], edx

    mov     eax, g_Ed.docLen
    shl     eax, 1
    add     eax, 8
    shl     eax, 1
    xor     ecx, ecx
    mov     edx, eax
    mov     r8d, MEM_COMMIT OR MEM_RESERVE
    mov     r9d, PAGE_READWRITE
    call    VirtualAlloc
    test    rax, rax
    jz      @@err_save
    mov     r13, rax                        ; r13 = pWideCrlf

    mov     rsi, g_Ed.pDocBuf
    mov     ebx, g_Ed.docLen
    xor     r12d, r12d                      ; outWchars
    xor     ecx, ecx
@@exp_crlf:
    cmp     ecx, ebx
    jge     @@exp_done
    movzx   eax, WORD PTR [rsi + rcx*2]
    cmp     eax, 0Ah
    jne     @@st_w
    mov     WORD PTR [r13 + r12*2], 0Dh
    inc     r12d
@@st_w:
    mov     WORD PTR [r13 + r12*2], ax
    inc     r12d
    inc     ecx
    jmp     @@exp_crlf
@@exp_done:
    mov     WORD PTR [r13 + r12*2], 0

    mov     rcx, QWORD PTR [rsp + 50h]
    mov     edx, GENERIC_WRITE
    xor     r8d, r8d
    xor     r9d, r9d
    mov     DWORD PTR [rsp + 20h], CREATE_ALWAYS
    mov     DWORD PTR [rsp + 28h], FILE_ATTRIBUTE_NORMAL
    mov     QWORD PTR [rsp + 30h], 0
    call    CreateFileW
    cmp     rax, INVALID_HANDLE_VALUE
    je      @@free_w_err
    mov     r14, rax

    mov     eax, DWORD PTR [rsp + 58h]
    cmp     eax, ENC_UTF16_LE
    je      @@wr_u16

    cmp     eax, ENC_UTF8_BOM
    jne     @@chk_cp
    mov     rcx, r14
    lea     rdx, BOM_UTF8
    mov     r8d, 3
    lea     r9, [rsp + 48h]
    mov     QWORD PTR [rsp + 20h], 0
    call    WriteFile
@@chk_cp:
    mov     ebp, CP_UTF8
    cmp     DWORD PTR [rsp + 58h], ENC_GBK
    jne     @@w2mb
    mov     ebp, CP_GBK
@@w2mb:
    test    r12d, r12d
    jz      @@wr_ok
    mov     ecx, ebp
    xor     edx, edx
    mov     r8, r13
    mov     r9d, r12d
    mov     QWORD PTR [rsp + 20h], 0
    mov     DWORD PTR [rsp + 28h], 0
    mov     QWORD PTR [rsp + 30h], 0
    mov     QWORD PTR [rsp + 38h], 0
    call    WideCharToMultiByte
    test    eax, eax
    jz      @@wr_ok
    mov     ebx, eax

    xor     ecx, ecx
    lea     edx, [rbx + 4]
    mov     r8d, MEM_COMMIT OR MEM_RESERVE
    mov     r9d, PAGE_READWRITE
    call    VirtualAlloc
    test    rax, rax
    jz      @@close_err
    mov     rsi, rax

    mov     ecx, ebp
    xor     edx, edx
    mov     r8, r13
    mov     r9d, r12d
    mov     QWORD PTR [rsp + 20h], rsi
    mov     DWORD PTR [rsp + 28h], ebx
    mov     QWORD PTR [rsp + 30h], 0
    mov     QWORD PTR [rsp + 38h], 0
    call    WideCharToMultiByte

    mov     rcx, r14
    mov     rdx, rsi
    mov     r8d, ebx
    lea     r9, [rsp + 48h]
    mov     QWORD PTR [rsp + 20h], 0
    call    WriteFile

    mov     rcx, rsi
    xor     edx, edx
    mov     r8d, MEM_RELEASE
    call    VirtualFree
    jmp     @@wr_ok

@@wr_u16:
    mov     rcx, r14
    lea     rdx, BOM_UTF16
    mov     r8d, 2
    lea     r9, [rsp + 48h]
    mov     QWORD PTR [rsp + 20h], 0
    call    WriteFile
    test    r12d, r12d
    jz      @@wr_ok
    mov     rcx, r14
    mov     rdx, r13
    mov     r8d, r12d
    shl     r8d, 1
    lea     r9, [rsp + 48h]
    mov     QWORD PTR [rsp + 20h], 0
    call    WriteFile

@@wr_ok:
    mov     rcx, r14
    call    CloseHandle
    mov     rcx, r13
    xor     edx, edx
    mov     r8d, MEM_RELEASE
    call    VirtualFree

    lea     rcx, g_Ed.szFilePath
    mov     rdx, QWORD PTR [rsp + 50h]
    cmp     rcx, rdx
    je      @@upd_e
    call    lstrcpyW
@@upd_e:
    mov     eax, DWORD PTR [rsp + 58h]
    mov     g_Ed.encodingId, eax
    mov     g_Ed.isDirty, 0
    call    UpdateWindowTitle
    call    RedrawNow
    mov     eax, 1
    jmp     @@done

@@close_err:
    mov     rcx, r14
    call    CloseHandle
@@free_w_err:
    mov     rcx, r13
    xor     edx, edx
    mov     r8d, MEM_RELEASE
    call    VirtualFree
@@err_save:
    mov     rcx, g_Ed.hWndMain
    lea     rdx, szMsgErrSave
    mov     r10, rcx
    mov     r11, rdx
    mov     ecx, STR_APP_TITLE
    call    UI_GetStr
    mov     r8, rax
    mov     rcx, r10
    mov     rdx, r11
    mov     r9d, MB_OK OR MB_ICONERROR
    call    MessageBoxW
    xor     eax, eax
@@done:
    add     rsp, 70h
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
File_SaveWithEncoding ENDP

; =============================================================================
; File_PromptOpen() / File_PromptSaveAs(ecx=encId)
; =============================================================================
File_PromptOpen PROC FRAME
    sub     rsp, 2C8h
    .allocstack 2C8h
    .endprolog

    lea     rcx, [rsp + 20h]
    mov     edx, SIZEOF OPENFILENAMEW
    call    Mem_Zero
    mov     WORD PTR [rsp + 0C0h], 0

    mov     DWORD PTR [rsp + 20h + OPENFILENAMEW.lStructSize], SIZEOF OPENFILENAMEW
    mov     rax, g_Ed.hWndMain
    mov     QWORD PTR [rsp + 20h + OPENFILENAMEW.hwndOwner], rax
    lea     rax, szFileFilter
    mov     QWORD PTR [rsp + 20h + OPENFILENAMEW.lpstrFilter], rax
    lea     rax, [rsp + 0C0h]
    mov     QWORD PTR [rsp + 20h + OPENFILENAMEW.lpstrFile], rax
    mov     DWORD PTR [rsp + 20h + OPENFILENAMEW.nMaxFile], MAX_PATH_CHARS
    mov     DWORD PTR [rsp + 20h + OPENFILENAMEW.Flags], OFN_FILEMUSTEXIST OR OFN_PATHMUSTEXIST OR OFN_EXPLORER OR OFN_HIDEREADONLY

    lea     rcx, [rsp + 20h]
    call    GetOpenFileNameW
    test    eax, eax
    jz      @@done
    lea     rcx, [rsp + 0C0h]
    mov     edx, -1
    call    File_LoadWithEncoding
@@done:
    add     rsp, 2C8h
    ret
File_PromptOpen ENDP

File_PromptSaveAs PROC FRAME
    push    rbx
    .pushreg rbx
    sub     rsp, 2C0h
    .allocstack 2C0h
    .endprolog

    mov     ebx, ecx
    lea     rcx, [rsp + 20h]
    mov     edx, SIZEOF OPENFILENAMEW
    call    Mem_Zero

    cmp     WORD PTR g_Ed.szFilePath, 0
    je      @@def_n
    lea     rcx, [rsp + 0C0h]
    lea     rdx, g_Ed.szFilePath
    call    lstrcpyW
    jmp     @@ofn
@@def_n:
    mov     eax, g_Ed.langId
    cmp     eax, LANG_MARKDOWN
    jbe     @@def_lang_ok
    xor     eax, eax
@@def_lang_ok:
    lea     rcx, DefSaveNameTable
    mov     rdx, QWORD PTR [rcx + rax*8]
    lea     rcx, [rsp + 0C0h]
    call    lstrcpyW
@@ofn:
    mov     DWORD PTR [rsp + 20h + OPENFILENAMEW.lStructSize], SIZEOF OPENFILENAMEW
    mov     rax, g_Ed.hWndMain
    mov     QWORD PTR [rsp + 20h + OPENFILENAMEW.hwndOwner], rax
    lea     rax, szFileFilter
    mov     QWORD PTR [rsp + 20h + OPENFILENAMEW.lpstrFilter], rax
    lea     rax, [rsp + 0C0h]
    mov     QWORD PTR [rsp + 20h + OPENFILENAMEW.lpstrFile], rax
    mov     DWORD PTR [rsp + 20h + OPENFILENAMEW.nMaxFile], MAX_PATH_CHARS
    mov     eax, g_Ed.langId
    cmp     eax, LANG_MARKDOWN
    jbe     @@ext_lang_ok
    xor     eax, eax
@@ext_lang_ok:
    lea     rcx, DefSaveExtTable
    mov     rax, QWORD PTR [rcx + rax*8]
    mov     QWORD PTR [rsp + 20h + OPENFILENAMEW.lpstrDefExt], rax
    mov     DWORD PTR [rsp + 20h + OPENFILENAMEW.Flags], OFN_PATHMUSTEXIST OR OFN_OVERWRITEPROMPT OR OFN_EXPLORER

    lea     rcx, [rsp + 20h]
    call    GetSaveFileNameW
    test    eax, eax
    jz      @@done
    lea     rcx, [rsp + 0C0h]
    mov     edx, ebx
    call    File_SaveWithEncoding
@@done:
    add     rsp, 2C0h
    pop     rbx
    ret
File_PromptSaveAs ENDP

; =============================================================================
; =============================================================================
ConfirmSaveIfDirty PROC FRAME
    sub     rsp, 28h                        ; 8 + 28h = 30h (aligned)
    .allocstack 28h
    .endprolog

    cmp     g_Ed.isDirty, 0
    je      @@allow

    mov     rcx, g_Ed.hWndMain
    lea     rdx, szConfirmSave
    mov     r10, rcx
    mov     r11, rdx
    mov     ecx, STR_APP_TITLE
    call    UI_GetStr
    mov     r8, rax
    mov     rcx, r10
    mov     rdx, r11
    mov     r9d, MB_YESNOCANCEL OR MB_ICONWARNING
    call    MessageBoxW
    cmp     eax, IDNO
    je      @@allow
    cmp     eax, IDYES
    jne     @@cancel

    cmp     WORD PTR g_Ed.szFilePath, 0
    je      @@do_saveas
    lea     rcx, g_Ed.szFilePath
    mov     edx, g_Ed.encodingId
    call    File_SaveWithEncoding
    jmp     @@done
@@do_saveas:
    mov     ecx, g_Ed.encodingId
    call    File_PromptSaveAs
    jmp     @@done

@@allow:
    mov     eax, 1
    jmp     @@done
@@cancel:
    xor     eax, eax
@@done:
    add     rsp, 28h
    ret
ConfirmSaveIfDirty ENDP

; =============================================================================
; Cmd_FormatDocument(ecx=minifyJson)
; =============================================================================
Cmd_FormatDocument PROC FRAME
    push    rbx
    .pushreg rbx
    push    rdi
    .pushreg rdi
    sub     rsp, 28h
    .allocstack 28h
    .endprolog

    cmp     g_Ed.docLen, 0
    je      @@done
    mov     ebx, ecx

    mov     rcx, g_Ed.pDocBuf
    mov     edx, g_Ed.langId
    test    ebx, ebx
    jz      @@call_f
    mov     edx, LANG_JSON
@@call_f:
    mov     r8d, ebx
    call    Format_DocumentW
    test    rax, rax
    jz      @@unsup
    mov     rdi, rax

    mov     rcx, rdi
    call    lstrlenW
    xor     ecx, ecx
    mov     edx, g_Ed.docLen
    mov     r8, rdi
    mov     r9d, eax
    call    Doc_ReplaceRange

    mov     rcx, rdi
    xor     edx, edx
    mov     r8d, MEM_RELEASE
    call    VirtualFree
    jmp     @@done

@@unsup:
    mov     rcx, g_Ed.hWndMain
    lea     rdx, szMsgFmtUnsupported
    mov     r10, rcx
    mov     r11, rdx
    mov     ecx, STR_APP_TITLE
    call    UI_GetStr
    mov     r8, rax
    mov     rcx, r10
    mov     rdx, r11
    mov     r9d, MB_OK OR MB_ICONINFORMATION
    call    MessageBoxW
@@done:
    add     rsp, 28h
    pop     rdi
    pop     rbx
    ret
Cmd_FormatDocument ENDP

; =============================================================================
; =============================================================================
Find_DoNext PROC FRAME
    push    rbx
    .pushreg rbx
    push    r12
    .pushreg r12
    sub     rsp, 48h                        ; 8+16+48h = 60h (aligned)
    .allocstack 48h
    .endprolog

    mov     r12d, ecx
    cmp     WORD PTR g_Ed.szFindText, 0
    je      @@not_found

    mov     ebx, g_Ed.caretPos
    cmp     ebx, g_Ed.selAnchor
    jge     @@start_ok
    mov     ebx, g_Ed.selAnchor
@@start_ok:
    xor     eax, eax
    cmp     g_Ed.findMatchCase, 0
    je      @@chk_rx
    or      eax, 1
@@chk_rx:
    cmp     g_Ed.findUseRegex, 0
    je      @@go_s
    or      eax, 2
@@go_s:
    mov     DWORD PTR [rsp + 38h], eax

    mov     rcx, g_Ed.pDocBuf
    mov     edx, g_Ed.docLen
    lea     r8, g_Ed.szFindText
    mov     r9d, ebx
    mov     DWORD PTR [rsp + 20h], eax
    lea     rax, [rsp + 3Ch]
    mov     QWORD PTR [rsp + 28h], rax
    call    Regex_SearchW
    cmp     eax, -1
    jne     @@found

    test    ebx, ebx
    jz      @@not_found
    mov     rcx, g_Ed.pDocBuf
    mov     edx, g_Ed.docLen
    lea     r8, g_Ed.szFindText
    xor     r9d, r9d
    mov     eax, DWORD PTR [rsp + 38h]
    mov     DWORD PTR [rsp + 20h], eax
    lea     rax, [rsp + 3Ch]
    mov     QWORD PTR [rsp + 28h], rax
    call    Regex_SearchW
    cmp     eax, -1
    je      @@not_found

@@found:
    mov     g_Ed.selAnchor, eax
    add     eax, DWORD PTR [rsp + 3Ch]
    mov     g_Ed.caretPos, eax
    call    UpdateCursorLineCol
    call    EnsureCaretVisible
    call    RedrawNow
    mov     eax, 1
    jmp     @@done

@@not_found:
    test    r12d, r12d
    jz      @@ret0
    mov     rcx, g_Ed.hWndMain
    lea     rdx, szMsgNotFound
    mov     r10, rcx
    mov     r11, rdx
    mov     ecx, STR_APP_TITLE
    call    UI_GetStr
    mov     r8, rax
    mov     rcx, r10
    mov     rdx, r11
    mov     r9d, MB_OK OR MB_ICONINFORMATION
    call    MessageBoxW
@@ret0:
    xor     eax, eax
@@done:
    add     rsp, 48h
    pop     r12
    pop     rbx
    ret
Find_DoNext ENDP

Find_DoReplaceOne PROC FRAME
    sub     rsp, 28h
    .allocstack 28h
    .endprolog

    mov     eax, g_Ed.caretPos
    cmp     eax, g_Ed.selAnchor
    je      @@just_find

    lea     rcx, g_Ed.szReplaceText
    call    lstrlenW
    mov     r9d, eax
    mov     ecx, g_Ed.selAnchor
    mov     edx, g_Ed.caretPos
    lea     r8, g_Ed.szReplaceText
    call    Doc_ReplaceRange

@@just_find:
    mov     ecx, 1
    call    Find_DoNext
    add     rsp, 28h
    ret
Find_DoReplaceOne ENDP

Find_DoReplaceAll PROC FRAME
    push    rbx
    .pushreg rbx
    push    r12
    .pushreg r12
    push    r13
    .pushreg r13
    push    r14
    .pushreg r14
    sub     rsp, 148h                       ; 8+32+148h = 170h (aligned)
    .allocstack 148h
    .endprolog

    cmp     WORD PTR g_Ed.szFindText, 0
    je      @@done
    lea     rcx, g_Ed.szReplaceText
    call    lstrlenW
    mov     r14d, eax

    xor     r13d, r13d
    cmp     g_Ed.findMatchCase, 0
    je      @@c_rx
    or      r13d, 1
@@c_rx:
    cmp     g_Ed.findUseRegex, 0
    je      @@init
    or      r13d, 2
@@init:
    xor     ebx, ebx
    xor     r12d, r12d
@@loop:
    cmp     ebx, g_Ed.docLen
    jg      @@fin
    mov     rcx, g_Ed.pDocBuf
    mov     edx, g_Ed.docLen
    lea     r8, g_Ed.szFindText
    mov     r9d, ebx
    mov     DWORD PTR [rsp + 20h], r13d
    lea     rax, [rsp + 3Ch]
    mov     QWORD PTR [rsp + 28h], rax
    call    Regex_SearchW
    cmp     eax, -1
    je      @@fin

    mov     ecx, eax
    mov     edx, eax
    add     edx, DWORD PTR [rsp + 3Ch]
    mov     DWORD PTR [rsp + 38h], eax
    lea     r8, g_Ed.szReplaceText
    mov     r9d, r14d
    call    Doc_ReplaceRange

    inc     r12d
    mov     ebx, DWORD PTR [rsp + 38h]
    add     ebx, r14d
    cmp     DWORD PTR [rsp + 3Ch], 0
    jne     @@loop
    inc     ebx
    jmp     @@loop

@@fin:
    lea     rcx, [rsp + 48h]
    lea     rdx, szMsgReplacedFmt
    mov     r8d, r12d
    call    wsprintfW
    mov     rcx, g_Ed.hWndMain
    lea     rdx, [rsp + 48h]
    mov     r10, rcx
    mov     r11, rdx
    mov     ecx, STR_APP_TITLE
    call    UI_GetStr
    mov     r8, rax
    mov     rcx, r10
    mov     rdx, r11
    mov     r9d, MB_OK OR MB_ICONINFORMATION
    call    MessageBoxW
@@done:
    add     rsp, 148h
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
    ret
Find_DoReplaceAll ENDP

; =============================================================================
; FindReplaceDlgProc / SyncFindDlgFields / GotoLineDlgProc
; =============================================================================
SyncFindDlgFields PROC FRAME
    sub     rsp, 28h
    .allocstack 28h
    .endprolog
    mov     rcx, g_Ed.hWndFindBar
    test    rcx, rcx
    jz      @@done
    mov     edx, IDC_EDT_FIND
    lea     r8, g_Ed.szFindText
    mov     r9d, 255
    call    GetDlgItemTextW
    mov     rcx, g_Ed.hWndFindBar
    mov     edx, IDC_EDT_REPLACE
    lea     r8, g_Ed.szReplaceText
    mov     r9d, 255
    call    GetDlgItemTextW
@@done:
    add     rsp, 28h
    ret
SyncFindDlgFields ENDP

FindReplaceDlgProc PROC FRAME
    push    rbx
    .pushreg rbx
    sub     rsp, 20h
    .allocstack 20h
    .endprolog
    mov     rbx, rcx
    cmp     edx, WM_INITDIALOG
    je      @@init
    cmp     edx, WM_COMMAND
    je      @@cmd
    cmp     edx, WM_CLOSE
    je      @@cls
    xor     eax, eax
    jmp     @@done
@@init:
    mov     rcx, rbx
    mov     edx, IDC_EDT_FIND
    lea     r8, g_Ed.szFindText
    call    SetDlgItemTextW
    mov     rcx, rbx
    mov     edx, IDC_EDT_REPLACE
    lea     r8, g_Ed.szReplaceText
    call    SetDlgItemTextW
    mov     rcx, rbx
    mov     edx, IDC_CHK_CASE
    mov     r8d, g_Ed.findMatchCase
    call    CheckDlgButton
    mov     rcx, rbx
    mov     edx, IDC_CHK_REGEX
    mov     r8d, g_Ed.findUseRegex
    call    CheckDlgButton
    mov     eax, 1
    jmp     @@done
@@cmd:
    movzx   eax, r8w
    cmp     eax, IDCANCEL
    je      @@cls
    cmp     eax, IDC_BTN_FINDNEXT
    je      @@fn
    cmp     eax, IDC_BTN_REPLACE
    je      @@rp
    cmp     eax, IDC_BTN_REPLACEALL
    je      @@ra
    xor     eax, eax
    jmp     @@done
@@fn:
    call    SyncFindDlgFields
    mov     ecx, 1
    call    Find_DoNext
    mov     eax, 1
    jmp     @@done
@@rp:
    call    SyncFindDlgFields
    call    Find_DoReplaceOne
    mov     eax, 1
    jmp     @@done
@@ra:
    call    SyncFindDlgFields
    call    Find_DoReplaceAll
    mov     eax, 1
    jmp     @@done
@@cls:
    mov     rcx, rbx
    call    DestroyWindow
    mov     g_Ed.hWndFindBar, 0
    mov     eax, 1
@@done:
    add     rsp, 20h
    pop     rbx
    ret
FindReplaceDlgProc ENDP

GotoLineDlgProc PROC FRAME
    push    rbx
    .pushreg rbx
    sub     rsp, 30h
    .allocstack 30h
    .endprolog
    mov     rbx, rcx
    cmp     edx, WM_INITDIALOG
    je      @@t
    cmp     edx, WM_COMMAND
    jne     @@f
    movzx   eax, r8w
    cmp     eax, IDCANCEL
    je      @@c
    cmp     eax, IDOK
    jne     @@f
    mov     rcx, rbx
    mov     edx, IDC_EDT_LINENUM
    lea     r8, [rsp + 28h]
    xor     r9d, r9d
    call    GetDlgItemInt
    cmp     DWORD PTR [rsp + 28h], 0
    je      @@c
    test    eax, eax
    jle     @@c1
    cmp     eax, g_Ed.totalLines
    jle     @@jmp
    mov     eax, g_Ed.totalLines
    jmp     @@jmp
@@c1:
    mov     eax, 1
@@jmp:
    dec     eax
    mov     rcx, g_Ed.pLineOffs
    mov     eax, DWORD PTR [rcx + rax*4]
    mov     g_Ed.caretPos, eax
    mov     g_Ed.selAnchor, eax
    call    UpdateCursorLineCol
    call    EnsureCaretVisible
    call    RedrawNow
    mov     rcx, rbx
    mov     edx, IDOK
    call    EndDialog
    jmp     @@t
@@c:
    mov     rcx, rbx
    mov     edx, IDCANCEL
    call    EndDialog
@@t:
    mov     eax, 1
    jmp     @@done
@@f:
    xor     eax, eax
@@done:
    add     rsp, 30h
    pop     rbx
    ret
GotoLineDlgProc ENDP

; =============================================================================
; BuildMainMenu() -> rax=hMenu
; =============================================================================

; =============================================================================
; =============================================================================
ShowLangPopupMenu PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    sub     rsp, 40h                        ; 8 + 24 + 40h = 60h (16B aligned)
    .allocstack 40h
    .endprolog

    mov     esi, ecx
    mov     edi, edx

    call    CreatePopupMenu
    mov     rbx, rax
    test    rbx, rbx
    jz      @@done

    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     ecx, STR_MI_LANG_PLAIN
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_PLAIN
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_JSON
    lea     r9, szMiLangJson
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_XML
    lea     r9, szMiLangXml
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_HTML
    lea     r9, szMiLangHtml
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_MARKDOWN
    lea     r9, szMiLangMarkdown
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_SEPARATOR
    xor     r8d, r8d
    xor     r9d, r9d
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_CSHARP
    lea     r9, szMiLangCsharp
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_PYTHON
    lea     r9, szMiLangPython
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_JS
    lea     r9, szMiLangJs
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_SQL
    lea     r9, szMiLangSql
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_CSS
    lea     r9, szMiLangCss
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_JAVA
    lea     r9, szMiLangJava
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_C
    lea     r9, szMiLangC
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_CPP
    lea     r9, szMiLangCpp
    call    AppendMenuW
    mov     rcx, rbx
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_RUST
    lea     r9, szMiLangRust
    call    AppendMenuW
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_MARKDOWN
    lea     r9, szMiLangMarkdown
    call    AppendMenuW

    mov     eax, g_Ed.langId
    cmp     eax, LANG_MARKDOWN
    ja      @@show_m
    mov     rcx, rbx
    lea     edx, [eax + IDM_LANG_PLAIN]
    mov     r8d, MF_CHECKED
    call    CheckMenuItem

@@show_m:
    mov     rcx, rbx
    mov     edx, 20h
    mov     r8d, esi
    mov     r9d, edi
    mov     DWORD PTR [rsp + 20h], 0
    mov     rax, g_Ed.hWndMain
    mov     QWORD PTR [rsp + 28h], rax
    mov     QWORD PTR [rsp + 30h], 0
    call    TrackPopupMenu

    mov     rcx, rbx
    call    DestroyMenu
@@done:
    add     rsp, 40h
    pop     rdi
    pop     rsi
    pop     rbx
    ret
ShowLangPopupMenu ENDP

BuildMainMenu PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    sub     rsp, 38h
    .allocstack 38h
    .endprolog

    call    CreateMenu
    mov     rbx, rax

    call    CreatePopupMenu
    mov     rsi, rax
    mov     ecx, STR_MI_NEW
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_FILE_NEW
    call    AppendMenuW
    mov     ecx, STR_MI_OPEN
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_FILE_OPEN
    call    AppendMenuW
    mov     ecx, STR_MI_SAVE
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_FILE_SAVE
    call    AppendMenuW
    mov     ecx, STR_MI_SAVEAS
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_FILE_SAVEAS
    call    AppendMenuW
    mov     rcx, rsi
    mov     edx, MF_SEPARATOR
    xor     r8d, r8d
    xor     r9d, r9d
    call    AppendMenuW
    mov     ecx, STR_MI_EXIT
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_FILE_EXIT
    call    AppendMenuW
    mov     ecx, STR_MENU_FILE
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rbx
    mov     edx, MF_POPUP
    mov     r8, rsi
    call    AppendMenuW

    call    CreatePopupMenu
    mov     rsi, rax
    mov     ecx, STR_MI_UNDO
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_UNDO
    call    AppendMenuW
    mov     ecx, STR_MI_REDO
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_REDO
    call    AppendMenuW
    mov     rcx, rsi
    mov     edx, MF_SEPARATOR
    xor     r8d, r8d
    xor     r9d, r9d
    call    AppendMenuW
    mov     ecx, STR_MI_FIND
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_FIND
    call    AppendMenuW
    mov     ecx, STR_MI_REPLACE
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_REPLACE
    call    AppendMenuW
    mov     ecx, STR_MI_GOTO
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_GOTO
    call    AppendMenuW
    mov     ecx, STR_MENU_EDIT
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rbx
    mov     edx, MF_POPUP
    mov     r8, rsi
    call    AppendMenuW

    call    CreatePopupMenu
    mov     rsi, rax
    mov     ecx, STR_MI_FORMAT_DOC
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_FORMAT
    call    AppendMenuW
    mov     ecx, STR_MI_MINIFY_JSON
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_MINIFY_JSON
    call    AppendMenuW
    mov     ecx, STR_MENU_FORMAT
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rbx
    mov     edx, MF_POPUP
    mov     r8, rsi
    call    AppendMenuW

    call    CreatePopupMenu
    mov     rsi, rax
    mov     ecx, STR_MI_REOPEN_U8
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_ENC_REOPEN_UTF8
    call    AppendMenuW
    mov     ecx, STR_MI_REOPEN_U8B
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_ENC_REOPEN_UTF8BOM
    call    AppendMenuW
    mov     ecx, STR_MI_REOPEN_GBK
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_ENC_REOPEN_GBK
    call    AppendMenuW
    mov     ecx, STR_MI_REOPEN_U16
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_ENC_REOPEN_UTF16
    call    AppendMenuW
    mov     rcx, rsi
    mov     edx, MF_SEPARATOR
    xor     r8d, r8d
    xor     r9d, r9d
    call    AppendMenuW
    mov     ecx, STR_MI_SAVE_U8
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_ENC_SAVE_UTF8
    call    AppendMenuW
    mov     ecx, STR_MI_SAVE_U8B
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_ENC_SAVE_UTF8BOM
    call    AppendMenuW
    mov     ecx, STR_MI_SAVE_GBK
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_ENC_SAVE_GBK
    call    AppendMenuW
    mov     ecx, STR_MI_SAVE_U16
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_ENC_SAVE_UTF16
    call    AppendMenuW
    mov     ecx, STR_MENU_ENCODING
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rbx
    mov     edx, MF_POPUP
    mov     r8, rsi
    call    AppendMenuW

    call    CreatePopupMenu
    mov     rsi, rax
    mov     ecx, STR_MI_LANG_AUTO
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_AUTO
    call    AppendMenuW
    mov     rcx, rsi
    mov     edx, MF_SEPARATOR
    xor     r8d, r8d
    xor     r9d, r9d
    call    AppendMenuW
    mov     ecx, STR_MI_LANG_PLAIN
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_PLAIN
    call    AppendMenuW
    mov     ecx, STR_MI_LANG_JSON
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_JSON
    call    AppendMenuW
    mov     ecx, STR_MI_LANG_XML
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_XML
    call    AppendMenuW
    mov     ecx, STR_MI_LANG_HTML
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_HTML
    call    AppendMenuW
    mov     ecx, STR_MI_LANG_MD
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_MARKDOWN
    call    AppendMenuW
    mov     ecx, STR_MI_LANG_CSHARP
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_CSHARP
    call    AppendMenuW
    mov     ecx, STR_MI_LANG_PYTHON
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_PYTHON
    call    AppendMenuW
    mov     ecx, STR_MI_LANG_JS
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_JS
    call    AppendMenuW
    mov     ecx, STR_MI_LANG_SQL
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_SQL
    call    AppendMenuW
    mov     ecx, STR_MI_LANG_CSS
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_CSS
    call    AppendMenuW
    mov     ecx, STR_MI_LANG_JAVA
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_JAVA
    call    AppendMenuW
    mov     ecx, STR_MI_LANG_C
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_C
    call    AppendMenuW
    mov     ecx, STR_MI_LANG_CPP
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_CPP
    call    AppendMenuW
    mov     ecx, STR_MI_LANG_RUST
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_LANG_RUST
    call    AppendMenuW
    mov     ecx, STR_MENU_LANG
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rbx
    mov     edx, MF_POPUP
    mov     r8, rsi
    call    AppendMenuW

    call    CreatePopupMenu
    mov     rsi, rax
    mov     ecx, STR_MI_WRAP
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_EDIT_WRAP
    call    AppendMenuW
    mov     ecx, STR_MI_MD_PREV
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_VIEW_MD_PREVIEW
    call    AppendMenuW
    mov     rcx, rsi
    mov     edx, MF_SEPARATOR
    xor     r8d, r8d
    xor     r9d, r9d
    call    AppendMenuW
    mov     ecx, STR_MI_FONT
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_VIEW_FONT
    call    AppendMenuW
    mov     rcx, rsi
    mov     edx, MF_SEPARATOR
    xor     r8d, r8d
    xor     r9d, r9d
    call    AppendMenuW
    mov     ecx, STR_MI_ZOOM_IN
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_VIEW_ZOOM_IN
    call    AppendMenuW
    mov     ecx, STR_MI_ZOOM_OUT
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_VIEW_ZOOM_OUT
    call    AppendMenuW
    mov     ecx, STR_MI_ZOOM_RST
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_VIEW_ZOOM_RESET
    call    AppendMenuW
    mov     rcx, rsi
    mov     edx, MF_SEPARATOR
    xor     r8d, r8d
    xor     r9d, r9d
    call    AppendMenuW
    mov     ecx, STR_MI_SETTINGS
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_VIEW_SETTINGS
    call    AppendMenuW
    mov     ecx, STR_MENU_VIEW
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rbx
    mov     edx, MF_POPUP
    mov     r8, rsi
    call    AppendMenuW

    call    CreatePopupMenu
    mov     rsi, rax
    call    CreatePopupMenu
    mov     QWORD PTR [rsp + 28h], rax
    mov     rcx, QWORD PTR [rsp + 28h]
    mov     edx, MF_STRING
    mov     r8d, IDM_UILANG_ZH
    lea     r9, szLangNameZh
    call    AppendMenuW
    mov     rcx, QWORD PTR [rsp + 28h]
    mov     edx, MF_STRING
    mov     r8d, IDM_UILANG_EN
    lea     r9, szLangNameEn
    call    AppendMenuW
    mov     rcx, QWORD PTR [rsp + 28h]
    mov     edx, MF_STRING
    mov     r8d, IDM_UILANG_JA
    lea     r9, szLangNameJa
    call    AppendMenuW
    mov     rcx, QWORD PTR [rsp + 28h]
    mov     edx, MF_STRING
    mov     r8d, IDM_UILANG_FR
    lea     r9, szLangNameFr
    call    AppendMenuW
    mov     rcx, QWORD PTR [rsp + 28h]
    mov     edx, MF_STRING
    mov     r8d, IDM_UILANG_DE
    lea     r9, szLangNameDe
    call    AppendMenuW
    mov     rcx, QWORD PTR [rsp + 28h]
    mov     edx, MF_STRING
    mov     r8d, IDM_UILANG_ES
    lea     r9, szLangNameEs
    call    AppendMenuW
    mov     ecx, STR_MI_UILANG
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_POPUP
    mov     r8, QWORD PTR [rsp + 28h]
    call    AppendMenuW
    mov     rcx, rsi
    mov     edx, MF_SEPARATOR
    xor     r8d, r8d
    xor     r9d, r9d
    call    AppendMenuW
    mov     ecx, STR_MI_USAGE
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_HELP_USAGE
    call    AppendMenuW
    mov     ecx, STR_MI_ABOUT
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rsi
    mov     edx, MF_STRING
    mov     r8d, IDM_HELP_ABOUT
    call    AppendMenuW
    mov     ecx, STR_MENU_HELP
    call    UI_GetStr
    mov     r9, rax
    mov     rcx, rbx
    mov     edx, MF_POPUP
    mov     r8, rsi
    call    AppendMenuW

    mov     rax, rbx
    add     rsp, 38h
    pop     rsi
    pop     rbx
    ret
BuildMainMenu ENDP

; =============================================================================
; =============================================================================
HandleKeyDown PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    sub     rsp, 28h                        ; 8+16+28h = 40h (aligned)
    .allocstack 28h
    .endprolog

    mov     ebx, ecx
    mov     g_Ed.caretVisible, 1

    mov     ecx, VK_CONTROL
    call    GetKeyState
    mov     esi, eax                        ; bit15 = Ctrl
    mov     ecx, VK_SHIFT
    call    GetKeyState
    and     eax, 8000h

    test    si, 8000h
    jz      @@no_ctrl

    cmp     ebx, VK_A
    je      @@ctrl_a
    cmp     ebx, VK_C
    je      @@ctrl_c
    cmp     ebx, VK_X
    je      @@ctrl_x
    cmp     ebx, VK_V
    je      @@ctrl_v
    cmp     ebx, VK_Z
    je      @@ctrl_z
    cmp     ebx, VK_M
    je      @@ctrl_m
    cmp     ebx, VK_Y
    je      @@ctrl_y
    cmp     ebx, VK_HOME
    je      @@ctrl_home
    cmp     ebx, VK_END
    je      @@ctrl_end
    jmp     @@done

@@ctrl_a:
    mov     g_Ed.selAnchor, 0
    mov     eax, g_Ed.docLen
    mov     g_Ed.caretPos, eax
    call    UpdateCursorLineCol
    call    RedrawNow
    jmp     @@done
@@ctrl_c:
    call    Clip_CopySelection
    jmp     @@done
@@ctrl_x:
    call    Clip_CopySelection
    mov     ecx, g_Ed.caretPos
    mov     edx, g_Ed.selAnchor
    cmp     ecx, edx
    je      @@done
    lea     r8, szNewline1 + 2
    xor     r9d, r9d
    call    Doc_ReplaceRange
    jmp     @@done
@@ctrl_v:
    call    Clip_Paste
    jmp     @@done
@@ctrl_z:
    call    Cmd_Undo
    jmp     @@done
@@ctrl_m:
    mov     rcx, g_Ed.hWndMain
    mov     edx, WM_COMMAND
    mov     r8d, IDM_VIEW_MD_PREVIEW
    xor     r9d, r9d
    call    SendMessageW
    jmp     @@done
@@ctrl_y:
    call    Cmd_Redo
    jmp     @@done
@@ctrl_home:
    mov     g_Ed.caretPos, 0
    test    eax, eax
    jnz     @@after_move
    mov     g_Ed.selAnchor, 0
    jmp     @@after_move
@@ctrl_end:
    mov     edx, g_Ed.docLen
    mov     g_Ed.caretPos, edx
    test    eax, eax
    jnz     @@after_move
    mov     g_Ed.selAnchor, edx
    jmp     @@after_move

@@no_ctrl:
    cmp     g_Ed.mdPreviewMode, 0
    je      @@nc_ed
    cmp     g_Ed.langId, LANG_MARKDOWN
    jne     @@nc_ed
    mov     ecx, ebx
    call    MD_PreviewKeyDown
    test    eax, eax
    jz      @@nc_ed
    call    RedrawNow
    jmp     @@done
@@nc_ed:
    mov     esi, eax                        ; esi = shiftDown
    cmp     ebx, VK_LEFT
    je      @@k_left
    cmp     ebx, VK_RIGHT
    je      @@k_right
    cmp     ebx, VK_UP
    je      @@k_up
    cmp     ebx, VK_DOWN
    je      @@k_down
    cmp     ebx, VK_HOME
    je      @@k_home
    cmp     ebx, VK_END
    je      @@k_end
    cmp     ebx, VK_PRIOR
    je      @@k_pgup
    cmp     ebx, VK_NEXT
    je      @@k_pgdn
    cmp     ebx, VK_DELETE
    je      @@k_del
    jmp     @@done

@@k_left:
    cmp     g_Ed.caretPos, 0
    je      @@sync_sel
    dec     g_Ed.caretPos
    jmp     @@sync_sel
@@k_right:
    mov     eax, g_Ed.caretPos
    cmp     eax, g_Ed.docLen
    jge     @@sync_sel
    inc     g_Ed.caretPos
    jmp     @@sync_sel
@@k_up:
    mov     ecx, g_Ed.curLine
    sub     ecx, 2
    js      @@done
    call    Doc_GetLineSpan
    mov     eax, g_Ed.curCol
    dec     eax
    cmp     eax, edx
    jle     @@ku_ok
    mov     eax, edx
@@ku_ok:
    add     eax, r8d
    mov     g_Ed.caretPos, eax
    jmp     @@sync_sel
@@k_down:
    mov     ecx, g_Ed.curLine
    cmp     ecx, g_Ed.totalLines
    jge     @@done
    call    Doc_GetLineSpan
    mov     eax, g_Ed.curCol
    dec     eax
    cmp     eax, edx
    jle     @@kd_ok
    mov     eax, edx
@@kd_ok:
    add     eax, r8d
    mov     g_Ed.caretPos, eax
    jmp     @@sync_sel
@@k_home:
    mov     ecx, g_Ed.curLine
    dec     ecx
    call    Doc_GetLineSpan
    mov     g_Ed.caretPos, r8d
    jmp     @@sync_sel
@@k_end:
    mov     ecx, g_Ed.curLine
    dec     ecx
    call    Doc_GetLineSpan
    lea     eax, [r8d + edx]
    mov     g_Ed.caretPos, eax
    jmp     @@sync_sel
@@k_pgup:
    mov     eax, g_Ed.clientH
    sub     eax, STATUSBAR_HEIGHT
    xor     edx, edx
    div     g_Ed.lineH
    mov     ecx, g_Ed.curLine
    dec     ecx
    sub     ecx, eax
    jns     @@pu_ok
    xor     ecx, ecx
@@pu_ok:
    call    Doc_GetLineSpan
    mov     g_Ed.caretPos, r8d
    jmp     @@sync_sel
@@k_pgdn:
    mov     eax, g_Ed.clientH
    sub     eax, STATUSBAR_HEIGHT
    xor     edx, edx
    div     g_Ed.lineH
    mov     ecx, g_Ed.curLine
    dec     ecx
    add     ecx, eax
    cmp     ecx, g_Ed.totalLines
    jl      @@pd_ok
    mov     ecx, g_Ed.totalLines
    dec     ecx
@@pd_ok:
    call    Doc_GetLineSpan
    mov     g_Ed.caretPos, r8d
    jmp     @@sync_sel

@@k_del:
    mov     ecx, g_Ed.caretPos
    mov     edx, g_Ed.selAnchor
    cmp     ecx, edx
    jne     @@do_del
    cmp     ecx, g_Ed.docLen
    jge     @@done
    lea     edx, [ecx + 1]
@@do_del:
    lea     r8, szNewline1 + 2
    xor     r9d, r9d
    call    Doc_ReplaceRange
    jmp     @@done

@@sync_sel:
    test    esi, esi
    jnz     @@after_move
    mov     eax, g_Ed.caretPos
    mov     g_Ed.selAnchor, eax
@@after_move:
    call    UpdateCursorLineCol
    call    EnsureCaretVisible
    call    RedrawNow
@@done:
    add     rsp, 28h
    pop     rsi
    pop     rbx
    ret
HandleKeyDown ENDP

; =============================================================================
; MainWndProc(rcx=hWnd, edx=msg, r8=wParam, r9=lParam)
; =============================================================================

; =============================================================================
; =============================================================================
SmartEdit_OnChar PROC FRAME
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
    sub     rsp, 248h                       ; 8 + 64 + 248h = 290h (16B aligned)
    .allocstack 248h
    .endprolog

    ; [rsp + 020h..03Fh] shadow/args
    ; [rsp + 040h..23Fh] insBuf WORD 256 DUP(?) (512 bytes)

    mov     ebx, ecx                        ; ebx = wch
    mov     esi, g_Ed.caretPos              ; esi = pos
    cmp     esi, g_Ed.selAnchor
    jne     @@se_pass

    mov     r12d, g_Ed.langId
    cmp     r12d, LANG_JSON
    je      @@se_lang_ok
    cmp     r12d, LANG_XML
    je      @@se_lang_ok
    cmp     r12d, LANG_HTML
    je      @@se_lang_ok
    cmp     r12d, LANG_PLAIN
    jne     @@se_pass

    mov     rdi, g_Ed.pDocBuf
    test    rdi, rdi
    jz      @@se_pass
    xor     ecx, ecx
    mov     edx, g_Ed.docLen
    cmp     edx, 64
    jle     @@se_sn_lp
    mov     edx, 64
@@se_sn_lp:
    cmp     ecx, edx
    jge     @@se_sn_empty
    movzx   eax, WORD PTR [rdi + rcx*2]
    cmp     eax, ' '
    je      @@se_sn_nx
    cmp     eax, 9
    je      @@se_sn_nx
    cmp     eax, 10
    je      @@se_sn_nx
    cmp     eax, 13
    je      @@se_sn_nx
    cmp     eax, '{'
    je      @@se_sn_json
    cmp     eax, '['
    je      @@se_sn_json
    cmp     eax, '<'
    je      @@se_sn_xml
    jmp     @@se_pass
@@se_sn_nx:
    inc     ecx
    jmp     @@se_sn_lp
@@se_sn_empty:
    cmp     ebx, '{'
    je      @@se_sn_json
    cmp     ebx, '['
    je      @@se_sn_json
    jmp     @@se_pass
@@se_sn_json:
    mov     r12d, LANG_JSON
    jmp     @@se_lang_ok
@@se_sn_xml:
    mov     r12d, LANG_XML

@@se_lang_ok:
    mov     rdi, g_Ed.pDocBuf
    test    rdi, rdi
    jz      @@se_pass
    mov     r13d, g_Ed.docLen               ; r13d = docLen

    xor     r14d, r14d
    test    esi, esi
    jle     @@se_chk_nx
    movzx   r14d, WORD PTR [rdi + rsi*2 - 2]
@@se_chk_nx:
    xor     r15d, r15d
    cmp     esi, r13d
    jge     @@se_dispatch
    movzx   r15d, WORD PTR [rdi + rsi*2]

@@se_dispatch:
    cmp     ebx, VK_BACK
    je      @@se_backspace
    cmp     ebx, VK_RETURN
    je      @@se_enter
    cmp     ebx, VK_TAB
    je      @@se_tab

    cmp     r12d, LANG_JSON
    je      @@se_json_char
    jmp     @@se_xml_char

@@se_backspace:
    cmp     r14d, '{'
    jne     @@se_bs1
    cmp     r15d, '}'
    je      @@se_bs_pair
@@se_bs1:
    cmp     r14d, '['
    jne     @@se_bs2
    cmp     r15d, ']'
    je      @@se_bs_pair
@@se_bs2:
    cmp     r14d, 22h
    jne     @@se_bs3
    cmp     r15d, 22h
    je      @@se_bs_pair
@@se_bs3:
    cmp     r12d, LANG_JSON
    je      @@se_pass
    cmp     r14d, 27h                       ; '''
    jne     @@se_pass
    cmp     r15d, 27h
    jne     @@se_pass
@@se_bs_pair:
    lea     ecx, [esi - 1]
    lea     edx, [esi + 1]
    lea     r8, szNewline1 + 2
    xor     r9d, r9d
    call    Doc_ReplaceRange
    jmp     @@se_handled

@@se_enter:
    mov     ecx, esi
@@se_fls:
    test    ecx, ecx
    jz      @@se_got_ls
    cmp     WORD PTR [rdi + rcx*2 - 2], 10
    je      @@se_got_ls
    dec     ecx
    jmp     @@se_fls
@@se_got_ls:
    xor     ebp, ebp                        ; ebp = indent
@@se_cnt_ind:
    cmp     ecx, esi
    jge     @@se_ind_done
    cmp     ebp, 64
    jge     @@se_ind_done
    movzx   eax, WORD PTR [rdi + rcx*2]
    cmp     eax, ' '
    je      @@se_add_sp
    cmp     eax, 9
    jne     @@se_ind_done
    add     ebp, g_Ed.tabWidth
    inc     ecx
    jmp     @@se_cnt_ind
@@se_add_sp:
    inc     ebp
    inc     ecx
    jmp     @@se_cnt_ind
@@se_ind_done:
    cmp     ebp, 64
    jle     @@se_ind_cap
    mov     ebp, 64
@@se_ind_cap:

    ;   XML/HTML: >|</
    xor     eax, eax                        ; eax = isBlockExpand
    cmp     r12d, LANG_JSON
    jne     @@se_ent_xml
    cmp     r14d, '{'
    jne     @@se_ent_j2
    cmp     r15d, '}'
    je      @@se_ent_yes
@@se_ent_j2:
    cmp     r14d, '['
    jne     @@se_ent_plain
    cmp     r15d, ']'
    je      @@se_ent_yes
    jmp     @@se_ent_plain

@@se_ent_xml:
    cmp     r14d, '>'
    jne     @@se_ent_plain
    cmp     r15d, '<'
    jne     @@se_ent_plain
    lea     edx, [esi + 1]
    cmp     edx, r13d
    jge     @@se_ent_plain
    cmp     WORD PTR [rdi + rdx*2], '/'
    jne     @@se_ent_plain

@@se_ent_yes:
    lea     r8, [rsp + 40h]
    xor     r9d, r9d
    mov     WORD PTR [r8 + r9*2], 10
    inc     r9d
    mov     ecx, ebp
    mov     edx, g_Ed.tabWidth
    cmp     edx, 2
    je      @@se_tw_ok
    mov     edx, 4
@@se_tw_ok:
    add     ecx, edx                        ; innerIndent
    mov     r14d, ecx
    xor     edx, edx
@@se_sp1:
    cmp     edx, ecx
    jge     @@se_sp1_done
    mov     WORD PTR [r8 + r9*2], ' '
    inc     r9d
    inc     edx
    jmp     @@se_sp1
@@se_sp1_done:
    mov     WORD PTR [r8 + r9*2], 10
    inc     r9d
    xor     edx, edx
@@se_sp2:
    cmp     edx, ebp
    jge     @@se_sp2_done
    mov     WORD PTR [r8 + r9*2], ' '
    inc     r9d
    inc     edx
    jmp     @@se_sp2
@@se_sp2_done:
    mov     WORD PTR [r8 + r9*2], 0
    mov     ecx, esi
    mov     edx, esi
    call    Doc_ReplaceRange
    lea     eax, [esi + 1]
    add     eax, r14d
    jmp     @@se_set_caret

@@se_ent_plain:
    test    ebp, ebp
    jz      @@se_pass
    lea     r8, [rsp + 40h]
    mov     WORD PTR [r8], 10
    mov     r9d, 1
    xor     edx, edx
@@se_sp_p:
    cmp     edx, ebp
    jge     @@se_sp_p_done
    mov     WORD PTR [r8 + r9*2], ' '
    inc     r9d
    inc     edx
    jmp     @@se_sp_p
@@se_sp_p_done:
    mov     WORD PTR [r8 + r9*2], 0
    mov     ecx, esi
    mov     edx, esi
    call    Doc_ReplaceRange
    jmp     @@se_handled

@@se_json_char:
    cmp     ebx, '{'
    je      @@se_j_brace
    cmp     ebx, '['
    je      @@se_j_brack
    cmp     ebx, 22h
    je      @@se_j_quote
    cmp     ebx, '}'
    je      @@se_skip_if_match
    cmp     ebx, ']'
    je      @@se_skip_if_match
    cmp     ebx, ':'
    je      @@se_j_colon
    jmp     @@se_pass

@@se_j_brace:
    lea     r8, [rsp + 40h]
    mov     WORD PTR [r8], '{'
    mov     WORD PTR [r8 + 2], '}'
    mov     WORD PTR [r8 + 4], 0
    mov     ecx, esi
    mov     edx, esi
    mov     r9d, 2
    call    Doc_ReplaceRange
    lea     eax, [esi + 1]
    jmp     @@se_set_caret

@@se_j_brack:
    lea     r8, [rsp + 40h]
    mov     WORD PTR [r8], '['
    mov     WORD PTR [r8 + 2], ']'
    mov     WORD PTR [r8 + 4], 0
    mov     ecx, esi
    mov     edx, esi
    mov     r9d, 2
    call    Doc_ReplaceRange
    lea     eax, [esi + 1]
    jmp     @@se_set_caret

@@se_j_quote:
    cmp     r14d, 5Ch
    je      @@se_pass
    cmp     r15d, 22h
    je      @@se_skip_one
    lea     r8, [rsp + 40h]
    mov     WORD PTR [r8], 22h
    mov     WORD PTR [r8 + 2], 22h
    mov     WORD PTR [r8 + 4], 0
    mov     ecx, esi
    mov     edx, esi
    mov     r9d, 2
    call    Doc_ReplaceRange
    lea     eax, [esi + 1]
    jmp     @@se_set_caret

@@se_j_colon:
    cmp     r14d, 22h
    jne     @@se_jc_in_q
    cmp     r15d, ' '
    je      @@se_pass
    lea     r8, [rsp + 40h]
    mov     WORD PTR [r8], ':'
    mov     WORD PTR [r8 + 2], ' '
    mov     WORD PTR [r8 + 4], 0
    mov     ecx, esi
    mov     edx, esi
    mov     r9d, 2
    call    Doc_ReplaceRange
    jmp     @@se_handled

@@se_jc_in_q:
    cmp     r15d, 22h
    jne     @@se_jc_bare
    test    r14d, r14d
    jz      @@se_pass
    cmp     r14d, 5Ch                       ; '\'
    je      @@se_pass
    lea     r8, [rsp + 40h]
    mov     WORD PTR [r8], ':'
    mov     WORD PTR [r8 + 2], ' '
    mov     WORD PTR [r8 + 4], 0
    lea     ecx, [esi + 1]
    lea     edx, [esi + 1]
    mov     r9d, 2
    call    Doc_ReplaceRange
    jmp     @@se_handled

@@se_jc_bare:
    mov     ecx, esi
    xor     ebp, ebp                        ; wordLen
@@se_jcb_scan:
    test    ecx, ecx
    jz      @@se_jcb_done
    cmp     ebp, 48
    jge     @@se_pass
    movzx   eax, WORD PTR [rdi + rcx*2 - 2]
    cmp     eax, '_'
    je      @@se_jcb_ok
    cmp     eax, '-'
    je      @@se_jcb_ok
    cmp     eax, '0'
    jb      @@se_jcb_done
    cmp     eax, '9'
    jbe     @@se_jcb_ok
    mov     edx, eax
    or      edx, 20h
    cmp     edx, 'a'
    jb      @@se_jcb_done
    cmp     edx, 'z'
    ja      @@se_jcb_done
@@se_jcb_ok:
    dec     ecx
    inc     ebp
    jmp     @@se_jcb_scan
@@se_jcb_done:
    test    ebp, ebp
    jz      @@se_pass
    mov     r14d, ecx                       ; r14d = wordStart
@@se_jcb_pre:
    test    ecx, ecx
    jz      @@se_jcb_wrap
    movzx   eax, WORD PTR [rdi + rcx*2 - 2]
    cmp     eax, ' '
    je      @@se_jcb_pdec
    cmp     eax, 9
    je      @@se_jcb_pdec
    cmp     eax, 10
    je      @@se_jcb_wrap
    cmp     eax, '{'
    je      @@se_jcb_wrap
    cmp     eax, ','
    je      @@se_jcb_wrap
    jmp     @@se_pass
@@se_jcb_pdec:
    dec     ecx
    jmp     @@se_jcb_pre
@@se_jcb_wrap:
    lea     r8, [rsp + 40h]
    mov     WORD PTR [r8], 22h
    mov     r9d, 1
    xor     edx, edx
@@se_jcb_cp:
    cmp     edx, ebp
    jge     @@se_jcb_end
    lea     eax, [r14d + edx]
    movzx   ecx, WORD PTR [rdi + rax*2]
    mov     WORD PTR [r8 + r9*2], cx
    inc     r9d
    inc     edx
    jmp     @@se_jcb_cp
@@se_jcb_end:
    mov     WORD PTR [r8 + r9*2], 22h
    inc     r9d
    mov     WORD PTR [r8 + r9*2], ':'
    inc     r9d
    mov     WORD PTR [r8 + r9*2], ' '
    inc     r9d
    mov     WORD PTR [r8 + r9*2], 0
    mov     ecx, r14d
    mov     edx, esi
    call    Doc_ReplaceRange
    jmp     @@se_handled

@@se_skip_if_match:
    cmp     r15d, ebx
    jne     @@se_pass
@@se_skip_one:
    lea     eax, [esi + 1]
    jmp     @@se_set_caret

@@se_xml_char:
    cmp     ebx, '>'
    je      @@se_xml_gt
    cmp     ebx, '/'
    je      @@se_xml_slash
    cmp     ebx, '='
    je      @@se_xml_eq
    cmp     ebx, 22h
    je      @@se_xml_quote
    cmp     ebx, 27h                        ; single quote
    je      @@se_xml_quote
    cmp     ebx, '-'
    je      @@se_xml_comment
    jmp     @@se_pass

@@se_xml_eq:
    cmp     r15d, 22h
    je      @@se_pass
    cmp     r15d, 27h
    je      @@se_pass
    cmp     r14d, '_'
    je      @@se_eq_chk_tag
    cmp     r14d, '-'
    je      @@se_eq_chk_tag
    cmp     r14d, ':'
    je      @@se_eq_chk_tag
    cmp     r14d, '0'
    jb      @@se_pass
    cmp     r14d, '9'
    jbe     @@se_eq_chk_tag
    mov     eax, r14d
    or      eax, 20h
    cmp     eax, 'a'
    jb      @@se_pass
    cmp     eax, 'z'
    ja      @@se_pass
@@se_eq_chk_tag:
    mov     ecx, esi
    xor     edx, edx
@@se_eq_scan:
    test    ecx, ecx
    jz      @@se_pass
    cmp     edx, 160
    jge     @@se_pass
    dec     ecx
    inc     edx
    movzx   eax, WORD PTR [rdi + rcx*2]
    cmp     eax, '>'
    je      @@se_pass
    cmp     eax, 10
    je      @@se_pass
    cmp     eax, '<'
    jne     @@se_eq_scan
    lea     r8, [rsp + 40h]
    mov     WORD PTR [r8 + 0], '='
    mov     WORD PTR [r8 + 2], 22h
    mov     WORD PTR [r8 + 4], 22h
    mov     WORD PTR [r8 + 6], 0
    mov     ecx, esi
    mov     edx, esi
    mov     r9d, 3
    call    Doc_ReplaceRange
    lea     eax, [esi + 2]
    jmp     @@se_set_caret

@@se_tab:
    cmp     r12d, LANG_JSON
    je      @@se_tab_json
    cmp     r12d, LANG_XML
    je      @@se_tab_xml
    cmp     r12d, LANG_HTML
    jne     @@se_pass
    jmp     @@se_tab_xml

@@se_tab_json:
    cmp     r15d, 22h
    jne     @@se_tj_word
    test    r14d, r14d
    jz      @@se_pass
    cmp     r14d, 22h
    je      @@se_pass
    lea     r8, [rsp + 40h]
    mov     WORD PTR [r8 + 0], ':'
    mov     WORD PTR [r8 + 2], ' '
    mov     WORD PTR [r8 + 4], 22h
    mov     WORD PTR [r8 + 6], 22h
    mov     WORD PTR [r8 + 8], 0
    lea     ecx, [esi + 1]
    lea     edx, [esi + 1]
    mov     r9d, 4
    call    Doc_ReplaceRange
    lea     eax, [esi + 4]
    jmp     @@se_set_caret

@@se_tj_word:
    mov     ecx, esi
    xor     ebp, ebp
@@se_tj_scan:
    test    ecx, ecx
    jz      @@se_tj_sdone
    cmp     ebp, 48
    jge     @@se_pass
    movzx   eax, WORD PTR [rdi + rcx*2 - 2]
    cmp     eax, '_'
    je      @@se_tj_ok
    cmp     eax, '-'
    je      @@se_tj_ok
    cmp     eax, '0'
    jb      @@se_tj_sdone
    cmp     eax, '9'
    jbe     @@se_tj_ok
    mov     edx, eax
    or      edx, 20h
    cmp     edx, 'a'
    jb      @@se_tj_sdone
    cmp     edx, 'z'
    ja      @@se_tj_sdone
@@se_tj_ok:
    dec     ecx
    inc     ebp
    jmp     @@se_tj_scan
@@se_tj_sdone:
    test    ebp, ebp
    jz      @@se_pass
    mov     r14d, ecx                       ; r14d = wordStart

@@se_tj_pre:
    test    ecx, ecx
    jz      @@se_tj_key
    movzx   eax, WORD PTR [rdi + rcx*2 - 2]
    cmp     eax, ' '
    je      @@se_tj_pdec
    cmp     eax, 9
    je      @@se_tj_pdec
    cmp     eax, ':'
    je      @@se_tj_val
    cmp     eax, '['
    je      @@se_tj_val
    cmp     eax, 10
    je      @@se_tj_key
    cmp     eax, '{'
    je      @@se_tj_key
    cmp     eax, ','
    je      @@se_tj_key
    jmp     @@se_pass
@@se_tj_pdec:
    dec     ecx
    jmp     @@se_tj_pre

@@se_tj_val:
    movzx   eax, WORD PTR [rdi + r14*2]
    or      eax, 20h
    lea     r8, [rsp + 40h]
    cmp     eax, 't'
    je      @@se_tj_true
    cmp     eax, 'f'
    je      @@se_tj_false
    cmp     eax, 'n'
    je      @@se_tj_null
    jmp     @@se_pass
@@se_tj_true:
    mov     WORD PTR [r8 + 0], 't'
    mov     WORD PTR [r8 + 2], 'r'
    mov     WORD PTR [r8 + 4], 'u'
    mov     WORD PTR [r8 + 6], 'e'
    mov     WORD PTR [r8 + 8], 0
    mov     r9d, 4
    jmp     @@se_tj_vemit
@@se_tj_false:
    mov     WORD PTR [r8 + 0], 'f'
    mov     WORD PTR [r8 + 2], 'a'
    mov     WORD PTR [r8 + 4], 'l'
    mov     WORD PTR [r8 + 6], 's'
    mov     WORD PTR [r8 + 8], 'e'
    mov     WORD PTR [r8 + 10], 0
    mov     r9d, 5
    jmp     @@se_tj_vemit
@@se_tj_null:
    mov     WORD PTR [r8 + 0], 'n'
    mov     WORD PTR [r8 + 2], 'u'
    mov     WORD PTR [r8 + 4], 'l'
    mov     WORD PTR [r8 + 6], 'l'
    mov     WORD PTR [r8 + 8], 0
    mov     r9d, 4
@@se_tj_vemit:
    mov     ecx, r14d
    mov     edx, esi
    call    Doc_ReplaceRange
    jmp     @@se_handled

@@se_tj_key:
    lea     r8, [rsp + 40h]
    mov     WORD PTR [r8], 22h
    mov     r9d, 1
    xor     edx, edx
@@se_tjk_cp:
    cmp     edx, ebp
    jge     @@se_tjk_end
    lea     eax, [r14d + edx]
    movzx   ecx, WORD PTR [rdi + rax*2]
    mov     WORD PTR [r8 + r9*2], cx
    inc     r9d
    inc     edx
    jmp     @@se_tjk_cp
@@se_tjk_end:
    mov     WORD PTR [r8 + r9*2], 22h
    inc     r9d
    mov     WORD PTR [r8 + r9*2], ':'
    inc     r9d
    mov     WORD PTR [r8 + r9*2], ' '
    inc     r9d
    mov     WORD PTR [r8 + r9*2], 22h
    inc     r9d
    mov     WORD PTR [r8 + r9*2], 22h
    inc     r9d
    mov     WORD PTR [r8 + r9*2], 0
    mov     r15d, r9d
    mov     ecx, r14d
    mov     edx, esi
    call    Doc_ReplaceRange
    lea     eax, [r14d + r15d - 1]
    jmp     @@se_set_caret
@@se_tab_xml:
    mov     ecx, esi
    xor     ebp, ebp                        ; prefixLen
@@se_tb_pref:
    test    ecx, ecx
    jz      @@se_tb_p_done
    cmp     ebp, 12
    jge     @@se_pass
    movzx   eax, WORD PTR [rdi + rcx*2 - 2]
    mov     edx, eax
    or      edx, 20h
    cmp     edx, 'a'
    jb      @@se_tb_p_done
    cmp     edx, 'z'
    ja      @@se_tb_p_done
    dec     ecx
    inc     ebp
    jmp     @@se_tb_pref
@@se_tb_p_done:
    test    ebp, ebp
    jz      @@se_pass
    test    ecx, ecx
    jz      @@se_pass
    movzx   eax, WORD PTR [rdi + rcx*2 - 2]
    cmp     eax, ' '
    je      @@se_tb_in_tag
    cmp     eax, 9
    jne     @@se_pass
@@se_tb_in_tag:
    mov     r14d, ecx                       ; r14d = prefixStart
    xor     edx, edx
@@se_tb_scan:
    test    ecx, ecx
    jz      @@se_pass
    cmp     edx, 160
    jge     @@se_pass
    dec     ecx
    inc     edx
    movzx   eax, WORD PTR [rdi + rcx*2]
    cmp     eax, '>'
    je      @@se_pass
    cmp     eax, 10
    je      @@se_pass
    cmp     eax, '<'
    jne     @@se_tb_scan

    lea     r10, szXmlAttrTable
@@se_tb_entry:
    movzx   eax, BYTE PTR [r10]
    test    eax, eax
    jz      @@se_pass
    xor     edx, edx                        ; k = 0..prefixLen-1
@@se_tb_cmp:
    cmp     edx, ebp
    jge     @@se_tb_match
    movzx   eax, BYTE PTR [r10 + rdx]
    cmp     eax, '|'
    je      @@se_tb_next
    test    eax, eax
    jz      @@se_pass
    lea     r11d, [r14d + edx]
    movzx   ecx, WORD PTR [rdi + r11*2]
    or      ecx, 20h
    cmp     eax, ecx
    jne     @@se_tb_next
    inc     edx
    jmp     @@se_tb_cmp
@@se_tb_next:
    movzx   eax, BYTE PTR [r10]
    test    eax, eax
    jz      @@se_pass
    inc     r10
    cmp     eax, '|'
    jne     @@se_tb_next
    jmp     @@se_tb_entry

@@se_tb_match:
    lea     r8, [rsp + 40h]
    xor     r9d, r9d
@@se_tb_cp:
    movzx   eax, BYTE PTR [r10 + r9]
    cmp     eax, '|'
    je      @@se_tb_cp_end
    test    eax, eax
    jz      @@se_tb_cp_end
    mov     WORD PTR [r8 + r9*2], ax
    inc     r9d
    jmp     @@se_tb_cp
@@se_tb_cp_end:
    mov     WORD PTR [r8 + r9*2], '='
    inc     r9d
    mov     WORD PTR [r8 + r9*2], 22h
    inc     r9d
    mov     WORD PTR [r8 + r9*2], 22h
    inc     r9d
    mov     WORD PTR [r8 + r9*2], 0
    mov     r15d, r9d
    mov     ecx, r14d                       ; prefixStart
    mov     edx, esi                        ; pos
    call    Doc_ReplaceRange
    lea     eax, [r14d + r15d - 1]
    jmp     @@se_set_caret

@@se_xml_slash:
    cmp     r14d, '<'
    jne     @@se_pass
    mov     ecx, esi
    dec     ecx
    xor     ebp, ebp                        ; depth = 0
    xor     r10d, r10d                      ; scanned count
@@se_sl_scan:
    test    ecx, ecx
    jle     @@se_pass
    cmp     r10d, 2048
    jge     @@se_pass
    dec     ecx
    inc     r10d
    cmp     WORD PTR [rdi + rcx*2], '>'
    jne     @@se_sl_scan
    test    ecx, ecx
    jz      @@se_sl_scan
    cmp     WORD PTR [rdi + rcx*2 - 2], '/'
    je      @@se_sl_scan
    mov     edx, ecx
@@se_sl_lt:
    test    edx, edx
    jz      @@se_pass
    dec     edx
    inc     r10d
    movzx   eax, WORD PTR [rdi + rdx*2]
    cmp     eax, '>'
    je      @@se_sl_scan
    cmp     eax, '<'
    jne     @@se_sl_lt
    mov     ecx, edx
    lea     r11d, [edx + 1]
    movzx   eax, WORD PTR [rdi + r11*2]
    cmp     eax, '?'
    je      @@se_sl_scan
    cmp     eax, '!'
    je      @@se_sl_scan
    cmp     eax, '/'
    jne     @@se_sl_open
    inc     ebp
    jmp     @@se_sl_scan
@@se_sl_open:
    test    ebp, ebp
    jz      @@se_sl_found
    dec     ebp
    jmp     @@se_sl_scan
@@se_sl_found:
    lea     r8, [rsp + 40h]
    mov     WORD PTR [r8], '/'
    mov     r9d, 1
    xor     ebp, ebp                        ; tagLen
@@se_sl_cp:
    cmp     r11d, esi
    jge     @@se_sl_emit
    cmp     ebp, 48
    jge     @@se_sl_emit
    movzx   eax, WORD PTR [rdi + r11*2]
    cmp     eax, '_'
    je      @@se_sl_ok
    cmp     eax, '-'
    je      @@se_sl_ok
    cmp     eax, ':'
    je      @@se_sl_ok
    cmp     eax, '.'
    je      @@se_sl_ok
    cmp     eax, '0'
    jb      @@se_sl_emit
    cmp     eax, '9'
    jbe     @@se_sl_ok
    mov     edx, eax
    or      edx, 20h
    cmp     edx, 'a'
    jb      @@se_sl_emit
    cmp     edx, 'z'
    ja      @@se_sl_emit
@@se_sl_ok:
    mov     WORD PTR [r8 + r9*2], ax
    inc     r9d
    inc     ebp
    inc     r11d
    jmp     @@se_sl_cp
@@se_sl_emit:
    test    ebp, ebp
    jz      @@se_pass
    mov     WORD PTR [r8 + r9*2], '>'
    inc     r9d
    mov     WORD PTR [r8 + r9*2], 0
    mov     ecx, esi
    mov     edx, esi
    call    Doc_ReplaceRange
    jmp     @@se_handled

@@se_xml_comment:
    cmp     esi, 3
    jl      @@se_pass
    cmp     WORD PTR [rdi + rsi*2 - 6], '<'
    jne     @@se_pass
    cmp     WORD PTR [rdi + rsi*2 - 4], '!'
    jne     @@se_pass
    cmp     WORD PTR [rdi + rsi*2 - 2], '-'
    jne     @@se_pass
    lea     r8, [rsp + 40h]
    mov     WORD PTR [r8 + 0], '-'
    mov     WORD PTR [r8 + 2], ' '
    mov     WORD PTR [r8 + 4], ' '
    mov     WORD PTR [r8 + 6], '-'
    mov     WORD PTR [r8 + 8], '-'
    mov     WORD PTR [r8 + 10], '>'
    mov     WORD PTR [r8 + 12], 0
    mov     ecx, esi
    mov     edx, esi
    mov     r9d, 6
    call    Doc_ReplaceRange
    lea     eax, [esi + 2]
    jmp     @@se_set_caret

@@se_xml_quote:
    cmp     r15d, ebx
    je      @@se_skip_one
    mov     ecx, esi
    xor     edx, edx
@@se_xq_scan:
    test    ecx, ecx
    jz      @@se_pass
    cmp     edx, 128
    jge     @@se_pass
    dec     ecx
    inc     edx
    movzx   eax, WORD PTR [rdi + rcx*2]
    cmp     eax, '>'
    je      @@se_pass
    cmp     eax, 10
    je      @@se_pass
    cmp     eax, '<'
    jne     @@se_xq_scan
    lea     r8, [rsp + 40h]
    mov     WORD PTR [r8], bx
    mov     WORD PTR [r8 + 2], bx
    mov     WORD PTR [r8 + 4], 0
    mov     ecx, esi
    mov     edx, esi
    mov     r9d, 2
    call    Doc_ReplaceRange
    lea     eax, [esi + 1]
    jmp     @@se_set_caret

@@se_xml_gt:
    mov     ecx, esi
@@se_gt_sp:
    test    ecx, ecx
    jz      @@se_pass
    movzx   eax, WORD PTR [rdi + rcx*2 - 2]
    cmp     eax, ' '
    je      @@se_gt_sp_dec
    cmp     eax, 9
    jne     @@se_gt_chk_sl
@@se_gt_sp_dec:
    dec     ecx
    jmp     @@se_gt_sp
@@se_gt_chk_sl:
    cmp     eax, '/'
    je      @@se_pass

    mov     ecx, esi
    xor     edx, edx
@@se_gt_scan:
    test    ecx, ecx
    jz      @@se_pass
    cmp     edx, 160
    jge     @@se_pass
    dec     ecx
    inc     edx
    movzx   eax, WORD PTR [rdi + rcx*2]
    cmp     eax, '>'
    je      @@se_pass
    cmp     eax, 10
    je      @@se_pass
    cmp     eax, '<'
    jne     @@se_gt_scan

    inc     ecx
    cmp     ecx, esi
    jge     @@se_pass
    movzx   eax, WORD PTR [rdi + rcx*2]
    cmp     eax, '/'
    je      @@se_pass
    cmp     eax, '?'
    je      @@se_pass
    cmp     eax, '!'
    je      @@se_pass
    cmp     eax, '_'
    je      @@se_tag_start_ok
    or      eax, 20h
    cmp     eax, 'a'
    jb      @@se_pass
    cmp     eax, 'z'
    ja      @@se_pass

@@se_tag_start_ok:
    lea     r8, [rsp + 40h]
    mov     WORD PTR [r8 + 0], '>'
    mov     WORD PTR [r8 + 2], '<'
    mov     WORD PTR [r8 + 4], '/'
    mov     r9d, 3
    xor     ebp, ebp                        ; tagLen
@@se_tag_cp:
    cmp     ecx, esi
    jge     @@se_tag_done
    cmp     ebp, 48
    jge     @@se_tag_done
    movzx   eax, WORD PTR [rdi + rcx*2]
    cmp     eax, '_'
    je      @@se_tag_ch_ok
    cmp     eax, '-'
    je      @@se_tag_ch_ok
    cmp     eax, ':'
    je      @@se_tag_ch_ok
    cmp     eax, '.'
    je      @@se_tag_ch_ok
    cmp     eax, '0'
    jb      @@se_tag_done
    cmp     eax, '9'
    jbe     @@se_tag_ch_ok
    mov     edx, eax
    or      edx, 20h
    cmp     edx, 'a'
    jb      @@se_tag_done
    cmp     edx, 'z'
    ja      @@se_tag_done
@@se_tag_ch_ok:
    mov     WORD PTR [r8 + r9*2], ax
    inc     r9d
    inc     ebp
    inc     ecx
    jmp     @@se_tag_cp

@@se_tag_done:
    test    ebp, ebp
    jz      @@se_pass

    cmp     r12d, LANG_HTML
    jne     @@se_tag_emit
    cmp     ebp, 2
    jne     @@se_ht_l3
    movzx   eax, WORD PTR [r8 + 6]
    or      eax, 20h
    movzx   edx, WORD PTR [r8 + 8]
    or      edx, 20h
    cmp     eax, 'b'
    jne     @@se_ht_hr
    cmp     edx, 'r'
    je      @@se_pass
@@se_ht_hr:
    cmp     eax, 'h'
    jne     @@se_tag_emit
    cmp     edx, 'r'
    je      @@se_pass
    jmp     @@se_tag_emit
@@se_ht_l3:
    cmp     ebp, 3
    jne     @@se_ht_l4
    movzx   eax, WORD PTR [r8 + 6]
    or      eax, 20h
    cmp     eax, 'i'
    jne     @@se_tag_emit
    movzx   eax, WORD PTR [r8 + 8]
    or      eax, 20h
    cmp     eax, 'm'
    jne     @@se_tag_emit
    movzx   eax, WORD PTR [r8 + 10]
    or      eax, 20h
    cmp     eax, 'g'
    je      @@se_pass
    jmp     @@se_tag_emit
@@se_ht_l4:
    cmp     ebp, 4
    jne     @@se_ht_l5
    movzx   eax, WORD PTR [r8 + 6]
    or      eax, 20h
    cmp     eax, 'm'
    je      @@se_ht_meta
    cmp     eax, 'l'
    jne     @@se_tag_emit
    movzx   eax, WORD PTR [r8 + 8]
    or      eax, 20h
    cmp     eax, 'i'
    jne     @@se_tag_emit
    movzx   eax, WORD PTR [r8 + 10]
    or      eax, 20h
    cmp     eax, 'n'
    jne     @@se_tag_emit
    movzx   eax, WORD PTR [r8 + 12]
    or      eax, 20h
    cmp     eax, 'k'
    je      @@se_pass
    jmp     @@se_tag_emit
@@se_ht_meta:
    movzx   eax, WORD PTR [r8 + 8]
    or      eax, 20h
    cmp     eax, 'e'
    jne     @@se_tag_emit
    movzx   eax, WORD PTR [r8 + 10]
    or      eax, 20h
    cmp     eax, 't'
    jne     @@se_tag_emit
    movzx   eax, WORD PTR [r8 + 12]
    or      eax, 20h
    cmp     eax, 'a'
    je      @@se_pass
    jmp     @@se_tag_emit
@@se_ht_l5:
    cmp     ebp, 5
    jne     @@se_tag_emit
    movzx   eax, WORD PTR [r8 + 6]
    or      eax, 20h
    cmp     eax, 'i'
    jne     @@se_tag_emit
    movzx   eax, WORD PTR [r8 + 8]
    or      eax, 20h
    cmp     eax, 'n'
    jne     @@se_tag_emit
    movzx   eax, WORD PTR [r8 + 10]
    or      eax, 20h
    cmp     eax, 'p'
    jne     @@se_tag_emit
    movzx   eax, WORD PTR [r8 + 12]
    or      eax, 20h
    cmp     eax, 'u'
    jne     @@se_tag_emit
    movzx   eax, WORD PTR [r8 + 14]
    or      eax, 20h
    cmp     eax, 't'
    je      @@se_pass

@@se_tag_emit:
    mov     WORD PTR [r8 + r9*2], '>'
    inc     r9d
    mov     WORD PTR [r8 + r9*2], 0
    mov     ecx, esi
    mov     edx, esi
    call    Doc_ReplaceRange
    lea     eax, [esi + 1]

@@se_set_caret:
    mov     g_Ed.caretPos, eax
    mov     g_Ed.selAnchor, eax
    call    UpdateCursorLineCol
    call    EnsureCaretVisible
    call    RedrawNow
@@se_handled:
    mov     eax, 1
    jmp     @@se_exit

@@se_pass:
    xor     eax, eax
@@se_exit:
    add     rsp, 248h
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
SmartEdit_OnChar ENDP

MainWndProc PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    sub     rsp, 2B0h                       ; 8+24+2B0h = 2D0h (aligned)
    .allocstack 2B0h
    .endprolog

    mov     rbx, rcx
    mov     esi, edx
    mov     rdi, r8
    mov     QWORD PTR [rsp + 2A0h], r9

    cmp     esi, WM_ERASEBKGND
    je      @@on_erase
    cmp     esi, WM_PAINT
    je      @@on_paint
    cmp     esi, WM_SIZE
    je      @@on_size
    cmp     esi, WM_VSCROLL
    je      @@on_vscroll
    cmp     esi, WM_HSCROLL
    je      @@on_hscroll
    cmp     esi, WM_MOUSEWHEEL
    je      @@on_wheel
    cmp     esi, WM_SETCURSOR
    je      @@on_setcursor
    cmp     esi, WM_LBUTTONDOWN
    je      @@on_lbtn_down
    cmp     esi, WM_MOUSEMOVE
    je      @@on_mousemove
    cmp     esi, WM_LBUTTONUP
    je      @@on_lbtn_up
    cmp     esi, WM_LBUTTONDBLCLK
    je      @@on_dblclk
    cmp     esi, WM_RBUTTONUP
    je      @@on_rbtn_up
    cmp     esi, WM_KEYDOWN
    je      @@on_keydown
    cmp     esi, WM_CHAR
    je      @@on_char
    cmp     esi, WM_IME_STARTCOMPOSITION
    je      @@on_ime_start
    cmp     esi, WM_SETFOCUS
    je      @@on_focus
    cmp     esi, WM_KILLFOCUS
    je      @@on_blur
    cmp     esi, WM_TIMER
    je      @@on_timer
    cmp     esi, WM_COMMAND
    je      @@on_command
    cmp     esi, WM_DROPFILES
    je      @@on_drop
    cmp     esi, WM_CLOSE
    je      @@on_close
    cmp     esi, WM_DESTROY
    je      @@on_destroy

    mov     rcx, rbx
    mov     edx, esi
    mov     r8, rdi
    mov     r9, QWORD PTR [rsp + 2A0h]
    call    DefWindowProcW
    jmp     @@done

@@on_erase:
    mov     eax, 1
    jmp     @@done

@@on_paint:
    mov     rcx, rbx
    lea     rdx, [rsp + 30h]
    call    BeginPaint
    mov     rcx, rax
    call    PaintFrame
    mov     rcx, rbx
    lea     rdx, [rsp + 30h]
    call    EndPaint
    jmp     @@ret0

@@on_size:
    mov     rax, QWORD PTR [rsp + 2A0h]
    movzx   ecx, ax
    shr     eax, 16
    mov     g_Ed.clientW, ecx
    mov     g_Ed.clientH, eax
    call    FindBar_Position
    call    Doc_RebuildVisualRows
    call    UpdateScrollBars
    call    RedrawNow
    jmp     @@ret0

@@on_vscroll:
    mov     DWORD PTR [rsp + 30h + SCROLLINFO.cbSize], SIZEOF SCROLLINFO
    mov     DWORD PTR [rsp + 30h + SCROLLINFO.fMask], SIF_ALL
    mov     rcx, rbx
    mov     edx, SB_VERT
    lea     r8, [rsp + 30h]
    call    GetScrollInfo

    mov     eax, g_Ed.scrollY
    movzx   ecx, di
    cmp     ecx, SB_LINEUP
    je      @@vs_up
    cmp     ecx, SB_LINEDOWN
    je      @@vs_dn
    cmp     ecx, SB_PAGEUP
    je      @@vs_pu
    cmp     ecx, SB_PAGEDOWN
    je      @@vs_pd
    cmp     ecx, SB_THUMBTRACK
    je      @@vs_trk
    cmp     ecx, SB_THUMBPOSITION
    je      @@vs_trk
    jmp     @@ret0
@@vs_up:
    dec     eax
    jmp     @@vs_apply
@@vs_dn:
    inc     eax
    jmp     @@vs_apply
@@vs_pu:
    sub     eax, DWORD PTR [rsp + 30h + SCROLLINFO.nPage]
    jmp     @@vs_apply
@@vs_pd:
    add     eax, DWORD PTR [rsp + 30h + SCROLLINFO.nPage]
    jmp     @@vs_apply
@@vs_trk:
    mov     eax, DWORD PTR [rsp + 30h + SCROLLINFO.nTrackPos]
@@vs_apply:
    test    eax, eax
    jns     @@vs_cmax
    xor     eax, eax
@@vs_cmax:
    mov     edx, g_Ed.totalLines
    cmp     g_Ed.wordWrap, 0
    je      @@vs_m_ok
    mov     edx, g_Ed.totalVisRows
@@vs_m_ok:
    sub     edx, DWORD PTR [rsp + 30h + SCROLLINFO.nPage]
    jns     @@vs_ok
    xor     edx, edx
@@vs_ok:
    cmp     eax, edx
    jle     @@vs_set
    mov     eax, edx
@@vs_set:
    mov     g_Ed.scrollY, eax
    call    UpdateScrollBars
    call    RedrawNow
    mov     rcx, rbx
    call    UpdateWindow
    jmp     @@ret0

@@on_hscroll:
    mov     DWORD PTR [rsp + 30h + SCROLLINFO.cbSize], SIZEOF SCROLLINFO
    mov     DWORD PTR [rsp + 30h + SCROLLINFO.fMask], SIF_ALL
    mov     rcx, rbx
    mov     edx, SB_HORZ
    lea     r8, [rsp + 30h]
    call    GetScrollInfo

    mov     eax, g_Ed.scrollX
    movzx   ecx, di
    cmp     ecx, SB_LINELEFT
    je      @@hs_l
    cmp     ecx, SB_LINERIGHT
    je      @@hs_r
    cmp     ecx, SB_PAGELEFT
    je      @@hs_pl
    cmp     ecx, SB_PAGERIGHT
    je      @@hs_pr
    cmp     ecx, SB_THUMBTRACK
    je      @@hs_trk
    cmp     ecx, SB_THUMBPOSITION
    je      @@hs_trk
    jmp     @@ret0
@@hs_l:
    sub     eax, 4
    jmp     @@hs_app
@@hs_r:
    add     eax, 4
    jmp     @@hs_app
@@hs_pl:
    sub     eax, DWORD PTR [rsp + 30h + SCROLLINFO.nPage]
    jmp     @@hs_app
@@hs_pr:
    add     eax, DWORD PTR [rsp + 30h + SCROLLINFO.nPage]
    jmp     @@hs_app
@@hs_trk:
    mov     eax, DWORD PTR [rsp + 30h + SCROLLINFO.nTrackPos]
@@hs_app:
    test    eax, eax
    jns     @@hs_set
    xor     eax, eax
@@hs_set:
    mov     g_Ed.scrollX, eax
    call    UpdateScrollBars
    call    RedrawNow
    mov     rcx, rbx
    call    UpdateWindow
    jmp     @@ret0

@@on_wheel:
    mov     rax, rdi
    sar     eax, 16                         ; signed wheel delta (+120 / -120)
    mov     esi, eax
    mov     ecx, VK_CONTROL
    call    GetKeyState
    test    ax, 8000h
    jnz     @@wheel_zoom
    mov     ecx, VK_SHIFT
    call    GetKeyState
    test    ax, 8000h
    jnz     @@wheel_horz

    cmp     g_Ed.mdPreviewMode, 0
    je      @@wh_main
    cmp     g_Ed.langId, LANG_MARKDOWN
    jne     @@wh_main
    mov     rax, QWORD PTR [rsp + 2A0h]
    movsx   ecx, ax
    sar     eax, 16
    movsx   edx, ax
    mov     DWORD PTR [rsp + 30h], ecx
    mov     DWORD PTR [rsp + 34h], edx
    mov     rcx, rbx
    lea     rdx, [rsp + 30h]
    call    ScreenToClient
    mov     ecx, DWORD PTR [rsp + 30h]
    mov     edx, DWORD PTR [rsp + 34h]
    mov     r8d, esi
    call    MD_PreviewWheel
    test    eax, eax
    jz      @@wh_main
    call    RedrawNow
    jmp     @@ret0

@@wh_main:
    mov     eax, g_Ed.scrollY
    test    esi, esi
    js      @@w_dn
    sub     eax, 4
    jns     @@w_set
    xor     eax, eax
    jmp     @@w_set
@@w_dn:
    add     eax, 4
@@w_set:
    mov     g_Ed.scrollY, eax
    call    UpdateScrollBars
    call    RedrawNow
    jmp     @@ret0

@@wheel_horz:
    mov     eax, g_Ed.scrollX
    test    esi, esi
    js      @@wh_r
    sub     eax, 8
    jns     @@wh_set
    xor     eax, eax
    jmp     @@wh_set
@@wh_r:
    add     eax, 8
@@wh_set:
    mov     g_Ed.scrollX, eax
    call    UpdateScrollBars
    call    RedrawNow
    jmp     @@ret0

@@wheel_zoom:
    mov     ecx, -2
    test    esi, esi
    jns     @@wz_go
    mov     ecx, 2
@@wz_go:
    call    Cmd_ZoomFont
    jmp     @@ret0

@@on_setcursor:
    mov     rax, QWORD PTR [rsp + 2A0h]
    cmp     ax, 1
    jne     @@sc_def
    lea     rcx, [rsp + 30h]
    call    GetCursorPos
    mov     rcx, rbx
    lea     rdx, [rsp + 30h]
    call    ScreenToClient
    mov     ecx, DWORD PTR [rsp + 30h]      ; x
    mov     edx, DWORD PTR [rsp + 34h]      ; y
    mov     eax, g_Ed.clientH
    sub     eax, STATUSBAR_HEIGHT
    cmp     edx, eax
    jl      @@sc_client
    cmp     ecx, g_Ed.mdLangBtnLeft
    jl      @@sc_sb_md
    cmp     ecx, g_Ed.mdLangBtnRight
    jle     @@sc_hand
@@sc_sb_md:
    cmp     g_Ed.langId, LANG_MARKDOWN
    jne     @@sc_arrow
    cmp     ecx, g_Ed.mdPrevBtnLeft
    jl      @@sc_arrow
    cmp     ecx, g_Ed.mdPrevBtnRight
    jle     @@sc_hand
    jmp     @@sc_arrow
@@sc_client:
    cmp     g_Ed.mdPreviewMode, 0
    je      @@sc_ed
    cmp     g_Ed.langId, LANG_MARKDOWN
    jne     @@sc_ed
    call    MD_GetCursorType                ; 0=IBEAM, 1=HAND, 2=ARROW, 3=SIZEWE
    cmp     eax, 1
    je      @@sc_hand
    cmp     eax, 2
    je      @@sc_arrow
    cmp     eax, 3
    je      @@sc_sizewe
    jmp     @@sc_ibeam
@@sc_ed:
    cmp     ecx, GUTTER_WIDTH
    jl      @@sc_arrow
@@sc_ibeam:
    xor     ecx, ecx
    mov     edx, IDC_IBEAM
    call    LoadCursorW
    mov     rcx, rax
    call    SetCursor
    mov     eax, 1
    jmp     @@done
@@sc_hand:
    xor     ecx, ecx
    mov     edx, IDC_HAND
    call    LoadCursorW
    mov     rcx, rax
    call    SetCursor
    mov     eax, 1
    jmp     @@done
@@sc_sizewe:
    xor     ecx, ecx
    mov     edx, IDC_SIZEWE
    call    LoadCursorW
    mov     rcx, rax
    call    SetCursor
    mov     eax, 1
    jmp     @@done
@@sc_arrow:
    xor     ecx, ecx
    mov     edx, IDC_ARROW
    call    LoadCursorW
    mov     rcx, rax
    call    SetCursor
    mov     eax, 1
    jmp     @@done
@@sc_def:
    mov     rcx, rbx
    mov     edx, esi
    mov     r8, rdi
    mov     r9, QWORD PTR [rsp + 2A0h]
    call    DefWindowProcW
    jmp     @@done

@@on_lbtn_down:
    mov     rcx, rbx
    call    SetFocus
    mov     rax, QWORD PTR [rsp + 2A0h]
    movsx   ecx, ax                         ; clickX
    mov     edx, eax
    sar     edx, 16                         ; clickY
    mov     r8d, g_Ed.clientH
    sub     r8d, STATUSBAR_HEIGHT
    cmp     edx, r8d
    jl      @@lbtn_not_sb
    cmp     ecx, g_Ed.mdLangBtnLeft
    jl      @@lbtn_chk_mdp
    cmp     ecx, g_Ed.mdLangBtnRight
    jg      @@lbtn_chk_mdp
    mov     eax, g_Ed.mdLangBtnLeft
    mov     DWORD PTR [rsp + 30h], eax
    mov     DWORD PTR [rsp + 34h], r8d
    mov     rcx, rbx
    lea     rdx, [rsp + 30h]
    call    ClientToScreen
    mov     ecx, DWORD PTR [rsp + 30h]
    mov     edx, DWORD PTR [rsp + 34h]
    call    ShowLangPopupMenu
    jmp     @@ret0
@@lbtn_chk_mdp:
    cmp     g_Ed.langId, LANG_MARKDOWN
    jne     @@ret0
    cmp     ecx, g_Ed.mdPrevBtnLeft
    jl      @@ret0
    cmp     ecx, g_Ed.mdPrevBtnRight
    jg      @@ret0
    xor     g_Ed.mdPreviewMode, 1
    call    UpdateScrollBars
    call    UpdateMenuChecks
    call    RedrawNow
    jmp     @@ret0
@@lbtn_not_sb:
    cmp     g_Ed.mdPreviewMode, 0
    je      @@lbtn_ed_go
    cmp     g_Ed.langId, LANG_MARKDOWN
    jne     @@lbtn_ed_go
    call    MD_PreviewLBtnDown
    test    eax, eax
    jz      @@ret0
    cmp     eax, 2
    jne     @@mdp_lb_r
    call    UpdateScrollBars
@@mdp_lb_r:
    call    RedrawNow
    jmp     @@ret0
@@lbtn_ed_go:
    mov     rax, QWORD PTR [rsp + 2A0h]
    movsx   ecx, ax
    cmp     ecx, GUTTER_WIDTH + 4
    jg      @@normal_click
    cmp     g_Ed.enableFolding, 0
    je      @@normal_click
    sar     eax, 16
    movsx   edx, ax
    test    edx, edx
    js      @@ret0
    mov     eax, edx
    xor     edx, edx
    div     g_Ed.lineH
    mov     r8d, eax                        ; target visRow

    cmp     g_Ed.wordWrap, 0
    je      @@g_nowrap
    mov     eax, g_Ed.scrollY
    add     eax, r8d
    cmp     eax, g_Ed.totalVisRows
    jge     @@ret0
    mov     r9, g_Ed.pVisRows
    test    r9, r9
    jz      @@ret0
    imul    eax, SIZEOF VIS_ROW
    mov     ecx, DWORD PTR [r9 + rax + VIS_ROW.logicalLine]
    jmp     @@g_do_tog

@@g_nowrap:
    mov     ecx, g_Ed.scrollY               ; logical line
    mov     r9, g_Ed.pFoldState
@@g_walk:
    cmp     ecx, g_Ed.totalLines
    jge     @@ret0
    test    r9, r9
    jz      @@g_vis_step
    cmp     BYTE PTR [r9 + rcx], 2
    jne     @@g_vis_step
    inc     ecx
    jmp     @@g_walk
@@g_vis_step:
    test    r8d, r8d
    jz      @@g_do_tog
    dec     r8d
    inc     ecx
    jmp     @@g_walk
@@g_do_tog:
    call    Fold_ToggleAtLine
    jmp     @@ret0
@@normal_click:
    mov     rcx, rbx
    call    SetCapture
    mov     g_Ed.isDragging, 1
    mov     g_Ed.caretVisible, 1

    mov     rax, QWORD PTR [rsp + 2A0h]
    movsx   ecx, ax
    sar     eax, 16
    movsx   edx, ax
    call    Doc_HitTestXY
    mov     g_Ed.caretPos, eax
    mov     g_Ed.selAnchor, eax
    call    UpdateCursorLineCol
    call    RedrawNow
    jmp     @@ret0

@@on_mousemove:
    cmp     g_Ed.mdPreviewMode, 0
    je      @@mm_ed
    cmp     g_Ed.langId, LANG_MARKDOWN
    jne     @@mm_ed
    mov     rax, QWORD PTR [rsp + 2A0h]
    movsx   ecx, ax
    sar     eax, 16
    movsx   edx, ax
    call    MD_PreviewMouseMove
    test    eax, eax
    jz      @@ret0
    cmp     eax, 2
    jne     @@mm_md_rd
    call    UpdateScrollBars
@@mm_md_rd:
    call    RedrawNow
    jmp     @@ret0
@@mm_ed:
    cmp     g_Ed.isDragging, 0
    je      @@ret0
    mov     rax, QWORD PTR [rsp + 2A0h]
    movsx   ecx, ax
    sar     eax, 16
    movsx   edx, ax
    call    Doc_HitTestXY
    cmp     eax, g_Ed.caretPos
    je      @@ret0
    mov     g_Ed.caretPos, eax
    call    UpdateCursorLineCol
    call    RedrawNow
    jmp     @@ret0

@@on_lbtn_up:
    call    MD_PreviewLBtnUp
    cmp     g_Ed.isDragging, 0
    je      @@ret0
    mov     g_Ed.isDragging, 0
    call    ReleaseCapture
    jmp     @@ret0

@@on_dblclk:
    mov     rax, QWORD PTR [rsp + 2A0h]
    movsx   ecx, ax
    sar     eax, 16
    movsx   edx, ax
    call    Doc_HitTestXY
    mov     ecx, eax
    call    SelectWordAtPos
    jmp     @@ret0

@@on_rbtn_up:
    mov     rcx, rbx
    call    SetFocus
    mov     rax, QWORD PTR [rsp + 2A0h]
    movsx   ecx, ax
    sar     eax, 16
    movsx   edx, ax
    call    ShowContextMenu
    jmp     @@ret0

@@on_keydown:
    mov     ecx, edi
    call    HandleKeyDown
    jmp     @@ret0

@@on_ime_start:
    call    UpdateImePosition
    mov     rcx, rbx
    mov     edx, esi
    mov     r8, rdi
    mov     r9, QWORD PTR [rsp + 2A0h]
    call    DefWindowProcW
    jmp     @@done

@@on_char:
    mov     ecx, edi
    call    SmartEdit_OnChar
    test    eax, eax
    jnz     @@ret0
    mov     eax, edi
    cmp     eax, VK_BACK
    je      @@ch_bs
    cmp     eax, VK_RETURN
    je      @@ch_cr
    cmp     eax, VK_TAB
    je      @@ch_tab
    cmp     eax, 20h
    jb      @@ret0

    mov     WORD PTR [rsp + 30h], ax
    mov     WORD PTR [rsp + 32h], 0
    mov     ecx, g_Ed.caretPos
    mov     edx, g_Ed.selAnchor
    lea     r8, [rsp + 30h]
    mov     r9d, 1
    call    Doc_ReplaceRange
    jmp     @@ret0

@@ch_bs:
    mov     ecx, g_Ed.caretPos
    mov     edx, g_Ed.selAnchor
    cmp     ecx, edx
    jne     @@bs_del
    test    ecx, ecx
    jz      @@ret0
    dec     ecx
@@bs_del:
    lea     r8, szNewline1 + 2
    xor     r9d, r9d
    call    Doc_ReplaceRange
    jmp     @@ret0

@@ch_cr:
    mov     ecx, g_Ed.caretPos
    mov     edx, g_Ed.selAnchor
    lea     r8, szNewline1
    mov     r9d, 1
    call    Doc_ReplaceRange
    jmp     @@ret0

@@ch_tab:
    mov     ecx, g_Ed.caretPos
    mov     edx, g_Ed.selAnchor
    lea     r8, szSpaces4
    mov     r9d, g_Ed.tabWidth
    cmp     r9d, 2
    je      @@tab_go
    mov     r9d, 4
@@tab_go:
    call    Doc_ReplaceRange
    jmp     @@ret0

@@on_focus:
    mov     g_Ed.hasFocus, 1
    mov     g_Ed.caretVisible, 1
    mov     rcx, rbx
    mov     edx, TIMER_CARET
    mov     r8d, 530
    xor     r9d, r9d
    call    SetTimer
    call    RedrawNow
    jmp     @@ret0

@@on_blur:
    mov     g_Ed.hasFocus, 0
    mov     g_Ed.caretVisible, 0
    mov     rcx, rbx
    mov     edx, TIMER_CARET
    call    KillTimer
    call    RedrawNow
    jmp     @@ret0

@@on_timer:
    cmp     rdi, TIMER_CARET
    jne     @@ret0
    xor     g_Ed.caretVisible, 1
    call    RedrawNow
    jmp     @@ret0

@@on_drop:
    mov     rcx, rdi
    xor     edx, edx
    lea     r8, [rsp + 80h]
    mov     r9d, MAX_PATH_CHARS
    call    DragQueryFileW
    mov     rcx, rdi
    call    DragFinish
    cmp     WORD PTR [rsp + 80h], 0
    je      @@ret0
    call    ConfirmSaveIfDirty
    test    eax, eax
    jz      @@ret0
    lea     rcx, [rsp + 80h]
    mov     edx, -1
    call    File_LoadWithEncoding
    jmp     @@ret0

@@on_command:
    movzx   eax, di
    cmp     eax, IDM_FILE_NEW
    je      @@cmd_new
    cmp     eax, IDM_FILE_OPEN
    je      @@cmd_open
    cmp     eax, IDM_FILE_SAVE
    je      @@cmd_save
    cmp     eax, IDM_FILE_SAVEAS
    je      @@cmd_saveas
    cmp     eax, IDM_FILE_EXIT
    je      @@cmd_exit
    cmp     eax, IDM_EDIT_FIND
    je      @@cmd_find
    cmp     eax, IDM_EDIT_REPLACE
    je      @@cmd_replace
    cmp     eax, IDM_EDIT_GOTO
    je      @@cmd_goto
    cmp     eax, IDM_EDIT_FORMAT
    je      @@cmd_fmt
    cmp     eax, IDM_EDIT_MINIFY_JSON
    je      @@cmd_min
    cmp     eax, IDM_EDIT_WRAP
    je      @@cmd_wrap
    cmp     eax, IDM_EDIT_UNDO
    je      @@cmd_undo
    cmp     eax, IDM_EDIT_REDO
    je      @@cmd_redo
    cmp     eax, IDM_EDIT_CUT
    je      @@cmd_cut
    cmp     eax, IDM_EDIT_COPY
    je      @@cmd_copy
    cmp     eax, IDM_EDIT_PASTE
    je      @@cmd_paste
    cmp     eax, IDM_EDIT_SELALL
    je      @@cmd_selall
    cmp     eax, IDM_VIEW_FONT
    je      @@cmd_vfont
    cmp     eax, IDM_VIEW_ZOOM_IN
    je      @@cmd_zin
    cmp     eax, IDM_VIEW_ZOOM_OUT
    je      @@cmd_zout
    cmp     eax, IDM_VIEW_ZOOM_RESET
    je      @@cmd_zrst
    cmp     eax, IDM_VIEW_SETTINGS
    je      @@cmd_settings

    cmp     eax, IDM_ENC_REOPEN_UTF8
    jb      @@chk_es
    cmp     eax, IDM_ENC_REOPEN_UTF16
    ja      @@chk_es
    sub     eax, IDM_ENC_REOPEN_UTF8
    cmp     WORD PTR g_Ed.szFilePath, 0
    je      @@ret0
    lea     rcx, g_Ed.szFilePath
    mov     edx, eax
    call    File_LoadWithEncoding
    jmp     @@ret0

@@chk_es:
    cmp     eax, IDM_ENC_SAVE_UTF8
    jb      @@chk_lc
    cmp     eax, IDM_ENC_SAVE_UTF16
    ja      @@chk_lc
    sub     eax, IDM_ENC_SAVE_UTF8
    cmp     WORD PTR g_Ed.szFilePath, 0
    je      @@save_eas
    lea     rcx, g_Ed.szFilePath
    mov     edx, eax
    call    File_SaveWithEncoding
    jmp     @@ret0
@@save_eas:
    mov     ecx, eax
    call    File_PromptSaveAs
    jmp     @@ret0

@@chk_lc:
    cmp     eax, IDM_HELP_USAGE
    je      @@cmd_usage
    cmp     eax, IDM_HELP_ABOUT
    je      @@cmd_about
    cmp     eax, IDM_UILANG_ZH
    jb      @@chk_lc_md
    cmp     eax, IDM_UILANG_ES
    jbe     @@cmd_uilang_set
@@chk_lc_md:
    cmp     eax, IDM_VIEW_MD_PREVIEW
    je      @@cmd_md_prev
    cmp     eax, IDM_LANG_AUTO
    je      @@cmd_lauto
    cmp     eax, IDM_LANG_PLAIN
    jb      @@ret0
    cmp     eax, IDM_LANG_MARKDOWN
    ja      @@ret0
    sub     eax, IDM_LANG_PLAIN
    mov     g_Ed.langId, eax
    cmp     eax, LANG_MARKDOWN
    je      @@lc_upd
    mov     g_Ed.mdPreviewMode, 0
    call    MD_ResetState
@@lc_upd:
    call    UpdateMenuChecks
    call    RedrawNow
    jmp     @@ret0

@@cmd_md_prev:
    cmp     g_Ed.langId, LANG_MARKDOWN
    je      @@cmd_mp_tog
    mov     g_Ed.langId, LANG_MARKDOWN
    mov     g_Ed.mdPreviewMode, 1
    jmp     @@cmd_mp_upd
@@cmd_mp_tog:
    xor     g_Ed.mdPreviewMode, 1
@@cmd_mp_upd:
    call    UpdateScrollBars
    call    UpdateMenuChecks
    call    RedrawNow
    jmp     @@ret0

@@cmd_uilang_set:
    sub     eax, IDM_UILANG_ZH
    mov     g_Ed.uiLang, eax
    call    Settings_Save
    mov     rcx, g_Ed.hMenuMain
    test    rcx, rcx
    jz      @@ul_new_m
    call    DestroyMenu
@@ul_new_m:
    call    BuildMainMenu
    mov     g_Ed.hMenuMain, rax
    mov     rcx, g_Ed.hWndMain
    mov     rdx, rax
    call    SetMenu
    mov     rcx, g_Ed.hWndMain
    call    DrawMenuBar
    call    UpdateMenuChecks
    call    UpdateWindowTitle
    call    RedrawNow
    jmp     @@ret0

@@cmd_usage:
    mov     ecx, STR_USAGE_BODY
    call    UI_GetStr
    mov     QWORD PTR [rsp + 30h], rax
    mov     ecx, STR_USAGE_TITLE
    call    UI_GetStr
    mov     r8, rax
    mov     rdx, QWORD PTR [rsp + 30h]
    mov     rcx, g_Ed.hWndMain
    mov     r9d, MB_OK OR MB_ICONINFORMATION
    call    MessageBoxW
    jmp     @@ret0

@@cmd_about:
    mov     ecx, STR_ABOUT_BODY
    call    UI_GetStr
    mov     QWORD PTR [rsp + 30h], rax
    mov     ecx, STR_ABOUT_TITLE
    call    UI_GetStr
    mov     r8, rax
    mov     rdx, QWORD PTR [rsp + 30h]
    mov     rcx, g_Ed.hWndMain
    mov     r9d, MB_OK OR MB_ICONINFORMATION
    call    MessageBoxW
    jmp     @@ret0

@@cmd_lauto:
    lea     rcx, g_Ed.szFilePath
    call    Syntax_DetectLangFromPath
    mov     g_Ed.langId, eax
    call    UpdateMenuChecks
    call    RedrawNow
    jmp     @@ret0

@@cmd_new:
    call    ConfirmSaveIfDirty
    test    eax, eax
    jz      @@ret0
    mov     WORD PTR g_Ed.szFilePath, 0
    mov     g_Ed.langId, LANG_PLAIN
    mov     g_Ed.mdPreviewMode, 0
    mov     g_Ed.encodingId, ENC_UTF8
    lea     rcx, szNewline1 + 2
    xor     edx, edx
    call    Doc_SetTextW
    call    UpdateWindowTitle
    call    UpdateMenuChecks
    jmp     @@ret0

@@cmd_open:
    call    ConfirmSaveIfDirty
    test    eax, eax
    jz      @@ret0
    call    File_PromptOpen
    jmp     @@ret0

@@cmd_save:
    cmp     WORD PTR g_Ed.szFilePath, 0
    je      @@cmd_saveas
    lea     rcx, g_Ed.szFilePath
    mov     edx, g_Ed.encodingId
    call    File_SaveWithEncoding
    jmp     @@ret0

@@cmd_saveas:
    mov     ecx, g_Ed.encodingId
    call    File_PromptSaveAs
    jmp     @@ret0

@@on_close:
@@cmd_exit:
    call    ConfirmSaveIfDirty
    test    eax, eax
    jz      @@ret0
    mov     rcx, rbx
    call    IsIconic
    test    eax, eax
    jnz     @@cls_destroy
    mov     rcx, rbx
    lea     rdx, [rsp + 30h]
    call    GetWindowRect
    test    eax, eax
    jz      @@cls_destroy
    mov     eax, DWORD PTR [rsp + 38h]      ; right
    sub     eax, DWORD PTR [rsp + 30h]      ; width
    mov     edx, DWORD PTR [rsp + 3Ch]      ; bottom
    sub     edx, DWORD PTR [rsp + 34h]      ; height
    cmp     eax, 640
    jl      @@cls_def_sz
    cmp     edx, 460
    jl      @@cls_def_sz
    mov     g_Ed.winW, eax
    mov     g_Ed.winH, edx
    jmp     @@cls_save
@@cls_def_sz:
    mov     g_Ed.winW, 1180
    mov     g_Ed.winH, 760
@@cls_save:
    call    Settings_Save
@@cls_destroy:
    mov     rcx, rbx
    call    DestroyWindow
    jmp     @@ret0

@@cmd_find:
    mov     ecx, 1
    call    FindBar_Show
    jmp     @@ret0

@@cmd_replace:
    mov     ecx, 2
    call    FindBar_Show
    jmp     @@ret0

@@cmd_goto:
    mov     rcx, g_Ed.hInstance
    mov     edx, IDD_GOTOLINE
    mov     r8, rbx
    lea     r9, GotoLineDlgProc
    mov     QWORD PTR [rsp + 20h], 0
    call    DialogBoxParamW
    jmp     @@ret0

@@cmd_fmt:
    xor     ecx, ecx
    call    Cmd_FormatDocument
    jmp     @@ret0

@@cmd_min:
    mov     ecx, 1
    call    Cmd_FormatDocument
    jmp     @@ret0

@@cmd_undo:
    call    Cmd_Undo
    jmp     @@ret0
@@cmd_redo:
    call    Cmd_Redo
    jmp     @@ret0
@@cmd_cut:
    call    Clip_CopySelection
    mov     ecx, g_Ed.caretPos
    mov     edx, g_Ed.selAnchor
    cmp     ecx, edx
    je      @@ret0
    lea     r8, szNewline1 + 2
    xor     r9d, r9d
    call    Doc_ReplaceRange
    jmp     @@ret0
@@cmd_copy:
    call    Clip_CopySelection
    jmp     @@ret0
@@cmd_paste:
    call    Clip_Paste
    jmp     @@ret0
@@cmd_selall:
    mov     g_Ed.selAnchor, 0
    mov     eax, g_Ed.docLen
    mov     g_Ed.caretPos, eax
    call    UpdateCursorLineCol
    call    RedrawNow
    jmp     @@ret0

@@cmd_wrap:
    xor     g_Ed.wordWrap, 1
    mov     g_Ed.scrollX, 0
    call    Settings_Save
    call    UpdateMenuChecks
    call    UpdateScrollBars
    call    RedrawNow
    jmp     @@ret0

@@cmd_vfont:
    call    Cmd_ChooseFont
    jmp     @@ret0
@@cmd_zin:
    mov     ecx, -2
    call    Cmd_ZoomFont
    jmp     @@ret0
@@cmd_zout:
    mov     ecx, 2
    call    Cmd_ZoomFont
    jmp     @@ret0
@@cmd_zrst:
    xor     ecx, ecx
    call    Cmd_ZoomFont
    jmp     @@ret0

@@cmd_settings:
    mov     rcx, g_Ed.hInstance
    mov     edx, IDD_SETTINGS
    mov     r8, rbx
    lea     r9, SettingsDlgProc
    mov     QWORD PTR [rsp + 20h], 0
    call    DialogBoxParamW
    jmp     @@ret0

@@on_destroy:
    xor     ecx, ecx
    call    MD_CleanupFonts
    call    PostQuitMessage
@@ret0:
    xor     eax, eax
@@done:
    add     rsp, 2B0h
    pop     rdi
    pop     rsi
    pop     rbx
    ret
MainWndProc ENDP

; =============================================================================
; WinMainCRTStartup
; =============================================================================
WinMainCRTStartup PROC FRAME
    sub     rsp, 168h                       ; 8 + 168h = 170h (aligned)
    .allocstack 168h
    .endprolog

    lea     rcx, g_Ed
    mov     edx, SIZEOF EDITOR_STATE
    call    Mem_Zero
    call    Doc_Init

    xor     ecx, ecx
    call    GetModuleHandleW
    mov     g_Ed.hInstance, rax

    mov     g_Ed.tabWidth, 4
    mov     g_Ed.enableFolding, 0
    mov     g_Ed.themeId, 0
    mov     g_Ed.winW, 1180
    mov     g_Ed.winH, 760
    mov     g_Ed.assocMask, 3Fh

    mov     g_Ed.curLogFont.lfHeight, -15
    mov     g_Ed.curLogFont.lfWeight, FW_NORMAL
    mov     g_Ed.curLogFont.lfCharSet, DEFAULT_CHARSET
    mov     g_Ed.curLogFont.lfQuality, CLEARTYPE_QUALITY
    lea     rcx, g_Ed.curLogFont.lfFaceName
    lea     rdx, szFontCode
    call    lstrcpyW
    call    Settings_Load
    call    ApplyTheme
    call    ApplyCodeFont

    mov     ecx, -12
    xor     edx, edx
    xor     r8d, r8d
    xor     r9d, r9d
    mov     DWORD PTR [rsp + 20h], FW_NORMAL
    mov     DWORD PTR [rsp + 28h], 0
    mov     DWORD PTR [rsp + 30h], 0
    mov     DWORD PTR [rsp + 38h], 0
    mov     DWORD PTR [rsp + 40h], DEFAULT_CHARSET
    mov     DWORD PTR [rsp + 48h], 0
    mov     DWORD PTR [rsp + 50h], 0
    mov     DWORD PTR [rsp + 58h], CLEARTYPE_QUALITY
    mov     DWORD PTR [rsp + 60h], 0
    lea     rax, szFontUI
    mov     QWORD PTR [rsp + 68h], rax
    call    CreateFontW
    mov     g_Ed.hFontUI, rax


    lea     rcx, [rsp + 80h]
    mov     edx, SIZEOF WNDCLASSEXW
    call    Mem_Zero
    mov     DWORD PTR [rsp + 80h + WNDCLASSEXW.cbSize], SIZEOF WNDCLASSEXW
    mov     DWORD PTR [rsp + 80h + WNDCLASSEXW.style], CS_HREDRAW OR CS_VREDRAW OR CS_DBLCLKS
    lea     rax, MainWndProc
    mov     QWORD PTR [rsp + 80h + WNDCLASSEXW.lpfnWndProc], rax
    mov     rax, g_Ed.hInstance
    mov     QWORD PTR [rsp + 80h + WNDCLASSEXW.hInstance], rax
    lea     rax, szAppClass
    mov     QWORD PTR [rsp + 80h + WNDCLASSEXW.lpszClassName], rax

    xor     ecx, ecx
    mov     edx, IDC_IBEAM
    call    LoadCursorW
    mov     QWORD PTR [rsp + 80h + WNDCLASSEXW.hCursor], rax

    mov     rcx, g_Ed.hInstance
    mov     edx, IDI_APPICON
    mov     r8d, IMAGE_ICON
    mov     r9d, 32
    mov     DWORD PTR [rsp + 20h], 32
    mov     DWORD PTR [rsp + 28h], 0
    call    LoadImageW
    mov     QWORD PTR [rsp + 80h + WNDCLASSEXW.hIcon], rax

    mov     rcx, g_Ed.hInstance
    mov     edx, IDI_APPICON
    mov     r8d, IMAGE_ICON
    mov     r9d, 16
    mov     DWORD PTR [rsp + 20h], 16
    mov     DWORD PTR [rsp + 28h], 0
    call    LoadImageW
    mov     QWORD PTR [rsp + 80h + WNDCLASSEXW.hIconSm], rax

    lea     rcx, [rsp + 80h]
    call    RegisterClassExW

    mov     ecx, SM_CXSCREEN
    call    GetSystemMetrics
    sub     eax, g_Ed.winW
    sar     eax, 1
    jns     @@x_ok
    xor     eax, eax
@@x_ok:
    mov     DWORD PTR [rsp + 70h], eax

    mov     ecx, SM_CYSCREEN
    call    GetSystemMetrics
    sub     eax, g_Ed.winH
    sar     eax, 1
    jns     @@y_ok
    xor     eax, eax
@@y_ok:
    mov     DWORD PTR [rsp + 74h], eax

    call    BuildMainMenu
    mov     g_Ed.hMenuMain, rax

    xor     ecx, ecx
    lea     rdx, szAppClass
    mov     r10, rcx
    mov     r11, rdx
    mov     ecx, STR_APP_TITLE
    call    UI_GetStr
    mov     r8, rax
    mov     rcx, r10
    mov     rdx, r11
    mov     r9d, WS_OVERLAPPEDWINDOW OR WS_VSCROLL OR WS_HSCROLL OR WS_CLIPCHILDREN
    mov     eax, DWORD PTR [rsp + 70h]
    mov     DWORD PTR [rsp + 20h], eax
    mov     eax, DWORD PTR [rsp + 74h]
    mov     DWORD PTR [rsp + 28h], eax
    mov     eax, g_Ed.winW
    mov     DWORD PTR [rsp + 30h], eax
    mov     eax, g_Ed.winH
    mov     DWORD PTR [rsp + 38h], eax
    mov     QWORD PTR [rsp + 40h], 0
    mov     rax, g_Ed.hMenuMain
    mov     QWORD PTR [rsp + 48h], rax
    mov     rax, g_Ed.hInstance
    mov     QWORD PTR [rsp + 50h], rax
    mov     QWORD PTR [rsp + 58h], 0
    call    CreateWindowExW
    mov     g_Ed.hWndMain, rax

    mov     rcx, rax
    mov     edx, 1
    call    DragAcceptFiles

    call    GetCommandLineW
    mov     rcx, rax
    lea     rdx, [rsp + 78h]
    call    CommandLineToArgvW
    test    rax, rax
    jz      @@do_show
    mov     QWORD PTR [rsp + 70h], rax
    cmp     DWORD PTR [rsp + 78h], 2
    jl      @@free_argv
    mov     rcx, QWORD PTR [rax + 8]
    mov     edx, -1
    call    File_LoadWithEncoding
@@free_argv:
    mov     rcx, QWORD PTR [rsp + 70h]
    call    LocalFree

@@do_show:
    call    UpdateWindowTitle
    call    UpdateMenuChecks

    mov     rcx, g_Ed.hWndMain
    mov     edx, SW_SHOW
    call    ShowWindow
    mov     rcx, g_Ed.hWndMain
    call    UpdateWindow

@@msg_loop:
    lea     rcx, [rsp + 0E0h]               ; MSG (48 bytes: E0h..10Fh)
    xor     edx, edx
    xor     r8d, r8d
    xor     r9d, r9d
    call    GetMessageW
    test    eax, eax
    jle     @@exit_app

    cmp     g_Ed.findBarVisible, 0
    je      @@chk_hk
    cmp     DWORD PTR [rsp + 0E0h + MSG.message], WM_KEYDOWN
    jne     @@chk_hk
    mov     rax, QWORD PTR [rsp + 0E0h + MSG.wParam]
    cmp     eax, VK_ESCAPE
    jne     @@chk_fb_enter
    xor     ecx, ecx
    call    FindBar_Show
    jmp     @@msg_loop
@@chk_fb_enter:
    cmp     eax, VK_RETURN
    jne     @@chk_hk
    mov     rax, QWORD PTR [rsp + 0E0h + MSG.hwnd]
    cmp     rax, g_Ed.hEdtFind
    je      @@fb_enter_go
    cmp     rax, g_Ed.hEdtReplace
    jne     @@chk_hk
@@fb_enter_go:
    call    SyncFindDlgFields
    mov     ecx, 1
    call    Find_DoNext
    jmp     @@msg_loop

@@chk_hk:
    cmp     DWORD PTR [rsp + 0E0h + MSG.message], WM_KEYDOWN
    jne     @@disp

    mov     rax, QWORD PTR [rsp + 0E0h + MSG.wParam]
    mov     DWORD PTR [rsp + 78h], eax

    cmp     eax, VK_F3
    jne     @@chk_alt
    mov     ecx, 1
    call    Find_DoNext
    jmp     @@msg_loop

@@chk_alt:
    mov     ecx, VK_MENU
    call    GetKeyState
    test    ax, 8000h
    jz      @@chk_ctrl
    mov     ecx, VK_SHIFT
    call    GetKeyState
    test    ax, 8000h
    jz      @@disp
    cmp     DWORD PTR [rsp + 78h], VK_F
    jne     @@disp
    mov     rcx, g_Ed.hWndMain
    mov     edx, WM_COMMAND
    mov     r8d, IDM_EDIT_FORMAT
    xor     r9d, r9d
    call    SendMessageW
    jmp     @@msg_loop

@@chk_ctrl:
    mov     ecx, VK_CONTROL
    call    GetKeyState
    test    ax, 8000h
    jz      @@disp

    mov     eax, DWORD PTR [rsp + 78h]
    cmp     eax, VK_N
    je      @@hk_n
    cmp     eax, VK_O
    je      @@hk_o
    cmp     eax, VK_S
    je      @@hk_s
    cmp     eax, VK_F
    je      @@hk_f
    cmp     eax, VK_H
    je      @@hk_h
    cmp     eax, VK_G
    je      @@hk_g
    cmp     eax, VK_0
    je      @@hk_z0
    cmp     eax, VK_OEM_PLUS
    je      @@hk_zp
    cmp     eax, VK_OEM_MINUS
    je      @@hk_zm
    jmp     @@disp
@@hk_z0:
    mov     r8d, IDM_VIEW_ZOOM_RESET
    jmp     @@fire
@@hk_zp:
    mov     r8d, IDM_VIEW_ZOOM_IN
    jmp     @@fire
@@hk_zm:
    mov     r8d, IDM_VIEW_ZOOM_OUT
    jmp     @@fire

@@hk_n:
    mov     r8d, IDM_FILE_NEW
    jmp     @@fire
@@hk_o:
    mov     r8d, IDM_FILE_OPEN
    jmp     @@fire
@@hk_s:
    mov     ecx, VK_SHIFT
    call    GetKeyState
    mov     r8d, IDM_FILE_SAVE
    test    ax, 8000h
    jz      @@fire
    mov     r8d, IDM_FILE_SAVEAS
    jmp     @@fire
@@hk_f:
    mov     r8d, IDM_EDIT_FIND
    jmp     @@fire
@@hk_h:
    mov     r8d, IDM_EDIT_REPLACE
    jmp     @@fire
@@hk_g:
    mov     r8d, IDM_EDIT_GOTO
@@fire:
    mov     rcx, g_Ed.hWndMain
    mov     edx, WM_COMMAND
    xor     r9d, r9d
    call    SendMessageW
    jmp     @@msg_loop

@@disp:
    lea     rcx, [rsp + 0E0h]
    call    TranslateMessage
    lea     rcx, [rsp + 0E0h]
    call    DispatchMessageW
    jmp     @@msg_loop

@@exit_app:
    xor     ecx, ecx
    call    ExitProcess
WinMainCRTStartup ENDP

END
