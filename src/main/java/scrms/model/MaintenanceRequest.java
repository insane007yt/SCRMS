package scrms.model;

import java.time.LocalDateTime;

public class MaintenanceRequest {
    private int id; // request_id
    private Integer labId;
    private String labName; // optional join output
    private String issue;
    private String priority; // Low | Medium | High | Urgent
    private String status;   // Pending | In Progress | Resolved | Cancelled
    private Integer requestedByUserId;
    private LocalDateTime requestedAt;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public Integer getLabId() { return labId; }
    public void setLabId(Integer labId) { this.labId = labId; }
    public String getLabName() { return labName; }
    public void setLabName(String labName) { this.labName = labName; }
    public String getIssue() { return issue; }
    public void setIssue(String issue) { this.issue = issue; }
    public String getPriority() { return priority; }
    public void setPriority(String priority) { this.priority = priority; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Integer getRequestedByUserId() { return requestedByUserId; }
    public void setRequestedByUserId(Integer requestedByUserId) { this.requestedByUserId = requestedByUserId; }
    public LocalDateTime getRequestedAt() { return requestedAt; }
    public void setRequestedAt(LocalDateTime requestedAt) { this.requestedAt = requestedAt; }
}
