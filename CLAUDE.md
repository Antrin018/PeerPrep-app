## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- For codebase questions, first run `graphify query "<question>"` when graphify-out/graph.json exists. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).

## Design Context

Strategy lives in [PRODUCT.md](PRODUCT.md); the visual system lives in [DESIGN.md](DESIGN.md) (with the machine-readable sidecar at `.impeccable/design.json`). Read both before designing or changing UI.

- **Register:** product · **Platform:** adaptive (Flutter, iOS + Android)
- **Users:** two-sided and co-equal — student learners + peer tutors. **Success:** learning outcomes / retention.
- **North Star:** "The Printed Fingerprint" — every session is a stamped, filed, uniquely-yours record; both the print-record and fingerprint ideas seed a future on-device local AI study buddy.
- **Design principles:** every session leaves a mark · peers teach peers · two-sided and symmetric · retain through personality not grind · personalization stays private (local).
- **Palette:** dark-first, blue-dominant. Electric blue = identity; violet = the one rare action; sky-blue = small indicators. No orange, no green. All color is defined in `lib/theme/app_theme.dart`.
- **Anti-references:** generic edtech SaaS, sterile corporate tools, childish/cutesy.
