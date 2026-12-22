package embarque;

import java.nio.file.Path;

import org.neo4j.configuration.GraphDatabaseSettings;
import org.neo4j.dbms.api.DatabaseManagementService;
import org.neo4j.dbms.api.DatabaseManagementServiceBuilder;
import org.neo4j.graphdb.GraphDatabaseService;
import org.neo4j.graphdb.Transaction;
import org.neo4j.graphdb.Result;

import java.util.Map;


/* mode embarque, arret du serveur au prealable */
/* cibler le bon chemin */
/* modifier le chemin des plugins car apoc....jar pose un conflit donc
 * pointer sur un rep de plugins prive d'apoc a creer au prealable ici embedded-plugins a la racine du rep. neo4j
 */


public class Ex4_Correction_Embedded {

	static String neo4jPath =
		    "/home/isa/Enseignement/BasesDeDonnees/NoSQL/Applicatifs/Neo4J/Neo4J_26";

		private static final Path DATABASE_PATH =
		    Path.of(neo4jPath + "/neo4j-community-5.26.20");

		public static void main(String[] args) {

		    System.out.println(
		            "Répertoire Neo4j : "
		            + DATABASE_PATH.toAbsolutePath().normalize()
		    );

		    DatabaseManagementService managementService =
		            new DatabaseManagementServiceBuilder(DATABASE_PATH)
		                    .setConfig(
		                            GraphDatabaseSettings.plugin_dir,
		                            Path.of(
		                                    neo4jPath + "/embedded-plugins"
		                            )
		                    )
		                    .build();

		    GraphDatabaseService database =
		            managementService.database("neo4j");

		    
		    String cypher = """
		    	    MATCH (c1:Commune {nom: $name}), (c2:Commune)
		    	    WHERE c1.longitude < c2.longitude
		    	    RETURN c2.nom AS name, c2.codeinsee AS codeinsee
		    	    """;

		    	Map<String, Object> params = Map.of(
		    	    "name", "MONTPELLIER"
		    	);

            try (Transaction tx = database.beginTx();
            		     Result result = tx.execute(cypher, params)) {

            		    while (result.hasNext()) {
            		        Map<String, Object> row = result.next();

            		        String name = (String) row.get("name");
            		        long codeInsee = (long) row.get("codeinsee");

            		        System.out.println(
            		            "Commune : " + name +
            		            " | INSEE : " + codeInsee
            		        );
            		    }
                tx.commit();
            }

         finally {

            managementService.shutdown();
            System.out.println("Base arrêtée.");
        }
    }

}
