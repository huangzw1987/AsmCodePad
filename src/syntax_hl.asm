; =============================================================================
; =============================================================================

INCLUDE win64_defs.inc
INCLUDE editor_state.inc

.const
ext_json        WORD '.', 'j', 's', 'o', 'n', 0
ext_jsonc       WORD '.', 'j', 's', 'o', 'n', 'c', 0
ext_xml         WORD '.', 'x', 'm', 'l', 0
ext_xaml        WORD '.', 'x', 'a', 'm', 'l', 0
ext_csproj      WORD '.', 'c', 's', 'p', 'r', 'o', 'j', 0
ext_config      WORD '.', 'c', 'o', 'n', 'f', 'i', 'g', 0
ext_props       WORD '.', 'p', 'r', 'o', 'p', 's', 0
ext_targets     WORD '.', 't', 'a', 'r', 'g', 'e', 't', 's', 0
ext_svg         WORD '.', 's', 'v', 'g', 0
ext_resx        WORD '.', 'r', 'e', 's', 'x', 0
ext_html        WORD '.', 'h', 't', 'm', 'l', 0
ext_htm         WORD '.', 'h', 't', 'm', 0
ext_vue         WORD '.', 'v', 'u', 'e', 0
ext_razor       WORD '.', 'r', 'a', 'z', 'o', 'r', 0
ext_cshtml      WORD '.', 'c', 's', 'h', 't', 'm', 'l', 0
ext_cs          WORD '.', 'c', 's', 0
ext_py          WORD '.', 'p', 'y', 0
ext_pyw         WORD '.', 'p', 'y', 'w', 0
ext_js          WORD '.', 'j', 's', 0
ext_ts          WORD '.', 't', 's', 0
ext_jsx         WORD '.', 'j', 's', 'x', 0
ext_tsx         WORD '.', 't', 's', 'x', 0
ext_mjs         WORD '.', 'm', 'j', 's', 0
ext_sql         WORD '.', 's', 'q', 'l', 0
ext_css         WORD '.', 'c', 's', 's', 0
ext_scss        WORD '.', 's', 'c', 's', 's', 0
ext_less        WORD '.', 'l', 'e', 's', 's', 0
ext_java        WORD '.', 'j', 'a', 'v', 'a', 0
ext_c           WORD '.', 'c', 0
ext_h           WORD '.', 'h', 0
ext_cpp         WORD '.', 'c', 'p', 'p', 0
ext_cc          WORD '.', 'c', 'c', 0
ext_cxx         WORD '.', 'c', 'x', 'x', 0
ext_hpp         WORD '.', 'h', 'p', 'p', 0
ext_hh          WORD '.', 'h', 'h', 0
ext_hxx         WORD '.', 'h', 'x', 'x', 0
ext_rs          WORD '.', 'r', 's', 0
ext_md          WORD '.', 'm', 'd', 0
ext_markdown    WORD '.', 'm', 'a', 'r', 'k', 'd', 'o', 'w', 'n', 0
ext_mdown       WORD '.', 'm', 'd', 'o', 'w', 'n', 0

ExtTable        QWORD OFFSET ext_json,    LANG_JSON
                QWORD OFFSET ext_jsonc,   LANG_JSON
                QWORD OFFSET ext_xml,     LANG_XML
                QWORD OFFSET ext_xaml,    LANG_XML
                QWORD OFFSET ext_csproj,  LANG_XML
                QWORD OFFSET ext_config,  LANG_XML
                QWORD OFFSET ext_props,   LANG_XML
                QWORD OFFSET ext_targets, LANG_XML
                QWORD OFFSET ext_svg,     LANG_XML
                QWORD OFFSET ext_resx,    LANG_XML
                QWORD OFFSET ext_html,    LANG_HTML
                QWORD OFFSET ext_htm,     LANG_HTML
                QWORD OFFSET ext_vue,     LANG_HTML
                QWORD OFFSET ext_razor,   LANG_HTML
                QWORD OFFSET ext_cshtml,  LANG_HTML
                QWORD OFFSET ext_cs,      LANG_CSHARP
                QWORD OFFSET ext_py,      LANG_PYTHON
                QWORD OFFSET ext_pyw,     LANG_PYTHON
                QWORD OFFSET ext_js,      LANG_JS
                QWORD OFFSET ext_ts,      LANG_JS
                QWORD OFFSET ext_jsx,     LANG_JS
                QWORD OFFSET ext_tsx,     LANG_JS
                QWORD OFFSET ext_mjs,     LANG_JS
                QWORD OFFSET ext_sql,     LANG_SQL
                QWORD OFFSET ext_css,     LANG_CSS
                QWORD OFFSET ext_scss,    LANG_CSS
                QWORD OFFSET ext_less,    LANG_CSS
                QWORD OFFSET ext_java,    LANG_JAVA
                QWORD OFFSET ext_c,       LANG_C
                QWORD OFFSET ext_h,       LANG_C
                QWORD OFFSET ext_cpp,     LANG_CPP
                QWORD OFFSET ext_cc,      LANG_CPP
                QWORD OFFSET ext_cxx,     LANG_CPP
                QWORD OFFSET ext_hpp,     LANG_CPP
                QWORD OFFSET ext_hh,      LANG_CPP
                QWORD OFFSET ext_hxx,     LANG_CPP
                QWORD OFFSET ext_rs,      LANG_RUST
                QWORD OFFSET ext_md,      LANG_MARKDOWN
                QWORD OFFSET ext_markdown,LANG_MARKDOWN
                QWORD OFFSET ext_mdown,   LANG_MARKDOWN
                QWORD 0, 0

szLangPlain     WORD 'P','l','a','i','n',' ','T','e','x','t',0
szLangJson      WORD 'J','S','O','N',0
szLangXml       WORD 'X','M','L',' ','/',' ','X','A','M','L',0
szLangHtml      WORD 'H','T','M','L',' ','/',' ','V','u','e',' ','/',' ','B','l','a','z','o','r',0
szLangCsharp    WORD 'C','#',0
szLangPython    WORD 'P','y','t','h','o','n',0
szLangJs        WORD 'J','S',' ','/',' ','T','S',0
szLangSql       WORD 'S','Q','L',0
szLangCss       WORD 'C','S','S',0
szLangJava      WORD 'J','a','v','a',0
szLangC         WORD 'C',0
szLangCpp       WORD 'C','+','+',0
szLangRust      WORD 'R','u','s','t',0
szLangMarkdown  WORD 'M','a','r','k','d','o','w','n',0

LangNameTable   QWORD OFFSET szLangPlain
                QWORD OFFSET szLangJson
                QWORD OFFSET szLangXml
                QWORD OFFSET szLangHtml
                QWORD OFFSET szLangCsharp
                QWORD OFFSET szLangPython
                QWORD OFFSET szLangJs
                QWORD OFFSET szLangSql
                QWORD OFFSET szLangCss
                QWORD OFFSET szLangJava
                QWORD OFFSET szLangC
                QWORD OFFSET szLangCpp
                QWORD OFFSET szLangRust
                QWORD OFFSET szLangMarkdown

kw_json         BYTE "true|false|null", 0
kw_java         BYTE "abstract|assert|boolean|break|byte|case|catch|char|class|const|continue|"
                BYTE "default|do|double|else|enum|extends|false|final|finally|float|for|goto|if|"
                BYTE "implements|import|instanceof|int|interface|long|native|new|null|package|"
                BYTE "private|protected|public|record|return|sealed|short|static|strictfp|super|"
                BYTE "switch|synchronized|this|throw|throws|transient|true|try|var|void|volatile|"
                BYTE "while|yield|String|Object|System|Override|List|Map|Set|Optional", 0

kw_c            BYTE "auto|break|case|char|const|continue|default|do|double|else|enum|extern|"
                BYTE "float|for|goto|if|inline|int|long|register|restrict|return|short|signed|"
                BYTE "sizeof|static|struct|switch|typedef|union|unsigned|void|volatile|while|"
                BYTE "bool|true|false|NULL|size_t|ptrdiff_t|intptr_t|uintptr_t|"
                BYTE "int8_t|int16_t|int32_t|int64_t|uint8_t|uint16_t|uint32_t|uint64_t|"
                BYTE "include|define|ifdef|ifndef|endif|elif|undef|pragma", 0

kw_cpp          BYTE "alignas|alignof|and|asm|auto|bool|break|case|catch|char|char8_t|char16_t|"
                BYTE "char32_t|class|co_await|co_return|co_yield|concept|const|consteval|constexpr|"
                BYTE "constinit|const_cast|continue|decltype|default|delete|do|double|dynamic_cast|"
                BYTE "else|enum|explicit|export|extern|false|final|float|for|friend|goto|if|inline|"
                BYTE "int|long|mutable|namespace|new|noexcept|nullptr|operator|override|private|"
                BYTE "protected|public|register|reinterpret_cast|requires|return|short|signed|"
                BYTE "sizeof|static|static_assert|static_cast|struct|switch|template|this|"
                BYTE "thread_local|throw|true|try|typedef|typeid|typename|union|unsigned|using|"
                BYTE "virtual|void|volatile|wchar_t|while|size_t|NULL|std|string|vector|map|"
                BYTE "unordered_map|shared_ptr|unique_ptr|include|define|ifdef|ifndef|endif|pragma", 0

kw_rust         BYTE "as|async|await|break|const|continue|crate|dyn|else|enum|extern|false|fn|"
                BYTE "for|if|impl|in|let|loop|match|mod|move|mut|pub|ref|return|self|Self|static|"
                BYTE "struct|super|trait|true|type|unsafe|use|where|while|"
                BYTE "i8|i16|i32|i64|i128|isize|u8|u16|u32|u64|u128|usize|f32|f64|bool|char|str|"
                BYTE "String|Vec|Option|Result|Some|None|Ok|Err|Box|Arc|Rc|println|format|vec", 0


kw_csharp       BYTE "abstract|as|async|await|base|bool|break|byte|case|catch|char|checked|"
                BYTE "class|const|continue|decimal|default|delegate|do|double|else|enum|"
                BYTE "event|explicit|extern|false|finally|fixed|float|for|foreach|get|goto|"
                BYTE "if|implicit|in|init|int|interface|internal|is|lock|long|namespace|new|"
                BYTE "null|object|operator|out|override|params|partial|private|protected|"
                BYTE "public|readonly|record|ref|required|return|sbyte|sealed|set|short|"
                BYTE "sizeof|static|string|struct|switch|this|throw|true|try|typeof|uint|"
                BYTE "ulong|unchecked|unsafe|ushort|using|var|virtual|void|volatile|where|"
                BYTE "while|yield", 0

kw_python       BYTE "False|None|True|and|as|assert|async|await|break|class|continue|def|"
                BYTE "del|elif|else|except|finally|for|from|global|if|import|in|is|lambda|"
                BYTE "match|case|nonlocal|not|or|pass|raise|return|try|while|with|yield|"
                BYTE "self|print|len|range|int|str|float|list|dict|set|tuple|bool", 0

kw_js           BYTE "abstract|any|as|async|await|boolean|break|case|catch|class|const|"
                BYTE "constructor|continue|debugger|declare|default|delete|do|else|enum|"
                BYTE "export|extends|false|finally|for|from|function|get|if|implements|"
                BYTE "import|in|instanceof|interface|keyof|let|module|namespace|never|new|"
                BYTE "null|number|object|of|package|private|protected|public|readonly|"
                BYTE "return|set|static|string|super|switch|symbol|this|throw|true|try|"
                BYTE "type|typeof|undefined|unknown|var|void|while|with|yield|ref|reactive|"
                BYTE "computed|watch|onMounted|defineProps|defineEmits", 0

kw_sql          BYTE "SELECT|FROM|WHERE|INSERT|INTO|VALUES|UPDATE|SET|DELETE|CREATE|ALTER|"
                BYTE "DROP|TABLE|VIEW|INDEX|TRIGGER|PROCEDURE|FUNCTION|DATABASE|SCHEMA|"
                BYTE "JOIN|INNER|LEFT|RIGHT|FULL|OUTER|CROSS|ON|AS|AND|OR|NOT|IN|IS|NULL|"
                BYTE "LIKE|BETWEEN|EXISTS|CASE|WHEN|THEN|ELSE|END|GROUP|BY|ORDER|ASC|DESC|"
                BYTE "HAVING|LIMIT|OFFSET|TOP|DISTINCT|UNION|ALL|PRIMARY|KEY|FOREIGN|"
                BYTE "REFERENCES|CONSTRAINT|DEFAULT|CHECK|UNIQUE|BEGIN|COMMIT|ROLLBACK|"
                BYTE "TRANSACTION|DECLARE|EXEC|EXECUTE|RETURN|IF|WHILE|COUNT|SUM|AVG|MIN|"
                BYTE "MAX|CAST|CONVERT|COALESCE|ISNULL|NVARCHAR|VARCHAR|INT|BIGINT|DATETIME", 0

kw_css          BYTE "color|background|background-color|border|border-radius|margin|padding|"
                BYTE "display|flex|grid|position|top|left|right|bottom|width|height|max-width|"
                BYTE "min-width|font-size|font-family|font-weight|line-height|text-align|"
                BYTE "overflow|opacity|z-index|cursor|transition|transform|box-shadow|gap|"
                BYTE "align-items|justify-content|flex-direction|important|none|block|"
                BYTE "inline-block|relative|absolute|fixed|sticky|solid|auto|inherit", 0

kw_html_mix     BYTE "const|let|var|function|return|import|export|from|default|async|await|"
                BYTE "if|else|for|foreach|while|switch|case|break|new|this|true|false|null|"
                BYTE "public|private|protected|void|string|int|bool|Task|override|using|"
                BYTE "class|interface|ref|reactive|computed|watch|onMounted|defineProps", 0

.code

; =============================================================================
; Syntax_DetectLangFromPath(rcx=pPathW) -> eax=langId
; =============================================================================
Syntax_DetectLangFromPath PROC FRAME
    push    rbx
    .pushreg rbx
    push    rsi
    .pushreg rsi
    push    rdi
    .pushreg rdi
    sub     rsp, 20h
    .allocstack 20h
    .endprolog

    test    rcx, rcx
    jz      @@ret_plain
    mov     rsi, rcx
    xor     rdi, rdi

@@scan_path:
    movzx   eax, WORD PTR [rsi]
    test    eax, eax
    jz      @@scan_done
    cmp     eax, '\'
    je      @@reset_dot
    cmp     eax, '/'
    je      @@reset_dot
    cmp     eax, '.'
    jne     @@next_ch
    mov     rdi, rsi
    jmp     @@next_ch
@@reset_dot:
    xor     rdi, rdi
@@next_ch:
    add     rsi, 2
    jmp     @@scan_path

@@scan_done:
    test    rdi, rdi
    jz      @@ret_plain

    lea     rbx, ExtTable
@@cmp_loop:
    mov     rdx, QWORD PTR [rbx]
    test    rdx, rdx
    jz      @@ret_plain
    mov     rcx, rdi
    call    lstrcmpiW
    test    eax, eax
    jz      @@found_lang
    add     rbx, 16
    jmp     @@cmp_loop

@@found_lang:
    mov     rax, QWORD PTR [rbx + 8]
    jmp     @@done

@@ret_plain:
    mov     eax, LANG_PLAIN
@@done:
    add     rsp, 20h
    pop     rdi
    pop     rsi
    pop     rbx
    ret
Syntax_DetectLangFromPath ENDP

; =============================================================================
; Syntax_GetLangNameW(ecx=langId) -> rax=pNameW
; =============================================================================
Syntax_GetLangNameW PROC
    cmp     ecx, LANG_MARKDOWN
    ja      @@fallback
    mov     eax, ecx
    lea     rdx, LangNameTable
    mov     rax, QWORD PTR [rdx + rax*8]
    ret
@@fallback:
    lea     rax, szLangPlain
    ret
Syntax_GetLangNameW ENDP

; =============================================================================
; =============================================================================
IsIdentStartW PROC
    cmp     cx, 'A'
    jb      @@chk_us
    cmp     cx, 'Z'
    jbe     @@yes
    cmp     cx, 'a'
    jb      @@chk_us
    cmp     cx, 'z'
    jbe     @@yes
@@chk_us:
    cmp     cx, '_'
    je      @@yes
    xor     eax, eax
    ret
@@yes:
    mov     eax, 1
    ret
IsIdentStartW ENDP

IsIdentContW PROC
    cmp     cx, 'A'
    jb      @@chk_dig
    cmp     cx, 'Z'
    jbe     @@yes
    cmp     cx, 'a'
    jb      @@chk_us
    cmp     cx, 'z'
    jbe     @@yes
@@chk_dig:
    cmp     cx, '0'
    jb      @@chk_dash
    cmp     cx, '9'
    jbe     @@yes
@@chk_dash:
    test    edx, edx
    jz      @@chk_us
    cmp     cx, '-'
    je      @@yes
@@chk_us:
    cmp     cx, '_'
    je      @@yes
    xor     eax, eax
    ret
@@yes:
    mov     eax, 1
    ret
IsIdentContW ENDP

MatchKeywordList PROC
    push    rbx
    push    rsi
    push    rdi
    test    r8, r8
    jz      @@no_match
    test    edx, edx
    jle     @@no_match

    mov     rsi, r8
@@kw_loop:
    movzx   eax, BYTE PTR [rsi]
    test    eax, eax
    jz      @@no_match
    xor     ebx, ebx
    mov     rdi, rcx
@@char_loop:
    movzx   eax, BYTE PTR [rsi + rbx]
    cmp     eax, '|'
    je      @@kw_end
    test    eax, eax
    jz      @@kw_end
    cmp     ebx, edx
    jge     @@skip_to_sep
    movzx   r10d, WORD PTR [rdi + rbx*2]
    test    r9d, r9d
    jz      @@cmp_exact
    cmp     eax, 'a'
    jb      @@no_up1
    cmp     eax, 'z'
    ja      @@no_up1
    sub     eax, 32
@@no_up1:
    cmp     r10d, 'a'
    jb      @@no_up2
    cmp     r10d, 'z'
    ja      @@no_up2
    sub     r10d, 32
@@no_up2:
@@cmp_exact:
    cmp     eax, r10d
    jne     @@skip_to_sep
    inc     ebx
    jmp     @@char_loop
@@kw_end:
    cmp     ebx, edx
    je      @@matched
@@skip_to_sep:
    movzx   eax, BYTE PTR [rsi + rbx]
    test    eax, eax
    jz      @@no_match
    cmp     eax, '|'
    je      @@adv_sep
    inc     ebx
    jmp     @@skip_to_sep
@@adv_sep:
    lea     rsi, [rsi + rbx + 1]
    jmp     @@kw_loop
@@matched:
    mov     eax, 1
    pop     rdi
    pop     rsi
    pop     rbx
    ret
@@no_match:
    xor     eax, eax
    pop     rdi
    pop     rsi
    pop     rbx
    ret
MatchKeywordList ENDP

; =============================================================================
; Syntax_TokenizeLineW(rcx=pLineW, edx=lineLen, r8d=langId, r9=pSpansOut, [rsp+20h]=maxSpans) -> eax=spanCount
; =============================================================================
Syntax_TokenizeLineW PROC FRAME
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
    ; 8 pushes = 64; +8 ret = 72; sub 48h -> 72 + 72 = 144 (16-byte aligned)
    sub     rsp, 48h
    .allocstack 48h
    .endprolog

    mov     eax, DWORD PTR [rsp + 0B0h]
    mov     DWORD PTR [rsp + 20h], eax      ; maxSpans
    mov     DWORD PTR [rsp + 24h], 0        ; inTag = 0
    mov     DWORD PTR [rsp + 28h], 0        ; spanCount = 0

    mov     rsi, rcx                        ; rsi = pLineW
    mov     r12d, edx                       ; r12d = lineLen
    mov     r14d, r8d                       ; r14d = langId
    mov     r15, r9                         ; r15 = pSpansOut (current write ptr)

    test    r12d, r12d
    jle     @@done
    cmp     r14d, LANG_PLAIN
    je      @@emit_plain_all
    cmp     r14d, LANG_MARKDOWN
    je      @@tok_markdown

    xor     ebx, ebx                        ; ebx = curIdx

@@tok_loop:
    cmp     ebx, r12d
    jge     @@done
    mov     eax, DWORD PTR [rsp + 28h]
    cmp     eax, DWORD PTR [rsp + 20h]
    jge     @@done

    movzx   eax, WORD PTR [rsi + rbx*2]

    cmp     r14d, LANG_XML
    je      @@chk_xml
    cmp     r14d, LANG_HTML
    jne     @@chk_slash_cmt
@@chk_xml:
    cmp     eax, '<'
    jne     @@chk_tag_end
    lea     ecx, [ebx + 3]
    cmp     ecx, r12d
    jge     @@chk_tag_start
    cmp     WORD PTR [rsi + rbx*2 + 2], '!'
    jne     @@chk_tag_start
    cmp     WORD PTR [rsi + rbx*2 + 4], '-'
    jne     @@chk_tag_start
    cmp     WORD PTR [rsi + rbx*2 + 6], '-'
    jne     @@chk_tag_start
    ; <!-- ... -->
    mov     edi, ebx
    add     ebx, 4
@@scan_hcmt:
    cmp     ebx, r12d
    jge     @@emit_hcmt
    lea     ecx, [ebx + 2]
    cmp     ecx, r12d
    jge     @@inc_hcmt
    cmp     WORD PTR [rsi + rbx*2], '-'
    jne     @@inc_hcmt
    cmp     WORD PTR [rsi + rbx*2 + 2], '-'
    jne     @@inc_hcmt
    cmp     WORD PTR [rsi + rbx*2 + 4], '>'
    jne     @@inc_hcmt
    add     ebx, 3
    jmp     @@emit_hcmt
@@inc_hcmt:
    inc     ebx
    jmp     @@scan_hcmt
@@emit_hcmt:
    mov     r13d, CLR_COMMENT
    jmp     @@emit_span

@@chk_tag_start:
    lea     ecx, [ebx + 1]
    cmp     ecx, r12d
    jge     @@emit_def_run
    movzx   edx, WORD PTR [rsi + rbx*2 + 2]
    cmp     edx, '/'
    je      @@is_tag
    cmp     edx, '?'
    je      @@is_tag
    cmp     edx, '!'
    je      @@is_tag
    mov     cx, dx
    call    IsIdentStartW
    test    eax, eax
    jz      @@emit_def_run
@@is_tag:
    mov     edi, ebx
    inc     ebx
    movzx   edx, WORD PTR [rsi + rbx*2]
    cmp     edx, '/'
    je      @@tag_pfx
    cmp     edx, '?'
    je      @@tag_pfx
    cmp     edx, '!'
    jne     @@tag_name
@@tag_pfx:
    inc     ebx
@@tag_name:
    cmp     ebx, r12d
    jge     @@emit_tag
    movzx   ecx, WORD PTR [rsi + rbx*2]
    cmp     ecx, ':'
    je      @@tag_ok
    cmp     ecx, '.'
    je      @@tag_ok
    mov     edx, 1
    call    IsIdentContW
    test    eax, eax
    jz      @@emit_tag
@@tag_ok:
    inc     ebx
    jmp     @@tag_name
@@emit_tag:
    mov     DWORD PTR [rsp + 24h], 1
    mov     r13d, CLR_TAG
    jmp     @@emit_span

@@chk_tag_end:
    cmp     DWORD PTR [rsp + 24h], 0
    je      @@chk_blazor_at
    cmp     eax, '>'
    je      @@do_tclose
    cmp     eax, '/'
    jne     @@chk_tattr
    lea     ecx, [ebx + 1]
    cmp     ecx, r12d
    jge     @@chk_tattr
    cmp     WORD PTR [rsi + rbx*2 + 2], '>'
    jne     @@chk_tattr
    mov     edi, ebx
    add     ebx, 2
    jmp     @@emit_tclose
@@do_tclose:
    mov     edi, ebx
    inc     ebx
@@emit_tclose:
    mov     DWORD PTR [rsp + 24h], 0
    mov     r13d, CLR_TAG
    jmp     @@emit_span

@@chk_tattr:
    cmp     eax, '"'
    je      @@do_dquote
    cmp     eax, 27h
    je      @@do_squote
    cmp     eax, ':'
    je      @@scan_attr
    cmp     eax, '@'
    je      @@scan_attr
    mov     cx, ax
    call    IsIdentStartW
    test    eax, eax
    jz      @@emit_def_one
@@scan_attr:
    mov     edi, ebx
    inc     ebx
@@attr_loop:
    cmp     ebx, r12d
    jge     @@emit_attr
    movzx   ecx, WORD PTR [rsi + rbx*2]
    cmp     ecx, ':'
    je      @@attr_ok
    cmp     ecx, '.'
    je      @@attr_ok
    mov     edx, 1
    call    IsIdentContW
    test    eax, eax
    jz      @@emit_attr
@@attr_ok:
    inc     ebx
    jmp     @@attr_loop
@@emit_attr:
    mov     r13d, CLR_ATTR
    jmp     @@emit_span

@@chk_blazor_at:
    cmp     r14d, LANG_HTML
    jne     @@chk_slash_cmt
    cmp     eax, '@'
    jne     @@chk_slash_cmt
    lea     ecx, [ebx + 1]
    cmp     ecx, r12d
    jge     @@emit_def_one
    movzx   ecx, WORD PTR [rsi + rbx*2 + 2]
    call    IsIdentStartW
    test    eax, eax
    jz      @@emit_def_one
    mov     edi, ebx
    add     ebx, 2
@@at_loop:
    cmp     ebx, r12d
    jge     @@emit_at
    movzx   ecx, WORD PTR [rsi + rbx*2]
    xor     edx, edx
    call    IsIdentContW
    test    eax, eax
    jz      @@emit_at
    inc     ebx
    jmp     @@at_loop
@@emit_at:
    mov     r13d, CLR_KEYWORD
    jmp     @@emit_span

@@chk_slash_cmt:
    cmp     eax, '/'
    jne     @@chk_hash_cmt
    cmp     r14d, LANG_XML
    je      @@chk_strings
    cmp     r14d, LANG_PYTHON
    je      @@chk_strings
    lea     ecx, [ebx + 1]
    cmp     ecx, r12d
    jge     @@chk_strings
    movzx   edx, WORD PTR [rsi + rbx*2 + 2]
    cmp     edx, '/'
    je      @@cmt_to_eol
    cmp     edx, '*'
    je      @@cmt_block
    jmp     @@chk_strings

@@chk_hash_cmt:
    cmp     r14d, LANG_PYTHON
    jne     @@chk_sql_cmt
    cmp     eax, '#'
    je      @@cmt_to_eol
    jmp     @@chk_strings

@@chk_sql_cmt:
    cmp     r14d, LANG_SQL
    jne     @@chk_strings
    cmp     eax, '-'
    jne     @@chk_strings
    lea     ecx, [ebx + 1]
    cmp     ecx, r12d
    jge     @@chk_strings
    cmp     WORD PTR [rsi + rbx*2 + 2], '-'
    jne     @@chk_strings

@@cmt_to_eol:
    mov     edi, ebx
    mov     ebx, r12d
    mov     r13d, CLR_COMMENT
    jmp     @@emit_span

@@cmt_block:
    mov     edi, ebx
    add     ebx, 2
@@blk_loop:
    cmp     ebx, r12d
    jge     @@blk_done
    lea     ecx, [ebx + 1]
    cmp     ecx, r12d
    jge     @@blk_inc
    cmp     WORD PTR [rsi + rbx*2], '*'
    jne     @@blk_inc
    cmp     WORD PTR [rsi + rbx*2 + 2], '/'
    jne     @@blk_inc
    add     ebx, 2
    jmp     @@blk_done
@@blk_inc:
    inc     ebx
    jmp     @@blk_loop
@@blk_done:
    mov     r13d, CLR_COMMENT
    jmp     @@emit_span

@@chk_strings:
    cmp     eax, '"'
    je      @@do_dquote
    cmp     eax, 27h
    je      @@do_squote
    cmp     r14d, LANG_JS
    je      @@chk_bt
    cmp     r14d, LANG_HTML
    jne     @@chk_num
@@chk_bt:
    cmp     eax, '`'
    jne     @@chk_num
    mov     ebp, '`'
    jmp     @@scan_str
@@do_squote:
    mov     ebp, 27h
    jmp     @@scan_str
@@do_dquote:
    mov     ebp, '"'
@@scan_str:
    mov     edi, ebx
    inc     ebx
@@str_loop:
    cmp     ebx, r12d
    jge     @@str_done
    movzx   eax, WORD PTR [rsi + rbx*2]
    cmp     eax, '\'
    jne     @@str_end_chk
    add     ebx, 2
    cmp     ebx, r12d
    jle     @@str_loop
    mov     ebx, r12d
    jmp     @@str_done
@@str_end_chk:
    cmp     eax, ebp
    je      @@str_inc_done
    inc     ebx
    jmp     @@str_loop
@@str_inc_done:
    inc     ebx
@@str_done:
    mov     r13d, CLR_STRING
    cmp     r14d, LANG_JSON
    jne     @@emit_span
    cmp     ebp, '"'
    jne     @@emit_span
    mov     ecx, ebx
@@peek_colon:
    cmp     ecx, r12d
    jge     @@emit_span
    movzx   eax, WORD PTR [rsi + rcx*2]
    cmp     eax, ' '
    je      @@pk_nx
    cmp     eax, 09h
    je      @@pk_nx
    cmp     eax, ':'
    jne     @@emit_span
    mov     r13d, CLR_ATTR
    jmp     @@emit_span
@@pk_nx:
    inc     ecx
    jmp     @@peek_colon

@@chk_num:
    cmp     eax, '0'
    jb      @@chk_id
    cmp     eax, '9'
    ja      @@chk_id
    mov     edi, ebx
    inc     ebx
@@num_loop:
    cmp     ebx, r12d
    jge     @@emit_num
    movzx   eax, WORD PTR [rsi + rbx*2]
    cmp     eax, '0'
    jb      @@num_dot
    cmp     eax, '9'
    jbe     @@num_ok
@@num_dot:
    cmp     eax, '.'
    je      @@num_ok
    cmp     eax, 'x'
    je      @@num_ok
    cmp     eax, 'X'
    je      @@num_ok
    cmp     eax, 'a'
    jb      @@num_hexU
    cmp     eax, 'f'
    jbe     @@num_ok
@@num_hexU:
    cmp     eax, 'A'
    jb      @@emit_num
    cmp     eax, 'F'
    ja      @@emit_num
@@num_ok:
    inc     ebx
    jmp     @@num_loop
@@emit_num:
    mov     r13d, CLR_NUMBER
    jmp     @@emit_span

@@chk_id:
    mov     cx, ax
    call    IsIdentStartW
    test    eax, eax
    jz      @@emit_def_one

    mov     edi, ebx
    inc     ebx
    xor     ebp, ebp
    cmp     r14d, LANG_CSS
    sete    bpl
@@id_loop:
    cmp     ebx, r12d
    jge     @@id_done
    movzx   ecx, WORD PTR [rsi + rbx*2]
    mov     edx, ebp
    call    IsIdentContW
    test    eax, eax
    jz      @@id_done
    inc     ebx
    jmp     @@id_loop

@@id_done:
    xor     r9d, r9d
    cmp     r14d, LANG_JSON
    je      @@kw_j
    cmp     r14d, LANG_CSHARP
    je      @@kw_cs
    cmp     r14d, LANG_PYTHON
    je      @@kw_py
    cmp     r14d, LANG_JS
    je      @@kw_js
    cmp     r14d, LANG_SQL
    je      @@kw_sq
    cmp     r14d, LANG_CSS
    je      @@kw_c
    cmp     r14d, LANG_HTML
    je      @@kw_h
    cmp     r14d, LANG_JAVA
    je      @@kw_java
    cmp     r14d, LANG_C
    je      @@kw_clang
    cmp     r14d, LANG_CPP
    je      @@kw_cpp
    cmp     r14d, LANG_RUST
    je      @@kw_rust
    mov     r13d, CLR_DEFAULT
    jmp     @@emit_span

@@kw_j:
    lea     r8, kw_json
    jmp     @@do_kw
@@kw_cs:
    lea     r8, kw_csharp
    jmp     @@do_kw
@@kw_py:
    lea     r8, kw_python
    jmp     @@do_kw
@@kw_js:
    lea     r8, kw_js
    jmp     @@do_kw
@@kw_sq:
    lea     r8, kw_sql
    mov     r9d, 1
    jmp     @@do_kw
@@kw_c:
    lea     r8, kw_css
    jmp     @@do_kw
@@kw_h:
    lea     r8, kw_html_mix
    jmp     @@do_kw
@@kw_java:
    lea     r8, kw_java
    jmp     @@do_kw
@@kw_clang:
    lea     r8, kw_c
    jmp     @@do_kw
@@kw_cpp:
    lea     r8, kw_cpp
    jmp     @@do_kw
@@kw_rust:
    lea     r8, kw_rust

@@do_kw:
    lea     rcx, [rsi + rdi*2]
    mov     edx, ebx
    sub     edx, edi
    call    MatchKeywordList
    mov     r13d, CLR_DEFAULT
    test    eax, eax
    jz      @@emit_span
    mov     r13d, CLR_KEYWORD
    cmp     r14d, LANG_CSS
    jne     @@emit_span
    mov     r13d, CLR_ATTR
    jmp     @@emit_span

@@emit_def_run:
@@emit_def_one:
    mov     edi, ebx
    inc     ebx
    mov     r13d, CLR_DEFAULT

@@emit_span:
    mov     eax, DWORD PTR [rsp + 28h]
    test    eax, eax
    jz      @@push_new
    cmp     DWORD PTR [r15 - SIZEOF HL_SPAN + HL_SPAN.colorRef], r13d
    jne     @@push_new
    mov     edx, ebx
    sub     edx, edi
    add     DWORD PTR [r15 - SIZEOF HL_SPAN + HL_SPAN.spanLen], edx
    jmp     @@tok_loop

@@push_new:
    mov     DWORD PTR [r15 + HL_SPAN.startCol], edi
    mov     edx, ebx
    sub     edx, edi
    mov     DWORD PTR [r15 + HL_SPAN.spanLen], edx
    mov     DWORD PTR [r15 + HL_SPAN.colorRef], r13d
    add     r15, SIZEOF HL_SPAN
    inc     DWORD PTR [rsp + 28h]
    jmp     @@tok_loop


@@tok_markdown:
    xor     ebx, ebx
@@md_skip_sp:
    cmp     ebx, r12d
    jge     @@emit_plain_all
    movzx   eax, WORD PTR [rsi + rbx*2]
    cmp     eax, ' '
    je      @@md_sp_nx
    cmp     eax, 9
    jne     @@md_chk_line
@@md_sp_nx:
    inc     ebx
    jmp     @@md_skip_sp
@@md_chk_line:
    cmp     eax, '#'
    je      @@md_line_kw
    cmp     eax, '>'
    je      @@md_line_cmt
    cmp     eax, '`'
    jne     @@md_inline_start
    lea     ecx, [ebx + 2]
    cmp     ecx, r12d
    jge     @@md_inline_start
    cmp     WORD PTR [rsi + rbx*2 + 2], '`'
    jne     @@md_inline_start
    cmp     WORD PTR [rsi + rbx*2 + 4], '`'
    je      @@md_line_cmt
    jmp     @@md_inline_start

@@md_line_kw:
    mov     DWORD PTR [r15 + HL_SPAN.startCol], 0
    mov     DWORD PTR [r15 + HL_SPAN.spanLen], r12d
    mov     DWORD PTR [r15 + HL_SPAN.colorRef], CLR_KEYWORD
    mov     DWORD PTR [rsp + 28h], 1
    jmp     @@done
@@md_line_cmt:
    mov     DWORD PTR [r15 + HL_SPAN.startCol], 0
    mov     DWORD PTR [r15 + HL_SPAN.spanLen], r12d
    mov     DWORD PTR [r15 + HL_SPAN.colorRef], CLR_COMMENT
    mov     DWORD PTR [rsp + 28h], 1
    jmp     @@done

@@md_inline_start:
    xor     ebx, ebx
@@md_in_lp:
    cmp     ebx, r12d
    jge     @@done
    mov     eax, DWORD PTR [rsp + 28h]
    cmp     eax, DWORD PTR [rsp + 20h]
    jge     @@done
    movzx   eax, WORD PTR [rsi + rbx*2]
    cmp     eax, '`'
    je      @@md_in_code
    cmp     eax, '*'
    je      @@md_in_bold
    cmp     eax, '['
    je      @@md_in_link
    mov     edi, ebx
    inc     ebx
@@md_in_pl:
    cmp     ebx, r12d
    jge     @@md_emit_pl
    movzx   eax, WORD PTR [rsi + rbx*2]
    cmp     eax, '`'
    je      @@md_emit_pl
    cmp     eax, '*'
    je      @@md_emit_pl
    cmp     eax, '['
    je      @@md_emit_pl
    inc     ebx
    jmp     @@md_in_pl
@@md_emit_pl:
    mov     ecx, ebx
    sub     ecx, edi
    mov     DWORD PTR [r15 + HL_SPAN.startCol], edi
    mov     DWORD PTR [r15 + HL_SPAN.spanLen], ecx
    mov     DWORD PTR [r15 + HL_SPAN.colorRef], CLR_DEFAULT
    add     r15, SIZEOF HL_SPAN
    inc     DWORD PTR [rsp + 28h]
    jmp     @@md_in_lp

@@md_in_code:
    mov     edi, ebx
    inc     ebx
@@md_ic_lp:
    cmp     ebx, r12d
    jge     @@md_ic_emit
    cmp     WORD PTR [rsi + rbx*2], '`'
    je      @@md_ic_end
    inc     ebx
    jmp     @@md_ic_lp
@@md_ic_end:
    inc     ebx
@@md_ic_emit:
    mov     ecx, ebx
    sub     ecx, edi
    mov     DWORD PTR [r15 + HL_SPAN.startCol], edi
    mov     DWORD PTR [r15 + HL_SPAN.spanLen], ecx
    mov     DWORD PTR [r15 + HL_SPAN.colorRef], CLR_STRING
    add     r15, SIZEOF HL_SPAN
    inc     DWORD PTR [rsp + 28h]
    jmp     @@md_in_lp

@@md_in_bold:
    mov     edi, ebx
    lea     ecx, [ebx + 1]
    cmp     ecx, r12d
    jge     @@md_b_one
    cmp     WORD PTR [rsi + rbx*2 + 2], '*'
    jne     @@md_b_one
    add     ebx, 2
@@md_ib_lp:
    cmp     ebx, r12d
    jge     @@md_ib_emit
    lea     ecx, [ebx + 1]
    cmp     ecx, r12d
    jge     @@md_ib_inc
    cmp     WORD PTR [rsi + rbx*2], '*'
    jne     @@md_ib_inc
    cmp     WORD PTR [rsi + rbx*2 + 2], '*'
    jne     @@md_ib_inc
    add     ebx, 2
    jmp     @@md_ib_emit
@@md_ib_inc:
    inc     ebx
    jmp     @@md_ib_lp
@@md_ib_emit:
    mov     ecx, ebx
    sub     ecx, edi
    mov     DWORD PTR [r15 + HL_SPAN.startCol], edi
    mov     DWORD PTR [r15 + HL_SPAN.spanLen], ecx
    mov     DWORD PTR [r15 + HL_SPAN.colorRef], CLR_NUMBER
    add     r15, SIZEOF HL_SPAN
    inc     DWORD PTR [rsp + 28h]
    jmp     @@md_in_lp
@@md_b_one:
    inc     ebx
    mov     DWORD PTR [r15 + HL_SPAN.startCol], edi
    mov     DWORD PTR [r15 + HL_SPAN.spanLen], 1
    mov     DWORD PTR [r15 + HL_SPAN.colorRef], CLR_TAG
    add     r15, SIZEOF HL_SPAN
    inc     DWORD PTR [rsp + 28h]
    jmp     @@md_in_lp

@@md_in_link:
    mov     edi, ebx
    inc     ebx
@@md_il_lp:
    cmp     ebx, r12d
    jge     @@md_il_emit
    movzx   eax, WORD PTR [rsi + rbx*2]
    cmp     eax, ']'
    je      @@md_il_rb
    inc     ebx
    jmp     @@md_il_lp
@@md_il_rb:
    inc     ebx
    cmp     ebx, r12d
    jge     @@md_il_emit
    cmp     WORD PTR [rsi + rbx*2], '('
    jne     @@md_il_emit
    inc     ebx
@@md_il_p2:
    cmp     ebx, r12d
    jge     @@md_il_emit
    cmp     WORD PTR [rsi + rbx*2], ')'
    je      @@md_il_end
    inc     ebx
    jmp     @@md_il_p2
@@md_il_end:
    inc     ebx
@@md_il_emit:
    mov     ecx, ebx
    sub     ecx, edi
    mov     DWORD PTR [r15 + HL_SPAN.startCol], edi
    mov     DWORD PTR [r15 + HL_SPAN.spanLen], ecx
    mov     DWORD PTR [r15 + HL_SPAN.colorRef], CLR_ATTR
    add     r15, SIZEOF HL_SPAN
    inc     DWORD PTR [rsp + 28h]
    jmp     @@md_in_lp

@@emit_plain_all:
    mov     DWORD PTR [r15 + HL_SPAN.startCol], 0
    mov     DWORD PTR [r15 + HL_SPAN.spanLen], r12d
    mov     DWORD PTR [r15 + HL_SPAN.colorRef], CLR_DEFAULT
    mov     DWORD PTR [rsp + 28h], 1

@@done:
    mov     eax, DWORD PTR [rsp + 28h]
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
Syntax_TokenizeLineW ENDP

END
