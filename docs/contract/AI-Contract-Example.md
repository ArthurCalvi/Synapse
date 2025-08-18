# AI Contract System - Practical Example

## Scenario: Building a Task Management Feature

### Phase 1: Disclosure

**Core Context (PROJECT.md)**
```markdown
# Project: TaskFlow
Last Updated: 2024-01-15 by AI

## Vision & Objectives
Building a minimalist task management app that respects user attention.

## Current State
- Basic task creation working
- SQLite database implemented
- No UI for task editing yet

## Design Decisions
- SQLite for local-first approach (decided 2024-01-10)
- SwiftUI for all UI (no UIKit)
- MVVM architecture pattern

## Patterns & Preferences
- Error handling: Always show user-friendly messages
- Naming: Use descriptive names over abbreviations
- Testing: Unit test all ViewModels

## Completed Iterations
1. Database setup (2024-01-10): Created Core Data stack
2. Task creation (2024-01-12): Basic add task functionality
```

**Task Contract**
```markdown
# Task Contract: Add Task Editing
Date: 2024-01-15

## Objective
Enable users to edit existing tasks inline without navigation

## Scope
- Included: 
  - Tap to edit task title
  - Save on blur/return
  - Cancel with escape
- Excluded:
  - Task deletion (next iteration)
  - Subtasks
  - Due dates

## Success Criteria
- [ ] Tasks become editable on tap
- [ ] Changes persist to database
- [ ] UI provides clear edit state
- [ ] Tests cover ViewModel logic
```

### Phase 2: Alignment

**AI**: Looking at the contract, I have a few clarifying questions:

1. For "inline editing" - should this be a text field that appears in place of the task text, or a popover?

**Human**: In place - the task text should become a TextField when tapped.

**AI**: Got it. For the "clear edit state" - what visual indicators should show the user they're editing?

**Human**: Let's use a subtle blue border around the TextField and slightly larger text.

**AI**: Perfect. One more - should we auto-select all text when entering edit mode?

**Human**: Yes, that would be good UX.

**AI**: ✅ Contract signed. I understand:
- Tap task → TextField replaces text in-place
- Blue border + larger text during edit
- Auto-select all text on edit start
- Save on blur/return, cancel on escape
- Full test coverage for ViewModel

### Phase 3: Delegation

**AI executes autonomously:**

```swift
// TaskRowView.swift
struct TaskRowView: View {
    @StateObject var viewModel: TaskRowViewModel
    @FocusState private var isEditing: Bool
    
    var body: some View {
        if viewModel.isEditing {
            TextField("Task", text: $viewModel.editText)
                .textFieldStyle(.plain)
                .font(.system(size: 18))
                .border(Color.blue, width: 2)
                .focused($isEditing)
                .onSubmit {
                    viewModel.saveEdit()
                }
                .onKeyPress(.escape) {
                    viewModel.cancelEdit()
                    return .handled
                }
        } else {
            Text(viewModel.task.title)
                .onTapGesture {
                    viewModel.startEdit()
                    isEditing = true
                }
        }
    }
}
```

**Self-observation during execution:**
- ✓ Created ViewModel with edit logic
- ✓ Implemented inline TextField replacement
- ✓ Added blue border and size increase
- ⚠️ Escape key handling needed macOS 13+ check
- ✓ Added unit tests for all paths
- ✓ Verified persistence works

### Phase 4: Evolution

**AI updates Core Context:**

```markdown
## Completed Iterations
3. Task editing (2024-01-15): Inline editing with TextField replacement
   - Pattern established: Use @FocusState for edit mode management
   - Learning: Escape key handling requires availability check
   - UX decision: Auto-select text improves edit speed

## Patterns & Preferences
- Edit interactions: Inline replacement preferred over modals
- Visual feedback: Blue border for active edit states
- Keyboard: Always implement escape to cancel
- NEW: Use @FocusState for managing text input focus

## Next Steps
- Task deletion (swipe to delete pattern)
- Batch operations (select multiple)
- Keyboard shortcuts for power users
```

## Key Benefits Demonstrated

1. **Clear Handoff**: The contract made expectations explicit
2. **Efficient Clarification**: Alignment phase caught UX details early
3. **Autonomous Execution**: AI could work independently with clear bounds
4. **Knowledge Capture**: Learnings feed into next iteration
5. **Progressive Enhancement**: Each cycle builds on previous knowledge

## The Compounding Effect

### Iteration 1
- 10 minutes alignment
- Basic patterns established

### Iteration 5
- 2 minutes alignment (patterns known)
- Can reference "use our standard edit pattern"
- AI anticipates preferences

### Iteration 10
- Near-zero alignment needed
- AI suggests improvements based on patterns
- Human focuses on high-level direction