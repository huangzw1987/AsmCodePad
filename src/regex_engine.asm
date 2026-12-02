; =============================================================================
; =============================================================================

OPTION CASEMAP:NONE

INCLUDE win64_defs.inc
INCLUDE editor_state.inc

.CODE

; =============================================================================
; Mem_Zero (RCX = pDst, RDX = byteCount)
; =============================================================================
Mem_Zero PROC FRAME
    push    rdi
    .pushreg rdi
    .endprolog
    mov     rdi, rcx
    mov     rcx, rdx
    xor     eax, eax
    rep     stosb
    pop     rdi
    ret
Mem_Zero ENDP

; =============================================================================
; Helper: ToLowerAsciiW (ECX = wchar) -> EAX = lowercased ASCII or unchanged
; =============================================================================
ToLowerAsciiW PROC FRAME
    .endprolog
    mov     eax, ecx
    cmp     eax, 'A'
    jb      @tl_ret
    cmp     eax, 'Z'
    ja      @tl_ret
    add     eax, 32
@tl_ret:
    ret
ToLowerAsciiW ENDP

; =============================================================================
; Helper: IsWordCharW (ECX = wchar) -> EAX = 1/0
; =============================================================================
IsWordCharW PROC FRAME
    .endprolog
    cmp     ecx, '_'
    je      @iw_yes
    cmp     ecx, '0'
    jb      @iw_no
    cmp     ecx, '9'
    jbe     @iw_yes
    cmp     ecx, 'A'
    jb      @iw_no
    cmp     ecx, 'Z'
    jbe     @iw_yes
    cmp     ecx, 'a'
    jb      @iw_no
    cmp     ecx, 'z'
    jbe     @iw_yes
@iw_no:
    xor     eax, eax
    ret
@iw_yes:
    mov     eax, 1
    ret
IsWordCharW ENDP

; =============================================================================
; Helper: MatchAtom (RCX = pAtomW, EDX = textChar, R8D = matchCase)
; =============================================================================
MatchAtom PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    sub     rsp, 28h
    .allocstack 28h
    .endprolog

    mov     rsi, rcx
    movzx   eax, WORD PTR [rsi]
    cmp     eax, '.'
    je      @ma_dot
    cmp     eax, '\'
    je      @ma_esc
    cmp     eax, '['
    je      @ma_class

    lea     r9, [rsi + 2]
    test    r8d, r8d
    jnz     @ma_lit_cmp
    mov     ecx, eax
    call    ToLowerAsciiW
    mov     ebx, eax
    mov     ecx, edx
    call    ToLowerAsciiW
    cmp     eax, ebx
    je      @ma_yes
    jmp     @ma_no
@ma_lit_cmp:
    cmp     eax, edx
    je      @ma_yes
    jmp     @ma_no

@ma_dot:
    lea     r9, [rsi + 2]
    cmp     edx, 13
    je      @ma_no
    cmp     edx, 10
    je      @ma_no
    jmp     @ma_yes

@ma_esc:
    movzx   eax, WORD PTR [rsi + 2]
    test    eax, eax
    jz      @ma_no
    lea     r9, [rsi + 4]
    cmp     eax, 'd'
    je      @ma_digit
    cmp     eax, 'D'
    je      @ma_ndigit
    cmp     eax, 'w'
    je      @ma_word
    cmp     eax, 'W'
    je      @ma_nword
    cmp     eax, 's'
    je      @ma_space
    cmp     eax, 'S'
    je      @ma_nspace
    cmp     eax, 'n'
    je      @ma_nl
    cmp     eax, 'r'
    je      @ma_cr
    cmp     eax, 't'
    je      @ma_tab
    cmp     eax, edx
    je      @ma_yes
    jmp     @ma_no

@ma_digit:
    cmp     edx, '0'
    jb      @ma_no
    cmp     edx, '9'
    jbe     @ma_yes
    jmp     @ma_no
@ma_ndigit:
    cmp     edx, '0'
    jb      @ma_yes
    cmp     edx, '9'
    ja      @ma_yes
    jmp     @ma_no
@ma_word:
    mov     ecx, edx
    call    IsWordCharW
    jmp     @ma_ret
@ma_nword:
    mov     ecx, edx
    call    IsWordCharW
    xor     eax, 1
    jmp     @ma_ret
@ma_space:
    cmp     edx, ' '
    je      @ma_yes
    cmp     edx, 9
    je      @ma_yes
    cmp     edx, 13
    je      @ma_yes
    cmp     edx, 10
    je      @ma_yes
    jmp     @ma_no
@ma_nspace:
    cmp     edx, ' '
    je      @ma_no
    cmp     edx, 9
    je      @ma_no
    cmp     edx, 13
    je      @ma_no
    cmp     edx, 10
    je      @ma_no
    jmp     @ma_yes
@ma_nl:
    cmp     edx, 10
    je      @ma_yes
    jmp     @ma_no
@ma_cr:
    cmp     edx, 13
    je      @ma_yes
    jmp     @ma_no
@ma_tab:
    cmp     edx, 9
    je      @ma_yes
    jmp     @ma_no

@ma_class:
    add     rsi, 2
    xor     r10d, r10d                  ; negate = 0
    cmp     WORD PTR [rsi], '^'
    jne     @mc_scan
    mov     r10d, 1
    add     rsi, 2
@mc_scan:
    xor     r11d, r11d                  ; matched = 0
    mov     ecx, edx
    test    r8d, r8d
    jnz     @mc_loop
    call    ToLowerAsciiW
    mov     edx, eax                    ; edx = folded textChar
@mc_loop:
    movzx   eax, WORD PTR [rsi]
    test    eax, eax
    jz      @mc_end
    cmp     eax, ']'
    je      @mc_close
    cmp     WORD PTR [rsi + 2], '-'
    jne     @mc_single
    movzx   ebx, WORD PTR [rsi + 4]
    cmp     ebx, ']'
    je      @mc_single
    test    ebx, ebx
    jz      @mc_single
    test    r8d, r8d
    jnz     @mc_rng_cmp
    mov     ecx, eax
    call    ToLowerAsciiW
    mov     DWORD PTR [rsp + 20h], eax
    mov     ecx, ebx
    call    ToLowerAsciiW
    mov     ebx, eax
    mov     eax, DWORD PTR [rsp + 20h]
@mc_rng_cmp:
    cmp     edx, eax
    jb      @mc_rng_nx
    cmp     edx, ebx
    ja      @mc_rng_nx
    mov     r11d, 1
@mc_rng_nx:
    add     rsi, 6
    jmp     @mc_loop

@mc_single:
    test    r8d, r8d
    jnz     @mc_s_cmp
    mov     ecx, eax
    call    ToLowerAsciiW
@mc_s_cmp:
    cmp     edx, eax
    jne     @mc_s_nx
    mov     r11d, 1
@mc_s_nx:
    add     rsi, 2
    jmp     @mc_loop

@mc_close:
    lea     r9, [rsi + 2]
    jmp     @mc_eval
@mc_end:
    mov     r9, rsi
@mc_eval:
    mov     eax, r11d
    xor     eax, r10d
    jmp     @ma_ret

@ma_yes:
    mov     eax, 1
    jmp     @ma_ret
@ma_no:
    xor     eax, eax
@ma_ret:
    add     rsp, 28h
    pop     rsi
    pop     rbx
    ret
MatchAtom ENDP

; =============================================================================
; Helper: AdvanceAtomPtr (RCX = pAtomW) -> RAX = next atom ptr
; =============================================================================
AdvanceAtomPtr PROC FRAME
    .endprolog
    movzx   eax, WORD PTR [rcx]
    cmp     eax, '\'
    jne     @aa_cls
    cmp     WORD PTR [rcx + 2], 0
    je      @aa_one
    lea     rax, [rcx + 4]
    ret
@aa_cls:
    cmp     eax, '['
    jne     @aa_one
    add     rcx, 2
@aa_scan:
    movzx   eax, WORD PTR [rcx]
    test    eax, eax
    jz      @aa_done
    add     rcx, 2
    cmp     eax, ']'
    jne     @aa_scan
@aa_done:
    mov     rax, rcx
    ret
@aa_one:
    lea     rax, [rcx + 2]
    ret
AdvanceAtomPtr ENDP

; =============================================================================
; Regex_MatchHere (RCX=pTextBase, EDX=textLen, R8D=curPos, R9=pPatW, [rsp+20h]=matchCase, [rsp+28h]=depth)
; =============================================================================
Regex_MatchHere PROC FRAME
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
    sub     rsp, 50h                    ; 7 pushes(odd) + 50h -> 16B aligned
    .allocstack 50h
    .endprolog

    ; caller args at 7*8 + 8 + 50h + 20h = rsp + 0B0h
    mov     r12, rcx                    ; pTextBase
    mov     r13d, edx                   ; textLen
    mov     r14d, r8d                   ; curPos
    mov     r15, r9                     ; pPatW
    mov     ebx, DWORD PTR [rsp + 0B0h] ; matchCase
    mov     eax, DWORD PTR [rsp + 0B8h] ; depth
    cmp     eax, 512
    jge     @rmh_fail
    inc     eax
    mov     DWORD PTR [rsp + 40h], eax  ; nextDepth

@rmh_loop:
    movzx   eax, WORD PTR [r15]
    test    eax, eax
    jz      @rmh_success

    cmp     eax, '^'
    jne     @rmh_chk_dollar
    test    r14d, r14d
    jz      @rmh_adv_anchor
    mov     ecx, r14d
    dec     ecx
    movzx   edx, WORD PTR [r12 + rcx*2]
    cmp     edx, 10
    je      @rmh_adv_anchor
    cmp     edx, 13
    je      @rmh_adv_anchor
    jmp     @rmh_fail
@rmh_adv_anchor:
    add     r15, 2
    jmp     @rmh_loop

@rmh_chk_dollar:
    cmp     eax, '$'
    jne     @rmh_atom
    cmp     r14d, r13d
    je      @rmh_adv_anchor
    movzx   edx, WORD PTR [r12 + r14*2]
    cmp     edx, 10
    je      @rmh_adv_anchor
    cmp     edx, 13
    je      @rmh_adv_anchor
    jmp     @rmh_fail

@rmh_atom:
    mov     rcx, r15
    call    AdvanceAtomPtr
    mov     rsi, rax                    ; rsi = ptr after atom
    movzx   eax, WORD PTR [rsi]
    cmp     eax, '*'
    je      @rmh_star
    cmp     eax, '+'
    je      @rmh_plus
    cmp     eax, '?'
    je      @rmh_quest

    cmp     r14d, r13d
    jge     @rmh_fail
    mov     rcx, r15
    movzx   edx, WORD PTR [r12 + r14*2]
    mov     r8d, ebx
    call    MatchAtom
    test    eax, eax
    jz      @rmh_fail
    inc     r14d
    mov     r15, rsi
    jmp     @rmh_loop

@rmh_star:
    mov     edi, r14d                   ; edi = max matched pos
@star_eat:
    cmp     edi, r13d
    jge     @star_bt
    mov     rcx, r15
    movzx   edx, WORD PTR [r12 + rdi*2]
    mov     r8d, ebx
    call    MatchAtom
    test    eax, eax
    jz      @star_bt
    inc     edi
    jmp     @star_eat
@star_bt:
    mov     rcx, r12
    mov     edx, r13d
    mov     r8d, edi
    lea     r9, [rsi + 2]
    mov     DWORD PTR [rsp + 20h], ebx
    mov     eax, DWORD PTR [rsp + 40h]
    mov     DWORD PTR [rsp + 28h], eax
    call    Regex_MatchHere
    cmp     eax, 0
    jge     @rmh_exit
    cmp     edi, r14d
    jle     @rmh_fail
    dec     edi
    jmp     @star_bt

@rmh_plus:
    cmp     r14d, r13d
    jge     @rmh_fail
    mov     rcx, r15
    movzx   edx, WORD PTR [r12 + r14*2]
    mov     r8d, ebx
    call    MatchAtom
    test    eax, eax
    jz      @rmh_fail
    inc     r14d
    jmp     @rmh_star

@rmh_quest:
    cmp     r14d, r13d
    jge     @quest_zero
    mov     rcx, r15
    movzx   edx, WORD PTR [r12 + r14*2]
    mov     r8d, ebx
    call    MatchAtom
    test    eax, eax
    jz      @quest_zero
    mov     rcx, r12
    mov     edx, r13d
    lea     r8d, [r14d + 1]
    lea     r9, [rsi + 2]
    mov     DWORD PTR [rsp + 20h], ebx
    mov     eax, DWORD PTR [rsp + 40h]
    mov     DWORD PTR [rsp + 28h], eax
    call    Regex_MatchHere
    cmp     eax, 0
    jge     @rmh_exit
@quest_zero:
    lea     r15, [rsi + 2]
    jmp     @rmh_loop

@rmh_success:
    mov     eax, r14d
    jmp     @rmh_exit
@rmh_fail:
    mov     eax, -1
@rmh_exit:
    add     rsp, 50h
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbx
    ret
Regex_MatchHere ENDP

; =============================================================================
;       [rsp+20h] = flags (bit0=matchCase, bit1=useRegex)
;       [rsp+28h] = pOutMatchLen (ptr DWORD)
; =============================================================================
Regex_SearchW PROC FRAME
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
    sub     rsp, 40h                    ; 7 pushes(odd) + 40h -> 16B aligned
    .allocstack 40h
    .endprolog

    ; caller args at 7*8 + 8 + 40h + 20h = rsp + 0A0h
    mov     r12, rcx                    ; pTextW
    mov     r13d, edx                   ; textLen
    mov     r14, r8                     ; pPatW
    mov     r15d, r9d                   ; curPos = startPos
    mov     ebx, DWORD PTR [rsp + 0A0h] ; flags
    mov     rsi, QWORD PTR [rsp + 0A8h] ; pOutMatchLen

    test    r12, r12
    jz      @rs_notfound
    test    r14, r14
    jz      @rs_notfound
    cmp     WORD PTR [r14], 0
    je      @rs_notfound
    test    r15d, r15d
    jns     @rs_st_ok
    xor     r15d, r15d
@rs_st_ok:
    test    ebx, 2                      ; useRegex?
    jnz     @rs_regex_loop

    mov     rcx, r14
    call    lstrlenW
    mov     edi, eax                    ; patLen
    test    edi, edi
    jz      @rs_notfound

@rs_plain_loop:
    lea     eax, [r15d + edi]
    cmp     eax, r13d
    jg      @rs_notfound

    xor     ecx, ecx                    ; j = 0
@rs_cmp_loop:
    cmp     ecx, edi
    jge     @rs_plain_found
    lea     eax, [r15d + ecx]
    movzx   r8d, WORD PTR [r12 + rax*2]
    movzx   r9d, WORD PTR [r14 + rcx*2]
    test    ebx, 1                      ; matchCase?
    jnz     @rs_pcmp
    cmp     r8d, 'A'
    jb      @p1_ok
    cmp     r8d, 'Z'
    ja      @p1_ok
    add     r8d, 32
@p1_ok:
    cmp     r9d, 'A'
    jb      @rs_pcmp
    cmp     r9d, 'Z'
    ja      @rs_pcmp
    add     r9d, 32
@rs_pcmp:
    cmp     r8d, r9d
    jne     @rs_plain_next
    inc     ecx
    jmp     @rs_cmp_loop

@rs_plain_next:
    inc     r15d
    jmp     @rs_plain_loop

@rs_plain_found:
    test    rsi, rsi
    jz      @rs_ret_pos
    mov     DWORD PTR [rsi], edi
    jmp     @rs_ret_pos

@rs_regex_loop:
    cmp     r15d, r13d
    jg      @rs_notfound

    mov     rcx, r12
    mov     edx, r13d
    mov     r8d, r15d
    mov     r9, r14
    mov     eax, ebx
    and     eax, 1                      ; matchCase
    mov     DWORD PTR [rsp + 20h], eax
    mov     DWORD PTR [rsp + 28h], 0    ; depth = 0
    call    Regex_MatchHere
    cmp     eax, 0
    jl      @rs_regex_next

    sub     eax, r15d                   ; matchLen
    test    rsi, rsi
    jz      @rs_ret_pos
    mov     DWORD PTR [rsi], eax
    jmp     @rs_ret_pos

@rs_regex_next:
    inc     r15d
    jmp     @rs_regex_loop

@rs_ret_pos:
    mov     eax, r15d
    jmp     @rs_exit
@rs_notfound:
    mov     eax, -1
@rs_exit:
    add     rsp, 40h
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbx
    ret
Regex_SearchW ENDP

END
