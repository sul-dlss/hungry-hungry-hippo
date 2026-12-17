# Hungry Hungry Hippo (H3)

H3 is a Rails app for self-depositing Works and Collections into the Stanford Digital Repository (SDR).

- **Domain language**: use the terms in `GLOSSARY.md` when naming code, writing UI copy, or discussing behaviour; read it before introducing a new domain concept.
- **Source of truth**: SDR's Cocina objects, not H3's database, hold a Work's or Collection's description and files. The `Work` and `Collection` records only track H3-side state (participants, review, deposit progress). Changes flow Cocina → form (form mappers) → Cocina (Cocina mappers), and every edit must roundtrip without loss. `README.md` lists the architectural layers and the checklists for adding fields and emails.
- **Checks**: run the full suite with `bin/parallel_rspec` (much faster than `bin/rake spec`); run `bin/rake parallel:prepare` before the first run and `bin/rake parallel:migrate` after a migration. Use `bin/rspec <path>` for targeted specs and `bin/rake lint` for linters. Tag system specs that need no JavaScript with `:rack_test`.
