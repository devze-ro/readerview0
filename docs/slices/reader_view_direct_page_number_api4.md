# Reader View direct page-number entry (API 4)

Date: 2026-08-10

Status: implemented and validated in Readerview0; re10 and 8vo adoption is a
separate consumer checkpoint

## Outcome

Readerview0 advances to API 4 / `0.4.0-dev` with one opt-in common-reader
interaction: selecting the displayed progress footer label opens a bounded
direct page-number popup. This remains reader chrome. Document seeking,
rendering, history, persistence, and format policy stay with each application.

API 3 behavior is preserved when
`ReaderViewFeature_DirectPageNumber` is absent. The footer remains a semantic
status label and no new popup, input record, or action path is published.

## Public contract

The appended feature is eligible only when all of these are true:

- shared progress chrome is visible;
- the document is open;
- location and page counts are nonzero;
- the projected progress state permits seeking; and
- `ReaderViewFeature_DirectPageNumber` is set.

The existing progress label then becomes a semantic button with the finite
`ReaderViewSemanticControl_DirectPageTrigger` identity. Its popup publishes a
Dialog, a single-line TextBox, a Go to Button, and a Status node when validation
fails. Native adapters use the appended semantic-control identities instead of
matching localized text.

The popup initializes its draft from `page_index + 1`, displays pages as
one-based decimal values, accepts only the range `1..page_count`, and returns
`ReaderViewAction_SeekLocation` with `entered_page - 1`. The action kind is not
renumbered or duplicated.

## Bounded state and validation

The page draft has 21 bytes: at most 20 decimal digits plus its terminator. It
has an independent eight-edit / 256-byte history and a dedicated
`UI0TextInputFrameInput`. The frozen API 3 one-record member remains in its
original position and size. API 4 appends a separate active two-record block at
the end of `ReaderViewFrameStorage`, so Find and direct-page input records can
coexist without moving any API 3 field or sharing caret, selection, undo, or
history state.

The supported MSVC default-packing layouts are frozen as literal evidence, not
only as offsets computed from the current declaration:

| Pointer width | API 3 `text_input_records` | API 3 `text_area_records` | API 3 prefix size / API 4 append offset |
| --- | ---: | ---: | ---: |
| 64 bit | 523840 | 524024 | 655808 |
| 32 bit | 518720 | 518904 | 639168 |

Compilation fails for either supported pointer width if UI0 record layout or an
earlier Readerview0 member moves one of these boundaries. A new pointer-width or
packing ABI requires explicit baseline evidence before it is supported.

The other API 4 struct additions are guarded at their frozen API 3 prefix sizes
as well: `ReaderViewLabels` 1008/504, `ReaderViewState` 15216/15196, and
`ReaderViewInput` 208/176 bytes for 64/32-bit pointers respectively.

Readerview0 is currently source-consumed, version-pinned, and unreleased; an
API update requires consumers to recompile against the matching header and
source. Tail growth of the nested `ReaderViewLabels` value is an intentional
API 3 precedent, so adding its five API 4 texts shifts the later
`ReaderViewProjection` members by exactly 80 bytes on 64-bit builds and 40
bytes on 32-bit builds. This source-ABI transition is frozen explicitly:

| Pointer width | API 3 `progress` | API 4 `progress` | API 3 `selection` | API 4 `selection` | API 3/API 4 projection size |
| --- | ---: | ---: | ---: | ---: | ---: |
| 64 bit | 1112 | 1192 | 1544 | 1624 | 1680 / 1760 |
| 32 bit | 568 | 608 | 864 | 904 | 960 / 1000 |

Compile-time and runtime checks cover the unchanged `labels` offset and every
shifted projection suffix member (`progress`, `settings`, `toc`, `find`,
`right`, and `selection`), not only the outer structure size. Preserving all
API 3 offsets inside `ReaderViewFrameStorage` is a deliberately stricter rule
because that large caller-owned scratch block has an established append-only
extension seam. Neither rule promises that an API 3 binary can call API 4.

Validation distinguishes empty, non-decimal, unsigned-64 overflow, and
out-of-range values. Invalid commits leave the popup open, focus the input, and
publish a clear localized Status. Editing back to a valid value clears that
status. An over-cap insertion is rejected and treated as validation failure; it
cannot commit the prior draft accidentally. Typed and pasted payloads are
preflighted with normalized selection state and a fixed scan bound. A rejected
frame leaves the draft and history unchanged, suppresses Enter for that frame,
and remains rejected until a valid edit replaces it. A truncated copy-out on
commit fails the frame explicitly with `ReaderViewFrameError_TextCapacity`.
Frames whose pointer input can alter the persisted selection receive no
selection, cut, or deletion capacity savings during insertion preflight; the
conservative bound prevents a pointer collapse from turning an exact-capacity
typed or pasted payload into a partial insertion.
`UINT64_MAX` is accepted as a one-based page when `page_count` permits it and
maps exactly to `UINT64_MAX - 1`.

Escape and pointer click-away cancel without an action. Enter in the input,
keyboard activation of Go to, pointer activation, and native accessibility
invocation all use the same bounded commit path. Commit and cancellation restore
the exact footer trigger. A successful commit also clears the draft and its
bounded undo history. Withdrawing seek capability, the feature, open state,
visible progress, location ownership, or page ownership closes and resets stale
popup interaction without replaying it elsewhere.

## Rendering and accessibility

The popup is centered and clamped to the reader bounds at no more than 320 by
178 pixels. Popup-root text-input draw records are emitted after the popup
surface so the field cannot be obscured. Focus traversal is contained between
the input and Go to control while the popup root is active. The background Find
input remains published but blocked, preserving its independent draft and
history.

## Dependency and consumer audit

- Readerview0 API/version: 4 / `0.4.0-dev`;
- UI0 API/commit: 91 / `b1cf8e4fbe7e06b9799e251665bbe491ae4c22b5`;
- UI0 Ground0 source closure:
  `eda25991cc8bfbdb59e21508a8e0abd6d2263c0b`;
- no Reader0, application, allocation, persistence, or platform dependency was
  added; and
- re10 and 8vo must deliberately update their Readerview0 API pin, project the
  feature only for page-addressable documents, and translate the zero-based
  action. Their source changes and host smokes are not part of this isolated
  package diff.

## Regression evidence

The strict MSVC C11 `/W4 /WX` package build, exact clean dependency guard,
architecture audit, and complete package suite cover:

- unchanged footer semantics and inert pointer behavior without the feature;
- every eligibility and withdrawal gate, including seek capability, progress
  visibility, document state, and nonzero location/page ownership;
- bounded popup geometry and correct draw order;
- one-based draft and semantic range with zero-based seek actions;
- the frozen API 3 storage prefix plus the appended active API 4 record block;
- the frozen API 3 projection baseline and the exact nested-label tail shift;
- simultaneous Find and direct-page text-input records and separate histories;
- Enter, pointer Go to, forward/backward contained traversal, keyboard
  activation, and accessibility paths;
- same-frame pointer press/drag cannot collapse a selection and bypass
  transactional typed or pasted text preflight;
- Escape, click-away, focus restoration, and full owner-withdrawal cleanup;
- corrupt negative/oversized editor-state normalization;
- corrupt bounded-history payload rejection before undo/redo traversal;
- empty/non-decimal, out-of-range, unsigned overflow, atomic over-cap typed and
  pasted input, and explicit transfer-capacity failure behavior; and
- exact `UINT64_MAX` one-based endpoint handling.
