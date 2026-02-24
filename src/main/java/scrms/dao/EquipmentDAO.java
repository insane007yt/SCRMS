package scrms.dao;

import scrms.model.Equipment;
import java.util.List;

public interface EquipmentDAO {
    Equipment findById(int id);
    List<Equipment> findByLabId(int labId);
    List<Equipment> findByStatus(String status);
    List<Equipment> findAll();
    void create(Equipment equipment);
    void update(Equipment equipment);
    void delete(int id);
}
