package namedEntity.heuristic;

import java.util.Map;
import java.util.List;
import namedEntity.NamedEntity;

public abstract class Heuristic {

    protected static Map<String, String> categoryMap = Map.ofEntries(
        // Personas → Apellido, Nombre
        Map.entry("Musk", "Persona:Apellido"),
        Map.entry("Elon", "Persona:Nombre"),
        Map.entry("Biden", "Persona:Apellido"),
        Map.entry("Joe", "Persona:Nombre"),
        Map.entry("Trump", "Persona:Apellido"),
        Map.entry("Donald", "Persona:Nombre"),
        Map.entry("Messi", "Persona:Apellido"),
        Map.entry("Lionel", "Persona:Nombre"),
        Map.entry("Obama", "Persona:Apellido"),
        Map.entry("Barack", "Persona:Nombre"),
        Map.entry("Michelle", "Persona:Nombre"),
        Map.entry("Greta", "Persona:Nombre"),
        Map.entry("Thunberg", "Persona:Apellido"),
        Map.entry("Hillary", "Persona:Nombre"),
        Map.entry("Clinton", "Persona:Apellido"),
        Map.entry("Bezos", "Persona:Apellido"),
        Map.entry("Jeff", "Persona:Nombre"),
        Map.entry("Gates", "Persona:Apellido"),
        Map.entry("Bill", "Persona:Nombre"),
        Map.entry("Zuckerberg", "Persona:Apellido"),
        Map.entry("Mark", "Persona:Nombre"),

        // Lugar → País, Ciudad, Dirección, Otro
        Map.entry("USA", "Lugar:País"),
        Map.entry("United States", "Lugar:País"),
        Map.entry("Argentina", "Lugar:País"),
        Map.entry("Russia", "Lugar:País"),
        Map.entry("Moscow", "Lugar:Ciudad"),
        Map.entry("New York", "Lugar:Ciudad"),
        Map.entry("Buenos Aires", "Lugar:Ciudad"),
        Map.entry("Wall Street", "Lugar:Dirección"),
        Map.entry("Sahara", "Lugar:Otro"),

        // Organización
        Map.entry("Microsoft", "Organización"),
        Map.entry("Apple", "Organización"),
        Map.entry("Google", "Organización"),
        Map.entry("Amazon", "Organización"),
        Map.entry("Meta", "Organización"),
        Map.entry("Tesla", "Organización"),
        Map.entry("SpaceX", "Organización"),
        Map.entry("OpenAI", "Organización"),
        Map.entry("Netflix", "Organización"),
        Map.entry("Disney", "Organización"),
        Map.entry("CNN", "Organización"),
        Map.entry("BBC", "Organización"),
        Map.entry("NASA", "Organización"),
        Map.entry("Pfizer", "Organización"),
        Map.entry("Moderna", "Organización"),
        Map.entry("FBI", "Organización"),
        Map.entry("CIA", "Organización"),
        Map.entry("Pentagon", "Organización"),
        Map.entry("Congress", "Organización"),
        Map.entry("Senate", "Organización"),

        // Producto
        Map.entry("iPhone", "Producto"),
        Map.entry("Windows", "Producto"),
        Map.entry("Samsung", "Producto"),

        // Evento
        Map.entry("World Cup", "Evento"),
        Map.entry("Olympics", "Evento"),

        // Fecha
        Map.entry("2024", "Fecha")
    );
    
    
    public String getCategory(String entity){
        return categoryMap.getOrDefault(entity, "Other");
    }
    
    public abstract boolean isEntity(String word);

    public static void printAll(List<NamedEntity> namedEntityList, String title){
        System.out.println("--------------------------------------------------------------------------");
    System.out.printf("Título: %s%n", title);
    System.out.printf("%-20s %-15s %-15s %-10s%n", "Nombre", "Categoría", "Subcategoría", "Frecuencia");
    System.out.println("--------------------------------------------------------------------------");

    for (NamedEntity entidad : namedEntityList) {
        String nombre = entidad.getName();
        String categoriaCompleta = entidad.getCategory();
        int frecuencia = entidad.getFrequency();

        String categoria = "-";
        String subcategoria = "-";

            if (categoriaCompleta != null) {
                String[] parts = categoriaCompleta.split(":", 2);
                categoria = parts[0];
                if (parts.length > 1) {
                    subcategoria = parts[1];
                }
            }

            System.out.printf("%-20s %-15s %-15s %-10d%n", nombre, categoria, subcategoria, frecuencia);
        }
    }
}
   
		

