// src/utils/competencyLabel.js
// Single source of truth for how a competency is labelled in CL/IDP tables:
//   "Claims Adjudication (Technical Skills)"
//
// Kept here rather than inlined per page because the CL competency table is
// rendered in seven places (the create form, the CL-details modal, and the five
// role review pages) — inlining the same ternary seven times is how the existing
// duplication in this codebase got started.

/**
 * Format a competency for display as "Name (Area)".
 * Falls back to just the name when no area is set, so a row never renders "Name ()".
 * Whitespace is collapsed because some competency_area values in the database
 * contain embedded newlines (e.g. "Communication\r\nSkills").
 *
 * @param {string} name  competency name
 * @param {string} area  competency_area
 * @returns {string}
 */
export function competencyLabel(name, area) {
  const clean = (v) => String(v ?? '').replace(/\s+/g, ' ').trim();
  const n = clean(name);
  const a = clean(area);
  if (!n) return a ? `(${a})` : 'N/A';
  return a ? `${n} (${a})` : n;
}

export default competencyLabel;
