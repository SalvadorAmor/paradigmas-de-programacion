import httpRequest.httpRequester;
import parser.*;
import scala.Tuple2;
import subscription.*;

import java.util.List;
import java.util.ArrayList;

import feed.*;
import namedEntity.heuristic.*;
import namedEntity.NamedEntity;

import org.apache.spark.api.java.JavaRDD;
import org.apache.spark.api.java.JavaSparkContext;
import org.apache.spark.sql.SparkSession;
import org.apache.spark.api.java.JavaPairRDD;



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
     * Processes a feed to extract named entities from each article and prints them.
     *
     * @param feed the feed whose articles are analyzed
     */
    private static void setNamedEntities(Feed feed, SparkSession ss) {
        JavaSparkContext sc = new JavaSparkContext(ss.sparkContext());
        JavaRDD<Article> artRDD = sc.parallelize(feed.getArticleList());
        
       JavaRDD<NamedEntity> neRDD = artRDD.flatMap( art -> {
            Heuristic heuristic = new QuickHeuristic();
            art.computeNamedEntities(heuristic);
            List<NamedEntity> namedEntityList = art.getNamedEntityList();
            return namedEntityList.iterator();
        });

        JavaPairRDD<String, Integer> nePair = neRDD.mapToPair( ne -> {
            return new Tuple2<>( ne.getName() , ne.getFrequency());
        });

        JavaPairRDD<String, Integer> counts = nePair.reduceByKey((i1, i2) -> i1 + i2);

        List<Tuple2<String, Integer>> output = counts.collect();


        for (Tuple2<?, ?> tuple : output) {
            System.out.println(tuple._1() + ": " + tuple._2() + "\n");
        }

        sc.close();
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
        void process(Feed feed, SparkSession ss);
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
        public void process(Feed feed, SparkSession ss) {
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
        public void process(Feed feed, SparkSession ss) {
            setNamedEntities(feed, ss);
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

			SparkSession spark = SparkSession
                .builder()
                .appName("FeedReaderMain")
                .master("local[*]")
                .getOrCreate();

            JavaSparkContext sc = new JavaSparkContext(spark.sparkContext());
            

        try {
            List<SingleSubscription> subs = loadSubscriptions("config/subscriptions.json");
			JavaRDD<SingleSubscription> rdd = sc.parallelize(subs);
            
            httpRequester client = new httpRequester();

            JavaRDD<Article> feedRDD = rdd.flatMap(sub -> {
                List<Article> art = new ArrayList<>();
                for (int i = 0; i < sub.getUlrParams().size(); i++) {
                    String url = sub.getFeedToRequest(i);
                    String raw = client.getFeedRss(url);
                    Feed feed = (Feed) new RssParser(raw).getResponse();
                    art.addAll(feed.getArticleList());
                }
                
                return art.iterator();
            });
            Feed feed = new Feed("All");
            feed.setArticleList(feedRDD.collect());
            
            processor.process(feed, spark);

        } catch (Exception e) {
            System.err.println("Error en main: " + e.getMessage());
            e.printStackTrace();
        }

        sc.close();
        spark.stop();
    }
}