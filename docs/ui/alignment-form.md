## Alignment Form (Paged Wizard)

### JSON Schema (LLM Output)
- `version`, `title`, `groups[]`
- Each `group` → one page: `id`, `title`, optional `description`, `items[]`
- Field types: `single`, `multi`, `text`, `long_text`, `number`, `date`, `rating`, `chips`, `file_ref`
- Validation: `required`, `min`, `max`, `regex`, `visibleIf`, `dependsOn`

### UI Behavior
- Paged wizard with clear progress (page x of y)
- shadcn/ui components, React Hook Form + Zod (validators generated from schema)
- Live preview pane shows proposed diff as answers change
- Keyboard navigation; ARIA roles and labels; high contrast focus states

### Persistence
- Store quiz JSON, user responses, generated diffs/artifacts in Supabase; link session to `project_id`

### Error Handling
- Retries on model/API errors (no cross-model fallbacks)
- Show granular validation errors inline; preserve state across pages

### Example JSON
```json
{
  "version": "1.0",
  "title": "Alignment for Contract Update",
  "groups": [
    {
      "id": "scope",
      "title": "Scope",
      "items": [
        {
          "id": "target_section",
          "type": "single",
          "label": "Which section should be updated?",
          "options": [
            {"value": "vision", "label": "Vision"},
            {"value": "tasks", "label": "Tasks"}
          ],
          "required": true
        },
        {
          "id": "include_risks",
          "type": "multi",
          "label": "Risks to include",
          "options": [
            {"value": "latency", "label": "Latency"},
            {"value": "conflicts", "label": "Merge conflicts"}
          ]
        },
        {
          "id": "notes",
          "type": "long_text",
          "label": "Additional notes",
          "placeholder": "Context to guide changes"
        }
      ]
    }
  ]
}
```


