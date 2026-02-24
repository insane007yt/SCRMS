package scrms.ai;

import java.io.InputStream;
import weka.classifiers.Classifier;
import weka.core.DenseInstance;
import weka.core.Instance;
import weka.core.Instances;

public class MaintenancePredictor {
    private Classifier model = null;

    public MaintenancePredictor() {
        try (InputStream is = getClass().getClassLoader().getResourceAsStream("models/maintenance.model")) {
            if (is != null) {
                this.model = (Classifier) weka.core.SerializationHelper.read(is);
            }
        } catch (Exception e) {
            this.model = null;
        }
    }

    public double predictMaintenanceRisk(double usageHours, double errorCount, double ageYears) {
        if (model != null) {
            try {
                Instances template = new Instances(new java.io.StringReader("@relation temp\n@attribute usage numeric\n@attribute errors numeric\n@attribute age numeric\n@attribute class numeric\n@data\n"));
                template.setClassIndex(template.numAttributes()-1);
                Instance inst = new DenseInstance(template.numAttributes());
                inst.setDataset(template);
                inst.setValue(0, usageHours);
                inst.setValue(1, errorCount);
                inst.setValue(2, ageYears);
                double pred = model.classifyInstance(inst);
                return pred;
            } catch (Exception e) {
                // fallback
            }
        }
        return 0.6 * usageHours + 0.3 * errorCount + 0.1 * ageYears;
    }
}
