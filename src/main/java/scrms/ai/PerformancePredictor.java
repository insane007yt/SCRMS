package scrms.ai;

import java.io.InputStream;
import weka.classifiers.Classifier;
import weka.core.DenseInstance;
import weka.core.Instance;
import weka.core.Instances;

public class PerformancePredictor {
    private Classifier model = null;

    public PerformancePredictor() {
        try (InputStream is = getClass().getClassLoader().getResourceAsStream("models/performance.model")) {
            if (is != null) {
                // load Weka model
                this.model = (Classifier) weka.core.SerializationHelper.read(is);
            }
        } catch (Exception e) {
            // model not available or failed to load; fall back to heuristic
            this.model = null;
        }
    }

    public double predict(double attendanceRate, double avgMarks, double participation) {
        if (model != null) {
            try {
                // Create a single-instance dataset; placeholder attribute setup
                Instances template = new Instances(new java.io.StringReader("@relation temp\n@attribute attendance numeric\n@attribute avgMarks numeric\n@attribute participation numeric\n@attribute class numeric\n@data\n"));
                template.setClassIndex(template.numAttributes()-1);
                Instance inst = new DenseInstance(template.numAttributes());
                inst.setDataset(template);
                inst.setValue(0, attendanceRate);
                inst.setValue(1, avgMarks);
                inst.setValue(2, participation);
                double pred = model.classifyInstance(inst);
                return pred;
            } catch (Exception e) {
                // fallback
            }
        }
        // Fallback heuristic
        return 0.5 * attendanceRate + 0.4 * avgMarks + 0.1 * participation;
    }
}
