package scrms.dao;

import scrms.model.Announcement;
import java.util.List;

public interface AnnouncementsDAO {
    List<Announcement> findAll();
    void create(Announcement a);
    void delete(int id);
}
