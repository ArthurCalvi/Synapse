# Documentation Cleanup Plan

## Actions to Take

### 1. Remove Duplicates
- ❌ `Synapse-PRD-v0.1.md` (keep `Synapse-PRD.md`)
- ❌ `ai/pipeline.md` (merge into `ai-pipeline/overview.md`)
- ❌ `data-model/schema-v2.md` (merge into `database/schema.md`)

### 2. Consolidate Business Docs
- Merge `Business-Model/` folder into single `Business.md`
- Merge `Strategy/` folder into single `Strategy.md` 
- Keep `Ideal-Customer-Profile.md` as is

### 3. Consolidate Technical Specs
- Merge `contract/` folder (4 files) into `AI-Contract.md`
- Merge `ui/` folder (3 files) into `UI-Specs.md`
- Keep `architecture/overview.md` but move to root as `Architecture.md`

### 4. Remove/Archive Non-Essential
- ❌ `auxiliary/` folder (meta documentation about docs)
- ❌ `ops/` folder (move constraints to main docs)
- ❌ `deck/` folder (presentation outline)
- 📁 Move `images/` to `/assets/images/`
- ❌ `Synapse-User-Flow.md` (merge key points into PRD)
- ❌ `Meeting-Intelligence/` (merge schema into AI pipeline)

### 5. Final Structure
```
docs/
├── README.md                 # Central hub
├── Synapse-PRD.md           # Main product doc
├── Implementation-Plan.md    # Dev workflow
├── Architecture.md          # System design
├── AI-Pipeline.md          # Complete AI specs
├── Database.md             # Schema + RLS
├── Business.md             # Pricing + positioning
├── Strategy.md             # GTM + funding
├── AI-Contract.md          # Contract philosophy
├── UI-Specs.md            # Interface specs
├── github-integration/     # Implementation code
│   ├── README.md
│   ├── *.ts files
└── development/            # NEW: CI/CD specs
    ├── environments.md
    ├── deployment.md
    └── testing.md
```

## Size Reduction
- **Before**: 40+ files across 15+ folders
- **After**: 12 core files + github-integration + development
- **Reduction**: ~70% fewer files, much cleaner navigation