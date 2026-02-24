package scrms.dao;

import scrms.model.Attendance;
import java.time.LocalDate;
import java.util.List;

public interface AttendanceDAO {
    List<Attendance> findByStudentId(int studentId);
    List<Attendance> findByDateRange(int studentId, LocalDate from, LocalDate to);
    double getAttendancePercentage(int studentId);
    void create(Attendance attendance);
    void update(Attendance attendance);
    void delete(int id);
    List<Attendance> findAll();
}