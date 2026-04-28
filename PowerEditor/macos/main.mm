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

// main.mm
// macOS / ARM Cocoa application entry point for Notepad++.
// On macOS the standard POSIX main() function is used; wWinMain is not available.

#import <Cocoa/Cocoa.h>
#import "AppDelegate.h"

int main(int argc, const char * argv[])
{
    @autoreleasepool {
        // Create the shared NSApplication instance.
        NSApplication *app = [NSApplication sharedApplication];

        // Use a regular activation policy so the dock icon and menu bar appear.
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];

        // Wire up the application delegate.
        AppDelegate *delegate = [[AppDelegate alloc] init];
        app.delegate = delegate;

        // Hand off to the Cocoa event loop.
        [app run];
    }
    return 0;
}
