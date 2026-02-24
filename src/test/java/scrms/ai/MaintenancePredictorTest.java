package scrms.ai;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

public class MaintenancePredictorTest {
    @Test
    public void testHeuristicPrediction() {
        MaintenancePredictor m = new MaintenancePredictor();
        double risk = m.predictMaintenanceRisk(100.0, 2.0, 3.0);
        // Heuristic: 0.6*100 + 0.3*2 + 0.1*3 = 60 + 0.6 + 0.3 = 60.9
        assertEquals(61.0, Math.round(risk), 0.1);
    }

    @Test
    public void testModelLoadDoesNotThrow() {
        MaintenancePredictor m = new MaintenancePredictor();
        double risk = m.predictMaintenanceRisk(50.0, 1.0, 1.0);
        assertTrue(!Double.isNaN(risk));
    }
}
