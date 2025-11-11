# Configuration Maven Profiles (optionnel)

## Pour ajouter des profiles au pom.xml (avancé), vous pouvez faire:

```xml
<profiles>
    <!-- Profile: build avec tous les détails -->
    <profile>
        <id>verbose</id>
        <build>
            <plugins>
                <plugin>
                    <groupId>org.apache.maven.plugins</groupId>
                    <artifactId>maven-compiler-plugin</artifactId>
                    <configuration>
                        <showWarnings>true</showWarnings>
                        <showDeprecation>true</showDeprecation>
                    </configuration>
                </plugin>
            </plugins>
        </build>
    </profile>
    
    <!-- Profile: build minimal (tests skipped) -->
    <profile>
        <id>quick</id>
        <properties>
            <maven.test.skip>true</maven.test.skip>
        </properties>
    </profile>
</profiles>
```

Usage:
```bash
mvn clean package -P quick
mvn clean package -P verbose
```

