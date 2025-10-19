# RUNBOOK — Outside-Country Access Workflow

This runbook details the **operational** steps to build, cut over, verify, and roll back the solution.

---

## 1) Discovery 🔎

**Inputs**
- Country scope and policy intent
- Approver model (manager vs. security approver group)
- Target Entra ID group name
- Form/List fields and retention requirements

**Outputs**
- Group created (Assigned) and empty
- SharePoint site chosen
- Draft Form and List schema
- Change ticket raised (if applicable)

**Tasks**
1. Identify the Conditional Access policy to integrate.
2. Create **Assigned** group `ConditionalAccess-OutsideCountry-Exclusions`.
3. Define Microsoft Form fields (Requester, Dates, Reason, Manager).
4. Define SharePoint List column schema.
5. Confirm approval flow and expiry behavior.

---

## 2) Build 🧱

1. **SharePoint List** — create columns as per README.
2. **Form** — mirror fields; require organization sign-in.
3. **Power Automate Flow**:
   - Trigger: *When a new response is submitted* (Forms)
   - Actions:
     - Get response details
     - Create item (SharePoint)
     - Start and wait for an approval (Approver = ManagerUPN or security approver)
     - **Condition:** Approved?
       - **Yes:** Add user to Entra group; set `Status=Approved`, `GroupAction=Add`
       - **No:** `Status=Rejected`, `GroupAction=None`
   - **Scheduled cleanup flow** (optional): daily check for expired `DateTo` → remove user
4. **Connections**: Owner must have permission to write to SP list and modify Entra groups.

Artifacts:
- `scripts/powerautomate-export.json` (structure-only, no secrets).

---

## 3) Cutover 🚀

**Pre-checks**
- Group Object ID recorded
- SharePoint List URL and List Name confirmed
- Flow connections tested in lower environment
- Conditional Access change scheduled

**Actions**
1. Export current group membership to CSV (audit).
2. Import/enable the production flow and set variables for:
   - `<GROUP_OBJECT_ID>`
   - `<SITE_URL>` and `<LIST_NAME>`
3. Enable Conditional Access policy referencing the group.
4. Announce the new request process to users.

**Decision Point**
- If errors occur in approval or group add/remove, **stop here** and revert (see rollback).

---

## 4) Verification ✅

1. Submit a test request with valid dates.
2. Approve the request.
3. Confirm:
   - SharePoint item updated to `Approved`
   - User appears in Entra group
   - After `DateTo`, user is removed (manual or scheduled cleanup)
4. Attempt sign-in from non-allowed country using a test account.

---

## 5) Rollback 🔁

**Triggers**
- Unexpected access behavior
- Approval or group automation failure
- Emergency change request

**Steps**
1. Disable the flow(s) in Power Automate.
2. Remove the Entra group from Conditional Access policy (or disable policy).
3. Restore previous group membership from CSV if modified.
4. Communicate rollback to stakeholders and update incident/change records.

---

## 6) Operational Care & Feeding 🩺

- Weekly: review SharePoint list for stale `Approved` items past `DateTo`.
- Monthly: export group membership for audit.
- Annually: review policy scope and approver list.

**Monitoring**
- Sign-in logs filtered on Conditional Access policy result
- Power Automate run history for failures
- Audit logs for group membership changes