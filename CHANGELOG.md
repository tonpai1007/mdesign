# Changelog

## 0.3.0

- Rename the distribution to `mdesign`; the CLI installs as both `mdesign` and
  the short `mdie`, and the GitHub repository becomes
  [tonpai1007/mdesign](https://github.com/tonpai1007/mdesign).
- Add checked-in example deliverables (`examples/`) for the armchair and stepped
  shaft demos, including STEP, STL, SCAD, SVG and HTML reports.
- Rewrite the README to lead with a runnable demo, install steps and sample
  solver output.
- Make the package publishable: project URLs, keywords, OS-independent
  classifier, `MANIFEST.in`, and a release workflow for PyPI trusted publishing.
- Ship the DOCX report template inside `reporting/templates/` so templated DOCX
  generation works from an installed wheel, and resolve it relative to the
  package instead of the current working directory.
- Add a CI packaging job that builds the wheel, runs `twine check`, installs it
  into a clean environment and executes a prompt end to end.

## 0.2.0

- Initial public layout: CLI, deterministic physics solvers, CAD export,
  reporting, converter and optimizer.
