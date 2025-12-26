package parser;


/*Esta clase modela los atributos y metodos comunes a todos los distintos tipos de parser existentes en la aplicacion*/
public abstract class GeneralParser{
    protected Object response;
    public abstract void parsing() throws Exception;
    public Object getResponse(){
        return response;
    }
}
