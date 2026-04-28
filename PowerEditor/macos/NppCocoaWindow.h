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

// NppCocoaWindow.h
// macOS Cocoa window that hosts a Scintilla-based editing view.
// This is the primary macOS-native UI component for the Notepad++ ARM macOS port.

#pragma once

#import <Cocoa/Cocoa.h>

// Forward-declare ScintillaView from the Scintilla Cocoa framework.
// The actual header lives in scintilla/cocoa/ScintillaView.h.
@class ScintillaView;

/// NppCocoaWindow is an NSView that embeds a ScintillaView for text editing.
/// It exposes a document-oriented API used by AppDelegate.
@interface NppCocoaWindow : NSView

/// The currently displayed Scintilla editor view.
@property (strong, nonatomic, readonly) ScintillaView* editor;

/// URL of the file currently loaded in the editor (nil for unsaved buffers).
@property (strong, nonatomic) NSURL* currentFileURL;

// ---------------------------------------------------------------------------
// Document operations
// ---------------------------------------------------------------------------

/// Clear the editor and start a new empty document.
- (void)newDocument;

/// Load a file from disk into the editor.
- (void)openFileAtURL:(NSURL*)url;

/// Save the current editor content to its associated file URL.
/// Does nothing if currentFileURL is nil.
- (void)saveCurrentDocument;

/// Save the current editor content to an explicit URL and update currentFileURL.
- (void)saveCurrentDocumentToURL:(NSURL*)url;

@end
