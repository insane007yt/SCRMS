package scrms.dao;

import scrms.model.Student;
import java.util.List;

public interface StudentDAO {
    Student findById(int id);
    Student findByUserId(int userId);
    List<Student> findAll();
    List<Student> findByDepartment(String department);
    void create(Student student);
    void update(Student student);
    void delete(int id);
    int countAll();
}