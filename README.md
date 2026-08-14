# Student Grade Manager (Console App)

A console-based Student Grade Manager written in Dart that demonstrates:

- **Dependency Injection with Riverpod** (`package:riverpod`, the pure-Dart
  version — no Flutter required)
- **Models** — plain, immutable data classes
- **Services / Controllers** — business logic and state management, wired
  together entirely through Riverpod providers

Enroll students, record grades per subject, view averages and letter
grades, rank the class, and see class-wide statistics — all from the
terminal.

## Architecture

```
lib/
├── models/
│   ├── grade.dart            # Grade entity (subject + score -> letter grade)
│   └── student.dart           # Student entity (immutable, copyWith,
│                               # computes average & overall letter grade)
├── services/
│   ├── student_repository.dart   # Data layer: StudentRepository interface
│   │                               # + InMemoryStudentRepository implementation
│   └── student_service.dart      # Business logic: validation, ranking,
│                                   # class statistics (depends only on the
│                                   # StudentRepository interface)
├── providers/
│   └── providers.dart         # Riverpod DI graph + StudentListController
│                                # (a StateNotifier that coordinates the
│                                # service and republishes state for the UI)
├── utils/
│   └── console_io.dart        # Small stdin/stdout helper
└── main.dart                   # Console UI / entry point
```

### The dependency injection graph

```
studentRepositoryProvider        (Provider<StudentRepository>)
        │
        ▼
studentServiceProvider           (Provider<StudentService>)
        │
        ▼
studentListControllerProvider    (StateNotifierProvider<StudentListController, List<Student>>)
        │
        ▼
   main.dart (console UI)
```

Nothing in `main.dart` ever calls a constructor directly. Every dependency
is *injected* by Riverpod through `ref.watch` inside the provider
definitions, and read in the UI layer via `container.read(...)`. Because
`StudentService` only depends on the `StudentRepository` **interface**,
the storage implementation could be swapped (e.g. for a file-backed or
database-backed repository, or a fake repository in tests) by changing a
single provider — nothing else in the app would need to change.

This is also what makes the app unit-testable: `test/student_service_test.dart`
spins up its own `ProviderContainer` per test and exercises the real
provider graph without touching the console at all.

## Requirements

- [Dart SDK](https://dart.dev/get-dart) 3.0 or later

## Setup

```bash
# 1. Clone the repository
git clone <your-repo-url>
cd student_grade_manager

# 2. Fetch dependencies
dart pub get

# 3. Run the app
dart run
```

## Running the tests

```bash
dart test
```

## Using the app

On launch you'll see a menu:

```
1. Enroll a student
2. List all students
3. Add a grade to a student
4. View a student's full details
5. Remove a student
6. Rank students by average
7. Show class statistics
0. Exit
```

Example session:

```
Choose an option: 1
Student name: Ada Lovelace
✔ Enrolled: (S001) Ada Lovelace — 0 grade(s), avg: N/A

Choose an option: 3
(S001) Ada Lovelace — 0 grade(s), avg: N/A
Enter the student id: S001
Subject name: Mathematics
Score (0-100): 95
✔ Grade added. New average: 95.0 (A)

Choose an option: 7
Students: 1 | Class average: 95.0 | Top: Ada Lovelace (95.0) | Lowest: Ada Lovelace (95.0)
```

## Key concepts demonstrated

| Requirement | Where |
|---|---|
| Console I/O | `lib/main.dart`, `lib/utils/console_io.dart` |
| Riverpod DI | `lib/providers/providers.dart` |
| Models | `lib/models/student.dart`, `lib/models/grade.dart` |
| Services/Controllers | `lib/services/student_service.dart` (service), `lib/providers/providers.dart` → `StudentListController` (controller) |
