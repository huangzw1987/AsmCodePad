; =============================================================================
; =============================================================================

OPTION CASEMAP:NONE

INCLUDE win64_defs.inc
INCLUDE editor_state.inc

.CODE

; =============================================================================
; Helper: EmitIndent (RDI = pOutW, ECX = indentLevel, EDX = spacesPerLevel) -> RDI updated
; =============================================================================
EmitIndent PROC FRAME
    .endprolog
    test    ecx, ecx
    jle     @ei_done
    cmp     ecx, 32
    jle     @ei_cnt
    mov     ecx, 32
@ei_cnt:
    imul    ecx, edx
@ei_loop:
    mov     WORD PTR [rdi], ' '
    add     rdi, 2
    dec     ecx
    jnz     @ei_loop
@ei_done:
    ret
EmitIndent ENDP

; =============================================================================
; =============================================================================

.const
vt_br       WORD 'b','r',0
vt_hr       WORD 'h','r',0
vt_img      WORD 'i','m','g',0
vt_input    WORD 'i','n','p','u','t',0
vt_meta     WORD 'm','e','t','a',0
vt_link     WORD 'l','i','n','k',0
vt_area     WORD 'a','r','e','a',0
vt_base     WORD 'b','a','s','e',0
vt_col      WORD 'c','o','l',0
vt_embed    WORD 'e','m','b','e','d',0
vt_param    WORD 'p','a','r','a','m',0
vt_source   WORD 's','o','u','r','c','e',0
vt_track    WORD 't','r','a','c','k',0
vt_wbr      WORD 'w','b','r',0

VoidTagList QWORD OFFSET vt_br, OFFSET vt_hr, OFFSET vt_img, OFFSET vt_input
            QWORD OFFSET vt_meta, OFFSET vt_link, OFFSET vt_area, OFFSET vt_base
            QWORD OFFSET vt_col, OFFSET vt_embed, OFFSET vt_param, OFFSET vt_source
            QWORD OFFSET vt_track, OFFSET vt_wbr, 0

.code
IsHtmlVoidTagW PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    sub     rsp, 48h
    .allocstack 48h
    .endprolog

    cmp     edx, 1
    jl      @@no
    cmp     edx, 10
    jg      @@no

    xor     r8d, r8d
@@cp:
    cmp     r8d, edx
    jge     @@cp_end
    movzx   eax, WORD PTR [rcx + r8*2]
    mov     WORD PTR [rsp + 20h + r8*2], ax
    inc     r8d
    jmp     @@cp
@@cp_end:
    mov     WORD PTR [rsp + 20h + r8*2], 0

    lea     rbx, VoidTagList
@@lp:
    mov     rdx, QWORD PTR [rbx]
    test    rdx, rdx
    jz      @@no
    lea     rcx, [rsp + 20h]
    call    lstrcmpiW
    test    eax, eax
    jz      @@yes
    add     rbx, 8
    jmp     @@lp
@@yes:
    mov     eax, 1
    jmp     @@done
@@no:
    xor     eax, eax
@@done:
    add     rsp, 48h
    pop     rsi
    pop     rbx
    ret
IsHtmlVoidTagW ENDP

Format_DocumentW PROC FRAME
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
    sub     rsp, 40h
    .allocstack 40h
    .endprolog

    mov     rsi, rcx                    ; pSrcW
    mov     r12d, edx                   ; langId
    mov     r13d, r8d                   ; minifyJson

    test    rsi, rsi
    jz      @fmt_fail

    mov     rcx, rsi
    call    lstrlenW
    test    eax, eax
    jz      @fmt_fail

    mov     rdx, rax
    shl     rdx, 2
    add     rdx, 4096
    shl     rdx, 1
    xor     ecx, ecx
    mov     r8d, MEM_COMMIT OR MEM_RESERVE
    mov     r9d, PAGE_READWRITE
    call    VirtualAlloc
    test    rax, rax
    jz      @fmt_fail
    mov     rbx, rax                    ; rbx = pOutBase
    mov     rdi, rax                    ; rdi = pOutCur

    cmp     r12d, LANG_JSON
    je      @fmt_json
    cmp     r12d, LANG_XML
    je      @fmt_xml
    cmp     r12d, LANG_HTML
    je      @fmt_xml
    cmp     r12d, LANG_CSHARP
    je      @fmt_braces
    cmp     r12d, LANG_JS
    je      @fmt_braces
    cmp     r12d, LANG_CSS
    je      @fmt_braces
    cmp     r12d, LANG_SQL
    je      @fmt_sql
    jmp     @fmt_braces

; =============================================================================
; =============================================================================
@fmt_json:
    xor     r14d, r14d                  ; indent = 0
    xor     r15d, r15d                  ; inString = 0

@j_loop:
    movzx   eax, WORD PTR [rsi]
    test    eax, eax
    jz      @fmt_finish
    add     rsi, 2

    test    r15d, r15d
    jz      @j_out_str

    mov     WORD PTR [rdi], ax
    add     rdi, 2
    cmp     eax, '\'
    jne     @j_chk_qend
    movzx   edx, WORD PTR [rsi]
    test    edx, edx
    jz      @fmt_finish
    mov     WORD PTR [rdi], dx
    add     rdi, 2
    add     rsi, 2
    jmp     @j_loop
@j_chk_qend:
    cmp     eax, '"'
    jne     @j_loop
    xor     r15d, r15d
    jmp     @j_loop

@j_out_str:
    cmp     eax, ' '
    je      @j_loop
    cmp     eax, 9
    je      @j_loop
    cmp     eax, 13
    je      @j_loop
    cmp     eax, 10
    je      @j_loop

    cmp     eax, '"'
    jne     @j_chk_open
    mov     r15d, 1
    mov     WORD PTR [rdi], ax
    add     rdi, 2
    jmp     @j_loop

@j_chk_open:
    cmp     eax, '{'
    je      @j_is_open
    cmp     eax, '['
    jne     @j_chk_close
@j_is_open:
    mov     WORD PTR [rdi], ax
    add     rdi, 2
    test    r13d, r13d                  ; minify?
    jnz     @j_loop
    mov     rcx, rsi
@j_peek:
    movzx   edx, WORD PTR [rcx]
    cmp     edx, ' '
    je      @jp_nx
    cmp     edx, 9
    je      @jp_nx
    cmp     edx, 13
    je      @jp_nx
    cmp     edx, 10
    jne     @jp_done
@jp_nx:
    add     rcx, 2
    jmp     @j_peek
@jp_done:
    cmp     edx, '}'
    je      @j_loop
    cmp     edx, ']'
    je      @j_loop
    inc     r14d
    mov     WORD PTR [rdi], 10
    add     rdi, 2
    mov     ecx, r14d
    mov     edx, 2
    call    EmitIndent
    jmp     @j_loop

@j_chk_close:
    cmp     eax, '}'
    je      @j_is_close
    cmp     eax, ']'
    jne     @j_chk_comma
@j_is_close:
    test    r13d, r13d
    jnz     @j_cl_emit
    cmp     rdi, rbx
    jbe     @j_cl_dec
    movzx   edx, WORD PTR [rdi - 2]
    cmp     edx, '{'
    je      @j_cl_emit
    cmp     edx, '['
    je      @j_cl_emit
@j_cl_dec:
    dec     r14d
    jns     @j_cl_nl
    xor     r14d, r14d
@j_cl_nl:
    mov     WORD PTR [rdi], 10
    add     rdi, 2
    mov     ecx, r14d
    mov     edx, 2
    call    EmitIndent
@j_cl_emit:
    mov     WORD PTR [rdi], ax
    add     rdi, 2
    jmp     @j_loop

@j_chk_comma:
    cmp     eax, ','
    jne     @j_chk_colon
    mov     WORD PTR [rdi], ax
    add     rdi, 2
    test    r13d, r13d
    jnz     @j_loop
    mov     WORD PTR [rdi], 10
    add     rdi, 2
    mov     ecx, r14d
    mov     edx, 2
    call    EmitIndent
    jmp     @j_loop

@j_chk_colon:
    cmp     eax, ':'
    jne     @j_plain
    mov     WORD PTR [rdi], ax
    add     rdi, 2
    test    r13d, r13d
    jnz     @j_loop
    mov     WORD PTR [rdi], ' '
    add     rdi, 2
    jmp     @j_loop

@j_plain:
    mov     WORD PTR [rdi], ax
    add     rdi, 2
    jmp     @j_loop

; =============================================================================
; =============================================================================
@fmt_xml:
    xor     r14d, r14d                  ; indent = 0
@x_skip_ws:
    movzx   eax, WORD PTR [rsi]
    test    eax, eax
    jz      @fmt_finish
    cmp     eax, ' '
    je      @x_ws_nx
    cmp     eax, 9
    je      @x_ws_nx
    cmp     eax, 13
    je      @x_ws_nx
    cmp     eax, 10
    jne     @x_token
@x_ws_nx:
    add     rsi, 2
    jmp     @x_skip_ws

@x_token:
    cmp     eax, '<'
    jne     @x_text

    xor     r15d, r15d                  ; tagType: 0=open, 1=close, 2=self/decl/comment
    movzx   edx, WORD PTR [rsi + 2]
    cmp     edx, '/'
    jne     @x_chk_decl
    mov     r15d, 1
    dec     r14d
    jns     @x_emit_tag
    xor     r14d, r14d
    jmp     @x_emit_tag
@x_chk_decl:
    cmp     edx, '?'
    je      @x_is_special
    cmp     edx, '!'
    jne     @x_emit_tag
@x_is_special:
    mov     r15d, 2

@x_emit_tag:
    cmp     rdi, rbx
    jbe     @x_no_nl
    mov     WORD PTR [rdi], 10
    add     rdi, 2
@x_no_nl:
    mov     ecx, r14d
    mov     edx, 2
    call    EmitIndent

    test    r15d, r15d
    jnz     @x_do_copy
    lea     rcx, [rsi + 2]
    xor     edx, edx
@x_vt_len:
    movzx   eax, WORD PTR [rcx + rdx*2]
    cmp     eax, ' '
    jle     @x_vt_chk
    cmp     eax, '>'
    je      @x_vt_chk
    cmp     eax, '/'
    je      @x_vt_chk
    inc     edx
    jmp     @x_vt_len
@x_vt_chk:
    call    IsHtmlVoidTagW
    test    eax, eax
    jz      @x_do_copy
    mov     r15d, 2

@x_do_copy:
    xor     r8d, r8d                    ; prevChar
@x_copy_tag:
    movzx   eax, WORD PTR [rsi]
    test    eax, eax
    jz      @fmt_finish
    mov     WORD PTR [rdi], ax
    add     rdi, 2
    add     rsi, 2
    cmp     eax, '>'
    je      @x_tag_end
    mov     r8d, eax
    jmp     @x_copy_tag

@x_tag_end:
    cmp     r15d, 0
    jne     @x_skip_ws
    cmp     r8d, '/'
    je      @x_skip_ws
    inc     r14d
    jmp     @x_skip_ws

@x_text:
    cmp     rdi, rbx
    jbe     @x_t_copy
    mov     WORD PTR [rdi], 10
    add     rdi, 2
    mov     ecx, r14d
    mov     edx, 2
    call    EmitIndent
@x_t_copy:
    movzx   eax, WORD PTR [rsi]
    test    eax, eax
    jz      @fmt_finish
    cmp     eax, '<'
    je      @x_token
    cmp     eax, 13
    je      @x_t_nl
    cmp     eax, 10
    je      @x_t_nl
    mov     WORD PTR [rdi], ax
    add     rdi, 2
    add     rsi, 2
    jmp     @x_t_copy
@x_t_nl:
    add     rsi, 2
    jmp     @x_skip_ws

; =============================================================================
; =============================================================================
@fmt_braces:
    xor     r14d, r14d                  ; braceDepth = 0
@b_line:
@b_lws:
    movzx   eax, WORD PTR [rsi]
    test    eax, eax
    jz      @fmt_finish
    cmp     eax, ' '
    je      @b_lws_nx
    cmp     eax, 9
    je      @b_lws_nx
    jmp     @b_chk_empty
@b_lws_nx:
    add     rsi, 2
    jmp     @b_lws

@b_chk_empty:
    cmp     eax, 13
    je      @b_empty_nl
    cmp     eax, 10
    jne     @b_line_start
@b_empty_nl:
    add     rsi, 2
    cmp     WORD PTR [rsi], 10
    jne     @b_emit_blank
    add     rsi, 2
@b_emit_blank:
    mov     WORD PTR [rdi], 10
    add     rdi, 2
    jmp     @b_line

@b_line_start:
    mov     r8d, r14d
    cmp     eax, '}'
    jne     @b_do_indent
    dec     r8d
    jns     @b_do_indent
    xor     r8d, r8d
@b_do_indent:
    mov     ecx, r8d
    mov     edx, 4
    call    EmitIndent

    xor     r15d, r15d                  ; inStrQuote (0 / '"' / '\'')
@b_copy_ch:
    movzx   eax, WORD PTR [rsi]
    test    eax, eax
    jz      @fmt_finish
    cmp     eax, 13
    je      @b_eol
    cmp     eax, 10
    je      @b_eol
    mov     WORD PTR [rdi], ax
    add     rdi, 2
    add     rsi, 2

    test    r15d, r15d
    jz      @b_not_str
    cmp     eax, '\'
    jne     @b_str_end
    movzx   edx, WORD PTR [rsi]
    test    edx, edx
    jz      @fmt_finish
    mov     WORD PTR [rdi], dx
    add     rdi, 2
    add     rsi, 2
    jmp     @b_copy_ch
@b_str_end:
    cmp     eax, r15d
    jne     @b_copy_ch
    xor     r15d, r15d
    jmp     @b_copy_ch

@b_not_str:
    cmp     eax, '"'
    je      @b_enter_str
    cmp     eax, 39                     ; '\''
    je      @b_enter_str
    cmp     eax, '{'
    jne     @b_chk_rb
    inc     r14d
    jmp     @b_copy_ch
@b_chk_rb:
    cmp     eax, '}'
    jne     @b_copy_ch
    dec     r14d
    jns     @b_copy_ch
    xor     r14d, r14d
    jmp     @b_copy_ch
@b_enter_str:
    mov     r15d, eax
    jmp     @b_copy_ch

@b_eol:
    mov     WORD PTR [rdi], 10
    add     rdi, 2
    cmp     eax, 13
    jne     @b_eol_nx
    cmp     WORD PTR [rsi + 2], 10
    jne     @b_eol_nx
    add     rsi, 2
@b_eol_nx:
    add     rsi, 2
    jmp     @b_line

; =============================================================================
; =============================================================================
@fmt_sql:
    xor     r15d, r15d                  ; inSingleQuote
@s_loop:
    movzx   eax, WORD PTR [rsi]
    test    eax, eax
    jz      @fmt_finish
    mov     WORD PTR [rdi], ax
    add     rdi, 2
    add     rsi, 2
    cmp     eax, 39                     ; '\''
    jne     @s_chk_semi
    xor     r15d, 1
    jmp     @s_loop
@s_chk_semi:
    test    r15d, r15d
    jnz     @s_loop
    cmp     eax, ';'
    jne     @s_loop
    mov     WORD PTR [rdi], 10
    add     rdi, 2
    jmp     @s_loop

@fmt_finish:
    mov     WORD PTR [rdi], 0
    mov     rax, rbx
    jmp     @fmt_exit

@fmt_fail:
    xor     eax, eax

@fmt_exit:
    add     rsp, 40h
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbx
    ret
Format_DocumentW ENDP

END
