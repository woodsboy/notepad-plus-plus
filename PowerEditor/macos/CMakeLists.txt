# CMakeLists.txt – macOS / ARM build for Notepad++
#
# This file is part of Notepad++ project
# Copyright (C)2024 Don HO <don.h@free.fr>
#
# Prerequisites:
#   - macOS 12+ with Xcode command-line tools
#   - CMake >= 3.21
#   - Apple Silicon (arm64) or x86_64 host
#
# Typical usage (ARM):
#   mkdir build-macos && cd build-macos
#   cmake -G Ninja \
#         -DCMAKE_BUILD_TYPE=Release \
#         -DCMAKE_OSX_ARCHITECTURES=arm64 \
#         -DCMAKE_OSX_DEPLOYMENT_TARGET=12.0 \
#         ../PowerEditor/macos
#   ninja
#   open NotepadPlusPlus.app

cmake_minimum_required(VERSION 3.21)

project(NotepadPlusPlus
    VERSION 8.6.0
    DESCRIPTION "Notepad++ – macOS ARM port"
    LANGUAGES CXX OBJCXX
)

# ---------------------------------------------------------------------------
# Guard: this file is macOS-only.
# ---------------------------------------------------------------------------
if(NOT APPLE)
    message(FATAL_ERROR
        "This CMakeLists.txt is for the macOS build only.\n"
        "For Windows, use PowerEditor/src/CMakeLists.txt.")
endif()

# ---------------------------------------------------------------------------
# Minimum deployment target and architecture
# ---------------------------------------------------------------------------
if(NOT CMAKE_OSX_DEPLOYMENT_TARGET)
    set(CMAKE_OSX_DEPLOYMENT_TARGET "12.0" CACHE STRING
        "Minimum macOS deployment target" FORCE)
endif()

# Default to ARM64 (Apple Silicon); caller may override to x86_64 or
# "arm64;x86_64" for a universal binary.
if(NOT CMAKE_OSX_ARCHITECTURES)
    set(CMAKE_OSX_ARCHITECTURES "arm64" CACHE STRING
        "Target CPU architecture(s)" FORCE)
endif()

# ---------------------------------------------------------------------------
# Language standards
# ---------------------------------------------------------------------------
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_OBJCXX_STANDARD 20)

# ---------------------------------------------------------------------------
# Scintilla and Lexilla paths (relative to this file's location)
# ---------------------------------------------------------------------------
set(SCINTILLA_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../../scintilla")
set(LEXILLA_DIR   "${CMAKE_CURRENT_SOURCE_DIR}/../../lexilla")

# ---------------------------------------------------------------------------
# Build Scintilla static library for macOS (Cocoa backend)
# ---------------------------------------------------------------------------
set(SCINTILLA_COCOA_DIR "${SCINTILLA_DIR}/cocoa")
set(SCINTILLA_SRC_DIR   "${SCINTILLA_DIR}/src")
set(SCINTILLA_LEX_DIR   "${SCINTILLA_DIR}/lexlib")

file(GLOB SCINTILLA_SRC_FILES
    "${SCINTILLA_SRC_DIR}/*.cxx"
    "${SCINTILLA_LEX_DIR}/*.cxx"
)

file(GLOB SCINTILLA_COCOA_FILES
    "${SCINTILLA_COCOA_DIR}/*.mm"
)

add_library(scintilla_cocoa STATIC
    ${SCINTILLA_SRC_FILES}
    ${SCINTILLA_COCOA_FILES}
)

target_include_directories(scintilla_cocoa PUBLIC
    "${SCINTILLA_DIR}/include"
    "${SCINTILLA_DIR}/src"
    "${SCINTILLA_DIR}/lexlib"
    "${SCINTILLA_COCOA_DIR}"
    "${LEXILLA_DIR}/include"
)

target_compile_definitions(scintilla_cocoa PRIVATE
    SCINTILLA_MACOS=1
)

target_compile_options(scintilla_cocoa PRIVATE
    -Wall -Wextra -Wno-unused-parameter -Wno-deprecated-declarations
)

set_target_properties(scintilla_cocoa PROPERTIES
    OBJCXX_VISIBILITY_PRESET hidden
    CXX_VISIBILITY_PRESET hidden
)

# Link against Cocoa framework
target_link_libraries(scintilla_cocoa PUBLIC
    "-framework Cocoa"
    "-framework QuartzCore"
    "-framework Carbon"
)

# ---------------------------------------------------------------------------
# Build Lexilla static library
# ---------------------------------------------------------------------------
file(GLOB LEXILLA_SRC_FILES
    "${LEXILLA_DIR}/src/*.cxx"
    "${LEXILLA_DIR}/lexlib/*.cxx"
)

# Collect all lexer source files
file(GLOB LEXILLA_LEXER_FILES
    "${LEXILLA_DIR}/lexers/*.cxx"
)

add_library(lexilla STATIC
    ${LEXILLA_SRC_FILES}
    ${LEXILLA_LEXER_FILES}
)

target_include_directories(lexilla PUBLIC
    "${LEXILLA_DIR}/include"
    "${LEXILLA_DIR}/src"
    "${LEXILLA_DIR}/lexlib"
    "${SCINTILLA_DIR}/include"
)

target_compile_options(lexilla PRIVATE
    -Wall -Wextra -Wno-unused-parameter
)

# ---------------------------------------------------------------------------
# Notepad++ macOS application sources
# ---------------------------------------------------------------------------
set(NPP_MACOS_DIR "${CMAKE_CURRENT_SOURCE_DIR}")
set(NPP_SRC_DIR   "${CMAKE_CURRENT_SOURCE_DIR}/../src")

set(MACOS_SOURCES
    "${NPP_MACOS_DIR}/main.mm"
    "${NPP_MACOS_DIR}/AppDelegate.mm"
    "${NPP_MACOS_DIR}/NppCocoaWindow.mm"
)

# ---------------------------------------------------------------------------
# Application bundle
# ---------------------------------------------------------------------------
set(MACOS_APP_NAME "NotepadPlusPlus")

# App bundle icon (optional – provide a real .icns for a polished build)
set(APP_ICON_FILE "${NPP_MACOS_DIR}/res/NotepadPlusPlus.icns")
if(EXISTS "${APP_ICON_FILE}")
    list(APPEND MACOS_SOURCES "${APP_ICON_FILE}")
    set_source_files_properties("${APP_ICON_FILE}"
        PROPERTIES MACOSX_PACKAGE_LOCATION "Resources")
endif()

add_executable(${MACOS_APP_NAME} MACOSX_BUNDLE
    ${MACOS_SOURCES}
)

# Bundle Info.plist properties
set_target_properties(${MACOS_APP_NAME} PROPERTIES
    MACOSX_BUNDLE TRUE
    MACOSX_BUNDLE_INFO_PLIST "${NPP_MACOS_DIR}/Info.plist.in"
    MACOSX_BUNDLE_GUI_IDENTIFIER "org.notepad-plus-plus.NotepadPlusPlus"
    MACOSX_BUNDLE_BUNDLE_VERSION "${PROJECT_VERSION}"
    MACOSX_BUNDLE_SHORT_VERSION_STRING "${PROJECT_VERSION}"
    MACOSX_BUNDLE_BUNDLE_NAME "Notepad++"
    MACOSX_BUNDLE_COPYRIGHT "Copyright © 2024 Don HO"
    MACOSX_BUNDLE_ICON_FILE "NotepadPlusPlus.icns"
)

target_include_directories(${MACOS_APP_NAME} PRIVATE
    "${NPP_MACOS_DIR}"
    "${SCINTILLA_DIR}/include"
    "${SCINTILLA_COCOA_DIR}"
    "${LEXILLA_DIR}/include"
)

target_compile_options(${MACOS_APP_NAME} PRIVATE
    -Wall -Wextra -Wno-unused-parameter -Wno-deprecated-declarations
    -fobjc-arc
)

target_link_libraries(${MACOS_APP_NAME} PRIVATE
    scintilla_cocoa
    lexilla
    "-framework Cocoa"
    "-framework Foundation"
    "-framework QuartzCore"
    "-framework Carbon"
)

# ---------------------------------------------------------------------------
# Install target (copies the .app bundle to /Applications)
# ---------------------------------------------------------------------------
install(TARGETS ${MACOS_APP_NAME}
    BUNDLE DESTINATION /Applications
)

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
message(STATUS "")
message(STATUS "=== Notepad++ macOS Build Configuration ===")
message(STATUS "  Build type       : ${CMAKE_BUILD_TYPE}")
message(STATUS "  Architecture(s)  : ${CMAKE_OSX_ARCHITECTURES}")
message(STATUS "  Deployment target: ${CMAKE_OSX_DEPLOYMENT_TARGET}")
message(STATUS "  Scintilla dir    : ${SCINTILLA_DIR}")
message(STATUS "  Lexilla dir      : ${LEXILLA_DIR}")
message(STATUS "  Output app       : ${MACOS_APP_NAME}.app")
message(STATUS "")
