package scrms.model;

public class Marks {
    private int id;
    private int studentId;
    private String subject;
    private int marks;
    
    // Constructors
    public Marks() {}
    
    public Marks(int studentId, String subject, int marks) {
        this.studentId = studentId;
        this.subject = subject;
        this.marks = marks;
    }
    
    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public int getStudentId() { return studentId; }
    public void setStudentId(int studentId) { this.studentId = studentId; }
    
    public String getSubject() { return subject; }
    public void setSubject(String subject) { this.subject = subject; }
    
    public int getMarks() { return marks; }
    public void setMarks(int marks) { this.marks = marks; }
}