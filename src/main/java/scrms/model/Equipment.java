package scrms.model;

public class Equipment {
    private int id;
    private int labId;
    private String name;
    private String status; // OK, MAINTENANCE, BROKEN
    private int usageHours;
    private int errorCount;
    private int ageYears;
    
    // Constructors
    public Equipment() {}
    
    public Equipment(int labId, String name, String status, int usageHours, int errorCount, int ageYears) {
        this.labId = labId;
        this.name = name;
        this.status = status;
        this.usageHours = usageHours;
        this.errorCount = errorCount;
        this.ageYears = ageYears;
    }
    
    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public int getLabId() { return labId; }
    public void setLabId(int labId) { this.labId = labId; }
    
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    public int getUsageHours() { return usageHours; }
    public void setUsageHours(int usageHours) { this.usageHours = usageHours; }
    
    public int getErrorCount() { return errorCount; }
    public void setErrorCount(int errorCount) { this.errorCount = errorCount; }
    
    public int getAgeYears() { return ageYears; }
    public void setAgeYears(int ageYears) { this.ageYears = ageYears; }
}