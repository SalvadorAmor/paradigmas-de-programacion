package parser;
import java.io.Serializable;


/*Esta clase modela los atributos y metodos comunes a todos los distintos tipos de parser existentes en la aplicacion*/
public abstract class GeneralParser implements Serializable{
    protected Object response;
    public abstract void parsing() throws Exception;
    public Object getResponse(){
        return response;
    }
}
