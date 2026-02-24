package scrms.dao;

import scrms.model.MaintenanceRequest;
import java.util.List;

public interface MaintenanceDAO {
    List<MaintenanceRequest> findAll();
    void create(MaintenanceRequest req);
    void updateStatus(int id, String status);
}
