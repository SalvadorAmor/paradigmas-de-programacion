package feed;

import java.util.ArrayList;
import java.util.List;
import java.io.FileWriter;
import java.io.BufferedWriter;
import java.io.IOException;

/*Esta clase modela el concepto de Feed*/

public class Feed {
	String url;
	String type;
	private List<Article> articleList;
	
	public Feed(String url, String type) {
		this.url = url;
		this.type = type;
		this.articleList = new ArrayList<Article>();
	}
	
	public String getUrl(){
		return this.url;
	}
	public String getType(){
		return this.url;
	}
	public List<Article> getArticles(){
		return this.articleList;
	}

	public void addArticle(Article a){
		this.articleList.add(a);
	}
	
	
	@Override
	public String toString() {
		String feedString = "\n---------------------" + this.getUrl() + "---------------------\n";
		for (Article a: getArticles()){
			feedString+=a.toString();
		}
		return feedString;
	}

	
	public void prettyPrint(){
		System.out.println(this.toString());
	}

	public void filePrettyPrint(String dowloadPath){
		try {
		    FileWriter fstream = new FileWriter(dowloadPath, false); //true tells to append data.
		    BufferedWriter out = new BufferedWriter(fstream);
		    out.write(this.toString());
	        out.close();
		}
		catch (IOException e) {
		    System.err.println("Error: " + e.getMessage());
		}
	}
}
