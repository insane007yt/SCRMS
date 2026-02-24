package scrms.model;

public class Lab {
    private int id;
    private String name;
    private int energyWatts;
    
    // Constructors
    public Lab() {}
    
    public Lab(String name, int energyWatts) {
        this.name = name;
        this.energyWatts = energyWatts;
    }
    
    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    
    public int getEnergyWatts() { return energyWatts; }
    public void setEnergyWatts(int energyWatts) { this.energyWatts = energyWatts; }
}