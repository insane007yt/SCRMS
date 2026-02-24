package scrms.dao;

import scrms.model.Faculty;

public interface FacultyDAO {
    Faculty findByUserId(int userId);
}