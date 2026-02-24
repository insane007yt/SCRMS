package scrms.util;

import weka.classifiers.rules.ZeroR;
import weka.classifiers.Classifier;
import weka.core.Attribute;
import weka.core.DenseInstance;
import weka.core.Instances;

import java.io.File;
import java.io.FileOutputStream;
import java.io.OutputStream;
import java.util.ArrayList;

/**
 * Creates simple placeholder Weka models at runtime if model files are missing.
 * This avoids requiring binary model files in source and enables the predictors
 * to load a basic classifier for demo purposes.
 */
public class ModelInitializer {
    public static void createModelsIfMissing() {
        try {
            String baseDir = System.getProperty("user.dir") + File.separator + "target" + File.separator + "classes" + File.separator + "models";
            File dir = new File(baseDir);
            if (!dir.exists()) dir.mkdirs();

            File perf = new File(dir, "performance.model");
            if (!perf.exists()) {
                // Create a trivial ZeroR model (predicts mean) for performance
                ZeroR model = new ZeroR();
                // build dummy dataset
                ArrayList<Attribute> attrs = new ArrayList<>();
                attrs.add(new Attribute("attendance"));
                attrs.add(new Attribute("avgMarks"));
                attrs.add(new Attribute("participation"));
                attrs.add(new Attribute("class"));
                Instances data = new Instances("perf", attrs, 0);
                data.setClassIndex(data.numAttributes()-1);
                // add a single dummy instance
                DenseInstance inst = new DenseInstance(data.numAttributes());
                inst.setDataset(data);
                inst.setValue(0, 80);
                inst.setValue(1, 80);
                inst.setValue(2, 50);
                inst.setValue(3, 80);
                data.add(inst);
                model.buildClassifier(data);
                try (OutputStream os = new FileOutputStream(perf)) {
                    weka.core.SerializationHelper.write(os, model);
                }
            }

            File maint = new File(dir, "maintenance.model");
            if (!maint.exists()) {
                ZeroR model = new ZeroR();
                ArrayList<Attribute> attrs = new ArrayList<>();
                attrs.add(new Attribute("usage"));
                attrs.add(new Attribute("errors"));
                attrs.add(new Attribute("age"));
                attrs.add(new Attribute("class"));
                Instances data = new Instances("maint", attrs, 0);
                data.setClassIndex(data.numAttributes()-1);
                DenseInstance inst = new DenseInstance(data.numAttributes());
                inst.setDataset(data);
                inst.setValue(0, 100);
                inst.setValue(1, 1);
                inst.setValue(2, 2);
                inst.setValue(3, 50);
                data.add(inst);
                model.buildClassifier(data);
                try (OutputStream os = new FileOutputStream(maint)) {
                    weka.core.SerializationHelper.write(os, model);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
