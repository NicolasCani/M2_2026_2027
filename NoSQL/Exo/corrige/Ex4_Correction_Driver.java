package neo4j26;

import org.neo4j.driver.AuthTokens;
import org.neo4j.driver.Driver;
import org.neo4j.driver.GraphDatabase;
import org.neo4j.driver.Record;
import org.neo4j.driver.Session;
import org.neo4j.driver.SessionConfig;

import java.util.Map;

public class Ex4_Correction_Driver {

    public static void main(String[] args) {

        // Adresse du serveur Neo4j
        String uri = "bolt://localhost:7687";

        // Identifiants Neo4j
        String username = "neo4j";
        String password = "neo4j2026";

        try (Driver driver = GraphDatabase.driver(
                uri,
                AuthTokens.basic(username, password))) {

            // Vérifie que le serveur est accessible
            driver.verifyConnectivity();

            try (Session session = driver.session(
                    SessionConfig.forDatabase("neo4j"))) {

                String cypher = """
                    MATCH (c1:Commune {nom: $name}), (c2:Commune)
                    WHERE c1.longitude < c2.longitude
                    RETURN c2.nom AS name, c2.codeinsee AS codeinsee
                    """;

                Map<String, Object> parameters = Map.of(
                        "name", "MONTPELLIER"
                );

                var result = session.run(cypher, parameters);

                while (result.hasNext()) {

                    Record record = result.next();

                    String name =
                            record.get("name").asString();

                    long codeInsee =
                            record.get("codeinsee").asLong();

                    System.out.println(
                            "Commune : " + name +
                            " | INSEE : " + codeInsee
                    );
                }
            }
        }
    }
}
