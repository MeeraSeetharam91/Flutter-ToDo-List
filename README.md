# Flutter-ToDo-List

# Core Stack
Flutter with Material 3 design
Riverpod (AsyncNotifier/Notifier) for state management
SharedPreferences for local persistence (JSON serialization)
Feature-first clean architecture (core/, features/todo/, features/category/)
Features

# Task Management
Create, edit, and delete tasks
Each task has: title, category, optional description, optional due date, optional progress tracker (0-100%)
Tap a task card to edit it in a bottom sheet
Checkbox to mark tasks complete (with strikethrough styling)
Swipe-to-delete with undo snackbar

# Category System
4 default categories seeded on first launch: Work, Home, Personal/Self-Care, Finance
Create custom categories with a name, color (10-swatch palette), and icon (12 Material icons)
Horizontal scrollable filter bar to view tasks by category or "All"

# Theming
Light/dark mode toggle in the AppBar, persisted across restarts
Centralized AppTheme using ColorScheme.fromSeed

# Architecture Highlights
Abstract TodoRepository and CategoryRepository interfaces — swappable to Drift/Hive without touching UI or domain logic
Immutable models with copyWith(), toJson(), fromJson()
23 unit tests covering model serialization, roundtrips, filtering, and defaults

