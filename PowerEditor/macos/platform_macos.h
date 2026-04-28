// This file is part of Notepad++ project
// Copyright (C)2024 Don HO <don.h@free.fr>

// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// at your option any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program.  If not, see <https://www.gnu.org/licenses/>.

// platform_macos.h
// Cross-platform type definitions and stubs for compiling Notepad++ on macOS (ARM).
// This header provides macOS-compatible definitions for the most-used Win32/Windows
// types and functions so that the cross-platform parts of the codebase can compile
// without modification on Apple Silicon.

#pragma once

#if defined(__APPLE__)

#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <string>
#include <stdexcept>

// ---------------------------------------------------------------------------
// Basic Windows primitive type aliases
// ---------------------------------------------------------------------------

typedef unsigned char       BYTE;
typedef unsigned short      WORD;
typedef unsigned int        DWORD;
typedef unsigned long long  ULONGLONG;
typedef long long           LONGLONG;
typedef long                LONG;
typedef int                 BOOL;
typedef void*               HANDLE;
typedef void*               HMODULE;
typedef void*               HINSTANCE;
typedef void*               HWND;
typedef void*               HMENU;
typedef void*               HDC;
typedef void*               HBITMAP;
typedef void*               HICON;
typedef void*               HBRUSH;
typedef void*               HCURSOR;
typedef void*               HFONT;
typedef void*               HPEN;
typedef void*               HRGN;
typedef void*               HGLOBAL;
typedef void*               HLOCAL;
typedef void*               HRSRC;
typedef void*               HKEY;
typedef HANDLE              HFILE;
typedef DWORD               COLORREF;
typedef uintptr_t           UINT_PTR;
typedef intptr_t            INT_PTR;
typedef uintptr_t           WPARAM;
typedef intptr_t            LPARAM;
typedef intptr_t            LRESULT;
typedef unsigned int        UINT;
typedef const wchar_t*      LPCWSTR;
typedef wchar_t*            LPWSTR;
typedef const char*         LPCSTR;
typedef char*               LPSTR;
typedef void*               LPVOID;
typedef const void*         LPCVOID;
typedef DWORD*              LPDWORD;
typedef BOOL*               LPBOOL;

typedef wchar_t             WCHAR;
typedef WCHAR               TCHAR;

#define TRUE  1
#define FALSE 0
#define NULL  nullptr

// ---------------------------------------------------------------------------
// RECT / POINT / SIZE
// ---------------------------------------------------------------------------

typedef struct tagRECT {
    LONG left;
    LONG top;
    LONG right;
    LONG bottom;
} RECT, *PRECT, *LPRECT;

typedef struct tagPOINT {
    LONG x;
    LONG y;
} POINT, *PPOINT, *LPPOINT;

typedef struct tagSIZE {
    LONG cx;
    LONG cy;
} SIZE, *PSIZE, *LPSIZE;

// ---------------------------------------------------------------------------
// Windows message constants (used for Scintilla notification compatibility)
// ---------------------------------------------------------------------------

#define WM_USER     0x0400
#define WM_COMMAND  0x0111
#define WM_NOTIFY   0x004E
#define WM_COPYDATA 0x004A

// ---------------------------------------------------------------------------
// Win32 calling convention macros (no-ops on macOS/clang)
// ---------------------------------------------------------------------------

#define WINAPI
#define CALLBACK
#define APIENTRY
#define PASCAL

// ---------------------------------------------------------------------------
// Minimal WNDCLASSEX / WNDPROC stubs (for code that references them)
// ---------------------------------------------------------------------------

typedef LRESULT (*WNDPROC)(HWND, UINT, WPARAM, LPARAM);

typedef struct tagWNDCLASSEX {
    UINT      cbSize;
    UINT      style;
    WNDPROC   lpfnWndProc;
    int       cbClsExtra;
    int       cbWndExtra;
    HINSTANCE hInstance;
    HICON     hIcon;
    HCURSOR   hCursor;
    HBRUSH    hbrBackground;
    LPCWSTR   lpszMenuName;
    LPCWSTR   lpszClassName;
    HICON     hIconSm;
} WNDCLASSEX, *PWNDCLASSEX, *LPWNDCLASSEX;

// ---------------------------------------------------------------------------
// COLORREF helpers
// ---------------------------------------------------------------------------

#define RGB(r,g,b) ((COLORREF)(((BYTE)(r)) | (((BYTE)(g))<<8) | (((BYTE)(b))<<16)))
#define GetRValue(rgb) ((BYTE)(rgb))
#define GetGValue(rgb) ((BYTE)(((WORD)(rgb)) >> 8))
#define GetBValue(rgb) ((BYTE)((rgb)>>16))

// ---------------------------------------------------------------------------
// String / Unicode helpers
// ---------------------------------------------------------------------------

// TEXT / _T macro for wide-string literals (use L prefix)
#ifndef TEXT
#define TEXT(x) L##x
#endif
#ifndef _T
#define _T(x)   L##x
#endif

// ---------------------------------------------------------------------------
// MAKEWORD / MAKELONG / HIWORD / LOWORD helpers
// ---------------------------------------------------------------------------

#define MAKEWORD(a, b) ((WORD)(((BYTE)((DWORD_PTR)(a) & 0xff)) | ((WORD)((BYTE)((DWORD_PTR)(b) & 0xff))) << 8))
#define MAKELONG(a, b) ((LONG)(((WORD)((DWORD_PTR)(a) & 0xffff)) | (((DWORD)((WORD)((DWORD_PTR)(b) & 0xffff))) << 16)))
#define LOWORD(l)      ((WORD)((DWORD_PTR)(l) & 0xffff))
#define HIWORD(l)      ((WORD)((DWORD_PTR)(l) >> 16))
#define LOBYTE(w)      ((BYTE)((DWORD_PTR)(w) & 0xff))
#define HIBYTE(w)      ((BYTE)((DWORD_PTR)(w) >> 8))
typedef uintptr_t DWORD_PTR;

// ---------------------------------------------------------------------------
// Common Windows error / success codes
// ---------------------------------------------------------------------------

#define S_OK           ((LONG)0L)
#define S_FALSE        ((LONG)1L)
#define E_FAIL         ((LONG)0x80004005L)
#define E_INVALIDARG   ((LONG)0x80070057L)
#define E_OUTOFMEMORY  ((LONG)0x8007000EL)
#define ERROR_SUCCESS  0UL

// ---------------------------------------------------------------------------
// Windows version constants (referenced in Parameters.cpp etc.)
// ---------------------------------------------------------------------------

typedef enum _winVer {
    WV_UNKNOWN,
    WV_WIN32S,
    WV_95,
    WV_98,
    WV_ME,
    WV_NT,
    WV_W2K,
    WV_XP,
    WV_S2003,
    WV_XPX64,
    WV_VISTA,
    WV_WIN7,
    WV_WIN8,
    WV_WIN81,
    WV_WIN10,
    WV_WIN11
} winVer;

// ---------------------------------------------------------------------------
// Stub inline functions replacing the most-called Win32 GDI/User calls.
// These are intentionally no-ops so the codebase can be compiled; the real
// Cocoa implementations live in AppDelegate.mm / NppCocoaWindow.mm.
// ---------------------------------------------------------------------------

inline BOOL  ShowWindow(HWND, int)                    { return FALSE; }
inline BOOL  UpdateWindow(HWND)                       { return FALSE; }
inline BOOL  InvalidateRect(HWND, const RECT*, BOOL)  { return FALSE; }
inline BOOL  MoveWindow(HWND, int, int, int, int, BOOL){ return FALSE; }
inline BOOL  GetClientRect(HWND, RECT* rc)            { if(rc) *rc={0,0,0,0}; return FALSE; }
inline BOOL  GetWindowRect(HWND, RECT* rc)            { if(rc) *rc={0,0,0,0}; return FALSE; }
inline BOOL  IsWindowVisible(HWND)                    { return FALSE; }
inline HWND  SetFocus(HWND h)                         { return h; }
inline BOOL  DestroyWindow(HWND)                      { return FALSE; }
inline int   MessageBox(HWND, LPCWSTR, LPCWSTR, UINT) { return 0; }
inline HWND  GetParent(HWND)                          { return nullptr; }
inline BOOL  EnableWindow(HWND, BOOL)                 { return FALSE; }
inline BOOL  SetWindowPos(HWND, HWND, int, int, int, int, UINT){ return FALSE; }
inline LRESULT SendMessage(HWND, UINT, WPARAM, LPARAM){ return 0; }
inline LRESULT PostMessage(HWND, UINT, WPARAM, LPARAM){ return 0; }
inline BOOL  PostQuitMessage(int)                     { return FALSE; }

// ---------------------------------------------------------------------------
// HMODULE / proc-address stubs
// ---------------------------------------------------------------------------

inline HMODULE GetModuleHandle(LPCWSTR) { return nullptr; }
inline void*   GetProcAddress(HMODULE, LPCSTR) { return nullptr; }

// ---------------------------------------------------------------------------
// Critical-section stub (single-threaded no-op on macOS prototype)
// ---------------------------------------------------------------------------

typedef struct _CRITICAL_SECTION { int reserved; } CRITICAL_SECTION;
inline void InitializeCriticalSection(CRITICAL_SECTION*) {}
inline void DeleteCriticalSection(CRITICAL_SECTION*)     {}
inline void EnterCriticalSection(CRITICAL_SECTION*)      {}
inline void LeaveCriticalSection(CRITICAL_SECTION*)      {}

// ---------------------------------------------------------------------------
// wprintf / wsprintf shims
// ---------------------------------------------------------------------------

#include <cwchar>
#define wsprintf swprintf

#endif // __APPLE__
