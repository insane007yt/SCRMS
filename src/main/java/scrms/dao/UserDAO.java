package scrms.dao;

import scrms.model.User;

public interface UserDAO {
    User findByUsername(String username);
    void create(User user);
}
