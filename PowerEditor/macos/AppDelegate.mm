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

// AppDelegate.mm
// Cocoa application delegate – sets up the main window and wires up the
// Scintilla-based editor view for the macOS / ARM port of Notepad++.

#import "AppDelegate.h"
#import "NppCocoaWindow.h"

@implementation AppDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)__unused aNotification
{
    // -----------------------------------------------------------------
    // Create the main application window
    // -----------------------------------------------------------------
    NSRect frame = NSMakeRect(100, 100, 900, 700);
    NSWindowStyleMask style = NSWindowStyleMaskTitled
                            | NSWindowStyleMaskClosable
                            | NSWindowStyleMaskMiniaturizable
                            | NSWindowStyleMaskResizable;

    self.mainWindow = [[NSWindow alloc] initWithContentRect:frame
                                                  styleMask:style
                                                    backing:NSBackingStoreBuffered
                                                      defer:NO];
    self.mainWindow.title = @"Notepad++ (macOS ARM)";
    self.mainWindow.minSize = NSMakeSize(400, 300);

    // -----------------------------------------------------------------
    // Embed the Notepad++ Cocoa editor window inside the content view
    // -----------------------------------------------------------------
    self.nppWindow = [[NppCocoaWindow alloc] initWithFrame:self.mainWindow.contentView.bounds];
    self.nppWindow.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    [self.mainWindow.contentView addSubview:self.nppWindow];

    // -----------------------------------------------------------------
    // Build a minimal menu bar
    // -----------------------------------------------------------------
    [self buildMenuBar];

    [self.mainWindow makeKeyAndOrderFront:self];
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)__unused sender
{
    return YES;
}

// ---------------------------------------------------------------------------
#pragma mark - Menu bar
// ---------------------------------------------------------------------------

- (void)buildMenuBar
{
    NSMenu *menuBar = [[NSMenu alloc] init];

    // ---- Application menu ----
    NSMenuItem *appMenuItem = [[NSMenuItem alloc] init];
    [menuBar addItem:appMenuItem];
    NSMenu *appMenu = [[NSMenu alloc] initWithTitle:@"Notepad++"];
    appMenuItem.submenu = appMenu;
    [appMenu addItemWithTitle:@"About Notepad++"
                       action:@selector(orderFrontStandardAboutPanel:)
                keyEquivalent:@""];
    [appMenu addItem:[NSMenuItem separatorItem]];
    [appMenu addItemWithTitle:@"Quit Notepad++"
                       action:@selector(terminate:)
                keyEquivalent:@"q"];

    // ---- File menu ----
    NSMenuItem *fileMenuItem = [[NSMenuItem alloc] init];
    [menuBar addItem:fileMenuItem];
    NSMenu *fileMenu = [[NSMenu alloc] initWithTitle:@"File"];
    fileMenuItem.submenu = fileMenu;
    [fileMenu addItemWithTitle:@"New"
                        action:@selector(newDocument:)
                 keyEquivalent:@"n"];
    [fileMenu addItemWithTitle:@"Open…"
                        action:@selector(openDocument:)
                 keyEquivalent:@"o"];
    [fileMenu addItem:[NSMenuItem separatorItem]];
    [fileMenu addItemWithTitle:@"Save"
                        action:@selector(saveDocument:)
                 keyEquivalent:@"s"];
    [fileMenu addItemWithTitle:@"Save As…"
                        action:@selector(saveDocumentAs:)
                 keyEquivalent:@"S"];

    // ---- Edit menu ----
    NSMenuItem *editMenuItem = [[NSMenuItem alloc] init];
    [menuBar addItem:editMenuItem];
    NSMenu *editMenu = [[NSMenu alloc] initWithTitle:@"Edit"];
    editMenuItem.submenu = editMenu;
    [editMenu addItemWithTitle:@"Undo"  action:@selector(undo:)  keyEquivalent:@"z"];
    [editMenu addItemWithTitle:@"Redo"  action:@selector(redo:)  keyEquivalent:@"Z"];
    [editMenu addItem:[NSMenuItem separatorItem]];
    [editMenu addItemWithTitle:@"Cut"   action:@selector(cut:)   keyEquivalent:@"x"];
    [editMenu addItemWithTitle:@"Copy"  action:@selector(copy:)  keyEquivalent:@"c"];
    [editMenu addItemWithTitle:@"Paste" action:@selector(paste:) keyEquivalent:@"v"];
    [editMenu addItemWithTitle:@"Select All" action:@selector(selectAll:) keyEquivalent:@"a"];

    [NSApp setMainMenu:menuBar];
}

// ---------------------------------------------------------------------------
#pragma mark - File actions (basic open / save via NSOpenPanel / NSSavePanel)
// ---------------------------------------------------------------------------

- (void)newDocument:(id)__unused sender
{
    [self.nppWindow newDocument];
}

- (void)openDocument:(id)__unused sender
{
    NSOpenPanel *panel = [NSOpenPanel openPanel];
    panel.allowsMultipleSelection = YES;
    panel.canChooseFiles = YES;
    panel.canChooseDirectories = NO;

    if ([panel runModal] == NSModalResponseOK) {
        for (NSURL *url in panel.URLs) {
            [self.nppWindow openFileAtURL:url];
        }
    }
}

- (void)saveDocument:(id)__unused sender
{
    [self.nppWindow saveCurrentDocument];
}

- (void)saveDocumentAs:(id)__unused sender
{
    NSSavePanel *panel = [NSSavePanel savePanel];
    if ([panel runModal] == NSModalResponseOK) {
        [self.nppWindow saveCurrentDocumentToURL:panel.URL];
    }
}

@end
