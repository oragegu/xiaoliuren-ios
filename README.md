# Xiao Liu Ren iOS

A small SwiftUI prototype for Xiao Liu Ren divination. The app keeps the core casting flow simple for beginners while still exposing the traditional six-palace language for users who want it.

## Features

- One-tap casting CTA: `测`
- Two casting modes: Chinese-calendar time and three-number input
- Topic-aware readings for overview, love, career, study, and health
- Beginner-friendly explanations with optional traditional palace text
- Learning tab with six-palace reference material
- Local reading journal backed by `UserDefaults`

## Requirements

- Xcode 15 or newer
- iOS simulator or device supported by the project settings

## Run

Open `XiaoLiuRen.xcodeproj` in Xcode, select the `XiaoLiuRen` scheme, and run it on an iPhone simulator.

## Project Structure

- `XiaoLiuRen/ContentView.swift` - main SwiftUI tabs, casting UI, result card, learning view, and journal view
- `XiaoLiuRen/Models.swift` - reading modes, focus topics, palace copy, and casting engine
- `XiaoLiuRen/ReadingJournal.swift` - local saved-reading storage
