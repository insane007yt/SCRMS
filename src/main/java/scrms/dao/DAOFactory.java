package scrms.dao;

/**
 * Factory class to create and manage DAO implementations
 */
public class DAOFactory {
    private static final UserDAO userDAO = new UserDAOImpl();
    private static final StudentDAO studentDAO = new StudentDAOImpl();
    private static final AttendanceDAO attendanceDAO = new AttendanceDAOImpl();
    private static final FacultyDAO facultyDAO = new FacultyDAOImpl();
    private static final EquipmentDAO equipmentDAO = new EquipmentDAOImpl();
    private static final MarksDAO marksDAO = new MarksDAOImpl();
    private static final LabsDAO labsDAO = new LabsDAOImpl();
    private static final AnnouncementsDAO announcementsDAO = new AnnouncementsDAOImpl();
    private static final MaintenanceDAO maintenanceDAO = new MaintenanceDAOImpl();
    
    public static UserDAO getUserDAO() {
        return userDAO;
    }
    
    public static StudentDAO getStudentDAO() {
        return studentDAO;
    }
    
    public static AttendanceDAO getAttendanceDAO() {
        return attendanceDAO;
    }
    
    public static FacultyDAO getFacultyDAO() {
        return facultyDAO;
    }

    public static EquipmentDAO getEquipmentDAO() {
        return equipmentDAO;
    }

    public static MarksDAO getMarksDAO() {
        return marksDAO;
    }

    public static LabsDAO getLabsDAO() {
        return labsDAO;
    }

    public static AnnouncementsDAO getAnnouncementsDAO() {
        return announcementsDAO;
    }

    public static MaintenanceDAO getMaintenanceDAO() {
        return maintenanceDAO;
    }
}