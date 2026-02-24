package scrms.model;

import java.time.LocalDateTime;

public class Schedule {
    private int id;
    private String course;
    private String room;
    private LocalDateTime startTime;
    private LocalDateTime endTime;
    
    // Constructors
    public Schedule() {}
    
    public Schedule(String course, String room, LocalDateTime startTime, LocalDateTime endTime) {
        this.course = course;
        this.room = room;
        this.startTime = startTime;
        this.endTime = endTime;
    }
    
    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public String getCourse() { return course; }
    public void setCourse(String course) { this.course = course; }
    
    public String getRoom() { return room; }
    public void setRoom(String room) { this.room = room; }
    
    public LocalDateTime getStartTime() { return startTime; }
    public void setStartTime(LocalDateTime startTime) { this.startTime = startTime; }
    
    public LocalDateTime getEndTime() { return endTime; }
    public void setEndTime(LocalDateTime endTime) { this.endTime = endTime; }
}