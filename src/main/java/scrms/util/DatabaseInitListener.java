package scrms.util;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import scrms.util.ModelInitializer;

@WebListener
public class DatabaseInitListener implements ServletContextListener {
    
    @Override
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println("Initializing SCRMS database... [" + java.time.ZonedDateTime.now() + "]");
        try {
            System.out.println("Working dir: " + System.getProperty("user.dir"));
            System.out.println("Classpath: " + System.getProperty("java.class.path").replaceAll(";", "\n  "));
        } catch (Exception _ex) {
            // ignore
        }
        try {
            // Ensure placeholder ML models exist for demo/prediction
            ModelInitializer.createModelsIfMissing();
            DatabaseInitializer.initialize();
            System.out.println("Database initialized successfully!");
        } catch (Exception e) {
            System.err.println("Failed to initialize database: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        // Cleanup if needed
    }
}