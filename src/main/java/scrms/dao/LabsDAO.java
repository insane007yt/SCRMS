package scrms.dao;

import scrms.model.LabInfo;
import java.util.List;

public interface LabsDAO {
    List<LabInfo> findAll();
    LabInfo findById(int id);
    void create(LabInfo lab);
    void update(LabInfo lab);
    void delete(int id);
}
