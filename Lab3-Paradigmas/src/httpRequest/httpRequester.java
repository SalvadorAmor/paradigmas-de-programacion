package httpRequest;

import java.net.HttpURLConnection;
import java.net.URI;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.io.Serializable;

/* Esta clase se encarga de realizar efectivamente el pedido de feed al servidor de noticias
 * Leer sobre como hacer una http request en java
 * https://www.baeldung.com/java-http-request
 * */

public class httpRequester implements Serializable{
	
	public String getFeedRss (String urlFeed) throws Exception{
		String feedRssXml = new String();
		URI temp_url = new URI(urlFeed);
		URL url = temp_url.toURL();
		HttpURLConnection con = (HttpURLConnection) url.openConnection();
		con.setRequestMethod("GET");
		if(con.getResponseCode() == 200){
			feedRssXml = new String(con.getInputStream().readAllBytes(), StandardCharsets.UTF_8);
		}
		con.disconnect();
		return feedRssXml;
	}

	public String getFeedReedit(String urlFeed) {
		String feedReeditJson = null;
		return feedReeditJson;
	}

}
