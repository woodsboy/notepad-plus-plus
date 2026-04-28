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

// NppCocoaWindow.mm
// macOS Cocoa view that wraps a ScintillaView to provide the editor surface
// for the Notepad++ ARM macOS port.

#import "NppCocoaWindow.h"

// Scintilla Cocoa headers (from scintilla/cocoa/)
#import "ScintillaView.h"

// Scintilla message constants
#include "Scintilla.h"

#include <vector>
#include <cstring>

@interface NppCocoaWindow ()
@property (strong, nonatomic, readwrite) ScintillaView* editor;
@end

@implementation NppCocoaWindow

// ---------------------------------------------------------------------------
- (instancetype)initWithFrame:(NSRect)frameRect
// ---------------------------------------------------------------------------
{
    self = [super initWithFrame:frameRect];
    if (self) {
        [self _setupEditor];
    }
    return self;
}

// ---------------------------------------------------------------------------
- (instancetype)initWithCoder:(NSCoder *)coder
// ---------------------------------------------------------------------------
{
    self = [super initWithCoder:coder];
    if (self) {
        [self _setupEditor];
    }
    return self;
}

// ---------------------------------------------------------------------------
#pragma mark - Private setup
// ---------------------------------------------------------------------------

- (void)_setupEditor
{
    // Create the ScintillaView filling the entire bounds.
    _editor = [[ScintillaView alloc] initWithFrame:self.bounds];
    _editor.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    [self addSubview:_editor];

    // ------------------------------------------------------------------
    // Apply sensible default styling to match the Notepad++ look-and-feel
    // ------------------------------------------------------------------

    // Monospace font, 13pt
    NSFont *monoFont = [NSFont monospacedSystemFontOfSize:13.0 weight:NSFontWeightRegular];
    if (!monoFont) {
        monoFont = [NSFont fontWithName:@"Menlo" size:13.0];
    }
    if (monoFont) {
        const char *fontName = monoFont.fontName.UTF8String;
        [_editor message:SCI_STYLESETFONT wParam:STYLE_DEFAULT lParam:(sptr_t)fontName];
        [_editor message:SCI_STYLESETSIZE wParam:STYLE_DEFAULT lParam:(sptr_t)13];
    }

    // Dark-mode–compatible colours: light background, dark text
    [_editor message:SCI_STYLESETBACK wParam:STYLE_DEFAULT lParam:0xFFFFFF]; // white
    [_editor message:SCI_STYLESETFORE wParam:STYLE_DEFAULT lParam:0x000000]; // black
    [_editor message:SCI_STYLECLEARALL wParam:0 lParam:0];

    // Line numbers in margin 0
    [_editor message:SCI_SETMARGINTYPEN  wParam:0 lParam:SC_MARGIN_NUMBER];
    [_editor message:SCI_SETMARGINWIDTHN wParam:0 lParam:44];

    // Show fold margin
    [_editor message:SCI_SETMARGINTYPEN  wParam:2 lParam:SC_MARGIN_SYMBOL];
    [_editor message:SCI_SETMARGINMASKN  wParam:2 lParam:SC_MASK_FOLDERS];
    [_editor message:SCI_SETMARGINWIDTHN wParam:2 lParam:16];
    [_editor message:SCI_SETMARGINSENSITIVEN wParam:2 lParam:1];

    // Tab / indent settings matching Notepad++ defaults
    [_editor message:SCI_SETTABWIDTH  wParam:4 lParam:0];
    [_editor message:SCI_SETUSETABS   wParam:0 lParam:0]; // spaces
    [_editor message:SCI_SETINDENT    wParam:4 lParam:0];

    // Wrap long lines (Visual Studio style)
    [_editor message:SCI_SETWRAPMODE wParam:SC_WRAP_NONE lParam:0];

    // Enable auto-indent
    [_editor message:SCI_SETINDENTATIONGUIDES wParam:SC_IV_LOOKBOTH lParam:0];

    // Caret styling
    [_editor message:SCI_SETCARETWIDTH wParam:2 lParam:0];

    // Enable brace highlighting (highlight at invalid position to clear it initially)
    [_editor message:SCI_BRACEHIGHLIGHT wParam:(uptr_t)INVALID_POSITION lParam:(sptr_t)INVALID_POSITION];
}

// ---------------------------------------------------------------------------
#pragma mark - Document API
// ---------------------------------------------------------------------------

- (void)newDocument
{
    [_editor message:SCI_CLEARALL wParam:0 lParam:0];
    [_editor message:SCI_SETSAVEPOINT wParam:0 lParam:0];
    self.currentFileURL = nil;
}

// ---------------------------------------------------------------------------
- (void)openFileAtURL:(NSURL *)url
// ---------------------------------------------------------------------------
{
    if (!url) return;

    NSError *error = nil;
    NSString *content = [NSString stringWithContentsOfURL:url
                                                 encoding:NSUTF8StringEncoding
                                                    error:&error];
    if (error) {
        // Retry with system encoding
        content = [NSString stringWithContentsOfURL:url
                                       usedEncoding:nil
                                              error:&error];
    }

    if (!content) {
        NSAlert *alert = [[NSAlert alloc] init];
        alert.messageText = @"Cannot open file";
        alert.informativeText = error.localizedDescription ?: url.path;
        [alert runModal];
        return;
    }

    const char *utf8 = content.UTF8String;
    [_editor message:SCI_CLEARALL     wParam:0         lParam:0];
    [_editor message:SCI_ADDTEXT      wParam:(uptr_t)strlen(utf8) lParam:(sptr_t)utf8];
    [_editor message:SCI_SETSAVEPOINT wParam:0         lParam:0];
    [_editor message:SCI_GOTOPOS      wParam:0         lParam:0];

    self.currentFileURL = url;
    self.window.title = [NSString stringWithFormat:@"%@ – Notepad++ (macOS ARM)",
                         url.lastPathComponent];
}

// ---------------------------------------------------------------------------
- (void)saveCurrentDocument
// ---------------------------------------------------------------------------
{
    if (!self.currentFileURL) return;
    [self saveCurrentDocumentToURL:self.currentFileURL];
}

// ---------------------------------------------------------------------------
- (void)saveCurrentDocumentToURL:(NSURL *)url
// ---------------------------------------------------------------------------
{
    if (!url) return;

    // Retrieve the full document text from Scintilla
    sptr_t length = [_editor message:SCI_GETLENGTH wParam:0 lParam:0];
    std::vector<char> buf(static_cast<size_t>(length) + 1, '\0');
    [_editor message:SCI_GETTEXT wParam:(uptr_t)(length + 1) lParam:(sptr_t)buf.data()];

    NSString *content = [NSString stringWithUTF8String:buf.data()];
    if (!content) content = @"";   // fallback for non-UTF8

    NSError *error = nil;
    BOOL ok = [content writeToURL:url
                       atomically:YES
                         encoding:NSUTF8StringEncoding
                            error:&error];
    if (!ok) {
        NSAlert *alert = [[NSAlert alloc] init];
        alert.messageText = @"Cannot save file";
        alert.informativeText = error.localizedDescription ?: url.path;
        [alert runModal];
        return;
    }

    [_editor message:SCI_SETSAVEPOINT wParam:0 lParam:0];
    self.currentFileURL = url;
    self.window.title = [NSString stringWithFormat:@"%@ – Notepad++ (macOS ARM)",
                         url.lastPathComponent];
}

@end
