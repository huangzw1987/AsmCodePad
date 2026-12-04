; =============================================================================
; AsmCodePad - HKCU File Association Registrar (Selective Group Mask)
; =============================================================================

INCLUDE win64_defs.inc
INCLUDE editor_state.inc

.const
szCapKey        WORD 'S','o','f','t','w','a','r','e','\','A'
                WORD 's','m','C','o','d','e','P','a','d','\'
                WORD 'C','a','p','a','b','i','l','i','t','i'
                WORD 'e','s',0
szCapAssocKey   WORD 'S','o','f','t','w','a','r','e','\','A'
                WORD 's','m','C','o','d','e','P','a','d','\'
                WORD 'C','a','p','a','b','i','l','i','t','i'
                WORD 'e','s','\','F','i','l','e','A','s','s'
                WORD 'o','c','i','a','t','i','o','n','s',0
szRegAppsKey    WORD 'S','o','f','t','w','a','r','e','\','R'
                WORD 'e','g','i','s','t','e','r','e','d','A'
                WORD 'p','p','l','i','c','a','t','i','o','n'
                WORD 's',0
szAppNameVal    WORD 'A','p','p','l','i','c','a','t','i','o'
                WORD 'n','N','a','m','e',0
szAppDescVal    WORD 'A','p','p','l','i','c','a','t','i','o'
                WORD 'n','D','e','s','c','r','i','p','t','i'
                WORD 'o','n',0
szAppNameData   WORD 'A','s','m','C','o','d','e','P','a','d',0
szAppDescData   WORD 'A','s','m','C','o','d','e','P','a','d'
                WORD ' ','C','o','d','e',' ','V','i','e','w'
                WORD 'e','r',0
szIconKeyFmt    WORD 'S','o','f','t','w','a','r','e','\','C'
                WORD 'l','a','s','s','e','s','\','%','s','\'
                WORD 'D','e','f','a','u','l','t','I','c','o'
                WORD 'n',0
szCmdKeyFmt     WORD 'S','o','f','t','w','a','r','e','\','C'
                WORD 'l','a','s','s','e','s','\','%','s','\'
                WORD 's','h','e','l','l','\','o','p','e','n'
                WORD '\','c','o','m','m','a','n','d',0
szIconValFmt    WORD 22h,'%','s',22h,',','%','d',0
szCmdValFmt     WORD 22h,'%','s',22h,' ',22h,'%','%','1',22h,0
szExtKeyFmt     WORD 'S','o','f','t','w','a','r','e','\','C'
                WORD 'l','a','s','s','e','s','\','%','s',0
szOwpKeyFmt     WORD 'S','o','f','t','w','a','r','e','\','C'
                WORD 'l','a','s','s','e','s','\','%','s','\'
                WORD 'O','p','e','n','W','i','t','h','P','r'
                WORD 'o','g','i','d','s',0

szPidTxt        WORD 'A','s','m','C','o','d','e','P','a','d'
                WORD '.','T','X','T',0
szPidJson       WORD 'A','s','m','C','o','d','e','P','a','d'
                WORD '.','J','S','O','N',0
szPidXml        WORD 'A','s','m','C','o','d','e','P','a','d'
                WORD '.','X','M','L',0
szPidCs         WORD 'A','s','m','C','o','d','e','P','a','d'
                WORD '.','C','S',0
szPidSql        WORD 'A','s','m','C','o','d','e','P','a','d'
                WORD '.','S','Q','L',0
szPidWeb        WORD 'A','s','m','C','o','d','e','P','a','d'
                WORD '.','W','E','B',0

szExtGrp0       BYTE ".txt|.log|.md|.markdown|.ini|.conf|", 0
szExtGrp1       BYTE ".json|.jsonc|", 0
szExtGrp2       BYTE ".xml|.xaml|.csproj|.config|.props|.targets|.svg|.resx|", 0
szExtGrp3       BYTE ".cs|.py|.pyw|.java|.c|.h|.cpp|.cc|.cxx|.hpp|.hh|.hxx|.rs|", 0
szExtGrp4       BYTE ".sql|", 0
szExtGrp5       BYTE ".html|.htm|.vue|.razor|.cshtml|.js|.ts|.jsx|.tsx|.css|.scss|.less|", 0

szTxtShellNewKey WORD 'S','o','f','t','w','a','r','e','\','C'
                WORD 'l','a','s','s','e','s','\','.','t','x'
                WORD 't','\','S','h','e','l','l','N','e','w'
                WORD 0
szNullFileVal   WORD 'N','u','l','l','F','i','l','e',0
szItemNameVal   WORD 'I','t','e','m','N','a','m','e',0
szFriendlyVal   WORD 'F','r','i','e','n','d','l','y','T','y'
                WORD 'p','e','N','a','m','e',0
szTxtFriendly   WORD '@','%','S','y','s','t','e','m','R','o'
                WORD 'o','t','%','\','s','y','s','t','e','m'
                WORD '3','2','\','n','o','t','e','p','a','d'
                WORD '.','e','x','e',',','-','4','6','9',0
szTxtItemName   WORD '@','%','S','y','s','t','e','m','R','o'
                WORD 'o','t','%','\','s','y','s','t','e','m'
                WORD '3','2','\','n','o','t','e','p','a','d'
                WORD '.','e','x','e',',','-','4','7','0',0
szEmptyW        WORD 0
szDescTxt       WORD 'T','e','x','t',' ','D','o','c','u','m'
                WORD 'e','n','t',0
szDescJson      WORD 'J','S','O','N',' ','F','i','l','e',0
szDescXml       WORD 'X','M','L',' ','F','i','l','e',0
szDescCs        WORD 'S','o','u','r','c','e',' ','C','o','d'
                WORD 'e',' ','F','i','l','e',0
szDescSql       WORD 'S','Q','L',' ','S','c','r','i','p','t'
                WORD 0
szDescWeb       WORD 'W','e','b',' ','S','o','u','r','c','e'
                WORD ' ','F','i','l','e',0

; Group table: { QWORD pAsciiList, QWORD pProgIdW, QWORD iconIndex, QWORD pTypeNameW } (32 bytes each)
GroupTable      QWORD OFFSET szExtGrp0, OFFSET szPidTxt,  1, OFFSET szDescTxt
                QWORD OFFSET szExtGrp1, OFFSET szPidJson, 2, OFFSET szDescJson
                QWORD OFFSET szExtGrp2, OFFSET szPidXml,  3, OFFSET szDescXml
                QWORD OFFSET szExtGrp3, OFFSET szPidCs,   4, OFFSET szDescCs
                QWORD OFFSET szExtGrp4, OFFSET szPidSql,  5, OFFSET szDescSql
                QWORD OFFSET szExtGrp5, OFFSET szPidWeb,  6, OFFSET szDescWeb

.code

Reg_WriteStr PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    push    r12
    .pushreg r12
    sub     rsp, 68h
    .allocstack 68h
    .endprolog

    mov     rsi, rdx
    mov     rdi, r8
    mov     r12d, r9d

    mov     rdx, rcx
    mov     rcx, HKEY_CURRENT_USER
    xor     r8d, r8d
    xor     r9d, r9d
    mov     DWORD PTR [rsp + 20h], 0
    mov     DWORD PTR [rsp + 28h], KEY_WRITE
    mov     QWORD PTR [rsp + 30h], 0
    lea     rax, [rsp + 50h]
    mov     QWORD PTR [rsp + 38h], rax
    mov     QWORD PTR [rsp + 40h], 0
    call    RegCreateKeyExW
    test    eax, eax
    jnz     @@done
    mov     rbx, QWORD PTR [rsp + 50h]

    xor     eax, eax
    cmp     r12d, REG_NONE
    je      @@set_v
    mov     rcx, rdi
    call    lstrlenW
    inc     eax
    shl     eax, 1
@@set_v:
    mov     rcx, rbx
    mov     rdx, rsi
    xor     r8d, r8d
    mov     r9d, r12d
    mov     QWORD PTR [rsp + 20h], rdi
    mov     DWORD PTR [rsp + 28h], eax
    call    RegSetValueExW

    mov     rcx, rbx
    call    RegCloseKey

@@done:
    add     rsp, 68h
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbx
    ret
Reg_WriteStr ENDP

; =============================================================================
; Assoc_ApplyMask(ecx=mask bit0..5) -> eax=1
; Registers checked groups and unregisters unchecked groups cleanly.
; =============================================================================
Assoc_ApplyMask PROC FRAME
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
    sub     rsp, 8B8h                       ; 8 + 64 + 8B8h = 900h (16B aligned)
    .allocstack 8B8h
    .endprolog

    mov     r12d, ecx                       ; r12d = bitmask (bits 0..5)

    xor     ecx, ecx
    lea     rdx, [rsp + 40h]                ; szExePath
    mov     r8d, 260
    call    GetModuleFileNameW
    test    eax, eax
    jz      @@fail

    ; Register or remove Capabilities based on whether mask != 0
    test    r12d, 3Fh
    jz      @@rm_caps
    lea     rcx, szCapKey
    lea     rdx, szAppNameVal
    lea     r8, szAppNameData
    mov     r9d, REG_SZ
    call    Reg_WriteStr
    lea     rcx, szCapKey
    lea     rdx, szAppDescVal
    lea     r8, szAppDescData
    mov     r9d, REG_SZ
    call    Reg_WriteStr
    lea     rcx, szRegAppsKey
    lea     rdx, szAppNameData
    lea     r8, szCapKey
    mov     r9d, REG_SZ
    call    Reg_WriteStr
    jmp     @@loop_init

@@rm_caps:
    mov     rcx, HKEY_CURRENT_USER
    lea     rdx, szCapKey
    call    RegDeleteTreeW
    mov     rcx, HKEY_CURRENT_USER
    lea     rdx, szRegAppsKey
    xor     r8d, r8d
    mov     r9d, KEY_WRITE
    lea     rax, [rsp + 780h]
    mov     QWORD PTR [rsp + 20h], rax
    call    RegOpenKeyExW
    test    eax, eax
    jnz     @@loop_init
    mov     rcx, QWORD PTR [rsp + 780h]
    lea     rdx, szAppNameData
    call    RegDeleteValueW
    mov     rcx, QWORD PTR [rsp + 780h]
    call    RegCloseKey

@@loop_init:
    xor     r13d, r13d                      ; grpIdx = 0..5
    lea     rbx, GroupTable
@@grp_lp:
    cmp     r13d, 6
    jge     @@notify
    mov     rsi, QWORD PTR [rbx]            ; pAsciiList
    mov     rdi, QWORD PTR [rbx + 8]        ; pProgIdW
    mov     r14, QWORD PTR [rbx + 16]       ; iconIndex
    mov     r15, QWORD PTR [rbx + 24]       ; pTypeNameW

    mov     eax, 1
    mov     ecx, r13d
    shl     eax, cl
    test    r12d, eax
    jz      @@grp_remove

    ; --- Register this group ---
    lea     rcx, [rsp + 280h]
    lea     rdx, szExtKeyFmt
    mov     r8, rdi
    call    wsprintfW
    lea     rcx, [rsp + 280h]
    xor     edx, edx
    mov     r8, r15
    mov     r9d, REG_SZ
    call    Reg_WriteStr

    ; Preserve Windows Explorer "New -> Text Document" ShellNew for .txt
    test    r13d, r13d
    jnz     @@reg_icon
    lea     rcx, [rsp + 280h]
    lea     rdx, szFriendlyVal
    lea     r8, szTxtFriendly
    mov     r9d, REG_EXPAND_SZ
    call    Reg_WriteStr
    lea     rcx, szTxtShellNewKey
    lea     rdx, szNullFileVal
    lea     r8, szEmptyW
    mov     r9d, REG_SZ
    call    Reg_WriteStr
    lea     rcx, szTxtShellNewKey
    lea     rdx, szItemNameVal
    lea     r8, szTxtItemName
    mov     r9d, REG_EXPAND_SZ
    call    Reg_WriteStr
@@reg_icon:
    lea     rcx, [rsp + 280h]
    lea     rdx, szIconKeyFmt
    mov     r8, rdi
    call    wsprintfW
    lea     rcx, [rsp + 4C0h]
    lea     rdx, szIconValFmt
    lea     r8, [rsp + 40h]
    mov     r9d, r14d
    call    wsprintfW
    lea     rcx, [rsp + 280h]
    xor     edx, edx
    lea     r8, [rsp + 4C0h]
    mov     r9d, REG_SZ
    call    Reg_WriteStr

    lea     rcx, [rsp + 280h]
    lea     rdx, szCmdKeyFmt
    mov     r8, rdi
    call    wsprintfW
    lea     rcx, [rsp + 4C0h]
    lea     rdx, szCmdValFmt
    lea     r8, [rsp + 40h]
    call    wsprintfW
    lea     rcx, [rsp + 280h]
    xor     edx, edx
    lea     r8, [rsp + 4C0h]
    mov     r9d, REG_SZ
    call    Reg_WriteStr

@@add_ext_lp:
    movzx   eax, BYTE PTR [rsi]
    test    eax, eax
    jz      @@grp_nx
    xor     ecx, ecx
@@acp_e:
    movzx   eax, BYTE PTR [rsi]
    test    eax, eax
    jz      @@ae_done
    inc     rsi
    cmp     eax, '|'
    je      @@ae_done
    mov     WORD PTR [rsp + 700h + rcx*2], ax
    inc     ecx
    cmp     ecx, 30
    jl      @@acp_e
@@ae_done:
    mov     WORD PTR [rsp + 700h + rcx*2], 0
    test    ecx, ecx
    jz      @@add_ext_lp

    lea     rcx, szCapAssocKey
    lea     rdx, [rsp + 700h]
    mov     r8, rdi
    mov     r9d, REG_SZ
    call    Reg_WriteStr

    lea     rcx, [rsp + 280h]
    lea     rdx, szOwpKeyFmt
    lea     r8, [rsp + 700h]
    call    wsprintfW
    lea     rcx, [rsp + 280h]
    mov     rdx, rdi
    lea     r8, [rsp + 700h]
    mov     r9d, REG_NONE
    call    Reg_WriteStr

    lea     rcx, [rsp + 280h]
    lea     rdx, szExtKeyFmt
    lea     r8, [rsp + 700h]
    call    wsprintfW
    lea     rcx, [rsp + 280h]
    xor     edx, edx
    mov     r8, rdi
    mov     r9d, REG_SZ
    call    Reg_WriteStr
    jmp     @@add_ext_lp

@@grp_remove:
    ; --- Unregister this group ---
    lea     rcx, [rsp + 280h]
    lea     rdx, szExtKeyFmt
    mov     r8, rdi
    call    wsprintfW
    mov     rcx, HKEY_CURRENT_USER
    lea     rdx, [rsp + 280h]
    call    RegDeleteTreeW

    test    r13d, r13d
    jnz     @@rm_ext_lp
    mov     rcx, HKEY_CURRENT_USER
    lea     rdx, szTxtShellNewKey
    call    RegDeleteTreeW

@@rm_ext_lp:
    movzx   eax, BYTE PTR [rsi]
    test    eax, eax
    jz      @@grp_nx
    xor     ecx, ecx
@@rcp_e:
    movzx   eax, BYTE PTR [rsi]
    test    eax, eax
    jz      @@re_done
    inc     rsi
    cmp     eax, '|'
    je      @@re_done
    mov     WORD PTR [rsp + 700h + rcx*2], ax
    inc     ecx
    cmp     ecx, 30
    jl      @@rcp_e
@@re_done:
    mov     WORD PTR [rsp + 700h + rcx*2], 0
    test    ecx, ecx
    jz      @@rm_ext_lp

    lea     rcx, [rsp + 280h]
    lea     rdx, szOwpKeyFmt
    lea     r8, [rsp + 700h]
    call    wsprintfW
    mov     rcx, HKEY_CURRENT_USER
    lea     rdx, [rsp + 280h]
    xor     r8d, r8d
    mov     r9d, KEY_WRITE
    lea     rax, [rsp + 780h]
    mov     QWORD PTR [rsp + 20h], rax
    call    RegOpenKeyExW
    test    eax, eax
    jnz     @@rm_def
    mov     rcx, QWORD PTR [rsp + 780h]
    mov     rdx, rdi
    call    RegDeleteValueW
    mov     rcx, QWORD PTR [rsp + 780h]
    call    RegCloseKey

@@rm_def:
    lea     rcx, [rsp + 280h]
    lea     rdx, szExtKeyFmt
    lea     r8, [rsp + 700h]
    call    wsprintfW
    mov     rcx, HKEY_CURRENT_USER
    lea     rdx, [rsp + 280h]
    xor     r8d, r8d
    mov     r9d, KEY_WRITE
    lea     rax, [rsp + 780h]
    mov     QWORD PTR [rsp + 20h], rax
    call    RegOpenKeyExW
    test    eax, eax
    jnz     @@rm_ext_lp
    mov     rcx, QWORD PTR [rsp + 780h]
    xor     edx, edx
    call    RegDeleteValueW
    mov     rcx, QWORD PTR [rsp + 780h]
    call    RegCloseKey
    jmp     @@rm_ext_lp

@@grp_nx:
    add     rbx, 32
    inc     r13d
    jmp     @@grp_lp

@@notify:
    mov     ecx, 08000000h
    xor     edx, edx
    xor     r8d, r8d
    xor     r9d, r9d
    call    SHChangeNotify
    mov     eax, 1
    jmp     @@exit

@@fail:
    xor     eax, eax
@@exit:
    add     rsp, 8B8h
    pop     r15
    pop     r14
    pop     r13
    pop     r12
    pop     rdi
    pop     rsi
    pop     rbp
    pop     rbx
    ret
Assoc_ApplyMask ENDP

Assoc_RegisterAll PROC FRAME
    sub     rsp, 28h
    .allocstack 28h
    .endprolog
    mov     ecx, 3Fh
    call    Assoc_ApplyMask
    add     rsp, 28h
    ret
Assoc_RegisterAll ENDP

Assoc_UnregisterAll PROC FRAME
    sub     rsp, 28h
    .allocstack 28h
    .endprolog
    xor     ecx, ecx
    call    Assoc_ApplyMask
    add     rsp, 28h
    ret
Assoc_UnregisterAll ENDP

PUBLIC Assoc_ApplyMask
PUBLIC Assoc_RegisterAll
PUBLIC Assoc_UnregisterAll

END
