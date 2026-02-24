package scrms.ai;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

public class PerformancePredictorTest {
    @Test
    public void testHeuristicPrediction() {
        PerformancePredictor p = new PerformancePredictor();
        double score = p.predict(80.0, 85.0, 60.0);
        // Heuristic: 0.5*80 + 0.4*85 + 0.1*60 = 40 + 34 + 6 = 80
        assertEquals(80.0, Math.round(score), 0.1);
    }

    @Test
    public void testModelLoadDoesNotThrow() {
        PerformancePredictor p = new PerformancePredictor();
        double score = p.predict(70.0, 75.0, 50.0);
        assertTrue(!Double.isNaN(score));
    }
}
