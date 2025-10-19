# ARCHITECTURE

```mermaid
flowchart LR
    U[User] --> F[Microsoft Forms]
    F --> S[SharePoint List]
    S --> P[Power Automate]
    P -->|Approve| G[(Entra ID Group)]
    P -->|Reject/Expire| G
    G --> C[Conditional Access Policy]
    C --> R{Allow Outside-Country?}
```

**Key Components**
- **Form**: RequesterUPN, ManagerUPN, DateFrom, DateTo, Reason
- **SharePoint List**: Authoritative record of requests and status
- **Flow**: Approval, add/remove to group, and expiry cleanup
- **Entra Group**: Assigned security group used in policy include/exclude

**Design Notes**
- Use **assigned** group (not dynamic) for deterministic control.
- Consider **Access Reviews** for periodic revalidation.
- For expiry, either schedule a cleanup flow or use lifecycle rules in your automation.