<!--
OpenSpec delta in the central store:
  openspec/changes/<change-id>/specs/contracts/<contract>/spec.md   (cross-repo contract)
  openspec/changes/<change-id>/specs/<repo>/<capability>/spec.md    (repo capability)

Describes OBSERVABLE BEHAVIOR only (no implementation mechanism). Once all code PRs
have merged, `openspec archive <change-id>` folds it into openspec/specs/.
-->

## ADDED Requirements

### Requirement: <name>
The system SHALL <behavior>. (Constrained by: <ADR IDs>)

#### Scenario: <name>
- **WHEN** <trigger>
- **THEN** <observable outcome>

## MODIFIED Requirements

### Requirement: <existing name, verbatim>
<Full new text of the requirement.>

## REMOVED Requirements

### Requirement: <existing name>
**Reason**: <why> · **Migration**: <what callers do instead>
