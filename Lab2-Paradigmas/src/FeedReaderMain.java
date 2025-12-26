// tar -czvf archivo.tar.gz carpeta/
import httpRequest.httpRequester;
import parser.*;
import subscription.*;

import java.util.List;
import java.util.stream.Collectors;

import feed.*;
import namedEntity.heuristic.*;
import namedEntity.NamedEntity;



public class FeedReaderMain {

    /**
     * Prints command usage help.
     */
    private static void printHelp(){
        System.out.println("Please, call this program in correct way: FeedReader [-ne]");
    }
    
    /**
     * Loads subscription definitions from a JSON file.
     *
     * @param path the filesystem path to the subscriptions.json
     * @return list of SingleSubscription objects
     * @throws Exception if parsing or IO fails
     */
    private static List<SingleSubscription> loadSubscriptions(String path) throws Exception {
        SubscriptionParser parser = new SubscriptionParser(path);
        Subscription subscription = (Subscription) parser.getResponse();
        return subscription.getSubscriptionsList();
    }

    /**
     * Splits a text into words, removing non-alphanumeric characters.
     *
     * @param text the raw text to tokenize
     * @return array of alphanumeric word tokens
     */
    //private static String[] getTextWord(String text) {
    //    String cleaned = text.replaceAll("[^a-zA-Z0-9 ]", "");
    //    return cleaned.split("\\s+");
    //}

    /**
     * Processes a feed to extract named entities from each article and prints them.
     *
     * @param feed the feed whose articles are analyzed
     */
    private static void setNamedEntities(Feed feed) {
        for (int i = 0; i < feed.getNumberOfArticles(); i++) {
            Article art = feed.getArticle(i);
            String title = art.getTitle();
            Heuristic heuristic = new RandomHeuristic(); // Change heuristic here
            //Heuristic heuristic = new QuickHeuristic(); // Change heuristic here
            art.computeNamedEntities(heuristic);
            List<NamedEntity> namedEntityList = art.getNamedEntityList();
            Heuristic.printAll(namedEntityList, title);
        }
    }

    /**
     * Strategy interface for processing a Feed.
     */
    interface FeedProcessor {
        /**
         * Process a given Feed instance.
         *
         * @param feed the feed to process
         */
        void process(Feed feed);
    }

    /**
     * Implementation of FeedProcessor that prints feed contents.
     */
    static class PrintFeedProcessor implements FeedProcessor {
        /**
         * Prints the feed using its prettyPrint method.
         *
         * @param feed the feed to print
         */
        @Override
        public void process(Feed feed) {
            feed.prettyPrint();
        }
    }

    /**
     * Implementation of FeedProcessor that extracts named entities from a feed.
     */
    static class NamedEntityFeedProcessor implements FeedProcessor {
        /**
         * Extracts named entities from each article in the feed.
         *
         * @param feed feed article
         */
        @Override
        public void process(Feed feed) {
            setNamedEntities(feed);
        }
    }

    
    public static void main(String[] args) {
        System.out.println("************* FeedReader version 1.0 *************");
        if (args.length > 1) {
            printHelp();
            return;
        }
        boolean extractNE = (args.length == 1 && "-ne".equals(args[0])); 
        FeedProcessor processor = extractNE
            ? new NamedEntityFeedProcessor()
            : new PrintFeedProcessor();

        try {
            List<SingleSubscription> subs = loadSubscriptions("config/subscriptions.json");
            httpRequester client = new httpRequester();

            for (SingleSubscription sub : subs.stream()
                                               .filter(s -> "rss".equals(s.getUrlType()))
                                               .collect(Collectors.toList())) {
                for (int i = 0; i < sub.getUlrParams().size(); i++) {
                    String url = sub.getFeedToRequest(i);
                    String raw = client.getFeedRss(url);
                    Feed feed = (Feed) new RssParser(raw).getResponse();
                    processor.process(feed);
                }
            }

        } catch (Exception e) {
            System.err.println("Error en main: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
