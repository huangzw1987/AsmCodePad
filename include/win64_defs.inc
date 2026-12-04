; =============================================================================
; =============================================================================

CS_HREDRAW                  EQU 0002h
CS_VREDRAW                  EQU 0001h
CS_DBLCLKS                  EQU 0008h
WS_OVERLAPPEDWINDOW         EQU 00CF0000h
WS_VSCROLL                  EQU 00200000h
WS_HSCROLL                  EQU 00100000h
SW_SHOW                     EQU 5
SM_CXSCREEN                 EQU 0
SM_CYSCREEN                 EQU 1

WM_DESTROY                  EQU 0002h
WM_SIZE                     EQU 0005h
WM_SETFOCUS                 EQU 0007h
WM_KILLFOCUS                EQU 0008h
WM_PAINT                    EQU 000Fh
WM_CLOSE                    EQU 0010h
WM_ERASEBKGND               EQU 0014h
WM_KEYDOWN                  EQU 0100h
WM_CHAR                     EQU 0102h
WM_INITDIALOG               EQU 0110h
WM_COMMAND                  EQU 0111h
WM_TIMER                    EQU 0113h
WM_HSCROLL                  EQU 0114h
WM_VSCROLL                  EQU 0115h
WM_MOUSEMOVE                EQU 0200h
WM_SETCURSOR                EQU 0020h
WM_LBUTTONDOWN              EQU 0201h
WM_LBUTTONUP                EQU 0202h
WM_LBUTTONDBLCLK            EQU 0203h
WM_RBUTTONUP                EQU 0205h
WM_MOUSEWHEEL               EQU 020Ah
WM_DROPFILES                EQU 0233h
WM_IME_STARTCOMPOSITION     EQU 010Dh
WM_IME_COMPOSITION          EQU 010Fh
WM_SETFONT                  EQU 0030h
WM_CTLCOLORSTATIC           EQU 0138h
WS_CHILD                    EQU 40000000h
WS_VISIBLE                  EQU 10000000h
WS_BORDER                   EQU 00800000h
WS_TABSTOP                  EQU 00010000h
WS_CLIPSIBLINGS             EQU 04000000h
WS_CLIPCHILDREN             EQU 02000000h
ES_AUTOHSCROLL              EQU 0080h
BS_PUSHBUTTON               EQU 00000000h
BS_AUTOCHECKBOX             EQU 00000003h
BS_PUSHLIKE                 EQU 00001000h
SW_HIDE                     EQU 0
VK_ESCAPE                   EQU 1Bh
DT_CALCRECT                 EQU 00000400h
DT_EXPANDTABS               EQU 00000040h
DT_TABSTOP                  EQU 00000080h
DT_NOPREFIX                 EQU 00000800h
CFS_POINT                   EQU 0002h
CFS_CANDIDATEPOS            EQU 0040h
IDC_BTN_FINDCLOSE           EQU 2008
IDC_BTN_TOGGLEREPL          EQU 2009

SB_HORZ                     EQU 0
SB_VERT                     EQU 1
SB_LINEUP                   EQU 0
SB_LINELEFT                 EQU 0
SB_LINEDOWN                 EQU 1
SB_LINERIGHT                EQU 1
SB_PAGEUP                   EQU 2
SB_PAGELEFT                 EQU 2
SB_PAGEDOWN                 EQU 3
SB_PAGERIGHT                EQU 3
SB_THUMBPOSITION            EQU 4
SB_THUMBTRACK               EQU 5
SB_TOP                      EQU 6
SB_BOTTOM                   EQU 7
SIF_RANGE                   EQU 0001h
SIF_PAGE                    EQU 0002h
SIF_POS                     EQU 0004h
SIF_TRACKPOS                EQU 0010h
SIF_ALL                     EQU 0017h

CF_UNICODETEXT              EQU 13
GMEM_MOVEABLE               EQU 0002h

TIMER_CARET                 EQU 102

VK_BACK                     EQU 08h
VK_TAB                      EQU 09h
VK_RETURN                   EQU 0Dh
VK_SHIFT                    EQU 10h
VK_CONTROL                  EQU 11h
VK_MENU                     EQU 12h         ; Alt
VK_PRIOR                    EQU 21h         ; PageUp
VK_NEXT                     EQU 22h         ; PageDown
VK_END                      EQU 23h
VK_HOME                     EQU 24h
VK_LEFT                     EQU 25h
VK_UP                       EQU 26h
VK_RIGHT                    EQU 27h
VK_DOWN                     EQU 28h
VK_DELETE                   EQU 2Eh
VK_A                        EQU 41h
VK_C                        EQU 43h
VK_F                        EQU 46h
VK_G                        EQU 47h
VK_H                        EQU 48h
VK_N                        EQU 4Eh
VK_O                        EQU 4Fh
VK_S                        EQU 53h
VK_V                        EQU 56h
VK_X                        EQU 58h
VK_Y                        EQU 59h
VK_Z                        EQU 5Ah
VK_M                        EQU 4Dh
VK_F3                       EQU 72h

IDD_FINDREPLACE             EQU 201
IDD_GOTOLINE                EQU 202
IDD_SETTINGS                EQU 203
IDC_CHK_FOLDING             EQU 2201
IDC_CHK_SETWRAP             EQU 2202
IDC_RAD_TAB2                EQU 2203
IDC_RAD_TAB4                EQU 2204
IDC_RAD_THEME_LIGHT         EQU 2205
IDC_RAD_THEME_DARK          EQU 2206
IDC_RAD_THEME_WARM          EQU 2207
IDC_BTN_SETFONT             EQU 2208
IDC_CHK_GUIDES              EQU 2209
IDC_BTN_REG_ASSOC           EQU 2210
IDC_BTN_UNREG_ASSOC         EQU 2211
IDC_GRP_EDIT                EQU 2220
IDC_GRP_TAB                 EQU 2221
IDC_GRP_THEME               EQU 2222
IDC_GRP_ASSOC               EQU 2223
IDC_CHK_AS_TXT              EQU 2230
IDC_CHK_AS_JSON             EQU 2231
IDC_CHK_AS_XML              EQU 2232
IDC_CHK_AS_CODE             EQU 2233
IDC_CHK_AS_SQL              EQU 2234
IDC_CHK_AS_WEB              EQU 2235
IDM_VIEW_SETTINGS           EQU 5005
IDM_VIEW_MD_PREVIEW         EQU 5016
IDM_UILANG_ZH               EQU 6001
IDM_UILANG_EN               EQU 6002
IDM_UILANG_JA               EQU 6003
IDM_UILANG_FR               EQU 6004
IDM_UILANG_DE               EQU 6005
IDM_UILANG_ES               EQU 6006
IDM_HELP_USAGE              EQU 6010
IDM_HELP_ABOUT              EQU 6011
BS_OWNERDRAW                EQU 0000000Bh
WM_DRAWITEM                 EQU 002Bh
WM_CTLCOLOREDIT             EQU 0133h
ODS_SELECTED                EQU 0001h
IDOK                        EQU 1
IDCANCEL                    EQU 2
IDC_EDT_FIND                EQU 2001
IDC_EDT_REPLACE             EQU 2002
IDC_CHK_CASE                EQU 2003
IDC_CHK_REGEX               EQU 2004
IDC_BTN_FINDNEXT            EQU 2005
IDC_BTN_REPLACE             EQU 2006
IDC_BTN_REPLACEALL          EQU 2007
IDC_EDT_LINENUM             EQU 2101
BST_CHECKED                 EQU 1

IDM_FILE_NEW                EQU 1001
IDM_FILE_OPEN               EQU 1002
IDM_FILE_SAVE               EQU 1003
IDM_FILE_SAVEAS             EQU 1004
IDM_FILE_EXIT               EQU 1005

IDM_EDIT_FIND               EQU 2001
IDM_EDIT_REPLACE            EQU 2002
IDM_EDIT_GOTO               EQU 2003
IDM_EDIT_FORMAT             EQU 2004
IDM_EDIT_MINIFY_JSON        EQU 2005
IDM_EDIT_WRAP               EQU 2006
IDM_EDIT_UNDO               EQU 2010
IDM_EDIT_REDO               EQU 2011
IDM_EDIT_CUT                EQU 2012
IDM_EDIT_COPY               EQU 2013
IDM_EDIT_PASTE              EQU 2014
IDM_EDIT_SELALL             EQU 2015
TPM_RIGHTBUTTON             EQU 0002h
HKEY_CURRENT_USER           EQU 80000001h
KEY_READ                    EQU 00020019h
KEY_WRITE                   EQU 00020006h
REG_NONE                    EQU 0
REG_SZ                      EQU 1
REG_EXPAND_SZ               EQU 2
REG_DWORD                   EQU 4

IDM_ENC_REOPEN_UTF8         EQU 3001
IDM_ENC_REOPEN_UTF8BOM      EQU 3002
IDM_ENC_REOPEN_GBK          EQU 3003
IDM_ENC_REOPEN_UTF16        EQU 3004
IDM_ENC_SAVE_UTF8           EQU 3011
IDM_ENC_SAVE_UTF8BOM        EQU 3012
IDM_ENC_SAVE_GBK            EQU 3013
IDM_ENC_SAVE_UTF16          EQU 3014

IDM_LANG_AUTO               EQU 4000
IDM_LANG_PLAIN              EQU 4001
IDM_LANG_JSON               EQU 4002
IDM_LANG_XML                EQU 4003
IDM_LANG_HTML               EQU 4004
IDM_LANG_CSHARP             EQU 4005
IDM_LANG_PYTHON             EQU 4006
IDM_LANG_JS                 EQU 4007
IDM_LANG_SQL                EQU 4008
IDM_LANG_CSS                EQU 4009
IDM_LANG_JAVA               EQU 4010
IDM_LANG_C                  EQU 4011
IDM_LANG_CPP                EQU 4012
IDM_LANG_RUST               EQU 4013
IDM_LANG_MARKDOWN           EQU 4014

IDM_VIEW_FONT               EQU 5001
IDM_VIEW_ZOOM_IN            EQU 5002
IDM_VIEW_ZOOM_OUT           EQU 5003
IDM_VIEW_ZOOM_RESET         EQU 5004
VK_0                        EQU 30h
VK_OEM_PLUS                 EQU 0BBh
VK_OEM_MINUS                EQU 0BDh
CF_SCREENFONTS              EQU 00000001h
CF_INITTOLOGFONTSTRUCT      EQU 00000040h

MF_STRING                   EQU 00000000h
MF_POPUP                    EQU 00000010h
MF_SEPARATOR                EQU 00000800h
MF_CHECKED                  EQU 00000008h
MF_UNCHECKED                EQU 00000000h

OFN_FILEMUSTEXIST           EQU 00001000h
OFN_PATHMUSTEXIST           EQU 00000800h
OFN_OVERWRITEPROMPT         EQU 00000002h
OFN_EXPLORER                EQU 00080000h
OFN_HIDEREADONLY            EQU 00000004h

GENERIC_READ                EQU 80000000h
GENERIC_WRITE               EQU 40000000h
FILE_SHARE_READ             EQU 00000001h
OPEN_EXISTING               EQU 3
CREATE_ALWAYS               EQU 2
FILE_ATTRIBUTE_NORMAL       EQU 00000080h
INVALID_HANDLE_VALUE        EQU -1

MEM_COMMIT                  EQU 00001000h
MEM_RESERVE                 EQU 00002000h
MEM_RELEASE                 EQU 00008000h
PAGE_READWRITE              EQU 04h

CP_UTF8                     EQU 65001
CP_GBK                      EQU 936
MB_ERR_INVALID_CHARS        EQU 00000008h
MB_OK                       EQU 00000000h
MB_ICONINFORMATION          EQU 00000040h
MB_ICONERROR                EQU 00000010h
MB_YESNOCANCEL              EQU 00000003h
MB_ICONWARNING              EQU 00000030h
IDYES                       EQU 6
IDNO                        EQU 7

IDC_ARROW                   EQU 32512
IDC_IBEAM                   EQU 32513
IDC_HAND                    EQU 32649
IDC_SIZEWE                  EQU 32644
DC_BRUSH                    EQU 18
IDI_APPLICATION             EQU 32512
IDI_APPICON                 EQU 101
IMAGE_ICON                  EQU 1
TRANSPARENT                 EQU 1
SRCCOPY                     EQU 00CC0020h
DT_CENTER                   EQU 00000001h
DT_RIGHT                    EQU 00000002h
DT_END_ELLIPSIS             EQU 00008000h
DT_LEFT                     EQU 00000000h
DT_VCENTER                  EQU 00000004h
DT_SINGLELINE               EQU 00000020h
FW_NORMAL                   EQU 400
DEFAULT_CHARSET             EQU 1
CLEARTYPE_QUALITY           EQU 5
PS_SOLID                    EQU 0
PS_DOT                      EQU 2

POINT STRUCT
    ptX                     SDWORD ?
    ptY                     SDWORD ?
POINT ENDS

RECT STRUCT
    left                    SDWORD ?
    top                     SDWORD ?
    right                   SDWORD ?
    bottom                  SDWORD ?
RECT ENDS

SCROLLINFO STRUCT
    cbSize                  DWORD ?
    fMask                   DWORD ?
    nMin                    SDWORD ?
    nMax                    SDWORD ?
    nPage                   DWORD ?
    nPos                    SDWORD ?
    nTrackPos               SDWORD ?
SCROLLINFO ENDS

TEXTMETRICW STRUCT
    tmHeight                SDWORD ?
    tmAscent                SDWORD ?
    tmDescent               SDWORD ?
    tmInternalLeading       SDWORD ?
    tmExternalLeading       SDWORD ?
    tmAveCharWidth          SDWORD ?
    tmMaxCharWidth          SDWORD ?
    tmWeight                SDWORD ?
    tmOverhang              SDWORD ?
    tmDigitizedAspectX      SDWORD ?
    tmDigitizedAspectY      SDWORD ?
    tmFirstChar             WORD ?
    tmLastChar              WORD ?
    tmDefaultChar           WORD ?
    tmBreakChar             WORD ?
    tmItalic                BYTE ?
    tmUnderlined            BYTE ?
    tmStruckOut             BYTE ?
    tmPitchAndFamily        BYTE ?
    tmCharSet               BYTE ?
    _pad0                   BYTE 3 DUP(?)
TEXTMETRICW ENDS

WNDCLASSEXW STRUCT
    cbSize                  DWORD ?
    style                   DWORD ?
    lpfnWndProc             QWORD ?
    cbClsExtra              DWORD ?
    cbWndExtra              DWORD ?
    hInstance               QWORD ?
    hIcon                   QWORD ?
    hCursor                 QWORD ?
    hbrBackground           QWORD ?
    lpszMenuName            QWORD ?
    lpszClassName           QWORD ?
    hIconSm                 QWORD ?
WNDCLASSEXW ENDS

MSG STRUCT
    hwnd                    QWORD ?
    message                 DWORD ?
    _pad0                   DWORD ?
    wParam                  QWORD ?
    lParam                  QWORD ?
    time                    DWORD ?
    pt                      POINT <>
    _pad1                   DWORD ?
MSG ENDS


DRAWITEMSTRUCT STRUCT
    CtlType                 DWORD ?
    CtlID                   DWORD ?
    itemID                  DWORD ?
    itemAction              DWORD ?
    itemState               DWORD ?
    _pad0                   DWORD ?
    hwndItem                QWORD ?
    hDC                     QWORD ?
    rcItem                  RECT <>
    itemData                QWORD ?
DRAWITEMSTRUCT ENDS

PAINTSTRUCT STRUCT
    hdc                     QWORD ?
    fErase                  DWORD ?
    rcPaint                 RECT <>
    fRestore                DWORD ?
    fIncUpdate              DWORD ?
    rgbReserved             BYTE 32 DUP(?)
    _pad0                   DWORD ?
PAINTSTRUCT ENDS



COMPOSITIONFORM STRUCT
    dwStyle                 DWORD ?
    ptCurrentPos            POINT <>
    rcArea                  RECT <>
COMPOSITIONFORM ENDS

CANDIDATEFORM STRUCT
    dwIndex                 DWORD ?
    dwStyle                 DWORD ?
    ptCurrentPos            POINT <>
    rcArea                  RECT <>
CANDIDATEFORM ENDS

SIZEL_W STRUCT
    szCx                    SDWORD ?
    szCy                    SDWORD ?
SIZEL_W ENDS

LOGFONTW STRUCT
    lfHeight                SDWORD ?
    lfWidth                 SDWORD ?
    lfEscapement            SDWORD ?
    lfOrientation           SDWORD ?
    lfWeight                SDWORD ?
    lfItalic                BYTE ?
    lfUnderline             BYTE ?
    lfStrikeOut             BYTE ?
    lfCharSet               BYTE ?
    lfOutPrecision          BYTE ?
    lfClipPrecision         BYTE ?
    lfQuality               BYTE ?
    lfPitchAndFamily        BYTE ?
    lfFaceName              WORD 32 DUP(?)
LOGFONTW ENDS

CHOOSEFONT_T STRUCT
    lStructSize             DWORD ?
    _pad0                   DWORD ?
    hwndOwner               QWORD ?
    hDC                     QWORD ?
    lpLogFont               QWORD ?
    iPointSize              SDWORD ?
    Flags                   DWORD ?
    rgbColors               DWORD ?
    _pad1                   DWORD ?
    lCustData               QWORD ?
    lpfnHook                QWORD ?
    lpTemplateName          QWORD ?
    hInstance               QWORD ?
    lpszStyle               QWORD ?
    nFontType               WORD ?
    _pad2                   WORD ?
    nSizeMin                SDWORD ?
    nSizeMax                SDWORD ?
    _pad3                   DWORD ?
CHOOSEFONT_T ENDS

OPENFILENAMEW STRUCT
    lStructSize             DWORD ?
    _pad0                   DWORD ?
    hwndOwner               QWORD ?
    hInstance               QWORD ?
    lpstrFilter             QWORD ?
    lpstrCustomFilter       QWORD ?
    nMaxCustFilter          DWORD ?
    nFilterIndex            DWORD ?
    lpstrFile               QWORD ?
    nMaxFile                DWORD ?
    _pad1                   DWORD ?
    lpstrFileTitle          QWORD ?
    nMaxFileTitle           DWORD ?
    _pad2                   DWORD ?
    lpstrInitialDir         QWORD ?
    lpstrTitle              QWORD ?
    Flags                   DWORD ?
    nFileOffset             WORD ?
    nFileExtension          WORD ?
    lpstrDefExt             QWORD ?
    lCustData               QWORD ?
    lpfnHook                QWORD ?
    lpTemplateName          QWORD ?
    pvReserved              QWORD ?
    dwReserved              DWORD ?
    FlagsEx                 DWORD ?
OPENFILENAMEW ENDS

EXTERN GetModuleHandleW:PROC
EXTERN GetCommandLineW:PROC
EXTERN ExitProcess:PROC
EXTERN VirtualAlloc:PROC
EXTERN VirtualFree:PROC
EXTERN LocalFree:PROC
EXTERN GlobalAlloc:PROC
EXTERN GlobalLock:PROC
EXTERN GlobalUnlock:PROC
EXTERN CreateFileW:PROC
EXTERN GetFileSizeEx:PROC
EXTERN ReadFile:PROC
EXTERN WriteFile:PROC
EXTERN CloseHandle:PROC
EXTERN MultiByteToWideChar:PROC
EXTERN WideCharToMultiByte:PROC
EXTERN lstrlenW:PROC
EXTERN lstrcpyW:PROC
EXTERN lstrcatW:PROC
EXTERN lstrcmpiW:PROC
EXTERN wsprintfW:PROC

EXTERN RegisterClassExW:PROC
EXTERN CreateWindowExW:PROC
EXTERN ShowWindow:PROC
EXTERN UpdateWindow:PROC
EXTERN GetMessageW:PROC
EXTERN TranslateMessage:PROC
EXTERN DispatchMessageW:PROC
EXTERN DefWindowProcW:PROC
EXTERN PostQuitMessage:PROC
EXTERN SendMessageW:PROC
EXTERN InvalidateRect:PROC
EXTERN BeginPaint:PROC
EXTERN EndPaint:PROC
EXTERN GetDC:PROC
EXTERN ReleaseDC:PROC
EXTERN GetSystemMetrics:PROC
EXTERN LoadCursorW:PROC
EXTERN SetCursor:PROC
EXTERN GetStockObject:PROC
EXTERN SetDCBrushColor:PROC
EXTERN LoadImageW:PROC
EXTERN SetFocus:PROC
EXTERN SetWindowTextW:PROC
EXTERN GetWindowTextW:PROC
EXTERN MessageBoxW:PROC
EXTERN SetTimer:PROC
EXTERN KillTimer:PROC
EXTERN GetKeyState:PROC
EXTERN SetCapture:PROC
EXTERN ReleaseCapture:PROC
EXTERN SetScrollInfo:PROC
EXTERN GetScrollInfo:PROC
EXTERN OpenClipboard:PROC
EXTERN EmptyClipboard:PROC
EXTERN SetClipboardData:PROC
EXTERN GetClipboardData:PROC
EXTERN CloseClipboard:PROC
EXTERN CreateMenu:PROC
EXTERN CreatePopupMenu:PROC
EXTERN AppendMenuW:PROC
EXTERN SetMenu:PROC
EXTERN DrawMenuBar:PROC
EXTERN CheckMenuItem:PROC
EXTERN DialogBoxParamW:PROC
EXTERN CreateDialogParamW:PROC
EXTERN IsDialogMessageW:PROC
EXTERN DestroyWindow:PROC
EXTERN EndDialog:PROC
EXTERN GetDlgItemTextW:PROC
EXTERN SetDlgItemTextW:PROC
EXTERN GetWindowRect:PROC
EXTERN IsIconic:PROC
EXTERN RegDeleteValueW:PROC
EXTERN RegDeleteTreeW:PROC
EXTERN SHChangeNotify:PROC
EXTERN GetModuleFileNameW:PROC
EXTERN GetDlgItemInt:PROC
EXTERN CheckDlgButton:PROC
EXTERN IsDlgButtonChecked:PROC

EXTERN CreateFontW:PROC
EXTERN CreateSolidBrush:PROC
EXTERN CreatePen:PROC
EXTERN CreateCompatibleDC:PROC
EXTERN CreateCompatibleBitmap:PROC
EXTERN DeleteDC:PROC
EXTERN BitBlt:PROC
EXTERN SelectObject:PROC
EXTERN DeleteObject:PROC
EXTERN FillRect:PROC
EXTERN MoveToEx:PROC
EXTERN LineTo:PROC
EXTERN SetBkMode:PROC
EXTERN SetTextColor:PROC
EXTERN DrawTextW:PROC
EXTERN ExtTextOutW:PROC
EXTERN TextOutW:PROC
EXTERN GetTextMetricsW:PROC
EXTERN GetCharWidth32W:PROC
EXTERN GetTextExtentPoint32W:PROC
EXTERN CreateFontIndirectW:PROC
EXTERN SaveDC:PROC
EXTERN RestoreDC:PROC
EXTERN IntersectClipRect:PROC

EXTERN DragAcceptFiles:PROC
EXTERN DragQueryFileW:PROC
EXTERN DragFinish:PROC
EXTERN CommandLineToArgvW:PROC

EXTERN GetOpenFileNameW:PROC
EXTERN GetSaveFileNameW:PROC
EXTERN ChooseFontW:PROC

EXTERN MoveWindow:PROC
EXTERN ImmGetContext:PROC
EXTERN ImmReleaseContext:PROC
EXTERN ImmSetCompositionWindow:PROC
EXTERN ImmSetCandidateWindow:PROC
EXTERN ImmSetCompositionFontW:PROC

EXTERN CreateRoundRectRgn:PROC
EXTERN SetWindowRgn:PROC
EXTERN RoundRect:PROC
EXTERN TrackPopupMenu:PROC
EXTERN DestroyMenu:PROC
EXTERN ClientToScreen:PROC
EXTERN GetCursorPos:PROC
EXTERN ScreenToClient:PROC
EXTERN RegCreateKeyExW:PROC
EXTERN RegOpenKeyExW:PROC
EXTERN RegSetValueExW:PROC
EXTERN RegQueryValueExW:PROC
EXTERN RegCloseKey:PROC
