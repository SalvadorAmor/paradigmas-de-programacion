package parser;


import org.json.JSONObject;
import java.io.FileReader;
import org.json.JSONTokener;
import org.json.JSONArray;
import java.util.ArrayList;
import java.util.List;
import subscription.SingleSubscription;
import subscription.Subscription;

/*
 * Esta clase implementa el parser del  archivo de suscripcion (json)
 * Leer https://www.w3docs.com/snippets/java/how-to-parse-json-in-java.html
 * */


public class SubscriptionParser extends GeneralParser{
    
    private String jsonPath;

    public SubscriptionParser(String jsonPath) throws Exception{
        this.jsonPath = jsonPath;
        parsing();
    }

    private void JSONArrayToList(JSONArray arr, SingleSubscription sub){

        for(int i = 0; i < arr.length(); i++){
            sub.setUlrParams(arr.getString(i));
        }

    }

    @Override
    public void parsing() throws Exception{

        FileReader reader = new FileReader(this.jsonPath);
        JSONArray fetched = new JSONArray(new JSONTokener(reader));
        Subscription result = new Subscription(this.jsonPath);

        for(int i = 0; i < fetched.length(); i++){

            JSONObject source = fetched.getJSONObject(i);
            JSONArray urlParams = source.getJSONArray("urlParams");
            String url = source.getString("url");
            String urlType = source.getString("urlType");

            List<String> ParamsList = new ArrayList<>();
            SingleSubscription sub = new SingleSubscription(url, ParamsList, urlType);

            JSONArrayToList(urlParams, sub);

            result.addSingleSubscription(sub);
        }

        this.response = result;
    }
}
