package scrms.dao;

import scrms.model.Marks;
import java.util.List;

public interface MarksDAO {
    List<Marks> findByStudentId(int studentId);
    List<Marks> findBySubject(String subject);
    double getAverageMarksByStudentId(int studentId);
    double getAverageMarksBySubject(String subject);
    void create(Marks marks);
    void update(Marks marks);
    void delete(int id);
    Marks findById(int id);
    List<Marks> findAll();
}
