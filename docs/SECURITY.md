# SECURITY

**Principles**
- Least privilege for flow connections and scripts
- No secrets or tenant identifiers committed to source
- Audit changes to Conditional Access and group membership

**Permissions**
- Flow owner: SharePoint List write, Approvals, and Group Administrator (scoped)
- Scripts: Use delegated or app permissions via Microsoft Graph with consent

**Data Handling**
- SharePoint list stores minimal PII (UPNs, dates, reason)
- Retention per your internal policy
- Avoid free-text storing of sensitive details in the `Reason` field

**Monitoring**
- Review sign-in logs for policy results
- Alert on flow failures and Graph errors