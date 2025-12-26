package parser;

import java.io.ByteArrayInputStream;
import java.text.SimpleDateFormat;
import java.util.Date;

import feed.*;

import javax.xml.parsers.DocumentBuilder;
import javax.xml.parsers.DocumentBuilderFactory;

import org.w3c.dom.Document;
import org.w3c.dom.NodeList;
import org.w3c.dom.Element;
import org.w3c.dom.Node;

import java.io.Serializable;
/* Esta clase implementa el parser de feed de tipo rss (xml)
 * https://www.tutorialspoint.com/java_xml/java_dom_parse_document.htm 
 * */

public class RssParser extends GeneralParser implements Serializable{
    public String rawXml;

    public RssParser(String xml) throws Exception{
        this.rawXml = xml;
        parsing();
    } 
    /**
     * Método para parsear el contenido XML
     * @param rawXml El contenido XML a parsear
     * @return Una lista de artículos
     * @throws Exception Si salta un error
     */
    @Override
    public void parsing() throws Exception {
        Document doc = parseToRss(this.rawXml); // Document es el objeto DOM que representa el XML
        String siteName = siteNameParse(doc);
        this.response = new Feed(siteName);
        extractArticles(doc);
    }

    /**
     * Método para convertir el string crudo a un objeto DOM
     * @param rawXml El string crudo a parsear
     * @return Un objeto DOM que representa el XML
     */
    private Document parseToRss(String rawXml) throws Exception {
        DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance(); 
        DocumentBuilder doc = factory.newDocumentBuilder();
        ByteArrayInputStream input = new ByteArrayInputStream(rawXml.getBytes("UTF-8"));
        Document xmldoc = doc.parse(input);
        return xmldoc;            
    }
    /**
     * Método para extraer artículos del objeto DOM
     * @param doc El objeto DOM que representa el XML
     * @return Una lista de artículos
     */
    private void extractArticles(Document doc) {
        NodeList items = doc.getElementsByTagName("item");
        for (int i = 0; i < items.getLength(); i++) {
            Element item = (Element) items.item(i);
            String title = getTagValue("title", item);
            String text = getTagValue("description", item);
            Date pubDate = getTagDate("pubDate", item);
            String link = getTagValue("link", item);
            ((Feed) this.response).addArticle(new Article(title, text, pubDate, link));
        }
    }
    /**
     * Método para obtener el valor de un tag dentro de un elemento
     * @param tag
     * @param element
     * @return
     */
    private static String getTagValue(String tag, Element element) {
        Node node = element.getElementsByTagName(tag).item(0);
        return (node != null) ? node.getTextContent() : null;
    }
    /**
     * Método para obtener la fecha de un tag dentro de un elemento
     * @param tag
     * @param element
     * @return
     */
    private static Date getTagDate(String tag, Element element) {
        String raw = getTagValue(tag, element);
        if (raw == null) return null;
        // Intento parsear la fecha sino devuelvo null y muestro un error
        try { 
            SimpleDateFormat formatter = new SimpleDateFormat(
                "EEE, dd MMM yyyy HH:mm:ss Z", java.util.Locale.ENGLISH
            ); 
            return formatter.parse(raw); 
        } catch (Exception e) { return null; }
    }

      /**
     * Método para obtener el nombre del sitio desde un DOM.
     * @param xmldoc :DOM
     * @return siteName :String
     */
    private static String siteNameParse(Document xmldoc){
        Node node = xmldoc.getElementsByTagName("title").item(0);
        return (node != null) ? node.getTextContent() : null;
    }
}
