package scrms.util;

import org.mindrot.jbcrypt.BCrypt;

public class HashGen {
    public static void main(String[] args) {
        String hash = BCrypt.hashpw("password123", BCrypt.gensalt());
        System.out.println(hash);
    }
}
