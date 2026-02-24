package scrms.model;

import java.time.LocalDateTime;

public class Prediction {
    private int id;
    private Integer studentId; // Nullable for equipment predictions
    private Integer equipmentId; // Nullable for performance predictions
    private String type; // PERFORMANCE, MAINTENANCE
    private double predictionValue;
    private LocalDateTime createdAt;
    
    // Constructors
    public Prediction() {}
    
    public Prediction(Integer studentId, Integer equipmentId, String type, double predictionValue) {
        this.studentId = studentId;
        this.equipmentId = equipmentId;
        this.type = type;
        this.predictionValue = predictionValue;
        this.createdAt = LocalDateTime.now();
    }
    
    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public Integer getStudentId() { return studentId; }
    public void setStudentId(Integer studentId) { this.studentId = studentId; }
    
    public Integer getEquipmentId() { return equipmentId; }
    public void setEquipmentId(Integer equipmentId) { this.equipmentId = equipmentId; }
    
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    
    public double getPredictionValue() { return predictionValue; }
    public void setPredictionValue(double predictionValue) { this.predictionValue = predictionValue; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}