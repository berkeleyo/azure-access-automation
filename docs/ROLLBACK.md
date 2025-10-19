# ROLLBACK

**Objective**: Safely revert to pre-change state.

**Immediate Steps**
1. Disable the Power Automate flow(s).
2. Remove the Entra group from the Conditional Access policy (or disable the policy change).
3. Restore Entra group membership from your pre-cutover CSV snapshot.
4. Communicate rollback and capture lessons learned.