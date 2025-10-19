# 🌍 Azure Outside-Country Access — Forms → SharePoint → Power Automate → Entra ID

[![Redaction Status](https://img.shields.io/badge/Redaction-Verified-green)](#-redaction--security)
[![Secrets](https://img.shields.io/badge/Secrets-None-blue)](#-redaction--security)

> **Security note:** This repository contains **no tenant names, IPs, usernames, or secrets**. All sensitive values are replaced with placeholders like `<TENANT_NAME>`, `<GROUP_OBJECT_ID>`, `<SITE_URL>`, and `<LIST_NAME>`.


> Clean, production-ready repo documenting a real-world pattern to grant **approved** users access to Azure from outside a country (e.g., UK) via a governed workflow:
> **Microsoft Forms → SharePoint List → Power Automate → Entra ID Group → Conditional Access**.  
> ⚠️ All content is **redacted**. Replace placeholders like `<TENANT_NAME>` and `<GROUP_OBJECT_ID>` in your environment.

---

## ✨ What you get
- End-to-end docs and runbook for building and operating the workflow
- Minimal scripts for discovery and group updates (PowerShell)
- ✅ Cutover, verification, and rollback steps
- 🧹 No secrets, no tenant names, no IPs — fully generic

---

## 🧩 Architecture (high-level)

```mermaid
sequenceDiagram
    autonumber
    actor U as User
    participant MF as Microsoft Forms
    participant SP as SharePoint List
    participant PA as Power Automate Flow
    participant A as Approver
    participant E as Entra ID Group
    participant CA as Conditional Access

    U->>MF: Submit travel/access request ✈️
    MF-->>SP: Create list item (Request, Dates, Reason, Manager)
    PA-->>A: Send approval request (Teams/Email)
    A-->>PA: Approve or Reject ✅❌
    alt Approved
        PA-->>E: Add user to "Outside-Country Access" group
        E-->>CA: Group evaluated in policy (exclusion/allow rule)
        CA-->>U: Access from outside country is allowed (time-bound)
    else Rejected / Expired
        PA-->>E: Ensure user not in group
        E-->>CA: Policy evaluates → block remains
    end
```

---

## 🗺️ Migration Stages
**Discovery → Build → Cutover → Verification → Rollback**

1. **Discovery** 🔎
   - Identify target Conditional Access policy and desired country scope.
   - Create (or validate) a dedicated **assigned** Entra ID security group used by policy.
   - Confirm approval chain and data fields required (dates, reason, approver).

2. **Build** 🧱
   - Create **Microsoft Form** with required fields.
   - Create **SharePoint List** with matching columns for governance and reporting.
   - Build **Power Automate** flow:
     - Trigger on new form response → write to SharePoint
     - Send **approval** to the manager or security approver
     - On approve: add user to Entra group; set expiration
     - On reject/expired: remove user from group; update SharePoint

3. **Cutover** 🚀
   - Freeze changes, export flow definition, and take a backup of the group membership.
   - Point the production flow to the production SharePoint list and group.
   - Enable conditional access policy referencing the group.

4. **Verification** ✅
   - Submit test requests (approved & rejected).
   - Validate group membership adds/removes.
   - Confirm sign-in behavior from an out-of-country network (test account).

5. **Rollback** 🔁
   - Disable flow and conditional access references to the group.
   - Remove temporary group members; restore previous membership snapshot.
   - Re-enable the prior process if there was one.

---

## 🏁 Quickstart

### Prereqs
- Azure AD / Entra ID admin with **Group Administrator** (or scoped) permissions
- SharePoint site with permission to create a list
- Power Automate license for flow owner
- (Optional) GitHub Desktop / Git CLI / VS Code for versioning

### Deploy
1. **Create the Entra ID group** (Assigned):
   - Name: `ConditionalAccess-OutsideCountry-Exclusions`
   - Copy the **Object ID** → use in flow/group scripts.

2. **Create the SharePoint List** (columns):
   - `Title` (Single line) – Request title or user UPN
   - `RequesterUPN` (Single line)
   - `ManagerUPN` (Single line)
   - `DateFrom` (Date/Time)
   - `DateTo` (Date/Time)
   - `Reason` (Multiple lines)
   - `Status` (Choice: Pending, Approved, Rejected, Expired)
   - `GroupAction` (Choice: Add, Remove, None)
   - `Notes` (Multiple lines)

3. **Create the Microsoft Form**:
   - Mirror the fields above (Requester, Dates, Reason, Manager Email)

4. **Import/Build the Power Automate Flow**:
   - Use `scripts/powerautomate-export.json` as a structural reference.
   - Configure connections for Forms, SharePoint, and Entra ID (Graph).
   - Set **Group Object ID** and SharePoint site/list names as environment variables or variables in the flow.

5. **Wire Conditional Access**:
   - In your target policy, reference the **exclusion** or **allow** condition: the group created in step 1.

---

## 🧪 Testing
- Submit a form as a test user (not an admin).
- Approve the request.
- Verify the Entra group membership and **automatic removal** when `DateTo` passes.
- Try sign-in from an out-of-country network (test only) and confirm expected behavior.

---

## 🛡️ Redaction & Security
- This repo contains **no secrets**. Never commit tenant IDs, public IPs, or internal URLs.
- Replace placeholders like `<TENANT_NAME>`, `<SITE_URL>`, `<LIST_NAME>`, and `<GROUP_OBJECT_ID>`.
- Use least-privilege app permissions if you automate via Graph.

---

## 📂 Repository Layout
```
.
├── README.md
├── RUNBOOK.md
├── docs/
│   ├── OVERVIEW.md
│   ├── ARCHITECTURE.md
│   ├── CUTOVER_CHECKLIST.md
│   ├── ROLLBACK.md
│   └── SECURITY.md
└── scripts/
    ├── discover-requests.ps1
    ├── update-entra-group.ps1
    └── powerautomate-export.json
```

---

## ⤴️ Versioning & Git
```bash
git init
git add .
git commit -m "Initial commit: outside-country access workflow"
git branch -M main
git remote add origin <YOUR_EMPTY_GITHUB_REPO_URL>
git push -u origin main
```

---

## 🧹 Troubleshooting
- Ensure your flow **owner** has permission to add/remove members in Entra ID.
- If approvals fail, check **Power Automate connections** and mailbox rules.
- If group changes don’t reflect in sign-ins, allow for **Conditional Access policy propagation** and sign-out/in.

---

## 🙌 Credits
Built with ❤️ for clean, auditable, and secure access enablement. No real org details are included.